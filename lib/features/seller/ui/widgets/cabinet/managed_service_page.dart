import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/activity_journal_screen.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/menu_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_groups.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_status_rules.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/category_names.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_chats_section.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_glyph.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_payout_plan_sheet.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_status_block.dart';

/// Xizmat sahifasini ochadi (ildiz navigatorida, o'ngdan kiradi — pastki menyu ustida). [live] — ro'yxatdagi
/// qator va "amal bajarilmoqda" belgisi: holat, narx yoki qoidalar o'zgarsa sahifa o'zi yangilanadi.
Future<void> openServiceDetailsPage(
  BuildContext context, {
  required ValueListenable<(ServiceRow, bool)> live,
  required ServiceDetailsPage Function(ServiceRow row, bool busy) builder,
}) {
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: ServiceDetailsPage.routeName),
      builder: (_) =>
          ValueListenableBuilder<(ServiceRow, bool)>(valueListenable: live, builder: (_, v, _) => builder(v.$1, v.$2)),
    ),
  );
}

/// Xizmat sahifasi (2026-12-04, egasi: "pastdan chiqmasin, to'g'ridan-to'g'ri yangi oyna ochilib, ichiga kirib
/// ketsin"; avval pastki oyna edi). Tepadan pastga:
///
/// 1. bosh karta — belgi, nom, toifa;
/// 2. «Holat» — Faol · Pauzada · Nofaol tanlagichi va bitta qator ma'no yoki sabab (kerak bo'lsa tuzatish);
/// 3. «Narx» — "Sizning narxingiz", "Tizim narxi", "Eng past narx (50%)", oshirish yo'li va pastki qatori
///    «Narxni o'zgartirish»;
/// 4. «Tajriba izohi» (yozilgan bo'lsa) — mijozlar xizmat kartasida ko'radigan matn;
/// 5. «Shu xizmat bo'yicha chatlar» (egasi yoqtirgan ko'rinish);
/// 6. qo'shimcha qatorlar bitta oq kartada (nom, ostida qisqa izoh, "›"): Qoidalarni ko'rish, To'lov rejasi,
///    Tarix, Yaxshilashni taklif qilish (egasi: ko'k havolalar ustma-ust — "yoqmadi");
/// 7. alohida kartada qizil «Xizmatni o'chirish»;
/// 8. pastda yagona asosiy tugma — «Tahrirlash».
///
/// Amal bosilsa sahifa yopilmaydi (forma, qoidalar oynasi ustida ochiladi); o'chirilsa — sahifa yopiladi.
class ServiceDetailsPage extends StatelessWidget {
  const ServiceDetailsPage({
    super.key,
    required this.row,
    required this.busy,
    required this.owner,
    required this.quietRules,
    required this.gateClosed,
    required this.showNegotiation,
    required this.onStatus,
    this.onUnlock,
    this.onFix,
    this.onEdit,
    this.onEditPrice,
    this.onRules,
    this.onRemove,
    this.onImprove,
  });

  static const routeName = 'seller-service';

  final ServiceRow row;
  final bool busy;
  final bool owner;
  final bool quietRules;
  final bool gateClosed;
  final bool showNegotiation;
  final Future<void> Function(String status) onStatus;
  final ValueChanged<StatusLock>? onUnlock;
  final ValueChanged<ServiceFix>? onFix;
  final VoidCallback? onEdit;
  final VoidCallback? onEditPrice;
  final VoidCallback? onRules;
  final VoidCallback? onRemove;
  final VoidCallback? onImprove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final item = row.item;
    final category = item.service.categoryTitle.isEmpty
        ? ''
        : categoryLabel(l, lang, title: item.service.categoryTitle);
    final rules = onRules != null && ServiceStatusBlock.rulesLinkShown(row, self: !owner, gateClosed: gateClosed);
    final more = <Widget>[
      if (rules)
        _PageRow(
          key: ValueKey('svc-rules-${item.id}'),
          icon: AppIcons.policy,
          title: l.sellerServicesV3RulesView,
          subtitle: l.sellerServicesV3RulesViewText,
          onTap: busy ? null : onRules,
        ),
      // 2026-12-03 MD §1.1: pul qaysi bosqichda va qancha o'tkazilishi.
      if (!owner)
        _PageRow(
          key: ValueKey('svc-payout-plan-${item.id}'),
          icon: AppIcons.coins,
          title: l.orderMoneyPlanOpen,
          subtitle: l.sellerServicesV3PlanText,
          onTap: () => showServicePayoutPlan(context, serviceId: item.id),
        ),
      // 2026-12-03 MD §4.3: xizmat bo'yicha harakatlar tarixi. Tashkilot egasi rejimida yo'q: `/users/me/...`
      // egasining o'z tarixini berardi, a'zoniki emas.
      if (!owner)
        _PageRow(
          key: ValueKey('svc-history-${item.id}'),
          icon: AppIcons.history,
          title: l.activityHistoryOpen,
          subtitle: l.sellerServicesV3HistoryText,
          onTap: () => openObjectHistory(context, type: 'service', id: item.id),
        ),
      if (onImprove case final improve?)
        _PageRow(
          key: ValueKey('svc-improve-${item.id}'),
          icon: AppIcons.lightbulb,
          title: l.sellerProposalsImprove,
          subtitle: l.sellerServicesV3ImproveText,
          onTap: busy ? null : improve,
        ),
    ];
    final sections = <Widget>[
      _Head(row: row, category: category),
      ServiceStatusBlock(
        row: row,
        busy: busy,
        self: !owner,
        owner: owner,
        quietRules: quietRules,
        gateClosed: gateClosed,
        showNegotiation: showNegotiation,
        page: true,
        onStatus: onStatus,
        onUnlock: onUnlock,
        onFix: onFix,
        onEditPrice: onEditPrice,
      ),
      if (more.isNotEmpty) MenuGroup(line: true, children: more),
      if (onRemove != null)
        MenuGroup(
          line: true,
          children: [
            _PageRow(
              key: ValueKey('svc-remove-${item.id}'),
              destructive: true,
              icon: AppIcons.delete,
              title: l.sellerServicesV3RemoveRow,
              onTap: busy ? null : onRemove,
            ),
          ],
        ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.sellerServicesV3PageTitle)),
      body: Column(
        key: ValueKey('svc-page-${item.id}'),
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              children: [
                for (final (i, w) in sections.indexed) ...[
                  if (i > 0) SizedBox(height: i == 1 ? 16 : 20),
                  FadeSlideIn(delay: staggerOf(i), child: w),
                  // Chatlar — holat va narxdan keyin; chat bo'lmasa bo'lim (oralig'i bilan) joy olmaydi.
                  if (i == 1 && !owner) ServiceChatsSection(serviceId: item.id, gap: 20),
                ],
              ],
            ),
          ),
          if (onEdit != null)
            CabinetBottomBar(
              child: WideButton(
                key: ValueKey('svc-edit-${item.id}'),
                label: l.commonEdit,
                icon: AppIcons.edit,
                onPressed: busy ? null : onEdit,
              ),
            ),
        ],
      ),
    );
  }
}

/// Bosh karta: kategoriya belgisi, nom (kesilmaydi) va toifa.
class _Head extends StatelessWidget {
  const _Head({required this.row, required this.category});

  final ServiceRow row;
  final String category;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final item = row.item;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ServiceGlyph(service: item.service, width: 52, muted: row.reason == HiddenReason.catalogOff),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: LineFitText(
                    catalogServiceName(l, item.service),
                    maxLines: 4,
                    style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                  ),
                ),
                if (category.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(category, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.3)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sahifadagi qator: ko'k chiziqli belgi, nom (so'z bo'linmaydi — eng uzun so'z sig'masa shrift kichrayadi), ostida
/// qisqa izoh, o'ngda "›". [destructive] — qizil, "›" siz.
class _PageRow extends StatelessWidget {
  const _PageRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tone = destructive ? cs.error : cs.primary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 22, color: tone),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LineFitText(
                        title,
                        maxLines: 6,
                        minScale: 1,
                        style: theme.textTheme.bodyLarge!.copyWith(
                          fontWeight: FontWeight.w500,
                          color: destructive ? cs.error : cs.onSurface,
                        ),
                      ),
                      if (subtitle case final s? when s.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        LineFitText(
                          s,
                          maxLines: 8,
                          minScale: 1,
                          style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.3),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!destructive) ...[
                  const SizedBox(width: 8),
                  Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
