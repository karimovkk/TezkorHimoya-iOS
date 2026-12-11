import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_error.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_input.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_statuses.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_providers.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/config_sync.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_config_controller.dart';

/// Tasdiqlangan sotuvchining xizmatlari (`/lawyers/me/services/manage`).
/// Amallar xatoni chaqiruvchiga tashlaydi (UI `ServiceError.of` bilan o'qiydi).
///
/// Xizmatning marketplace sozlamasidagi `enabled` alohida kalit: har saqlash va
/// holat o'zgarishida u ham moslanadi (web `saveSellerService`,
/// `ServiceManager.changeStatus`). Backendda bu sozlama bo'lmasa — o'tkazib yuboriladi.
final managedServicesProvider = AsyncNotifierProvider.autoDispose<ManagedServicesController, ManagedServices>(
  ManagedServicesController.new,
);

/// Tashkilot egasi rejimida a'zoning xizmatlari (web `ServiceManager scope={org}`,
/// `/organizations/{org}/members/{m}/services/*`). Sozlama, narx kelishuvi va
/// qoidalar bu rejimda yo'q: ularni a'zo o'zi qabul qiladi (web `self`).
final memberServicesProvider = AsyncNotifierProvider.autoDispose
    .family<ManagedServicesController, ManagedServices, ServiceScope>(ManagedServicesController.new);

/// [scope] bo'yicha provayder: o'zimniki — [managedServicesProvider], a'zoniki —
/// [memberServicesProvider].
AsyncNotifierProvider<ManagedServicesController, ManagedServices> servicesProviderFor(ServiceScope scope) =>
    scope.isMe ? managedServicesProvider : memberServicesProvider(scope);

class ManagedServicesController extends AsyncNotifier<ManagedServices> {
  ManagedServicesController([this.scope = ServiceScope.me]);

  final ServiceScope scope;

  /// Sozlama (narx, kelishuv, qoidalar) faqat sotuvchining o'zida.
  bool get _self => scope.isMe;

  @override
  Future<ManagedServices> build() => ref.read(sellerServicesRepositoryProvider).listManaged(scope: scope);

  void _apply(ManagedServices Function(ManagedServices current) change) {
    final current = state.value;
    if (!ref.mounted || current == null) return;
    state = AsyncData(change(current));
  }

  void _reload() {
    if (ref.mounted) ref.invalidateSelf();
  }

  /// Yangi xizmat; keyin sozlama `{enabled: holat == active, selected_price,
  /// negotiation_allowed?, selected_rule_ids?}` (formadagi tanlov —
  /// [serviceConfigDraftProvider]; [negotiation]/[ruleIds] berilsa — ular).
  Future<ConfigSync> add(ServiceInput input, {bool? negotiation, List<String>? ruleIds}) async {
    final item = await ref.read(sellerServicesRepositoryProvider).add(input, scope: scope);
    _apply((s) => s.replace(item));
    if (!_self) return ConfigSync.ok;
    return _syncSaved(item.id, input, wasActive: false, negotiation: negotiation, ruleIds: ruleIds);
  }

  /// Narx, izoh yoki holat; keyin sozlama (xuddi [add] dagidek).
  Future<ConfigSync> edit(ServiceInput input, {bool? negotiation, List<String>? ruleIds}) async {
    final before = state.value?.items.where((x) => x.id == input.serviceId).firstOrNull;
    final item = await ref.read(sellerServicesRepositoryProvider).update(input, scope: scope);
    _apply((s) => s.replace(item));
    if (!_self) return ConfigSync.ok;
    return _syncSaved(
      item.id,
      input,
      wasActive: before?.status == ServiceStatuses.active,
      negotiation: negotiation,
      ruleIds: ruleIds,
    );
  }

  /// Saqlangan xizmat sozlamasini moslaydi. Qoidalar qabul qilinmagani uchun
  /// yoqib bo'lmasa va xizmat endi yoqilayotgan bo'lsa — u pauzaga qaytariladi.
  /// Tanlangan qoida rad etilsa (`rule_not_selectable`) — sozlama qayta
  /// o'qiladi va formadagi tanlovdan o'sha qoidalar olib tashlanadi.
  Future<ConfigSync> _syncSaved(
    String serviceId,
    ServiceInput input, {
    required bool wasActive,
    bool? negotiation,
    List<String>? ruleIds,
  }) async {
    final repo = ref.read(sellerServicesRepositoryProvider);
    final active = input.status == ServiceStatuses.active;
    final draft = ref.read(serviceConfigDraftProvider(serviceId));
    final sendNegotiation = negotiation ?? draft.negotiation;
    final sendRules = ruleIds ?? draft.ruleIds;
    try {
      final cfg = await repo.updateConfig(
        serviceId,
        enabled: active,
        selectedPrice: input.selectedPrice,
        negotiationAllowed: sendNegotiation,
        selectedRuleIds: sendRules,
      );
      // Keyingi ochilishda formadagi sozlama yangidan o'qiladi.
      if (ref.mounted) ref.invalidate(serviceConfigProvider(serviceId));
      if (cfg != null) {
        final allowed = cfg.negotiationAllowed ?? sendNegotiation;
        _apply((s) {
          final item = s.items.where((x) => x.id == serviceId).firstOrNull;
          return item == null ? s : s.replace(item.withNegotiation(allowed));
        });
      }
      if (active && cfg != null && cfg.rulesPending) {
        _reload();
        return ConfigSync.rulesRequired;
      }
      return ConfigSync.ok;
    } catch (e) {
      final se = ServiceError.of(e);
      if (se.kind == ServiceErrorKind.ruleNotSelectable) {
        if (ref.mounted) {
          final current = ref.read(serviceConfigProvider(serviceId)).value?.selectedRuleIds ?? const <String>[];
          ref
              .read(serviceConfigDraftProvider(serviceId).notifier)
              .notSelectable(invalid: se.invalidRuleIds, allowed: se.selectableRuleIds, current: current);
          ref.invalidate(serviceConfigProvider(serviceId));
        }
        return ConfigSync(ConfigSyncStatus.failed, e);
      }
      if (!active || se.kind != ServiceErrorKind.rulesRequired) {
        return ConfigSync(ConfigSyncStatus.failed, e);
      }
      if (!wasActive) {
        try {
          final paused = await repo.setStatus(serviceId, ServiceStatuses.paused, scope: scope);
          _apply((s) => s.replace(paused));
        } catch (_) {
          // Pauzaga qaytmadi: haqiqiy holat serverdan qayta o'qiladi.
          _reload();
        }
      }
      return ConfigSync.rulesRequired;
    }
  }

  /// Holatni o'zgartiradi. Yoqishdan oldin sozlama yoqiladi (qoidalar qabul
  /// qilinmagan bo'lsa server rad etadi va holat o'zgarmaydi); pauza yoki
  /// o'chirishdan keyin sozlama o'chiriladi. Egasi rejimida — faqat holat.
  Future<ConfigSync> setStatus(String serviceId, String status) async {
    final repo = ref.read(sellerServicesRepositoryProvider);
    if (!_self) {
      final item = await repo.setStatus(serviceId, status, scope: scope);
      _apply((s) => s.replace(item));
      return ConfigSync.ok;
    }
    if (status == ServiceStatuses.active) {
      final cfg = await repo.updateConfig(serviceId, enabled: true);
      if (cfg != null && cfg.rulesPending) return ConfigSync.rulesRequired;
      try {
        final item = await repo.setStatus(serviceId, status);
        _apply((s) => s.replace(item));
      } catch (_) {
        // Holat saqlanmadi — yoqilgan sozlama ham qaytariladi.
        if (cfg != null) repo.updateConfig(serviceId, enabled: false).ignore();
        rethrow;
      }
      return ConfigSync.ok;
    }
    final item = await repo.setStatus(serviceId, status);
    _apply((s) => s.replace(item));
    try {
      await repo.updateConfig(serviceId, enabled: false);
      return ConfigSync.ok;
    } catch (e) {
      return ConfigSync(ConfigSyncStatus.failed, e);
    }
  }

  /// Narx chegarasini xato tanasidagi `pricing_limits` bilan yangilaydi
  /// (2026-11-23, SERVICE_PRICING §6: 422 `price_above_maximum` /
  /// `price_below_minimum` — chegaralar yuklash va saqlash orasida
  /// o'zgargan). So'rov yuborilmaydi.
  void applyLimits(String serviceId, PriceBand band) => _apply((s) {
    final item = s.items.where((x) => x.id == serviceId).firstOrNull;
    return item == null ? s : s.replace(item.withLimits(band));
  });

  Future<void> remove(String serviceId) async {
    await ref.read(sellerServicesRepositoryProvider).remove(serviceId, scope: scope);
    _apply((s) => s.remove(serviceId));
  }

  /// Xizmat qoidalari qabul qilingach (2026-11-21, ilovada qabul qilish):
  /// ro'yxat serverdan qayta o'qiladi — backend qoidalar qabul qilingach avval
  /// faol bo'lgan xizmatlarni o'zi tiklaydi (web `rulesGate.ts`). Yuqoridagi
  /// saqlash va holat zanjiriga tegmaydi.
  Future<void> rulesAccepted() async {
    if (!ref.mounted) return;
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // Xato holatini ro'yxatning o'zi ko'rsatadi.
    }
  }
}
