import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/app_logo.dart';

/// Ilova ichidagi to'lov cheki (2026-11-26, egasi namunasi `design/references/image copy 69.png`:
/// "tiniq, haqiqiy qog'ozga o'xshagan, animatsiyalari bilan, Tezkor Himoya matnlari"):
/// to'q fon, tepada "To'lov cheki" va summa, printer tirqishi (ko'k chiroqcha), qog'oz tirqishdan
/// pastga sekin chiqadi (har qatorda yengil tebranish), keyin "TO'LANDI" muhri bosiladi; tishli
/// pastki chet, shtrix-kod va rahmat. Pastda: "Qayta chiqarish" (animatsiya qaytadan) va
/// "Tayyor"; tepada o'ngda — rasmiy PDF chek ([onPdf]). "Harakatni kamaytirish"da darhol.
///
/// Ma'lumot — backenddagi to'lov (`GET /payments/{id}`); ilova summani hisoblamaydi.
Future<void> showPaymentReceipt(
  BuildContext context, {
  required PaymentStatusInfo info,
  Future<bool> Function()? onPdf,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      transitionDuration: motionDurationOf(context, const Duration(milliseconds: 320)),
      reverseTransitionDuration: motionDurationOf(context, const Duration(milliseconds: 240)),
      pageBuilder: (_, _, _) => PaymentReceiptScreen(info: info, onPdf: onPdf),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ),
  );
}

class PaymentReceiptScreen extends StatefulWidget {
  const PaymentReceiptScreen({super.key, required this.info, this.onPdf});

  final PaymentStatusInfo info;
  final Future<bool> Function()? onPdf;

  /// Chek raqami: `TH-` va to'lov id sining oxirgi 8 belgisi (katta harf).
  static String numberOf(String id) {
    final clean = id.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase();
    return 'TH-${clean.length <= 8 ? clean : clean.substring(clean.length - 8)}';
  }

  @override
  State<PaymentReceiptScreen> createState() => _PaymentReceiptScreenState();
}

class _PaymentReceiptScreenState extends State<PaymentReceiptScreen> with TickerProviderStateMixin {
  /// Qog'oz chiqishi (0 — tirqishda, 1 — to'liq chiqqan).
  late final AnimationController _print = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  /// Muhr bosilishi.
  late final AnimationController _stamp = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  /// Printer chirog'i.
  late final AnimationController _led = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Timer? _ticks;
  bool _pdfBusy = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context)) {
      _print.value = 1;
      _stamp.value = 1;
    } else {
      unawaited(_run());
    }
  }

  Future<void> _run() async {
    _stamp.value = 0;
    _print.value = 0;
    unawaited(_led.repeat(reverse: true));
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    // Printer "chiqillashi" — chiqish davomida yengil tebranishlar.
    _ticks?.cancel();
    _ticks = Timer.periodic(const Duration(milliseconds: 180), (_) => HapticFeedback.selectionClick());
    await _print.animateTo(1, curve: const _PrinterCurve());
    _ticks?.cancel();
    if (!mounted) return;
    _led.stop();
    _led.value = 1;
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    await _stamp.forward(from: 0);
  }

  Future<void> _openPdf() async {
    final open = widget.onPdf;
    if (open == null || _pdfBusy) return;
    setState(() => _pdfBusy = true);
    final ok = await open();
    if (!mounted) return;
    setState(() => _pdfBusy = false);
    if (!ok) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).commonClickReceiptFailed)));
    }
  }

  @override
  void dispose() {
    _ticks?.cancel();
    _print.dispose();
    _stamp.dispose();
    _led.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final info = widget.info;
    final amount = formatSom(info.amount, lang);
    final method = _methodLabel(l, info.method);
    final media = MediaQuery.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.receiptNight,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.receiptNightTop, AppColors.receiptNight],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Sarlavha.
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Row(
                    children: [
                      const SizedBox(width: 48),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              l.commonReceiptTitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l.commonReceiptPaidWith(amount, method),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white.withValues(alpha: 0.65)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: widget.onPdf == null
                            ? null
                            : IconButton(
                                key: const ValueKey('receipt-pdf'),
                                tooltip: l.commonReceiptPdf,
                                onPressed: _pdfBusy ? null : _openPdf,
                                icon: _pdfBusy
                                    ? const SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : const Icon(AppIcons.share, color: Colors.white),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                // Printer va qog'oz.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          children: [
                            _PrinterSlot(led: _led, onTap: _run),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: _PaperArea(
                                  print: _print,
                                  child: _Paper(info: info, stamp: _stamp, method: method, amount: amount),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Tugmalar.
                Padding(
                  padding: EdgeInsets.fromLTRB(18, 12, 18, media.padding.bottom > 0 ? 4 : 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: _PillButton(
                          key: const ValueKey('receipt-again'),
                          label: l.commonReceiptAgain,
                          icon: AppIcons.receipt,
                          dark: true,
                          onTap: reduceMotionOf(context) ? null : _run,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PillButton(
                          key: const ValueKey('receipt-done'),
                          label: l.commonReceiptDone,
                          dark: false,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _methodLabel(AppLocalizations l, String method) => switch (method) {
    'click' => 'Click',
    'atmos' => 'ATMOS',
    'payme' => 'Payme',
    'uzum' => 'Uzum',
    _ => l.commonReceiptMethodCard,
  };
}

/// Printer qog'ozni bir tekis emas, "qadam-qadam" chiqaradi: tezlik biroz to'lqinlanadi, oxirida
/// sekinlashadi.
class _PrinterCurve extends Curve {
  const _PrinterCurve();

  @override
  double transformInternal(double t) {
    final base = Curves.easeOutCubic.transform(t);
    final wobble = math.sin(t * math.pi * 14) * 0.008 * (1 - t);
    return (base + wobble).clamp(0.0, 1.0);
  }
}

/// Printer tirqishi: kumushrang yumaloq tasma, ichida qora chiziq (qog'oz chiqadigan joy) va
/// o'ngda miltillovchi ko'k chiroqcha. Bosilsa — chek qayta chiqadi.
class _PrinterSlot extends StatelessWidget {
  const _PrinterSlot({required this.led, required this.onTap});

  final Animation<double> led;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF3F4F7), Color(0xFFC9CDD6), Color(0xFFA9AEBA)],
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 14, offset: const Offset(0, 6)),
          ],
        ),
        child: Stack(
          children: [
            // Tirqish.
            Positioned(
              left: 12,
              right: 12,
              bottom: 5,
              child: Container(
                height: 5,
                decoration: BoxDecoration(color: const Color(0xFF15171C), borderRadius: BorderRadius.circular(3)),
              ),
            ),
            Positioned(
              right: 16,
              top: 7,
              child: AnimatedBuilder(
                animation: led,
                builder: (_, _) => Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(AppColors.brandBlue.withValues(alpha: 0.35), AppColors.brandBlue, led.value),
                    boxShadow: [
                      BoxShadow(color: AppColors.brandBlue.withValues(alpha: 0.6 * led.value), blurRadius: 6),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Qog'oz tirqish ostidan chiqadi: ko'rinadigan joy kesiladi, qog'oz tepadan pastga suriladi.
/// Uzun chek to'liq chiqqach suriladi.
class _PaperArea extends StatelessWidget {
  const _PaperArea({required this.print, required this.child});

  final Animation<double> print;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: print,
          builder: (context, child) => SingleChildScrollView(
            physics: print.value < 1 ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            child: FractionalTranslation(translation: Offset(0, print.value - 1), child: child),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Chek qog'ozi.
class _Paper extends StatelessWidget {
  const _Paper({required this.info, required this.stamp, required this.method, required this.amount});

  final PaymentStatusInfo info;
  final Animation<double> stamp;
  final String method;
  final String amount;

  static const ink = Color(0xFF26282E);
  static const faint = Color(0xFF6B6F78);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    final paid = info.paidAt;
    final date = paid == null ? '' : DateFormat('dd.MM.yyyy  HH:mm', lang.startsWith('uz') ? 'uz' : lang).format(paid);
    final number = PaymentReceiptScreen.numberOf(info.id);
    final title = info.description.trim().isNotEmpty ? serverText(context, info.description) : _kindLabel(l, info.kind);
    const mono = TextStyle(
      // Ilovaning Inter shrifti, raqamlar bir xil enli (har telefonda bir xil ko'rinadi).
      fontFamily: 'Inter',
      color: ink,
      fontSize: 12.5,
      height: 1.45,
      letterSpacing: 0.2,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    final strong = mono.copyWith(fontWeight: FontWeight.w700);
    Widget row(String k, String v, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k.toUpperCase(), style: mono.copyWith(color: faint)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(v, textAlign: TextAlign.end, style: style ?? strong),
          ),
        ],
      ),
    );

    return PhysicalShape(
      clipper: const _TornEdgeClipper(),
      clipBehavior: Clip.antiAlias,
      color: AppColors.receiptPaper,
      elevation: 8,
      shadowColor: Colors.black,
      child: DecoratedBox(
        // Qog'oz tusi: tepa biroz soyada (tirqishdan chiqqan), pastga oqaradi.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE9E8E3), AppColors.receiptPaper, Color(0xFFF7F6F1)],
            stops: [0, 0.08, 1],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AppLogo(height: 30)),
              const SizedBox(height: 8),
              // Brend nomi doim bitta qatorda (tor ekranda kichrayadi).
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'TEZKOR HIMOYA',
                  maxLines: 1,
                  style: mono.copyWith(fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: 5),
                ),
              ),
              Text(
                l.commonReceiptKind.toUpperCase(),
                textAlign: TextAlign.center,
                style: mono.copyWith(fontSize: 10.5, color: faint, letterSpacing: 2.4),
              ),
              const _Dashed(),
              row(l.commonReceiptNumber, number),
              if (date.isNotEmpty) row(l.commonReceiptDate, date),
              if (info.orderId.isNotEmpty) row(l.commonReceiptOrder, '#${_short(info.orderId)}'),
              row(l.commonReceiptMethod, method),
              const _Dashed(),
              Text(title, style: mono),
              const SizedBox(height: 4),
              row(l.commonReceiptAmount, amount, style: mono),
              const _Dashed(solid: true),
              // Jami va muhr.
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(l.commonReceiptTotal.toUpperCase(), style: strong.copyWith(fontSize: 14)),
                          // Muhr uchun joy (summa ostida qolmasin).
                          const SizedBox(width: 84),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                amount,
                                style: strong.copyWith(fontSize: 21, fontFamily: 'Onest', letterSpacing: -0.3),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      row(l.commonReceiptStatus, l.commonReceiptApproved),
                    ],
                  ),
                  Positioned(
                    left: 44,
                    top: -10,
                    child: _Stamp(animation: stamp, label: l.commonReceiptStamp, date: paid),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(height: 54, child: CustomPaint(painter: _BarcodePainter(info.id.isEmpty ? number : info.id))),
              const SizedBox(height: 6),
              Text(
                number.split('').join(' '),
                textAlign: TextAlign.center,
                style: mono.copyWith(fontSize: 11, color: faint, letterSpacing: 1.5),
              ),
              const SizedBox(height: 12),
              Text(
                l.commonReceiptThanks,
                textAlign: TextAlign.center,
                style: mono.copyWith(fontStyle: FontStyle.italic, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _short(String id) => id.length <= 10 ? id : id.substring(0, 8).toUpperCase();

  static String _kindLabel(AppLocalizations l, String kind) {
    final k = kind.toLowerCase();
    if (k.contains('subscription') || k.contains('plan')) return l.commonReceiptForPlan;
    if (k.contains('chat')) return l.commonReceiptForChat;
    if (k.contains('document')) return l.commonReceiptForDocument;
    if (k.contains('marketplace') || k.contains('order')) return l.commonReceiptForService;
    return l.commonReceiptForPayment;
  }
}

/// Chiziq: uzuq-uzuq (yoki to'liq).
class _Dashed extends StatelessWidget {
  const _Dashed({this.solid = false});

  final bool solid;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: SizedBox(
      height: 1.2,
      child: CustomPaint(painter: _DashPainter(solid: solid)),
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter({required this.solid});

  final bool solid;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _Paper.ink.withValues(alpha: solid ? 0.85 : 0.45)
      ..strokeWidth = solid ? 1.2 : 1;
    if (solid) {
      canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), p);
      return;
    }
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(math.min(x + 3, size.width), size.height / 2), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.solid != solid;
}

/// "TO'LANDI" muhri: ko'k siyoh, qiya, ikki halqa, ichida sana; kattadan tushib "bosiladi".
class _Stamp extends StatelessWidget {
  const _Stamp({required this.animation, required this.label, required this.date});

  final Animation<double> animation;
  final String label;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2F5FD0);
    final d = date == null ? '' : DateFormat('dd.MM.yyyy').format(date!);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        if (t == 0) return const SizedBox(width: 78, height: 78);
        final scale = 1.6 - 0.6 * Curves.easeOutBack.transform(t);
        return Opacity(
          opacity: (t * 1.6).clamp(0.0, 0.78),
          child: Transform.rotate(
            angle: -0.21,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: Container(
        width: 78,
        height: 78,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: blue, width: 2.4),
        ),
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: blue.withValues(alpha: 0.8), width: 1),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Onest',
                      color: blue,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              if (d.isNotEmpty)
                Text(
                  d,
                  style: const TextStyle(fontFamily: 'Onest', color: blue, fontSize: 8, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shtrix-kod: to'lov id sidan aniqlangan chiziqlar (har chek uchun o'zgarmas).
class _BarcodePainter extends CustomPainter {
  const _BarcodePainter(this.seed);

  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    var h = 2166136261;
    final widths = <int>[];
    final source = seed.isEmpty ? 'tezkor' : seed;
    while (widths.length < 96) {
      for (final c in source.codeUnits) {
        h = ((h ^ c) * 16777619) & 0x7fffffff;
        widths.add(1 + h % 3);
        if (widths.length >= 96) break;
      }
      h = (h * 31 + 7) & 0x7fffffff;
    }
    final total = widths.fold(0, (a, b) => a + b) + 6;
    final unit = size.width / total;
    final p = Paint()..color = _Paper.ink;
    var x = unit * 3;
    for (var i = 0; i < widths.length; i++) {
      final w = widths[i] * unit;
      if (i.isEven) canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), p);
      x += w;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.seed != seed;
}

/// Qog'ozning pastki tishli cheti (yirtib olingan chek).
class _TornEdgeClipper extends CustomClipper<Path> {
  const _TornEdgeClipper();

  @override
  Path getClip(Size size) {
    const tooth = 12.0;
    const depth = 8.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - depth);
    var x = size.width;
    var up = false;
    while (x > 0) {
      x = math.max(0, x - tooth / 2);
      path.lineTo(x, up ? size.height - depth : size.height);
      up = !up;
    }
    path
      ..lineTo(0, size.height - depth)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(_TornEdgeClipper oldClipper) => false;
}

/// Pastdagi yumaloq tugmalar (namunadagidek: chapda to'q, o'ngda oq).
class _PillButton extends StatelessWidget {
  const _PillButton({super.key, required this.label, required this.dark, required this.onTap, this.icon});

  final String label;
  final bool dark;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : AppColors.brandInk;
    return Material(
      color: dark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, color: fg, size: 20), const SizedBox(width: 8)],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
