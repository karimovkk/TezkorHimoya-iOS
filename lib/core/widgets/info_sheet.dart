import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

/// Ma'lumot oynasi (2026-12-03, egasi: buyurtma sahifasidagi «Muammo bormi?», «Jarayon tarixi» va boshqa bo'limlar
/// "pastga qarab ochilmasin, alohida pastdan chiqib kelsin"). [showActionSheet] oilasidan: tepada belgi — 3D rasm
/// ([art], o'qilmasa — [icon]) yoki fonsiz glif ([icon]), o'rtada aniq sarlavha, ostida qisqa holat ([summary]),
/// keyin bo'limning o'zi ([child]) — uzun bo'lsa oyna ichida suriladi (oyna ekrandan oshmaydi). Klaviatura chiqsa —
/// tarkib uning ustida.
///
/// Ochuvchi vidjet qayta qurilganda ochiq oyna ham yangilanishi uchun — [LiveInfoSheet].
class InfoSheet extends StatelessWidget {
  const InfoSheet({super.key, required this.title, required this.child, this.icon, this.art, this.summary = ''});

  final String title;
  final Widget child;
  final IconData? icon;

  /// 3D rasm (`assets/images/...png`); o'qilmasa — [icon].
  final String? art;
  final String summary;

  /// Tepadagi 3D rasm o'lchami.
  static const artSize = 72.0;

  /// Tepadagi glif o'lchami (rasm yo'q bo'lsa).
  static const glyphSize = 52.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // Uy chizig'i: [SheetFrame] uni allaqachon olib tashlagan (bu yerda 0); oynadan tashqarida — o'zi.
    final safe = keyboard > 0 ? 0.0 : MediaQuery.paddingOf(context).bottom;
    final glyphIcon = icon;
    final path = art;
    Widget? glyph;
    if (path != null) {
      glyph = Image.asset(
        path,
        width: artSize,
        height: artSize,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) =>
            glyphIcon == null ? const SizedBox.shrink() : IconTile(icon: glyphIcon, size: glyphSize),
      );
    } else if (glyphIcon != null) {
      glyph = IconTile(icon: glyphIcon, size: glyphSize);
    }
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              children: [
                if (glyph != null) ...[ExcludeSemantics(child: glyph), const SizedBox(height: 10)],
                Semantics(
                  header: true,
                  child: FitText(title, textAlign: TextAlign.center, style: SheetTitle.styleOf(theme)),
                ),
                if (summary.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    summary,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + safe), child: child),
          ),
        ],
      ),
    );
  }
}

/// Ochiq [InfoSheet] ochuvchi vidjetning eng so'nggi holatini ko'rsatadi: ochuvchi (sahifadagi qator yoki karta)
/// qayta qurilganda [update] chaqiriladi — oyna keyingi kadrda o'sha tarkib bilan yangilanadi (buyurtma holati,
/// to'lov, nazorat ro'yxati oyna ochiq turganda ham o'zgarsa). Bir vaqtda bitta oyna: [open] ikkinchi marta
/// bosilganda hech narsa qilmaydi.
class LiveInfoSheet {
  ValueNotifier<InfoSheet>? _live;

  bool get isOpen => _live != null;

  Future<void> open(BuildContext context, InfoSheet sheet) async {
    if (_live != null) return;
    final live = _live = ValueNotifier<InfoSheet>(sheet);
    try {
      await showActionSheet<void>(
        context,
        builder: (_) => ValueListenableBuilder<InfoSheet>(valueListenable: live, builder: (_, s, _) => s),
      );
    } finally {
      if (identical(_live, live)) _live = null;
    }
  }

  /// Ochiq oyna tarkibi — keyingi kadrda (oyna boshqa yo'lda: qurilish paytida uni belgilab bo'lmaydi).
  void update(InfoSheet sheet) {
    final live = _live;
    if (live == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) => live.value = sheet);
  }
}
