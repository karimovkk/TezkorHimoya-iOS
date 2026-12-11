import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/balanced_text.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';

/// "Mutaxassis haqida" kartasidagi bitta ma'lumot qatori: fonsiz belgi,
/// kichik nom ("Hudud") va qiymat ("Toshkent shahri, Yunusobod tumani").
class LawyerProfileInfo {
  const LawyerProfileInfo({required this.icon, required this.label, this.value = '', this.items = const []});

  final IconData icon;
  final String label;
  final String value;

  /// Ro'yxat (yo'nalishlar): har biri alohida qatorda, oldida ko'k nuqta —
  /// nomlar ichidagi vergul ro'yxat vergullari bilan aralashmaydi.
  final List<String> items;
}

/// "Mutaxassis haqida" kartasi: o'zi haqida matn (uzun bo'lsa — 5 qator va
/// «Batafsil»), ostida ma'lumot qatorlari (yo'nalishlar, hudud, tillar,
/// tashkilot). Yo'nalishlar kapsulalar to'plami emas — nuqtali ro'yxat (har
/// biri o'z qatorida): ikkinchi qatorda yolg'iz kapsula qolmaydi.
class LawyerProfileAbout extends StatelessWidget {
  const LawyerProfileAbout({super.key, required this.bio, required this.emptyBio, this.info = const []});

  final String bio;

  /// Matn yo'q bo'lsa ko'rsatiladigan yozuv.
  final String emptyBio;
  final List<LawyerProfileInfo> info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (bio.trim().isNotEmpty)
            LawyerProfileBio(bio.trim())
          else
            Text(emptyBio, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45)),
          if (info.isNotEmpty) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
            const SizedBox(height: 4),
            for (final row in info) _InfoRow(row: row),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.row});

  final LawyerProfileInfo row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final value = theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w500);
    // Nuqta birinchi qatorning o'rtasida.
    final dotBox = MediaQuery.textScalerOf(context).scale(value.fontSize ?? 14) * (value.height ?? 1.43);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(icon: row.icon, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(row.label, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 1),
                  if (row.value.isNotEmpty)
                    BalancedText(row.value, textAlign: TextAlign.start, minScale: 0.6, style: value),
                  for (final item in row.items)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 14,
                            height: dotBox,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                              ),
                            ),
                          ),
                          Expanded(
                            child: BalancedText(item, textAlign: TextAlign.start, minScale: 0.6, style: value),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uzun matn: [maxLines] qatorgacha, sig'masa «Batafsil» bilan silliq ochiladi
/// va «Yig'ish» bilan yopiladi ("Harakatni kamaytirish"da — darhol).
class LawyerProfileBio extends StatefulWidget {
  const LawyerProfileBio(this.text, {super.key, this.maxLines = 5});

  final String text;
  final int maxLines;

  @override
  State<LawyerProfileBio> createState() => _LawyerProfileBioState();
}

class _LawyerProfileBioState extends State<LawyerProfileBio> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = DefaultTextStyle.of(context).style.merge(theme.textTheme.bodyMedium?.copyWith(height: 1.5));
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: widget.maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: c.maxWidth);
        final long = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MotionSize(
              duration: const Duration(milliseconds: 260),
              alignment: Alignment.topCenter,
              // Yopiq holatda ham "…" yo'q: matn kesilmaydi, faqat qisqa ko'rinishda
              // [maxLines] qator balandligida qirqiladi va pastki cheti so'nadi.
              child: _open || !long
                  ? Text(widget.text, style: style)
                  : _Faded(text: widget.text, style: style, lines: widget.maxLines),
            ),
            if (long)
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 48),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(() => _open = !_open),
                child: Text(_open ? l.lawyersReadLess : l.lawyersReadMore),
              ),
          ],
        );
      },
    );
  }
}

/// Matnning birinchi [lines] qatori, pastki qatori sekin so'nadi.
class _Faded extends StatelessWidget {
  const _Faded({required this.text, required this.style, required this.lines});

  final String text;
  final TextStyle style;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: c.maxWidth);
        final metrics = painter.computeLineMetrics();
        var height = 0.0;
        for (final m in metrics.take(lines)) {
          height += m.height;
        }
        painter.dispose();
        return SizedBox(
          height: height,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
              stops: [0, 1 - (metrics.isEmpty ? 0.2 : metrics.first.height / height).clamp(0.0, 1.0), 1],
            ).createShader(r),
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxHeight: double.infinity,
                child: Text(text, style: style),
              ),
            ),
          ),
        );
      },
    );
  }
}
