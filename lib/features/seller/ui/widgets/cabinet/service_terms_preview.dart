import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_terms.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/rule_text.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_config_controller.dart';

/// "Mijozga va'da" (web `SellerTermsPreview`): xizmat sahifasida mijoz
/// ko'radigan shartlar — bajarish muddati (qachondan hisoblanishi bilan),
/// kafolatlar, bajariladigan ishlar va ijrochi qoidalari
/// (`runtime-configuration?placement=service_detail`). Ochiladigan kapsula;
/// shartlar yo'q, yuklanmoqda yoki xato — hech narsa chizilmaydi.
class ServiceTermsPreview extends ConsumerWidget {
  const ServiceTermsPreview({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode;
    final terms = ref.watch(serviceTermsProvider((serviceId: serviceId, lang: lang))).value;
    if (terms == null || !terms.hasAny) return const SizedBox.shrink();
    return ServiceTermsCapsule(terms: terms);
  }
}

/// [ServiceTerms] kapsulasi (ma'lumot tayyor bo'lganda).
class ServiceTermsCapsule extends StatelessWidget {
  const ServiceTermsCapsule({super.key, required this.terms});

  final ServiceTerms terms;

  /// Muddat matni: "3 ish kuni · ish boshlangandan keyin".
  static String durationText(AppLocalizations l, TermsDuration d, String lang) {
    final n = d.value is int || d.value == d.value.roundToDouble()
        ? '${d.value.round()}'
        : (lang == 'en' ? '${d.value}' : '${d.value}'.replaceAll('.', ','));
    final value = switch (d.unit) {
      'minute' => l.sellerServicesCfgTermsMinutes(n),
      'hour' => l.sellerServicesCfgTermsHours(n),
      'day' => d.business ? l.sellerServicesCfgTermsBusinessDays(n) : l.sellerServicesCfgTermsDays(n),
      'week' => l.sellerServicesCfgTermsWeeks(n),
      'month' => l.sellerServicesCfgTermsMonths(n),
      _ => '$n ${d.unit}',
    };
    final start = switch (d.start) {
      'accept' => l.sellerServicesCfgTermsStartAccept,
      'payment' => l.sellerServicesCfgTermsStartPayment,
      _ => '',
    };
    // "·" oldingi bo'lakdan ajralmaydi (yolg'iz qolmasin).
    return [value, start].where((s) => s.isNotEmpty).join('\u00a0· ');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = terms;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final head = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    final body = theme.textTheme.bodyMedium?.copyWith(height: 1.4);
    final d = t.duration;
    Widget section(IconData icon, String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: head)),
            ],
          ),
          ...children,
        ],
      ),
    );
    Widget item(String title, String text, {String tag = ''}) => Padding(
      padding: const EdgeInsets.only(top: 8, left: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: title,
                  style: body?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (tag.isNotEmpty) TextSpan(text: '\u00a0· $tag', style: muted),
              ],
            ),
          ),
          if (text.isNotEmpty) ...[const SizedBox(height: 2), Text(text, style: muted)],
        ],
      ),
    );
    return InfoCapsule(
      icon: AppIcons.shieldCheck,
      title: l.sellerServicesCfgTermsTitle,
      summary: d != null ? durationText(l, d, lang) : l.sellerServicesCfgTermsLead,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.sellerServicesCfgTermsLead, style: muted),
          if (d != null)
            section(AppIcons.timer, l.sellerServicesCfgTermsDuration, [
              item(durationText(l, d, lang), d.business ? l.sellerServicesCfgTermsBusinessNote : ''),
            ]),
          if (t.guarantees.isNotEmpty)
            section(AppIcons.shieldCheck, l.sellerServicesCfgTermsGuarantees, [
              for (final g in t.guarantees) item(serverText(context, g.title), serverText(context, g.text)),
            ]),
          if (t.checklist.isNotEmpty)
            section(AppIcons.checklist, l.sellerServicesCfgTermsChecklist, [
              for (final c in t.checklist)
                item(
                  serverText(context, c.title),
                  serverText(context, c.text),
                  tag: c.required ? l.sellerServicesCfgTermsRequired : '',
                ),
            ]),
          if (t.executorRules.isNotEmpty)
            section(AppIcons.policy, l.sellerServicesCfgTermsRules, [
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 26),
                child: Text(l.sellerServicesCfgTermsRulesLead, style: muted),
              ),
              for (final r in t.executorRules)
                item(
                  r.title.isNotEmpty ? serverText(context, r.title) : l.sellerServicesCfgRulesUntitled,
                  ruleParagraphs(r.body).map((p) => serverText(context, p)).join('\n'),
                ),
            ]),
        ],
      ),
    );
  }
}
