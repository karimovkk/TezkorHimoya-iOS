import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_statuses.dart';

final _rulesPending = RegExp(r'^(rules?_pending|pending_rules?|rules?_acceptance_required)$');

/// Sotuvchi boshqaradigan xizmat (`/lawyers/me/services/manage` elementi,
/// web `normManaged`).
class ManagedService {
  const ManagedService({
    required this.service,
    required this.capabilityId,
    required this.status,
    required this.selectedPrice,
    required this.effectivePrice,
    required this.priceCapped,
    required this.experienceNote,
    required this.visible,
    required this.promoted,
    required this.promotionDaysLeft,
    required this.limits,
    required this.rulesPending,
    this.legacyPrice = 0,
    this.negotiationAllowed,
  });

  final CatalogService service;
  final String capabilityId;

  /// [ServiceStatuses] dan biri (qoidalar kutilayotgan bo'lsa — `paused`).
  final String status;

  /// Sotuvchi narxi (`configured_price`, bo'lmasa `selected_price`), so'm.
  final int selectedPrice;

  /// Mijoz to'laydigan narx (cheklovdan keyin).
  final int effectivePrice;
  final bool priceCapped;
  final String experienceNote;

  /// Marketplace'da ko'rinadi.
  final bool visible;

  /// Shu xizmatning o'z targ'ibi faol.
  final bool promoted;
  final int promotionDaysLeft;
  final PriceBand? limits;

  /// Yangi xizmat qoidalari hali qabul qilinmagan.
  final bool rulesPending;

  /// Eski (`selected_price`) narx — sozlama narxidan alohida.
  final int legacyPrice;

  /// Sotuvchi narx kelishuviga ruxsat berganmi (null — aytilmagan).
  final bool? negotiationAllowed;

  /// Sotuvchi o'z narxini qo'ymagan — mijoz katalog narxini ko'radi.
  bool get catalogPriced => selectedPrice == 0 && effectivePrice > 0;

  String get id => service.id;

  factory ManagedService.fromJson(Map<String, dynamic> j) {
    final service = CatalogService.fromJson(j);
    final promo = dict(j['promotion']);
    final promoActive = promo['active'] == true;
    final configured = uzs(j, const ['configured_price']);
    return ManagedService(
      service: service,
      capabilityId: str(j['capability_id']),
      status: _statusOf(j['status']),
      selectedPrice: configured != 0 ? configured : uzs(j, const ['selected_price']),
      effectivePrice: uzs(j, const ['effective_price']),
      priceCapped: j['price_capped'] == true,
      experienceNote: str(j['experience_note']),
      visible: j['is_marketplace_visible'] == true || j['marketplace_visible'] == true || j['visible'] == true,
      promoted: promoActive && str(promo['service_id']) == service.id,
      promotionDaysLeft: intOf(promo['days_left']),
      limits: PriceBand.fromJson(j['pricing_limits']),
      rulesPending: _rulesPendingOf(j),
      legacyPrice: uzs(j, const ['selected_price']),
      negotiationAllowed: j['negotiation_allowed'] is bool ? j['negotiation_allowed'] as bool : null,
    );
  }

  /// Sozlama javobidagi narx kelishuvi tanlovi bilan nusxa (web
  /// `applySellerConfig`: aytilmagan bo'lsa — avvalgisi).
  ManagedService withNegotiation(bool? allowed) => allowed == null || allowed == negotiationAllowed
      ? this
      : ManagedService(
          service: service,
          capabilityId: capabilityId,
          status: status,
          selectedPrice: selectedPrice,
          effectivePrice: effectivePrice,
          priceCapped: priceCapped,
          experienceNote: experienceNote,
          visible: visible,
          promoted: promoted,
          promotionDaysLeft: promotionDaysLeft,
          limits: limits,
          rulesPending: rulesPending,
          legacyPrice: legacyPrice,
          negotiationAllowed: allowed,
        );

  /// Yangi narx chegarasi bilan nusxa (2026-11-23: 422 `price_above_maximum`
  /// / `price_below_minimum` tanasidagi `pricing_limits` — ro'yxatdagi karta
  /// ham yangi "Tizim narxi"ni ko'rsatsin).
  ManagedService withLimits(PriceBand band) => ManagedService(
    service: service,
    capabilityId: capabilityId,
    status: status,
    selectedPrice: selectedPrice,
    effectivePrice: effectivePrice,
    priceCapped: priceCapped,
    experienceNote: experienceNote,
    visible: visible,
    promoted: promoted,
    promotionDaysLeft: promotionDaysLeft,
    limits: band,
    rulesPending: rulesPending,
    legacyPrice: legacyPrice,
    negotiationAllowed: negotiationAllowed,
  );

  static String _statusOf(Object? v) {
    final s = str(v).trim().toLowerCase();
    if (_rulesPending.hasMatch(s)) return ServiceStatuses.paused;
    return s == ServiceStatuses.active || s == ServiceStatuses.paused ? s : ServiceStatuses.inactive;
  }

  static bool _rulesPendingOf(Map<String, dynamic> j) {
    final rules = str(firstNonNull([j['rules_status'], j['rules_state']])).trim().toLowerCase();
    return j['rules_pending'] == true ||
        j['rules_accepted'] == false ||
        _rulesPending.hasMatch(str(j['status']).trim().toLowerCase()) ||
        rules == 'pending' ||
        _rulesPending.hasMatch(rules);
  }
}
