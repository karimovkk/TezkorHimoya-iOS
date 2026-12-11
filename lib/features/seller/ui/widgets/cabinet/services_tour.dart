import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/robot/robot_sheet.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/managed_service_tile.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_home_tour.dart';

/// «Xizmatlarim» tanishtiruvining nishonlari (sahifa bloklarni shu kalitlar bilan o'raydi).
class ServicesTourKeys {
  final accept = GlobalKey(debugLabel: 'services-tour-accept');
  final filter = GlobalKey(debugLabel: 'services-tour-filter');

  /// Xizmatlar ro'yxati (tablar ostidagi oq qism). Nishon — undagi birinchi qator: kalit qatorning o'zida emas,
  /// chunki tab almashayotganda eski va yangi ro'yxat bir zum birga turadi (kalit ikki marta bo'lib qolardi).
  final row = GlobalKey(debugLabel: 'services-tour-rows');

  /// Pastdagi «Xizmat qo'shish» — ro'yxat bilan surilmaydi.
  final add = GlobalKey(debugLabel: 'services-tour-add');

  /// Sahifada hozir bor bloklar (sahifa har qurilishda yozadi).
  Set<SellerTourSpot> present = const {};

  List<GlobalKey> get all => [accept, filter, row];
}

/// «Xizmatlarim» tanishtiruvi ilovaning shu ochilishida ko'rsatildimi (bosh sahifadagidek: xotiraga yozilmaydi —
/// ilova to'liq yopilib qayta ochilganda yana chiqadi). Robotli oynaga javob berilganda belgilanadi.
final servicesTourSeenProvider = NotifierProvider<ServicesTourSeen, bool>(ServicesTourSeen.new);

class ServicesTourSeen extends Notifier<bool> {
  @override
  bool build() => false;

  /// Shu ochilishda boshqa ko'rsatilmaydi.
  void mark() => state = true;
}

/// Qadamlar sahifa tartibida (2026-12-04, egasi: "Xizmatlarimga kirganda AI instruktor chiqsin… bosh
/// sahifadagidek, tushunarli qilib, xuddi odam yozgandek"): buyurtma qabul qilish kaliti → tablar → birinchi
/// xizmat → «Xizmat qo'shish». Sahifada yo'q blok qadami tuzilmaydi.
List<SellerTourStep> servicesTourSteps(AppLocalizations l, ServicesTourKeys keys) {
  SellerTourStep? block(SellerTourSpot spot, String text, GlobalKey key) =>
      keys.present.contains(spot) ? SellerTourStep.block(spot, text, key) : null;
  return [
    block(SellerTourSpot.servicesAccept, l.sellerServicesV3TourAccept, keys.accept),
    block(SellerTourSpot.servicesFilter, l.sellerServicesV3TourTabs, keys.filter),
    if (keys.present.contains(SellerTourSpot.servicesRow))
      SellerTourStep.block(
        SellerTourSpot.servicesRow,
        l.sellerServicesV3TourRow,
        keys.row,
        rect: () => _firstRowRect(keys.row),
      ),
    if (keys.present.contains(SellerTourSpot.servicesAdd))
      SellerTourStep.fixed(SellerTourSpot.servicesAdd, l.sellerServicesV3TourAdd, () => _rectOf(keys.add)),
  ].nonNulls.toList();
}

/// Ro'yxatdagi birinchi xizmat qatorining o'rni.
Rect? _firstRowRect(GlobalKey area) {
  final root = area.currentContext;
  if (root == null) return null;
  Element? found;
  void visit(Element e) {
    if (found != null) return;
    if (e.widget is ManagedServiceTile) {
      found = e;
      return;
    }
    e.visitChildElements(visit);
  }

  root.visitChildElements(visit);
  final box = found?.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize || box.size.isEmpty) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

Rect? _rectOf(GlobalKey key) {
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize || box.size.isEmpty) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Robotli oyna: "Xizmatlaringiz bilan tanishtiraman", qisqa izoh va "Qani, ko'rsating".
class ServicesTourSheet extends StatelessWidget {
  const ServicesTourSheet({super.key, this.animate = true});

  /// false — kirish harakatisiz (ko'rinish rasmlari).
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return RobotSheet(
      title: l.sellerServicesV3TourTitle,
      text: l.sellerServicesV3TourText,
      action: l.sellerTourStart,
      animate: animate,
    );
  }
}

/// «Xizmatlarim» tanishtiruvi — bosh sahifadagining o'zi ([runSellerTour]): robotli oyna, keyin robot qo'li va
/// chizilgan strelka bilan ko'rsatkichlar; surish va tizim "orqaga"si — oldingi qadam, oq tugma — keyingisi.
/// Qaytaradi: oynaga javob berildimi (javobsiz olib tashlansa — false, keyinroq yana taklif qilinadi).
Future<bool> runServicesTour(
  BuildContext context, {
  required ServicesTourKeys keys,
  Future<void> Function()? onAnswer,
}) => runSellerTour(
  context,
  sheet: () => showRobotSheet(context, sheet: const ServicesTourSheet()),
  anchors: keys.all,
  buildSteps: () => servicesTourSteps(AppLocalizations.of(context), keys),
  onAnswer: onAnswer,
);
