import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/router/routes.dart';

/// To'lovdan keyin tariflar sahifasiga qaytish (u stekda bo'lmasa — ochiladi;
/// [personal] — "Shaxsiy advokat" tarifi: "Shaxsiy advokatim" bo'limi birinchi).
void backToPlans(BuildContext context, {bool personal = false}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(personal ? Routes.plansPersonal : Routes.plans);
  }
}
