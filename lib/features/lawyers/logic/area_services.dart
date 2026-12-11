import 'package:tezkor_himoya_app/features/lawyers/data/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/category_row.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/meta_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/legal_areas.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/search_text.dart';

/// Yo'nalish (kategoriya) bo'yicha xizmat: kimdir taklif qilayotgan yoki
/// katalogdagi xizmat, uni taklif qilayotgan mutaxassislar soni va ular
/// orasidagi eng arzon narx.
class AreaService {
  const AreaService({required this.service, required this.sellers, required this.minPrice, this.catalog});

  final MetaService service;

  /// Ko'rsatilayotgan (filtrdan o'tgan) mutaxassislardan nechtasi taklif qiladi.
  /// 0 — faqat katalogda: mutaxassisni Tezkor Himoya tanlaydi.
  final int sellers;

  /// Ular orasidagi eng arzon narx (`price`, `selected_price`, `base_price`);
  /// hech kimda narx bo'lmasa (yoki taklif yo'q) — katalog narxi.
  final num minPrice;

  /// Katalogdagi yozuvi (nomi tarjimalari bilan); null — katalog o'qilmagan.
  final CatalogService? catalog;

  /// Hech kim taklif qilmagan katalog xizmati.
  bool get autoPick => sellers == 0;
}

/// Sotuvchi taklifining narxi: to'lanadigan narx, bo'lmasa tanlangani, bo'lmasa katalog narxi.
num offerPrice(MarketService x) => x.price > 0 ? x.price : (x.selectedPrice > 0 ? x.selectedPrice : x.basePrice);

/// Tanlangan kategoriyadagi xizmatlar (2026-11-18): faqat ANIQ a'zolik —
/// xizmatning `category_id` si kategoriya yoki uning avlodi ([categoryIds]).
/// Kalit so'zlar bilan taxmin qilinmaydi: avvalgi yo'nalish mosligi
/// "Avtoavariya"ga bank va sug'urta, "Ko'chmas mulk"ka intellektual mulk
/// xizmatlarini ham qo'shib yuborardi.
///
/// - Xizmatlar `meta.services` dan ([options]), bo'lmasa sotuvchilarnikidan —
///   bir martadan; faqat kimdir taklif qilayotganlari.
/// - [sellers] — ko'rsatilayotgan (boshqa filtrlardan o'tgan) mutaxassislar.
/// - [priceMax] (> 0) — narx chegarasi: undan qimmat takliflar sanalmaydi
///   (narx filtri xizmatning o'z narxiga qo'llanadi, sotuvchining eng arzon
///   boshqa xizmatiga emas).
/// - Ko'p taklif qilinganlari oldin, keyin nomi bo'yicha.
List<AreaService> categoryServices({
  required List<MarketSeller> sellers,
  required List<MetaService> options,
  required Set<String> categoryIds,
  num priceMax = 0,
}) {
  final count = <String, int>{};
  final best = <String, num>{};
  final offered = <String, MarketService>{};
  for (final s in sellers) {
    final seen = <String>{};
    for (final x in s.services) {
      if (x.id.isEmpty || !categoryIds.contains(x.categoryId) || !seen.add(x.id)) continue;
      final p = offerPrice(x);
      if (priceMax > 0 && !(p > 0 && p <= priceMax)) continue;
      count[x.id] = (count[x.id] ?? 0) + 1;
      offered.putIfAbsent(x.id, () => x);
      final cur = best[x.id];
      if (p > 0 && (cur == null || p < cur)) best[x.id] = p;
    }
  }
  final byId = {for (final x in options) x.id: x};
  final out = [
    for (final e in offered.entries)
      AreaService(
        service:
            byId[e.key] ??
            MetaService(id: e.key, title: e.value.title, categoryId: e.value.categoryId, basePrice: e.value.basePrice),
        sellers: count[e.key]!,
        minPrice: best[e.key] ?? byId[e.key]?.basePrice ?? e.value.basePrice,
      ),
  ];
  _sort(out);
  return out;
}

/// Kategoriya xizmatlari — katalog asosida (2026-11-21, MOBILE §10: ro'yxat
/// birinchi 100 mutaxassisga bog'liq emas). [offered] ([categoryServices]
/// natijasi) bilan boyitiladi: taklif qilinganida — mutaxassislar soni va eng
/// arzon narx; taklif yo'q — katalog narxi va "Mutaxassisni Tezkor Himoya
/// tanlaydi" ([AreaService.autoPick]).
///
/// Filtrlar:
/// - [priceMax] (> 0) — narx filtri taklif yo'q xizmatda katalog narxiga
///   qo'llanadi (taklif qilinganlarida — takliflar narxiga, [categoryServices]);
/// - [offeredOnly] — mutaxassisga tegishli filtr (hudud, tur, til, baho,
///   tajriba) tanlangan: faqat shu filtrlarga mos mutaxassislar taklif
///   qilayotgan xizmatlar qoladi (katalogdagi taklifsiz xizmatda mutaxassis yo'q).
///
/// Takliflar ichida katalogda yo'qlari (eski xizmat, kategoriya avlodi) ham
/// qoladi. Tartib — [categoryServices] dagidek (taklif qilinganlari oldin).
List<AreaService> withCatalog({
  required List<AreaService> offered,
  required List<CatalogService> catalog,
  num priceMax = 0,
  bool offeredOnly = false,
}) {
  final byId = {for (final x in offered) x.service.id: x};
  final seen = <String>{};
  final out = <AreaService>[];
  for (final c in catalog) {
    if (!c.offerable || !seen.add(c.id)) continue;
    final o = byId[c.id];
    if (o != null) {
      out.add(AreaService(service: o.service, sellers: o.sellers, minPrice: o.minPrice, catalog: c));
      continue;
    }
    if (offeredOnly) continue;
    if (priceMax > 0 && !(c.price > 0 && c.price <= priceMax)) continue;
    out.add(
      AreaService(
        service: MetaService(id: c.id, title: c.title, categoryId: c.categoryId, basePrice: c.price),
        sellers: 0,
        minPrice: c.price,
        catalog: c,
      ),
    );
  }
  for (final o in offered) {
    if (!seen.contains(o.service.id)) out.add(o);
  }
  _sort(out);
  return out;
}

/// Ko'p taklif qilinganlari oldin, keyin nomi bo'yicha — lotin alifbosida
/// (backend nomlari kirillda keladi, ilovada lotinda ko'rinadi).
void _sort(List<AreaService> list) => list.sort((a, b) {
  final c = b.sellers.compareTo(a.sellers);
  return c != 0 ? c : normalizeSearchText(a.service.title).compareTo(normalizeSearchText(b.service.title));
});

/// Tanlangan huquqiy yo'nalishdagi xizmatlar — kategoriyalar yuklanmasa
/// yoki bosh sahifa havolasidagi kategoriya topilmasa (zaxira yo'l).
///
/// Web qoidasi (`MarketDirectory.tsx`: `allServices`, `svcStats`): xizmatlar
/// `meta.services` dan (bo'lmasa sotuvchilarnikidan) bir martadan olinadi;
/// narx — uni taklif qilayotganlar ichidagi eng arzoni; faqat kimdir taklif
/// qilayotganlari. Yo'nalishga moslik — xizmat nomi, kategoriyasining nomi,
/// yo'li va slug'i bo'yicha ([LegalArea.matches]).
///
/// [sellers] — ko'rsatilayotgan mutaxassislar (boshqa filtrlar bilan);
/// [options] — `serviceOptions` natijasi. Ko'p taklif qilinganlari oldin.
List<AreaService> areaServices({
  required List<MarketSeller> sellers,
  required List<MetaService> options,
  required List<CategoryRow> treeRows,
  required LegalArea area,
  num priceMax = 0,
}) {
  // Kategoriya → uning nomi, yo'li va slug'i.
  final categoryTexts = <String, List<String>>{};
  for (final r in treeRows) {
    categoryTexts[r.node.id] = [...r.path, r.node.title, r.node.slug];
  }
  for (final s in sellers) {
    for (final x in s.services) {
      if (x.categoryId.isNotEmpty && x.categoryTitle.isNotEmpty) {
        (categoryTexts[x.categoryId] ??= []).add(x.categoryTitle);
      }
    }
  }

  // Xizmat → taklif qilayotganlar soni va eng arzon narx.
  final count = <String, int>{};
  final best = <String, num>{};
  for (final s in sellers) {
    final seen = <String>{};
    for (final x in s.services) {
      if (x.id.isEmpty || !seen.add(x.id)) continue;
      final p = offerPrice(x);
      if (priceMax > 0 && !(p > 0 && p <= priceMax)) continue;
      count[x.id] = (count[x.id] ?? 0) + 1;
      final cur = best[x.id];
      if (p > 0 && (cur == null || p < cur)) best[x.id] = p;
    }
  }

  final out = [
    for (final x in options)
      if ((count[x.id] ?? 0) > 0 && area.matches([x.title, ...?categoryTexts[x.categoryId]]))
        AreaService(service: x, sellers: count[x.id]!, minPrice: best[x.id] ?? x.basePrice),
  ];
  _sort(out);
  return out;
}
