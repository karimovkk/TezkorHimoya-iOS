import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_error.dart';

/// Xizmat xatosi uchun matn (web `sellerServices.errors`).
String serviceErrorText(BuildContext context, ServiceError e) {
  final l = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  String som(int v) => formatSom(v, lang);
  // Generatsiya qilingan tarjima metodlarida tartib: (max, min).
  return switch (e.kind) {
    ServiceErrorKind.range => l.sellerCabinetErrRange(som(e.max), som(e.min)),
    // 2026-11-23 (SERVICE_PRICING §5): "Tizim narxidan yuqori qo'yib bo'lmaydi" /
    // "Tizim narxining 50 foizidan past qo'yib bo'lmaydi" (summa bilan, bo'lsa).
    ServiceErrorKind.belowMin =>
      e.min > 0 ? l.sellerServicesCfgPriceBelowFloor(som(e.min)) : l.sellerServicesCfgPriceBelowFloorNoValue,
    ServiceErrorKind.aboveMax =>
      e.max > 0 ? l.sellerServicesCfgPriceAboveSystem(som(e.max)) : l.sellerServicesCfgPriceAboveSystemNoValue,
    ServiceErrorKind.noPrice => l.sellerCabinetErrNoPrice,
    ServiceErrorKind.advocateOnly => l.sellerCabinetErrAdvocateOnly,
    ServiceErrorKind.pendingAccount => l.sellerCabinetErrPendingAccount,
    ServiceErrorKind.forbidden => l.commonForbidden,
    ServiceErrorKind.notFound => l.sellerCabinetErrNotFound,
    // Qoidalar endi ilovaning o'zida qabul qilinadi (veb-saytga yo'naltirilmaydi).
    ServiceErrorKind.rulesRequired => l.sellerServicesV3ErrRules,
    ServiceErrorKind.ruleNotSelectable => l.sellerServicesCfgRulesNotSelectable,
    ServiceErrorKind.contact || ServiceErrorKind.other => errorText(context, e.error),
  };
}
