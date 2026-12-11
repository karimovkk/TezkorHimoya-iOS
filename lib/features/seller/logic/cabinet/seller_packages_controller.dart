import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/seller_package.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_providers.dart';

/// Paket ustidagi amal: yoqish, qayta yoqish yoki to'xtatish.
enum PackageAction { enable, activate, disable }

/// Amal natijasi (UI qisqa xabar tanlaydi).
enum PackageOutcome {
  /// Bajarildi.
  done,

  /// Tarif shartlari bajarilmagan — sabablari karta ichida ([SellerPackagesState.failures]).
  tier,

  /// 403 — bu hisob paketlarni boshqara olmaydi (tugmalar yashiriladi).
  denied,

  /// Boshqa xato ([SellerPackagesState] o'zgarmaydi).
  failed,
}

/// "Xizmatlarim" dagi paketlar bo'limi holati.
class SellerPackagesState {
  const SellerPackagesState({required this.items, this.busy = const {}, this.failures = const {}, this.denied = false});

  final List<SellerPackage> items;

  /// Amal ketayotgan paketlar.
  final Set<String> busy;

  /// Rad etilgan amalning tarif sabablari (paket id → sabab).
  final Map<String, TierFailure> failures;

  /// Amal 403 bilan rad etildi — tugmalar ekrandan ketadi, ro'yxat o'qiladi.
  final bool denied;

  /// Yoqilganlar (faol yoki to'xtatilgan).
  int get enabledCount => items.where((p) => p.enabled).length;

  SellerPackagesState copyWith({
    List<SellerPackage>? items,
    Set<String>? busy,
    Map<String, TierFailure>? failures,
    bool? denied,
  }) => SellerPackagesState(
    items: items ?? this.items,
    busy: busy ?? this.busy,
    failures: failures ?? this.failures,
    denied: denied ?? this.denied,
  );

  /// Paketlar guruhlari (bitta paketning tariflari bitta guruhda, Basic →
  /// Standard → Premium; guruhlar backend tartibida).
  List<List<SellerPackage>> get groups {
    final map = <String, List<SellerPackage>>{};
    for (final p in items) {
      final key = p.groupCode.isNotEmpty ? p.groupCode : (p.code.isNotEmpty ? p.code : p.id);
      map.putIfAbsent(key, () => []).add(p);
    }
    return [for (final g in map.values) g..sort((a, b) => a.tierRank.compareTo(b.tierRank))];
  }
}

/// Xizmat paketlari (web `SellerPackagesSection`): `GET /lawyers/me/packages/manage`,
/// `POST …/{id}/enable`, `PATCH …/{id}/status {active|disabled}`. Narx va
/// tarkibni Tezkor Himoya belgilaydi — sotuvchi faqat yoqadi yoki to'xtatadi.
final sellerPackagesProvider = AsyncNotifierProvider.autoDispose<SellerPackagesController, SellerPackagesState>(
  SellerPackagesController.new,
);

class SellerPackagesController extends AsyncNotifier<SellerPackagesState> {
  @override
  Future<SellerPackagesState> build() async =>
      SellerPackagesState(items: await ref.read(sellerServicesRepositoryProvider).packages());

  /// Qayta o'qiydi; amal holatlari (rad etish sabablari, 403) saqlanadi.
  Future<void> _reload() async {
    final keep = state.value;
    try {
      final items = await ref.read(sellerServicesRepositoryProvider).packages();
      if (!ref.mounted) return;
      final now = state.value ?? keep;
      state = AsyncData(now == null ? SellerPackagesState(items: items) : now.copyWith(items: items));
    } catch (_) {
      // Ro'yxat joyida qoladi.
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // Xato holatini bo'lim o'zi ko'rsatadi.
    }
  }

  /// Tarif sababini yopadi.
  void dismissFailure(String id) {
    final now = state.value;
    if (now == null || !now.failures.containsKey(id)) return;
    state = AsyncData(now.copyWith(failures: Map.of(now.failures)..remove(id)));
  }

  /// Paket ustidagi amal; xato bo'lsa sababi bilan [PackageOutcome].
  Future<(PackageOutcome, Object?)> act(SellerPackage p, PackageAction action) async {
    final now = state.value;
    if (now == null || now.busy.contains(p.id)) return (PackageOutcome.failed, null);
    state = AsyncData(now.copyWith(busy: {...now.busy, p.id}));
    final repo = ref.read(sellerServicesRepositoryProvider);
    try {
      final saved = switch (action) {
        PackageAction.enable => await repo.enablePackage(p.id),
        PackageAction.activate => await repo.setPackageStatus(p.id, 'active'),
        PackageAction.disable => await repo.setPackageStatus(p.id, 'disabled'),
      };
      final merged =
          saved ?? p.withState(enabled: true, status: action == PackageAction.disable ? 'disabled' : 'active');
      if (ref.mounted) {
        final cur = state.value ?? now;
        state = AsyncData(
          cur.copyWith(
            items: [
              for (final x in cur.items)
                x.id == p.id
                    ? (merged.title.isEmpty ? p.withState(enabled: merged.enabled, status: merged.status) : merged)
                    : x,
            ],
            busy: {...cur.busy}..remove(p.id),
            failures: Map.of(cur.failures)..remove(p.id),
          ),
        );
      }
      await _reload();
      return (PackageOutcome.done, null);
    } catch (e) {
      if (!ref.mounted) return (PackageOutcome.failed, e);
      final cur = state.value ?? now;
      final tier = TierFailure.of(e);
      if (tier != null) {
        state = AsyncData(cur.copyWith(busy: {...cur.busy}..remove(p.id), failures: {...cur.failures, p.id: tier}));
        await _reload();
        return (PackageOutcome.tier, e);
      }
      if (e is ApiError && e.isForbidden) {
        state = AsyncData(cur.copyWith(busy: {...cur.busy}..remove(p.id), denied: true));
        return (PackageOutcome.denied, e);
      }
      state = AsyncData(cur.copyWith(busy: {...cur.busy}..remove(p.id)));
      final code = e is ApiError ? e.errorCode : '';
      if (code == 'package_seller_not_eligible' || code == 'package_not_available_for_seller') await _reload();
      return (PackageOutcome.failed, e);
    }
  }
}
