import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_item.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_browser_page.dart';

/// Katalogdagi xizmat qo'shildi (odatda — xizmat formasi saqlandi): natija; null — qo'shilmadi (forma yopildi),
/// katalog ochiq qoladi.
typedef CatalogAdd<T> = Future<T?> Function(BuildContext context, CatalogItem item);

/// «Xizmat qo'shish» katalogi (2026-12-08, egasi: "xizmatlar kategoriyalar ichida bo'lsin, mijozlar rolidagidek, tanlab
/// ichiga kira oladigan"): to'liq sahifalar ildiz navigatorida — kategoriya kartalari → kategoriya ichidagi xizmatlar →
/// xizmat sahifasi va pastda «Xizmatni qo'shish». U bosilsa [onAdd] (xizmat formasi) xizmat sahifasi ustida ochiladi;
/// saqlansa — butun katalog yopiladi va natija qaytadi, forma yopilsa — xizmat sahifasiga qaytiladi. [lawyer] — faqat
/// advokatga xos xizmatlar yopiq.
Future<T?> showCatalogPicker<T>(
  BuildContext context, {
  required bool lawyer,
  ServiceScope scope = ServiceScope.me,
  required CatalogAdd<T> onAdd,
}) {
  final nav = Navigator.of(context, rootNavigator: true);
  late final Route<T> route;
  final flow = CatalogFlow<T>._(
    lawyer: lawyer,
    scope: scope,
    onAdd: onAdd,
    close: (result) {
      if (!route.isActive) return;
      nav.popUntil((r) => r == route);
      nav.pop(result);
    },
  );
  route = MaterialPageRoute<T>(
    settings: const RouteSettings(name: CatalogFlow.routeName),
    builder: (_) => CatalogBrowserPage(flow: flow),
  );
  return nav.push(route);
}

/// Katalog sahifalari orasidagi umumiy holat: kimning katalogi, qo'shish amali va katalogni yopish.
class CatalogFlow<T> {
  CatalogFlow._({required this.lawyer, required this.scope, required this.onAdd, required this.close});

  static const routeName = 'seller-catalog';

  final bool lawyer;
  final ServiceScope scope;
  final CatalogAdd<T> onAdd;
  final void Function(T result) close;

  /// Xizmatni qo'shadi: forma saqlansa — katalog yopiladi (true), aks holda false.
  Future<bool> add(BuildContext context, CatalogItem item) async {
    final result = await onAdd(context, item);
    if (result == null) return false;
    close(result);
    return true;
  }
}
