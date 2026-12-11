import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_coefficient.dart';

/// "Xizmatlarim" kartasining "Narx" bloki (2026-11-23, SERVICE_PRICING):
/// sotuvchi narxi, mijoz to'laydigani, "Tizim narxi" (`max_allowed`) va
/// "Eng past narx (50%)" (`min_allowed`), narxni oshirish yo'li. Hamma summa
/// va hukm backenddan — bu yerda faqat tanlanadi va tartiblanadi.
class ServicePricing {
  const ServicePricing({
    required this.own,
    required this.clientPays,
    required this.system,
    required this.floor,
    required this.potentialMax,
    required this.currentIncrease,
    required this.growth,
  });

  /// Sotuvchi qo'ygan narx (0 — qo'ymagan: mijoz katalog narxini ko'radi).
  final int own;

  /// Mijoz to'laydigan narx (`effective_price`; 0 — narx yo'q).
  final int clientPays;

  /// Tizim narxi — shift (0 — noma'lum yoki katalogda narx yo'q).
  final int system;

  /// Eng past narx (50%) (0 — noma'lum).
  final int floor;

  /// Hamma koeffitsient bajarilsa tizim narxi — faqat hozirgisidan yuqori
  /// bo'lsa (aks holda 0).
  final int potentialMax;

  /// Bajarilgan koeffitsientlar narxni necha foizga oshirgan (null yoki 0 —
  /// ko'rsatilmaydi).
  final num? currentIncrease;

  /// Narxni oshirish uchun bajarilmagan koeffitsientlar: foizi kattasi
  /// birinchi (teng bo'lsa — backend tartibi).
  final List<PriceCoefficient> growth;

  /// Sotuvchi o'z narxini qo'ymagan, mijoz katalog narxini ko'radi.
  bool get catalogPriced => own == 0 && clientPays > 0;

  /// Narx cheklangan: mijoz sotuvchi narxidan boshqasini to'laydi.
  bool get capped => own > 0 && clientPays > 0 && clientPays != own;

  /// Tizim narxi va eng past narx ma'lum.
  bool get hasBand => system > 0;

  /// Narxni oshirish bo'limi ko'rsatiladimi.
  bool get canGrow => potentialMax > 0 || growth.isNotEmpty;

  /// [item] dan; uning chegarasida oshirish yo'li bo'lmasa — [fallback] dan
  /// (xizmat sozlamasidagi `pricing_limits`).
  factory ServicePricing.of(ManagedService item, {PriceBand? fallback}) {
    final band = item.limits;
    final usable = band != null && !band.isZero ? band : null;
    final growthSource = usable != null && usable.canGrow ? usable : (fallback ?? usable);
    final system = usable?.max ?? 0;
    final potential = growthSource?.potentialMax ?? 0;
    final unmet =
        [
          for (final (i, c) in (growthSource?.coefficients ?? const <PriceCoefficient>[]).indexed)
            if (c.met == false) (i, c),
        ]..sort((a, b) {
          final byPct = (b.$2.increasePercent ?? 0).compareTo(a.$2.increasePercent ?? 0);
          return byPct != 0 ? byPct : a.$1.compareTo(b.$1);
        });
    return ServicePricing(
      own: item.selectedPrice,
      clientPays: item.effectivePrice,
      system: system,
      floor: usable?.min ?? 0,
      potentialMax: potential > system && system > 0 ? potential : 0,
      currentIncrease: growthSource?.currentIncreasePercent,
      growth: [for (final e in unmet) e.$2],
    );
  }
}

/// Narxning chegaraga munosabati (2026-11-23: oraliq `[min_allowed,
/// max_allowed]`).
enum PriceRangeVerdict { ok, belowFloor, aboveSystem }

/// [price] ni [floor] va [system] bilan solishtiradi (0 — chegara noma'lum,
/// tekshirilmaydi; [price] ≤ 0 — kiritilmagan, bu yerda tekshirilmaydi).
PriceRangeVerdict priceRangeVerdict(int price, {required int floor, required int system}) {
  if (price <= 0) return PriceRangeVerdict.ok;
  if (system > 0 && price > system) return PriceRangeVerdict.aboveSystem;
  if (floor > 0 && price < floor) return PriceRangeVerdict.belowFloor;
  return PriceRangeVerdict.ok;
}
