import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_kit.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/client_form_screen.dart';

/// Mijozlar bo'limi ichidagi o'tishlar — ildiz navigatorida, pastki menyu
/// ustida, orqaga — ochilgan joyga.
///
/// Mijoz kartasi — router yo'li `/s/clients/:id` ([Routes.sellerClient],
/// [openRoute]: hisob ocha olmasa — "yopilgan" xabari, ostidagi sahifaga
/// qaytish); forma — forma sahifasi.
abstract final class SellerClientsNav {
  /// Mijoz kartasi.
  static Future<void> openClient(BuildContext context, String clientId) async =>
      openRoute(context, Routes.sellerClient(clientId));

  /// Yangi mijoz formasi — to'liq forma sahifasi ([openFormPage]: o'ngdan kiradi, oldingi qisqa xabar yopiladi).
  /// Natija `true` — mijoz saqlandi.
  static Future<bool> openForm(BuildContext context) async =>
      await openFormPage<bool>(context, builder: (_) => const ClientFormScreen()) ?? false;
}
