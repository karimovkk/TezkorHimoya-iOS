import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_catalog.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_service.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_labels.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_capsule_summary.dart';

/// "Narx va shartlar" — ochiladigan kapsula (xizmat sahifasidagi
/// `InfoCapsule`): yopiq holatda ostida qisqa qiymat — narx va asosiy shart
/// ("220 000 so'm · 30 daqiqa", guruhda "600 000 so'm · 3 ta advokat", chatda
/// "… · yozma"); ochilganda — katalogdagi shartlar (`GET
/// /urgent-advokat/catalog`):
/// - narx (guruhda — bir advokat × soni = jami);
/// - uchrashuv davomiyligi, bir martalik bepul uzaytirish va keyingi har
///   daqiqa narxi (uchrashuvli xizmatda); chatda — "Aloqa turi: Yozma muloqot".
///
/// Narx faqat ko'rsatiladi (to'lov bosqichi yo'q); tanlangan aloqa turi
/// ([channel]) va advokatlar soni ([lawyers]) bilan hisoblanadi.
class UrgentTermsCapsule extends StatelessWidget {
  const UrgentTermsCapsule({
    super.key,
    required this.service,
    required this.catalog,
    required this.channel,
    required this.lawyers,
    this.initiallyOpen = false,
  });

  final UrgentService service;
  final UrgentCatalog catalog;

  /// Tanlangan aloqa turi (`video` | `chat`).
  final String channel;

  /// Guruhda advokatlar soni (boshqa xizmatda e'tiborga olinmaydi).
  final int lawyers;
  final bool initiallyOpen;

  /// Yopiq kapsula ostidagi qisqa qiymat.
  static String summaryOf(AppLocalizations l, String lang, UrgentService s, String channel, int lawyers) {
    // YTH: uch tur (audio, video, chat) — eng arzonidan ("90 000 so'mdan").
    final kinds = s.kindVariants.where((v) => v.price > 0).toList();
    if (kinds.length > 1) {
      final low = kinds.map((v) => v.price).reduce((a, b) => a < b ? a : b);
      return urgentKeep(l.urgentPriceFrom(formatSom(low, lang)));
    }
    final total = s.priceFor(channel, lawyerCount: s.isGroup ? lawyers : 1);
    final minutes = s.minutesFor(channel);
    return [
      if (total > 0) urgentKeep(formatSom(total, lang)),
      if (s.isGroup)
        urgentKeep(l.urgentLawyersN(lawyers))
      else if (minutes > 0)
        urgentKeep(l.urgentMinutesN(minutes))
      else
        l.urgentKindMetaChat,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final s = service;
    final n = s.isGroup ? lawyers : 1;
    final total = s.priceFor(channel, lawyerCount: n);
    final minutes = s.minutesFor(channel);
    String som(int v) => urgentKeep(formatSom(v, lang));
    return LayoutBuilder(
      builder: (context, c) => InfoCapsule(
        icon: AppIcons.card,
        title: l.urgentServiceTerms,
        summary: urgentCapsuleSummary(context, summaryOf(l, lang, s, channel, lawyers), c.maxWidth, emphasize: true),
        emphasize: true,
        initiallyOpen: initiallyOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s.kindVariants.length > 1) ...[
              // YTH: har tur o'z narxi bilan (audio, video, chat — katalog tartibida).
              for (final v in s.kindVariants)
                if (v.price > 0)
                  UrgentTermRow(label: UrgentLabels.channel(l, v.channel), value: som(v.price), strong: true),
            ] else if (total > 0) ...[
              if (s.isGroup) ...[
                UrgentTermRow(label: l.urgentServicePerLawyer, value: som(s.priceFor(channel))),
                UrgentTermRow(label: l.urgentLawyerCount, value: '$n'),
                UrgentTermRow(label: l.urgentTotal, value: som(total), strong: true),
              ] else
                UrgentTermRow(label: l.urgentPrice, value: som(total), strong: true),
            ],
            if (minutes > 0) ...[
              UrgentTermRow(label: l.urgentMetaMinutes, value: urgentKeep(l.urgentMinutesN(minutes))),
              if (catalog.freeExtensionOnceMinutes > 0)
                UrgentTermRow(
                  label: l.urgentMetaFree,
                  value: l.urgentServiceFreeOnce(urgentKeep(l.urgentMinutesN(catalog.freeExtensionOnceMinutes))),
                ),
              if (catalog.paidExtensionPricePerMinute > 0)
                UrgentTermRow(label: l.urgentServiceNextMinute, value: som(catalog.paidExtensionPricePerMinute)),
            ] else
              UrgentTermRow(label: l.urgentChannel, value: l.urgentChatWritten),
          ],
        ),
      ),
    );
  }
}

/// "Nom — qiymat" qatori (Buyurtmalardagi tafsilot qatori kabi): qiymat o'ng
/// chetda; bir qatorga sig'masa (tor ekran, katta matn) — nom ostida.
/// Hech narsa kesilmaydi.
class UrgentTermRow extends StatelessWidget {
  const UrgentTermRow({super.key, required this.label, required this.value, this.strong = false});

  final String label;
  final String value;

  /// Qiymat qalin va kattaroq (narx, jami).
  final bool strong;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final valueStyle = strong
        ? theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: LayoutBuilder(
          builder: (context, c) {
            final painter = TextPainter(
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: 1,
            );
            double width(String s, TextStyle style) {
              painter
                ..text = TextSpan(text: s, style: style)
                ..layout();
              return painter.width;
            }

            final inline = width(label, muted) + _gap + width(value, valueStyle) <= c.maxWidth;
            painter.dispose();
            if (!inline) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: muted),
                  const SizedBox(height: 2),
                  Text(value, style: valueStyle),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: Text(label, style: muted)),
                const SizedBox(width: _gap),
                Text(value, textAlign: TextAlign.end, style: valueStyle),
              ],
            );
          },
        ),
      ),
    );
  }
}
