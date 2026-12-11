import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_config.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_terms.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_providers.dart';

/// Xizmatning sotuvchi sozlamasi (`GET /marketplace/me/services/{id}/configuration`,
/// web `useSellerConfig`) — forma ochilganda o'qiladi: narx chegaralari,
/// yuqori narx mezonlari, narx izohi, narx kelishuvi va ixtiyoriy qoidalar.
/// Backendda bu yo'l bo'lmasa — null (forma avvalgidek ishlaydi).
final serviceConfigProvider = FutureProvider.autoDispose.family<ServiceConfig?, String>(
  (ref, serviceId) => ref.read(sellerServicesRepositoryProvider).config(serviceId),
);

/// [serviceTermsProvider] kaliti: xizmat va til (omillar nomi uchun).
typedef ServiceTermsKey = ({String serviceId, String lang});

/// Xizmat shartlari — mijozga va'da (`runtime-configuration?placement=service_detail`,
/// web `useRuntimeConfig`): muddat, kafolatlar, bajariladigan ishlar, ijrochi
/// qoidalari. Xato bo'lsa forma shartlarsiz qoladi (sababini ko'rsatmaydi).
final serviceTermsProvider = FutureProvider.autoDispose.family<ServiceTerms, ServiceTermsKey>(
  (ref, key) => ref.read(sellerServicesRepositoryProvider).terms(key.serviceId, lang: key.lang),
);

/// Formada sotuvchi o'zgartirgan, hali saqlanmagan sozlama: narx kelishuvi
/// kaliti va tanlangan ixtiyoriy qoidalar. Saqlashda `ManagedServicesController`
/// shu qiymatlarni sozlama bilan birga yuboradi (`negotiation_allowed`,
/// `selected_rule_ids`). null — sotuvchi tegmagan (yuborilmaydi; web
/// `negTouched`/`ruleSel`).
class ServiceConfigDraft {
  const ServiceConfigDraft({this.negotiation, this.ruleIds, this.invalidRuleIds = const [], this.ruleError = false});

  final bool? negotiation;
  final List<String>? ruleIds;

  /// Backend rad etgan qoidalar (`rule_not_selectable`).
  final List<String> invalidRuleIds;

  /// Oxirgi saqlashda qoidalar tanlovi rad etildi — xabar ko'rsatiladi.
  final bool ruleError;

  ServiceConfigDraft copyWith({
    bool? negotiation,
    List<String>? ruleIds,
    List<String>? invalidRuleIds,
    bool? ruleError,
  }) => ServiceConfigDraft(
    negotiation: negotiation ?? this.negotiation,
    ruleIds: ruleIds ?? this.ruleIds,
    invalidRuleIds: invalidRuleIds ?? this.invalidRuleIds,
    ruleError: ruleError ?? this.ruleError,
  );
}

/// [ServiceConfigDraft] — xizmat bo'yicha (forma ochiq turganda tirik).
final serviceConfigDraftProvider = NotifierProvider.autoDispose
    .family<ServiceConfigDraftController, ServiceConfigDraft, String>(ServiceConfigDraftController.new);

class ServiceConfigDraftController extends Notifier<ServiceConfigDraft> {
  ServiceConfigDraftController(this.serviceId);

  final String serviceId;

  @override
  ServiceConfigDraft build() => const ServiceConfigDraft();

  void setNegotiation(bool on) => state = state.copyWith(negotiation: on);

  /// Qoidani tanlaydi yoki tanlovdan olib tashlaydi; [current] — hozirgi
  /// tanlov (sozlamadan, sotuvchi hali tegmagan bo'lsa).
  void toggleRule(String id, {required List<String> current}) {
    final base = state.ruleIds ?? current;
    final next = base.contains(id) ? base.where((x) => x != id).toList() : [...base, id];
    state = ServiceConfigDraft(negotiation: state.negotiation, ruleIds: next);
  }

  /// `rule_not_selectable`: rad etilganlar va (aytilgan bo'lsa) ruxsat
  /// etilmaganlar tanlovdan olib tashlanadi, xabar belgilanadi (web
  /// `applyConfigError`).
  void notSelectable({required List<String> invalid, required List<String> allowed, required List<String> current}) {
    final base = state.ruleIds ?? current;
    final kept = base.where((x) => !invalid.contains(x) && (allowed.isEmpty || allowed.contains(x))).toList();
    state = ServiceConfigDraft(negotiation: state.negotiation, ruleIds: kept, invalidRuleIds: invalid, ruleError: true);
  }
}

/// E'lon narxining chegaraga munosabati (web `priceVerdict`).
enum PriceVerdict { ok, belowMin, aboveMax }

/// Narxni sozlama chegaralari bilan solishtiradi (saqlashdan oldin
/// `seller_price_below_minimum` / `seller_price_above_maximum` ko'rinsin).
/// 0 — narx kiritilmagan (tekshirilmaydi).
PriceVerdict priceVerdictOf(int price, ServiceConfig? config) {
  if (config == null || price <= 0) return PriceVerdict.ok;
  if (config.maximumPrice > 0 && price > config.maximumPrice) return PriceVerdict.aboveMax;
  if (config.minimumListingPrice > 0 && price < config.minimumListingPrice) return PriceVerdict.belowMin;
  return PriceVerdict.ok;
}
