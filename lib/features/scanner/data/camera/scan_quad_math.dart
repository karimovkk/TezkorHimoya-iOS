import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

/// Jonli hujjat to'rtburchagi hisoblari (Flutter'siz, testlanadi). To'rtburchak — 8 son: chap yuqori, o'ng
/// yuqori, o'ng past, chap past (x, y), tik kadrda 0…1, chap yuqori boshlang'ich.
abstract final class ScanQuadMath {
  /// Kadr nuqtasi (0…1) → ko'rinish nuqtasi: kadr ko'rinishni to'ldiradi (BoxFit.cover — kamera qatlami
  /// `resizeAspectFill` bilan bir xil), ortiqchasi teng kesiladi.
  static Offset toView(double x, double y, Size image, Size view) {
    final s = _coverScale(image, view);
    final dx = (view.width - image.width * s) / 2;
    final dy = (view.height - image.height * s) / 2;
    return Offset(x * image.width * s + dx, y * image.height * s + dy);
  }

  /// Ko'rinish nuqtasi → kadr nuqtasi (0…1; ko'rinishdan tashqarida — chegaradan chiqishi mumkin).
  static Offset toImage(Offset p, Size image, Size view) {
    final s = _coverScale(image, view);
    final dx = (view.width - image.width * s) / 2;
    final dy = (view.height - image.height * s) / 2;
    return Offset((p.dx - dx) / (image.width * s), (p.dy - dy) / (image.height * s));
  }

  /// To'rtburchakning ko'rinishdagi to'rt nuqtasi.
  static List<Offset> quadToView(List<double> q, Size image, Size view) => [
    for (var i = 0; i < 4; i++) toView(q[i * 2], q[i * 2 + 1], image, view),
  ];

  static double _coverScale(Size image, Size view) {
    if (image.width <= 0 || image.height <= 0) return 1;
    return math.max(view.width / image.width, view.height / image.height);
  }

  /// Yuzasi (shnurli formula, 0…1 birlikda).
  static double area(List<double> q) => _polyArea([for (var i = 0; i < 4; i++) Offset(q[i * 2], q[i * 2 + 1])]);

  /// Ikki to'rtburchak kesishmasi / birlashmasi (0…1). Qavariq bo'lmasa — chegara qutilari bo'yicha.
  static double iou(List<double> a, List<double> b) {
    final pa = _points(a);
    final pb = _points(b);
    final areaA = _polyArea(pa);
    final areaB = _polyArea(pb);
    if (areaA <= 0 || areaB <= 0) return 0;
    double inter;
    if (isConvex(b) && isConvex(a)) {
      inter = _polyArea(_clip(pa, pb));
    } else {
      final ra = bounds(pa);
      final rb = bounds(pb);
      final i = ra.intersect(rb);
      inter = i.width <= 0 || i.height <= 0 ? 0 : i.width * i.height;
      final union = ra.width * ra.height + rb.width * rb.height - inter;
      return union <= 0 ? 0 : (inter / union).clamp(0.0, 1.0);
    }
    final union = areaA + areaB - inter;
    return union <= 0 ? 0 : (inter / union).clamp(0.0, 1.0);
  }

  /// Qavariqmi (burchaklar bir tomonga buriladi).
  static bool isConvex(List<double> q) {
    final p = _points(q);
    var sign = 0;
    for (var i = 0; i < 4; i++) {
      final c = _cross(p[i], p[(i + 1) % 4], p[(i + 2) % 4]);
      if (c.abs() < 1e-12) continue;
      final s = c > 0 ? 1 : -1;
      if (sign == 0) {
        sign = s;
      } else if (s != sign) {
        return false;
      }
    }
    return sign != 0;
  }

  /// [a] dan [b] ga [t] (0…1) qadar.
  static List<double> lerp(List<double> a, List<double> b, double t) => [
    for (var i = 0; i < 8; i++) a[i] + (b[i] - a[i]) * t,
  ];

  /// Burchaklarning eng katta siljishi (0…1).
  static double maxShift(List<double> a, List<double> b) {
    var m = 0.0;
    for (var i = 0; i < 4; i++) {
      final d = (Offset(a[i * 2], a[i * 2 + 1]) - Offset(b[i * 2], b[i * 2 + 1])).distance;
      if (d > m) m = d;
    }
    return m;
  }

  /// Nuqtalarni o'rab turgan quti.
  static Rect bounds(List<Offset> points) {
    var l = double.infinity, t = double.infinity, r = -double.infinity, b = -double.infinity;
    for (final p in points) {
      l = math.min(l, p.dx);
      t = math.min(t, p.dy);
      r = math.max(r, p.dx);
      b = math.max(b, p.dy);
    }
    return Rect.fromLTRB(l, t, r, b);
  }

  static List<Offset> _points(List<double> q) => [for (var i = 0; i < 4; i++) Offset(q[i * 2], q[i * 2 + 1])];

  static double _cross(Offset a, Offset b, Offset c) => (b.dx - a.dx) * (c.dy - b.dy) - (b.dy - a.dy) * (c.dx - b.dx);

  static double _polyArea(List<Offset> p) {
    if (p.length < 3) return 0;
    var s = 0.0;
    for (var i = 0; i < p.length; i++) {
      final j = (i + 1) % p.length;
      s += p[i].dx * p[j].dy - p[j].dx * p[i].dy;
    }
    return s.abs() / 2;
  }

  /// Sutherland–Hodgman: [subject] ni qavariq [clip] bilan kesadi.
  static List<Offset> _clip(List<Offset> subject, List<Offset> clip) {
    // Kesuvchining aylanish yo'nalishi (ichkari — shu tomonda).
    var orient = 0.0;
    for (var i = 0; i < clip.length; i++) {
      final j = (i + 1) % clip.length;
      orient += clip[i].dx * clip[j].dy - clip[j].dx * clip[i].dy;
    }
    final dir = orient >= 0 ? 1.0 : -1.0;
    var out = List<Offset>.of(subject);
    for (var i = 0; i < clip.length && out.isNotEmpty; i++) {
      final a = clip[i];
      final b = clip[(i + 1) % clip.length];
      bool inside(Offset p) => dir * ((b.dx - a.dx) * (p.dy - a.dy) - (b.dy - a.dy) * (p.dx - a.dx)) >= 0;
      Offset cut(Offset p, Offset q) {
        final d1 = (b.dx - a.dx) * (p.dy - a.dy) - (b.dy - a.dy) * (p.dx - a.dx);
        final d2 = (b.dx - a.dx) * (q.dy - a.dy) - (b.dy - a.dy) * (q.dx - a.dx);
        final t = d1 / (d1 - d2);
        return Offset(p.dx + (q.dx - p.dx) * t, p.dy + (q.dy - p.dy) * t);
      }

      final input = out;
      out = [];
      for (var k = 0; k < input.length; k++) {
        final p = input[k];
        final q = input[(k + 1) % input.length];
        final pin = inside(p);
        final qin = inside(q);
        if (pin) out.add(p);
        if (pin != qin) out.add(cut(p, q));
      }
    }
    return out;
  }
}

/// Jonli natijalarni kuzatuvchi: to'rtburchakni silliqlaydi, qisqa yo'qolishlarda ([lostAfter] gacha)
/// ko'rsatib turadi, barqarorlikni o'lchaydi ([stableSince] — hujjat qimirlamay turgan vaqt boshi) va
/// avtomatik suratga olishni bir marta "o'qlaydi" ([armed]): olingan hujjat ketmaguncha (yoki joyi
/// sezilarli o'zgarmaguncha) qayta olinmaydi.
class ScanQuadTracker {
  ScanQuadTracker({
    this.smoothing = 0.6,
    this.lostAfter = const Duration(milliseconds: 350),
    this.stableIoU = 0.9,
    this.rearmIoU = 0.6,
  });

  /// Yangi natijaga qadam (0…1): 1 — darhol, kichigi — silliqroq (sekinroq).
  final double smoothing;
  final Duration lostAfter;

  /// Shu o'xshashlikdan (IoU) kam bo'lsa — hujjat "qimirladi", barqarorlik qaytadan sanaladi.
  final double stableIoU;

  /// Olingan hujjatga o'xshashlik shundan kam bo'lsa — boshqa hujjat (yana avtomatik olinadi).
  final double rearmIoU;

  List<double>? _quad;
  Duration? _seenAt;
  List<double>? _anchor;
  Duration _anchorAt = Duration.zero;
  List<double>? _taken;

  /// Ko'rsatiladigan (silliqlangan) to'rtburchak; hujjat yo'q — null.
  List<double>? get quad => _quad;

  bool get visible => _quad != null;

  /// Hujjat qimirlamay turgan vaqtning boshi; hujjat yo'q — null.
  Duration? get stableSince => _anchor == null ? null : _anchorAt;

  /// [now] gacha qancha vaqt qimirlamay turibdi.
  Duration stableFor(Duration now) => _anchor == null ? Duration.zero : now - _anchorAt;

  /// Avtomatik suratga olish mumkinmi (hujjat ko'rinib turibdi va hali olinmagan).
  bool get armed => _quad != null && _taken == null;

  /// [at] paytdagi natija ([q] null — topilmadi).
  void add(List<double>? q, Duration at) {
    if (q == null) {
      final seen = _seenAt;
      if (_quad != null && (seen == null || at - seen >= lostAfter)) {
        _quad = null;
        _anchor = null;
        _taken = null;
      }
      return;
    }
    _seenAt = at;
    final prev = _quad;
    _quad = prev == null || ScanQuadMath.iou(prev, q) < 0.5
        ? List<double>.of(q)
        : ScanQuadMath.lerp(prev, q, smoothing);
    final anchor = _anchor;
    if (anchor == null || ScanQuadMath.iou(anchor, q) < stableIoU) {
      _anchor = List<double>.of(q);
      _anchorAt = at;
    }
    final taken = _taken;
    if (taken != null && ScanQuadMath.iou(taken, q) < rearmIoU) _taken = null;
  }

  /// Hozirgi hujjat olindi — u ketmaguncha qayta avtomatik olinmaydi.
  void markTaken() {
    final q = _quad;
    if (q != null) _taken = List<double>.of(q);
  }

  void reset() {
    _quad = null;
    _seenAt = null;
    _anchor = null;
    _taken = null;
  }
}
