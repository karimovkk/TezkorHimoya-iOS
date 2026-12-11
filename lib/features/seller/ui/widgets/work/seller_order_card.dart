import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/application_card.dart';
import 'package:tezkor_himoya_app/core/widgets/case_countdown.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_case.dart';

/// Advokat «Buyurtmalar»idagi buyurtma kartasi (2026-12-02, egasi: "advokat yuristda ham buyurtmalar dizayni
/// shunaqa bo'lishi kerak" — mijozning «Arizalarim»idagi [ApplicationCard]): "№ ISH raqami" (nusxalanadi),
/// buyurtma sanasi, xizmat nomi, pastda mijoz va narx, o'ngda holat kapsulasi ([sellerOrderPill]: navbat
/// advokatda — to'liq ko'k, jarayonda — och ko'k, topshirilgan — to'q yozuv, muddati o'tgan va bekor — qizil).
/// Bosilsa — buyurtma sahifasi (amallar o'sha yerda). Kapsuladagi javob muddati tugaganda karta o'zi yangilanadi.
class SellerOrderCard extends StatefulWidget {
  const SellerOrderCard({super.key, required this.c, required this.onTap, this.viewer = ''});

  final SellerOrderCase c;
  final VoidCallback onTap;

  /// Narx kelishuvida navbat kimdaligi uchun.
  final String viewer;

  @override
  State<SellerOrderCard> createState() => _SellerOrderCardState();
}

class _SellerOrderCardState extends State<SellerOrderCard> {
  void _expired() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = widget.c;
    final o = c.order;
    final lang = Localizations.localeOf(context).languageCode;
    final client = o.clientName.trim();
    return ApplicationCard(
      number: o.workId,
      title: o.title.isNotEmpty ? serverText(context, o.title) : l.sellerWorkOrderTitle,
      date: o.createdAt,
      leadIcon: client.isNotEmpty ? AppIcons.person : AppIcons.coins,
      leadText: client,
      leadExtra: o.price > 0 ? formatSom(o.price, lang) : '',
      status: sellerOrderPill(
        l,
        c,
        now: DateTime.now().toUtc(),
        viewer: widget.viewer,
        star: AppColors.rating(Theme.of(context).colorScheme),
        onExpired: _expired,
      ),
      onTap: widget.onTap,
    );
  }
}

/// Holat kapsulasi — buyurtma sahifasidagi holat qatori ([SellerOrderKind]) bilan bir ma'noda, qisqa nom bilan.
/// Javob kutilayotganda — sanoq (5 daqiqadan kam qolganda qizil); baholangan — oltin yulduz va baho.
ApplicationStatus sellerOrderPill(
  AppLocalizations l,
  SellerOrderCase c, {
  required DateTime now,
  String viewer = '',
  Color? star,
  VoidCallback? onExpired,
}) {
  final o = c.order;
  ApplicationStatus pill(String label, ApplicationTone tone, {DateTime? until}) => ApplicationStatus(
    label: label,
    tone: tone,
    until: until,
    warnBelow: until == null ? null : CaseCountdown.lawyerWarn,
    onExpired: until == null ? null : onExpired,
  );
  switch (c.kind) {
    case SellerOrderKind.awaiting:
      final due = c.deadline;
      if (due != null && !due.isAfter(now)) return pill(l.sellerWorkRespondOver, ApplicationTone.danger);
      return pill(l.sellerKitAnswerNow, ApplicationTone.action, until: due);
    case SellerOrderKind.negotiation:
      return c.negotiationTurn(viewer, now: now)
          ? pill(l.sellerWorkPillPriceTurn, ApplicationTone.action)
          : pill(l.sellerOrdersNegWaitTitle, ApplicationTone.neutral);
    case SellerOrderKind.payWait:
      return pill(l.sellerOrdersPayWaitTitle, ApplicationTone.neutral);
    case SellerOrderKind.start:
      return c.view.showStart
          ? pill(l.sellerOrdersStartTitle, ApplicationTone.action)
          : pill(l.sellerWorkPhasePaid, ApplicationTone.active);
    case SellerOrderKind.working:
      final rework = o.rework.required;
      if (o.deadlinePaused) {
        return pill(rework ? l.sellerWorkPillRework : l.sellerWorkDeadlinePaused, ApplicationTone.neutral);
      }
      final due = rework ? (o.rework.deadlineAt ?? o.expectedCompletedAt) : o.expectedCompletedAt;
      if (due != null && !due.isAfter(now)) {
        return pill(rework ? l.sellerOrdersReworkOver : l.sellerOrdersOverdueTitle, ApplicationTone.danger);
      }
      return pill(rework ? l.sellerWorkPillRework : l.sellerWorkPhaseInProgress, ApplicationTone.active);
    case SellerOrderKind.paused:
      return pill(l.sellerOrdersPausedTitle, ApplicationTone.neutral);
    case SellerOrderKind.review:
      return pill(l.sellerWorkPillCancelReview, ApplicationTone.neutral);
    case SellerOrderKind.resolving:
      return pill(l.sellerWorkOrderResolutionRequired, ApplicationTone.active);
    case SellerOrderKind.delivered:
      return pill(l.sellerOrdersDeliveredTitle, ApplicationTone.done);
    case SellerOrderKind.rated:
      final r = o.ratingValue;
      if (r <= 0) return pill(l.sellerWorkPhaseRated, ApplicationTone.done);
      final digits = r.toStringAsFixed(r % 1 == 0 ? 0 : 1);
      return ApplicationStatus(
        label: '${l.sellerWorkPhaseRated} · ${l.localeName.startsWith('en') ? digits : digits.replaceAll('.', ',')}',
        tone: ApplicationTone.done,
        icon: AppIcons.starFill,
        iconColor: star,
      );
    case SellerOrderKind.cancelled:
      return pill(l.sellerWorkPhaseCancelled, ApplicationTone.danger);
  }
}
