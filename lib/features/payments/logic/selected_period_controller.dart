import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_section.dart';

/// Tariflar sahifasida bo'lim bo'yicha tanlangan davr (AI va boshqa
/// tariflarning muddati alohida, web kabi). To'lov sahifasi shundan boshlaydi
/// (yo'l faqat `planId` ni olib o'tadi; tariflar sahifasi stekda qoladi).
final selectedPeriodProvider = NotifierProvider.autoDispose
    .family<SelectedPeriodController, BillingPeriod, PlanSection>(SelectedPeriodController.new);

class SelectedPeriodController extends Notifier<BillingPeriod> {
  SelectedPeriodController(this.section);

  final PlanSection section;

  @override
  BillingPeriod build() => section.initialPeriod;

  void select(BillingPeriod period) => state = period;
}
