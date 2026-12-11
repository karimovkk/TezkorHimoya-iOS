import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_features.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_subscription.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_features_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_subscription_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plans_motion.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_catalog.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/cancel_subscription_sheet.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/feature_usage_tile.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_contract_section.dart';

/// "Mening tarifim": joriy tarif (`/clients/me`), tarif versiyasi va
/// shartnoma ([PlanContractSection] — shartlar qayd etilgani, o'zgargan
/// bo'lsa yangi shartlarga rozilik yoki «Yangilamaslik»), yangilanish holati (belgi va
/// izoh; yoqilgan — och ko'k, o'chirilgan — kulrang), imkoniyatlar limiti
/// to'lib boradigan chiziqlar bilan (`/subscriptions/me/features`) va
/// "Obunani bekor qilish" (pastdan chiqadigan tasdiqlash oynasi orqali).
/// Oila a'zosi sifatida qamrab olingan obunada (2026-11-21,
/// `covered_as_family_member`) bekor qilish, yangilanish va shartnoma
/// roziligi yo'q — ularni tarif egasi boshqaradi, o'rnida shu haqda izoh. Tarif
/// yo'q bo'lsa — ixcham karta (tariflar sahifasi kartani faqat obuna bo'lsa
/// yoki uni o'qib bo'lmasa ko'rsatadi; bu holat vidjetning o'zi to'liq
/// bo'lishi uchun qoldirilgan — boshqa joyda ishlatilsa ham to'g'ri chiqadi,
/// `no_data_badges_test` uni tekshiradi).
class MyPlanCard extends ConsumerStatefulWidget {
  const MyPlanCard({super.key, required this.plans});

  /// Tarif nomini joriy tilda ko'rsatish uchun.
  final List<SubscriptionPlan> plans;

  @override
  ConsumerState<MyPlanCard> createState() => _MyPlanCardState();
}

class _MyPlanCardState extends ConsumerState<MyPlanCard> {
  bool _busy = false;

  /// Shu ekranda bekor qilindi (profil yangilanguncha).
  bool _stopped = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final subscription = ref.watch(mySubscriptionProvider);
    final features = ref.watch(myFeaturesProvider).value;
    // "Harakatni kamaytirish"da AnimatedSize yo'q (nol davomiylikda u o'z joylashuvi ichida qayta chiziladi).
    Widget sized(Widget child) => plansStill(context)
        ? child
        : AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: child,
          );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: sized(
        subscription.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const _Loading(),
          error: (e, _) => Row(
            children: [
              IconTile(icon: AppIcons.warning, size: 40, color: theme.colorScheme.error),
              const SizedBox(width: 12),
              Expanded(child: Text(l.paymentsMyPlanError, style: theme.textTheme.bodyMedium)),
              TextButton(onPressed: () => ref.invalidate(mySubscriptionProvider), child: Text(l.commonRetry)),
            ],
          ),
          data: (s) => _content(context, s, features),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, MySubscription? s, MyFeatures? features) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    if (s == null && features == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            IconBadge(icon: AppIcons.premium, size: 48, color: cs.onSurfaceVariant),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.paymentsMyPlan, style: muted),
                  const SizedBox(height: 2),
                  Text(l.paymentsNoPlan, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(l.paymentsNoPlanHint, style: muted),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final renewsAt = s?.renewsAt;
    // Oila a'zosi: tarifni egasi boshqaradi — bekor qilish, yangilanish va rozilik yo'q.
    final family = s?.coveredAsFamilyMember ?? false;
    final renewOff = s?.autoRenew == false || (_stopped && s?.autoRenew != true);
    final renewTitle = renewOff
        ? l.paymentsRenewOff
        : (s?.autoRenew == true ? l.paymentsRenewOn : l.paymentsRenewTitle);
    final renewText = renewOff
        ? (renewsAt != null ? l.paymentsRenewEndsOn(formatDate(renewsAt)) : l.paymentsRenewEnds)
        : (renewsAt != null ? l.paymentsRenewNextOn(formatDate(renewsAt)) : l.paymentsRenewNext);
    final canCancel = !family && !renewOff && ((s?.id ?? '').isNotEmpty || (features?.subscriptionId ?? '').isNotEmpty);
    // Shartnoma obuna id si bo'yicha (profil bermasa — limitlardagi id).
    final subId = (s?.id ?? '').isNotEmpty ? s!.id : (features?.subscriptionId ?? '');
    final version = features?.planVersion;
    // "Shaxsiy advokat" obunasi — advokat belgisi (tarif kartasidagi bilan bir xil).
    final personal = isPersonalPlanSlug(_plan(s, features)?.slug ?? '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconTile(icon: personal ? AppIcons.roleLawyer : AppIcons.premium, size: 44, selected: true),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.paymentsMyPlan, style: muted),
                  const SizedBox(height: 2),
                  Text(
                    _planName(l, s, features),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (version != null) ...[
                    const SizedBox(height: 2),
                    Text(l.paymentsContractVersion(version), style: muted),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (subId.isNotEmpty && !family)
          PlanContractSection(
            subscriptionId: subId,
            renewOff: renewOff,
            onStopped: () => setState(() => _stopped = true),
          ),
        const SizedBox(height: 14),
        if (family) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(icon: AppIcons.family, size: 32, color: cs.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(child: Text(l.paymentsFamilyCovered, style: muted?.copyWith(height: 1.4))),
            ],
          ),
          if (renewsAt != null) ...[
            const SizedBox(height: 6),
            Text(l.paymentsFamilyCoveredUntil(formatDate(renewsAt)), style: muted?.copyWith(height: 1.4)),
          ],
        ] else ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusChip(
              label: renewTitle,
              // Rang lug'ati: yangilanadi — och ko'k (jarayonda); o'chirilgan — kulrang (foydalanuvchi tanlovi).
              tone: s?.autoRenew == true && !renewOff ? AppTone.info : AppTone.neutral,
              icon: renewOff ? AppIcons.timerOff : AppIcons.sync,
              // Sig'masa keyingi qatorga o'tadi ("…" yo'q).
              wrap: true,
            ),
          ),
          const SizedBox(height: 6),
          Text(renewText, style: muted?.copyWith(height: 1.4)),
        ],
        if (features != null && features.items.isNotEmpty) ...[
          const SizedBox(height: 12),
          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
          const SizedBox(height: 6),
          for (final f in features.items) FeatureUsageTile(feature: f),
        ],
        if (canCancel) ...[
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: cs.error,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              onPressed: _busy ? null : () => _cancel(s, features),
              icon: _busy
                  ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(AppIcons.close, size: 18),
              label: Text(l.paymentsCancelButton),
            ),
          ),
        ],
      ],
    );
  }

  /// Joriy tarif katalogda: obunaning (bo'lmasa limitlarning) `plan_id` si
  /// bo'yicha, id bo'lmasa — obunaning `plan_slug` i bo'yicha (oila a'zosi).
  SubscriptionPlan? _plan(MySubscription? s, MyFeatures? features) {
    final id = (s?.planId ?? '').isNotEmpty ? s!.planId : (features?.planId ?? '');
    if (id.isNotEmpty) {
      for (final p in widget.plans) {
        if (p.id == id) return p;
      }
      return null;
    }
    final slug = (s?.planSlug ?? '').trim().toLowerCase();
    if (slug.isEmpty) return null;
    for (final p in widget.plans) {
      if (p.slug.trim().toLowerCase() == slug) return p;
    }
    return null;
  }

  String _planName(AppLocalizations l, MySubscription? s, MyFeatures? features) {
    final plan = _plan(s, features);
    if (plan != null) return planNameOf(l, plan);
    final name = s?.planName ?? '';
    return name.isNotEmpty ? serverTextIn(l, name) : l.paymentsTermsPlan;
  }

  Future<void> _cancel(MySubscription? s, MyFeatures? features) async {
    final l = AppLocalizations.of(context);
    final until = s?.renewsAt != null ? formatDate(s!.renewsAt) : '';
    final ok = await showCancelSubscriptionSheet(context, until: until);
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(mySubscriptionProvider.notifier)
          .cancelRenewal(fallbackSubscriptionId: features?.subscriptionId ?? '');
      if (!mounted) return;
      setState(() => _stopped = true);
      showSnack(context, until.isEmpty ? l.paymentsCancelDone : l.paymentsCancelDoneUntil(until));
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// Joriy tarif yuklanayotganda.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Skeleton(width: 44, height: 44, radius: 12),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Skeleton(width: 90, height: 11), SizedBox(height: 8), Skeleton(width: 180, height: 16)],
            ),
          ),
        ],
      ),
    );
  }
}
