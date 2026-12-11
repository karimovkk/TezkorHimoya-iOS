import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/case_countdown.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';

/// Holat kapsulasining ohangi: [action] — navbat sizda (to'liq ko'k), [active] — jarayonda (och ko'k), [done] —
/// yakunlangan (to'q yozuv, och kulrang), [danger] — bekor yoki muddati o'tgan (qizil), [neutral] — kutish,
/// to'xtatilgan (kulrang). Yashil va sariq yo'q (Buyurtmalar ranglari qoidasi, 2026-11-20).
enum ApplicationTone { action, active, done, danger, neutral }

/// Kartadagi holat: nom, ohang va (bo'lsa) muddat — kapsulada "· 24:11" sanog'i ([until] gacha, umumiy soniya
/// soatida — faqat kapsula qayta chiziladi). Muddat o'tganda [onExpired] bir marta.
class ApplicationStatus {
  const ApplicationStatus({
    required this.label,
    required this.tone,
    this.until,
    this.onExpired,
    this.warnBelow,
    this.icon,
    this.iconColor,
  });

  final String label;
  final ApplicationTone tone;

  /// Nom oldidagi kichik belgi (masalan, baho yulduzi); [iconColor] — o'z rangi (yo'q bo'lsa — yozuv rangida).
  final IconData? icon;
  final Color? iconColor;
  final DateTime? until;
  final VoidCallback? onExpired;

  /// Qolgan vaqt shundan kam bo'lsa kapsula qizil (advokatning javob muddati — [CaseCountdown.lawyerWarn]).
  final Duration? warnBelow;
}

/// Ariza kartasi (2026-12-02, egasi namunasi `design/references/2026-12-02/9.png` — mijozning «Arizalarim» va
/// advokatning «Buyurtmalar»i): tepada chapda "№ MP-…" kapsulasi (bosilsa raqam nusxalanadi), o'ngda kalendar
/// belgisi va sana; o'rtada qalin nom va "›"; pastda chapda kim bilan ([leadText] — mutaxassis yoki mijoz), o'ngda
/// holat kapsulasi. Joy yetmasa (tor ekran, katta matn) kapsula [leadText] ostiga tushadi, kapsula matni ham kerak bo'lsa ikki
/// qatorga o'tadi — hech narsa "…" bilan kesilmaydi. [footer] — karta pastidagi qo'shimcha (masalan, yangi buyurtmaga
/// javob tugmalari).
///
/// Ekran o'quvchida karta — bitta tugma (nom, raqam, sana, kim bilan, holat), raqam kapsulasi va [footer] tugmalari —
/// alohida. Bosiladigan joylar ≥ 48 pt.
class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.number,
    required this.title,
    required this.status,
    this.date,
    this.leadIcon,
    this.leadText = '',
    this.leadExtra = '',
    this.onTap,
    this.footer,
  });

  /// Ariza raqami ('' — kapsula yo'q).
  final String number;
  final String title;
  final ApplicationStatus status;
  final DateTime? date;

  /// Pastki qatorning chap qismi — kim bilan (mutaxassis, mijoz): kichik belgi va kulrang matn ('' — yo'q).
  final IconData? leadIcon;
  final String leadText;

  /// [leadText] ning ikkinchi bo'lagi (masalan, narx) — bo'linmaydi: sig'sa "matn · narx" bir qatorda, sig'masa
  /// narx alohida qatorda (yolg'iz "·" va "650 / 000 so'm" bo'linishi yo'q).
  final String leadExtra;
  final VoidCallback? onTap;
  final Widget? footer;

  static const radius = 20.0;

  /// Pastki qatorda "kim bilan" uchun eng kam joy: undan torroq bo'lsa (yoki eng uzun so'zi sig'masa) kapsula pastga
  /// tushadi.
  static const minLead = 120.0;

  /// Kartadagi sana: "16 sen 2026" (ilova tilida, nuqtasiz).
  static String dayOf(BuildContext context, DateTime d) =>
      formatDatePattern(d, 'd MMM y', Localizations.localeOf(context).toString()).replaceAll('.', '');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final muted = cs.onSurfaceVariant;
    final day = date == null ? '' : dayOf(context, date!);
    final top = Row(
      children: [
        if (number.isNotEmpty) Flexible(child: _NumberChip(number: number)) else const SizedBox(height: 48),
        const Spacer(),
        if (day.isNotEmpty) ...[
          const SizedBox(width: 10),
          Icon(AppIcons.calendar, size: 15, color: muted),
          const SizedBox(width: 5),
          Text(
            day,
            style: theme.textTheme.bodySmall!.copyWith(color: muted, fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
    final name = Row(
      children: [
        Expanded(
          child: LineFitText(
            title,
            maxLines: 3,
            style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700, height: 1.25),
          ),
        ),
        // "›" — faqat bosiladigan kartada (sahifa boshidagi karta bosilmaydi).
        if (onTap != null) ...[const SizedBox(width: 8), Icon(AppIcons.chevronRight, size: 20, color: muted)],
      ],
    );
    final bottom = LayoutBuilder(
      builder: (context, c) {
        final pill = _StatusPill(status: status);
        if (leadText.isEmpty && leadExtra.isEmpty) {
          return Align(alignment: AlignmentDirectional.centerEnd, child: pill);
        }
        final side = _Lead(icon: leadIcon, text: leadText, extra: leadExtra);
        final room = c.maxWidth - _StatusPill.widthOf(context, status) - 10;
        if (room < minLead || room < _Lead.minWidthOf(context, leadIcon, leadText, leadExtra)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              side,
              const SizedBox(height: 10),
              Align(alignment: AlignmentDirectional.centerEnd, child: pill),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: side),
            const SizedBox(width: 10),
            pill,
          ],
        );
      },
    );
    final label = [
      title,
      if (number.isNotEmpty) '№ $number',
      if (day.isNotEmpty) day,
      if (leadText.isNotEmpty) leadText,
      if (leadExtra.isNotEmpty) leadExtra,
      status.label,
    ].join(', ');
    return Semantics(
      container: true,
      button: onTap != null,
      label: label,
      onTap: onTap,
      child: Material(
        color: dark ? cs.surfaceContainer : cs.surface,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          excludeFromSemantics: true,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 14, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                top,
                const SizedBox(height: 2),
                ExcludeSemantics(
                  child: Padding(padding: const EdgeInsetsDirectional.only(start: 2), child: name),
                ),
                const SizedBox(height: 14),
                ExcludeSemantics(
                  child: Padding(padding: const EdgeInsetsDirectional.only(start: 2), child: bottom),
                ),
                if (footer != null) Padding(padding: const EdgeInsets.only(top: 14), child: footer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastki qatorning chap qismi: kichik belgi va kulrang matn (mutaxassis, mijoz) — kerak bo'lsa bir necha qatorda.
class _Lead extends StatelessWidget {
  const _Lead({required this.icon, required this.text, this.extra = ''});

  final IconData? icon;
  final String text;
  final String extra;

  static const _icon = 16.0;
  static const _gap = 6.0;

  static TextStyle styleOf(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600);
  }

  /// Ikkinchi bo'lak bo'linmaydi (bo'shliqlar — bo'linmas).
  static String whole(String s) => s.trim().replaceAll(' ', ' ');

  static TextPainter _painter(BuildContext context, String text) => TextPainter(
    text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(styleOf(context))),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();

  /// Eng uzun so'z (yoki butun ikkinchi bo'lak) va belgi sig'adigan en — undan tor joyda so'z bo'linardi.
  static double minWidthOf(BuildContext context, IconData? icon, String text, [String extra = '']) {
    var w = 0.0;
    for (final part in [text, if (extra.isNotEmpty) whole(extra)]) {
      if (part.isEmpty) continue;
      final painter = _painter(context, part);
      if (painter.minIntrinsicWidth > w) w = painter.minIntrinsicWidth;
      painter.dispose();
    }
    return w + (icon == null ? 0 : _icon + _gap) + 1;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = styleOf(context);
    final mark = icon;
    final tail = extra.isEmpty ? '' : whole(extra);
    final body = tail.isEmpty
        ? Text(text, style: style)
        : LayoutBuilder(
            builder: (context, c) {
              double widthOf(String s) {
                final painter = _painter(context, s);
                final w = painter.maxIntrinsicWidth;
                painter.dispose();
                return w;
              }

              // Juda tor joyda (320 pt, katta matn) narx bo'linmaydi — sig'guncha biroz kichrayadi.
              Widget tailText() => widthOf(tail) <= c.maxWidth
                  ? Text(tail, style: style)
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(tail, style: style, maxLines: 1, softWrap: false),
                    );
              if (text.isEmpty) return tailText();
              final joined = '$text · $tail';
              if (widthOf(joined) <= c.maxWidth) return Text(joined, style: style);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: style),
                  const SizedBox(height: 2),
                  tailText(),
                ],
              );
            },
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mark != null) ...[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(mark, size: _icon, color: cs.onSurfaceVariant),
          ),
          const SizedBox(width: _gap),
        ],
        Expanded(child: body),
      ],
    );
  }
}

/// "№ MP-20261102-0002 ⧉" — bosilsa raqam nusxalanadi (bosiladigan joy 48 pt, kapsula ~32).
class _NumberChip extends StatelessWidget {
  const _NumberChip({required this.number});

  final String number;

  Future<void> _copy(BuildContext context) async {
    final l = AppLocalizations.of(context);
    await HapticFeedback.selectionClick();
    await Clipboard.setData(ClipboardData(text: number));
    if (context.mounted) showSnack(context, l.commonCopied);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final style = theme.textTheme.bodySmall!.copyWith(
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
      letterSpacing: 0.3,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      container: true,
      button: true,
      label: l.commonNumberCopy(number),
      excludeSemantics: true,
      onTap: () => _copy(context),
      child: InkWell(
        key: const ValueKey('application-number'),
        onTap: () => _copy(context),
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 8, 6),
              decoration: BoxDecoration(
                color: dark ? cs.surfaceContainerHighest : cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              // Raqam bo'linmaydi: juda tor joyda biroz kichrayadi.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('№ $number', style: style, maxLines: 1, softWrap: false),
                    const SizedBox(width: 6),
                    Icon(AppIcons.copy, size: 14, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Holat kapsulasi; muddat bo'lsa — "· 24:11" (faqat kapsula har soniyada qayta chiziladi).
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final ApplicationStatus status;

  static const _padding = EdgeInsets.symmetric(horizontal: 12, vertical: 7);

  static TextStyle styleOf(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!
          .copyWith(fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()], height: 1.2);

  /// Kapsulaning bir qatordagi eni (sanoq bilan — eng keng "0:00:00").
  static double widthOf(BuildContext context, ApplicationStatus s) {
    final painter = TextPainter(
      text: TextSpan(
        text: s.until == null ? s.label : '${s.label} · 0:00:00',
        style: DefaultTextStyle.of(context).style.merge(styleOf(context)),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w + _padding.horizontal + (s.icon == null ? 0 : _iconSize + _iconGap);
  }

  static const _iconSize = 15.0;
  static const _iconGap = 5.0;

  /// Sanoq: `mm:ss`, bir soatdan ko'p bo'lsa — `h:mm:ss`.
  static String clock(Duration left) {
    final total = left.isNegative ? 0 : left.inSeconds;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final until = status.until;
    if (until == null) return _pill(context, status.label, warn: false);
    return CaseCountdown(
      until: until,
      onExpired: status.onExpired,
      warnBelow: status.warnBelow,
      builder: (context, left) => _pill(
        context,
        left > Duration.zero ? '${status.label} · ${clock(left)}' : status.label,
        warn: CaseCountdown.warningOf(context),
      ),
    );
  }

  Widget _pill(BuildContext context, String text, {required bool warn}) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final tone = warn ? ApplicationTone.danger : status.tone;
    final (Color fill, Color ink) = switch (tone) {
      ApplicationTone.action => (dark ? AppColors.brandBlue : cs.primary, dark ? Colors.white : cs.onPrimary),
      ApplicationTone.active => (cs.primary.withValues(alpha: dark ? 0.22 : 0.10), blue),
      ApplicationTone.done => (cs.onSurface.withValues(alpha: dark ? 0.14 : 0.07), cs.onSurface),
      ApplicationTone.danger => (cs.error.withValues(alpha: dark ? 0.2 : 0.09), cs.error),
      ApplicationTone.neutral => (cs.onSurfaceVariant.withValues(alpha: dark ? 0.18 : 0.10), cs.onSurfaceVariant),
    };
    return Container(
      key: const ValueKey('application-status'),
      padding: _padding,
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(18)),
      // Juda tor joyda (320 pt, katta matn) ikki qatorga o'tadi; eng uzun so'z sig'magudek bo'lsa — biroz kichrayadi.
      child: status.icon == null
          ? LineFitText(text, maxLines: 2, minScale: 1, style: styleOf(context).copyWith(color: ink))
          : LayoutBuilder(
              builder: (context, c) {
                final label = LineFitText(text, maxLines: 2, minScale: 1, style: styleOf(context).copyWith(color: ink));
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(status.icon, size: _iconSize, color: status.iconColor ?? ink),
                    const SizedBox(width: _iconGap),
                    // Qator ichida (eni cheklanmagan) — o'z enida; tor ustunda — sig'guncha o'raladi.
                    if (c.maxWidth.isFinite) Flexible(child: label) else label,
                  ],
                );
              },
            ),
    );
  }
}

/// Ariza raqami kapsulasi ("№ MP-…", bosilsa nusxalanadi, ≥ 48 pt) — kartadan tashqarida ham (2026-12-02, advokat
/// buyurtma sahifasining boshi ro'yxatdagi kartaning o'zi bilan bir xil ko'rinsin).
class ApplicationNumber extends StatelessWidget {
  const ApplicationNumber({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context) => _NumberChip(number: number);
}
