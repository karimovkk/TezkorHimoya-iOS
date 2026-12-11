import 'dart:io' show Platform;

import 'package:tezkor_himoya_app/core/config/env.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_category.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_page.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_passport.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/seller_package.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_config.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_input.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_rule.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_terms.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/seller_services_api.dart';

/// Sotuvchi xizmatlari: boshqaruv (o'zi yoki egasi rejimida a'zo —
/// [ServiceScope]), sozlama va shartlar, qoidalar, paketlar, katalog va eski
/// tanlovchi.
class SellerServicesRepository {
  const SellerServicesRepository(this._api);

  final SellerServicesApi _api;

  static const catalogPageSize = 30;
  static const _servicesPage = 500;
  static const queryMax = 120;

  Future<ManagedServices> listManaged({ServiceScope scope = ServiceScope.me}) async =>
      ManagedServices.fromJson(dict(await _api.listManaged(scope: scope)));

  Future<ManagedService> add(ServiceInput input, {ServiceScope scope = ServiceScope.me}) async =>
      ManagedService.fromJson(
        dict(await _api.addManaged({'service_id': input.serviceId, ...input.toJson()}, scope: scope)),
      );

  Future<ManagedService> update(ServiceInput input, {ServiceScope scope = ServiceScope.me}) async =>
      ManagedService.fromJson(dict(await _api.updateManaged(input.serviceId, input.toJson(), scope: scope)));

  Future<ManagedService> setStatus(String serviceId, String status, {ServiceScope scope = ServiceScope.me}) async =>
      ManagedService.fromJson(dict(await _api.setStatus(serviceId, status, scope: scope)));

  Future<void> remove(String serviceId, {ServiceScope scope = ServiceScope.me}) async {
    await _api.removeManaged(serviceId, scope: scope);
  }

  /// Xizmatning sotuvchi sozlamasi (`GET …/configuration`). Backendda bu yo'l
  /// yo'q bo'lsa (web `isConfigUnsupported`) — null; boshqa xato tashlanadi.
  Future<ServiceConfig?> config(String serviceId) async {
    try {
      return ServiceConfig.fromJson(dict(await _api.getConfig(serviceId)), serviceId: serviceId);
    } on ApiError catch (e) {
      if (e.isRouteMissing && e.errorCode.isEmpty) return null;
      rethrow;
    }
  }

  /// Marketplace sozlamasini yangilaydi (web `sellerConfigBody`): `enabled`,
  /// narx > 0 bo'lsa `selected_price`, aytilgan bo'lsa `negotiation_allowed`
  /// va `selected_rule_ids` (takrorsiz). Backendda bu yo'l yo'q bo'lsa (405,
  /// 501 yoki kodsiz 404 — web `isConfigUnsupported`) null; boshqa xato
  /// tashlanadi.
  Future<ServiceConfig?> updateConfig(
    String serviceId, {
    bool? enabled,
    int? selectedPrice,
    bool? negotiationAllowed,
    List<String>? selectedRuleIds,
  }) async {
    try {
      final body = await _api.updateConfig(serviceId, {
        'enabled': ?enabled,
        if (selectedPrice != null && selectedPrice > 0) 'selected_price': selectedPrice,
        'negotiation_allowed': ?negotiationAllowed,
        if (selectedRuleIds != null)
          'selected_rule_ids': {
            for (final id in selectedRuleIds.map((x) => x.trim()))
              if (id.isNotEmpty) id,
          }.toList(),
      });
      return ServiceConfig.fromJson(dict(body), serviceId: serviceId);
    } on ApiError catch (e) {
      if (e.isRouteMissing && e.errorCode.isEmpty) return null;
      rethrow;
    }
  }

  /// Xizmat shartlari — mijozga va'da (`runtime-configuration`,
  /// `placement=service_detail`). [lang] — omillar nomi uchun til.
  Future<ServiceTerms> terms(String serviceId, {String lang = 'uz'}) async =>
      ServiceTerms.fromJson(await _api.runtimeConfig(serviceId.trim()), lang: lang);

  /// Buyurtma qabul qilinyaptimi (`GET /lawyers/me/accepting-orders`):
  /// `enabled`, zaxirasi `accepting_orders`. Backendda bu yo'l bo'lmasa yoki
  /// javobda qiymat kelmasa — null (kalit ko'rsatilmaydi).
  Future<bool?> acceptingOrders() async {
    try {
      return acceptingOf(await _api.acceptingOrders());
    } on ApiError catch (e) {
      if (e.isRouteMissing && e.errorCode.isEmpty) return null;
      rethrow;
    }
  }

  /// Buyurtma qabul qilishni yoqadi yoki pauzaga qo'yadi (`PUT … {enabled}`).
  /// Javobdagi qiymat (kelmasa — so'ralgani) qaytadi.
  Future<bool> setAcceptingOrders(bool enabled) async => acceptingOf(await _api.setAcceptingOrders(enabled)) ?? enabled;

  /// Javobdan `enabled` (zaxirasi `accepting_orders`); bool bo'lmasa — null.
  static bool? acceptingOf(Object? body) {
    final d = dict(body);
    final v = d['enabled'] ?? d['accepting_orders'];
    return v is bool ? v : null;
  }

  /// Xizmat paketlari (`GET /lawyers/me/packages/manage`).
  Future<List<SellerPackage>> packages() async => SellerPackage.listFromJson(await _api.listPackages());

  /// Paketni yoqadi; javobda paket kelmasa — null.
  Future<SellerPackage?> enablePackage(String packageId) async =>
      SellerPackage.itemFromJson(await _api.enablePackage(packageId));

  /// Paket holati (`active` | `disabled`); javobda paket kelmasa — null.
  Future<SellerPackage?> setPackageStatus(String packageId, String status) async =>
      SellerPackage.itemFromJson(await _api.setPackageStatus(packageId, status));

  Future<CatalogPage> catalog({
    String? categoryId,
    String q = '',
    int offset = 0,
    ServiceScope scope = ServiceScope.me,
  }) async {
    final query = q.trim();
    final clamped = query.length > queryMax ? query.substring(0, queryMax) : query;
    final body = await _api.catalog(
      categoryId: categoryId,
      q: clamped,
      limit: catalogPageSize,
      offset: offset < 0 ? 0 : offset,
      scope: scope,
    );
    return CatalogPage.fromJson(body, offset: offset, limit: catalogPageSize);
  }

  /// Xizmat pasporti; yo'l yo'q yoki bo'sh — null.
  Future<CatalogPassport?> servicePassport(String serviceId) async {
    final p = CatalogPassport.fromJson(await _api.servicePassport(serviceId));
    return p.isEmpty ? null : p;
  }

  /// Katalog toifalari daraxti (ro'yxat, `items` yoki `categories` ichida).
  Future<List<CatalogCategory>> catalogCategories({ServiceScope scope = ServiceScope.me}) async {
    final body = await _api.catalogCategories(scope: scope);
    return mapList(
      listFrom(body, const ['items', 'categories']),
      CatalogCategory.fromJson,
    ).where((c) => c.id.isNotEmpty).toList();
  }

  /// Shu xizmatning qoidalari (`GET /marketplace/service-rules?service_id=`);
  /// bo'sh [serviceId] — umumiy darvoza ro'yxati (`service_id` siz).
  Future<ServiceRules> serviceRules(String serviceId) async =>
      ServiceRules.fromJson(await _api.serviceRules(serviceId: serviceId.trim()));

  /// Qoidani qabul qiladi (`POST /marketplace/service-rules/{id}/accept`,
  /// `{device}`). [device] berilmasa — [ruleDevice].
  Future<RuleAcceptance> acceptRule(String ruleId, {String? device}) async {
    final id = ruleId.trim();
    final label = (device ?? ruleDevice()).trim();
    final body = await _api.acceptServiceRule(id, device: label.isEmpty ? 'mobile' : label);
    return RuleAcceptance.fromJson(body, requestedId: id);
  }

  /// Qabul yoziladigan qurilma nomi — web'dagi "brauzer / tizim" o'rnida
  /// ilova va tizim (shaxsiy ma'lumotsiz): `Tezkor Himoya 1.0.0 / iOS`.
  static String ruleDevice() {
    final os = Platform.isIOS
        ? 'iOS'
        : Platform.isAndroid
        ? 'Android'
        : Platform.operatingSystem;
    return 'Tezkor Himoya ${Env.appVersion} / $os';
  }

  /// ESKI: tanlangan xizmat id lari (`services: [{id|service_id} | id]`).
  Future<List<String>> legacySelected() async {
    final d = dict(await _api.legacySelected());
    return listOf(d['services'])
        .map((v) => v is Map ? str(pick(dict(v), const ['id', 'service_id'])) : str(v))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  Future<void> legacySave(List<String> serviceIds, Map<String, int> selectedPrices) async {
    await _api.legacySave(serviceIds, selectedPrices);
  }

  /// Sotuvchi taklif qila oladigan butun katalog (hujjat shablonlarisiz),
  /// barcha sahifalar bilan.
  Future<List<CatalogService>> allServices() async {
    final all = <CatalogService>[];
    var offset = 0;
    // Server `offset` ni e'tiborsiz qoldirsa ham cheksiz aylanmaslik uchun chegara.
    for (var i = 0; i < 40; i++) {
      final body = await _api.services(limit: _servicesPage, offset: offset);
      final page = mapList(listFrom(body, const ['services', 'items', 'data']), CatalogService.fromJson);
      all.addAll(page);
      if (page.length < _servicesPage) break;
      offset += page.length;
    }
    return all.where((s) => s.id.isNotEmpty && s.documentTemplateId.isEmpty).toList();
  }
}
