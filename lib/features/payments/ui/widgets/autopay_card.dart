import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/core/widgets/app_switch.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_features.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_subscription.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/logic/autopay_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_features_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_subscription_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/bind_card_screen.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';

/// Avtoto'lov (web `PlansPanel.AutopayCard`, 2026-11-23): joriy tarif,
/// keyingi to'lov sanasi va ulangan karta bir kartada, ostida avtoto'lov
/// kaliti (`PATCH /subscriptions/{id}/auto-renew`; oila a'zosida yo'q — tarifni
/// egasi boshqaradi) va «Kartani ulash».
/// Mijoz ham, advokat/yurist ham ko'radi; kartalar ro'yxati 403 bersa —
/// bo'lim umuman chizilmaydi. Bu yerdan pul yechilmaydi — faqat sozlama.
class AutopayCard extends ConsumerStatefulWidget {
  const AutopayCard({super.key, required this.plans, this.topGap = 0});

  /// Tarif nomini joriy tilda ko'rsatish uchun.
  final List<SubscriptionPlan> plans;

  /// Ustidagi bo'shliq — bo'lim chizilmasa (403) u ham yo'q.
  final double topGap;

  @override
  ConsumerState<AutopayCard> createState() => _AutopayCardState();
}

class _AutopayCardState extends ConsumerState<AutopayCard> {
  bool _saving = false;

  Future<void> _toggle(bool on, String fallbackId) async {
    final l = AppLocalizations.of(context);
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(mySubscriptionProvider.notifier).setRenewal(on, fallbackSubscriptionId: fallbackId);
      if (mounted) showSnack(context, l.paymentsAutopaySaved);
    } catch (_) {
      if (mounted) showSnack(context, l.paymentsAutopaySaveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _bind() async {
    final l = AppLocalizations.of(context);
    final added = await Navigator.of(
      context,
      rootNavigator: true,
    ).push<bool>(MaterialPageRoute(builder: (_) => const BindCardScreen()));
    if (added == true && mounted) showSnack(context, l.paymentsBindSaved);
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(autopayCardsProvider);
    // 403 — bo'lim yo'q (chizilmaydi). Yuklanish va xato — karta ichida.
    if (cards.value?.forbidden ?? false) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final sub = ref.watch(mySubscriptionProvider).value;
    final features = ref.watch(myFeaturesProvider).value;
    final subId = (sub?.id ?? '').isNotEmpty ? sub!.id : (features?.subscriptionId ?? '');
    final enabled = sub?.autoRenew ?? false;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);

    Widget body;
    if (cards.hasError && !cards.hasValue) {
      body = Row(
        children: [
          IconTile(icon: AppIcons.warning, size: 36, color: cs.error),
          const SizedBox(width: 12),
          Expanded(child: Text(l.paymentsAutopayCardsError, style: theme.textTheme.bodyMedium)),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => ref.invalidate(autopayCardsProvider),
            child: Text(l.commonRetry),
          ),
        ],
      );
    } else if (!cards.hasValue) {
      body = const Column(
        children: [
          Skeleton(height: 16),
          SizedBox(height: 10),
          Skeleton(height: 16),
          SizedBox(height: 10),
          Skeleton(height: 16),
        ],
      );
    } else {
      final card = cards.value!.primary;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Fact(
            icon: AppIcons.premium,
            label: l.paymentsAutopayCurrent,
            value: _planName(l, sub, features) ?? l.paymentsAutopayNone,
            hint: sub == null && !(features?.hasSubscription ?? false) ? l.paymentsAutopayNoneHint : null,
          ),
          _Fact(
            icon: AppIcons.calendar,
            label: l.paymentsAutopayNext,
            value: sub?.renewsAt != null ? formatDate(sub!.renewsAt) : '—',
            hint: sub?.renewsAt == null ? l.paymentsAutopayNextEmpty : null,
          ),
          _Fact(
            icon: AppIcons.card,
            label: l.paymentsAutopayCard,
            value: card?.label ?? l.paymentsAutopayNoCard,
            hint: card == null ? l.paymentsAutopayNoCardHint : null,
          ),
          const SizedBox(height: 6),
          // Oila a'zosi (2026-11-21): avtoto'lovni tarif egasi boshqaradi — kalit yo'q.
          if (sub?.coveredAsFamilyMember ?? false)
            Text(l.paymentsFamilyCovered, style: muted)
          else if (subId.isNotEmpty)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _saving ? null : () => _toggle(!enabled, subId),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FitText(
                            l.paymentsAutopayToggle,
                            style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
                          ),
                          FitText(
                            enabled ? l.paymentsAutopayOn : l.paymentsAutopayOff,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: enabled ? cs.primary : cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppSwitch(value: enabled, onChanged: _saving ? null : (v) => _toggle(v, subId)),
                  ],
                ),
              ),
            )
          else
            Text(l.paymentsAutopayNoSubscription, style: muted),
          const SizedBox(height: 10),
          WideButton(
            label: l.paymentsAutopayBind,
            icon: AppIcons.addCard,
            kind: WideButtonKind.secondary,
            onPressed: _bind,
          ),
        ],
      );
    }

    final card = AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconTile(icon: AppIcons.wallet, size: 44, selected: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sarlavha ostidagi izoh olib tashlandi (C1): pastdagi "Avtomatik yangilash" kaliti o'zi tushunarli.
                    Text(
                      l.paymentsAutopayTitle,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          body,
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppIcons.shieldCheck, size: 16, color: cs.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(child: Text(l.paymentsAutopaySafe, style: muted)),
            ],
          ),
        ],
      ),
    );
    return widget.topGap > 0
        ? Padding(
            padding: EdgeInsets.only(top: widget.topGap),
            child: card,
          )
        : card;
  }

  String? _planName(AppLocalizations l, MySubscription? s, MyFeatures? f) {
    final id = (s?.planId ?? '').isNotEmpty ? s!.planId : (f?.planId ?? '');
    // Id bo'lmasa — slug bo'yicha (2026-11-21: oila a'zosining obunasida faqat `plan_slug`).
    final slug = id.isEmpty ? (s?.planSlug ?? '').trim().toLowerCase() : '';
    for (final p in widget.plans) {
      if (id.isNotEmpty && p.id == id) return planNameOf(l, p);
      if (slug.isNotEmpty && p.slug.trim().toLowerCase() == slug) return planNameOf(l, p);
    }
    final name = s?.planName ?? '';
    return name.isNotEmpty ? serverTextIn(l, name) : null;
  }
}

/// Bir ma'lumot qatori: belgi, yorliq, qiymat (qalin) va ixtiyoriy izoh.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value, this.hint});

  final IconData icon;
  final String label;
  final String value;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 1),
                Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                if (hint != null) ...[
                  const SizedBox(height: 1),
                  Text(hint!, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
