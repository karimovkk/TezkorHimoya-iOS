import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/file_opener.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/robot/robot_sheet.dart';

import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_plan_sheet.dart';

export 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_plan_sheet.dart' show DocPlanReason;

/// Xato xabari — bitta qator: xatoning o'zi aniq bo'lsa (server matni,
/// internet yo'q) — u, umumiy xato bo'lsa — amal nomi ([title]). Bekor
/// qilingan so'rov uchun hech narsa.
void showDocError(BuildContext context, String title, Object? error) {
  if (error is ApiError && error.isAborted) return;
  final detail = errorText(context, error);
  final generic = detail.isEmpty || detail == AppLocalizations.of(context).commonServerError;
  showSnack(context, generic ? title : detail);
}

/// Ochiq tarif oynasini ochgan sahifa (bir vaqtda bitta oyna): kuchsiz
/// havola — sahifa daraxtdan chiqqan bo'lsa (oyna u bilan birga yopilgan)
/// hisobga olinmaydi va xotirada ushlab turilmaydi.
WeakReference<BuildContext>? _planGateOwner;
Object? _planGateToken;

/// Tarif kerak (402): pastdan qulfli oyna ([DocPlanSheet] — `AlertDialog`
/// emas, 2026-11-20). Sarlavha va matn [reason] bo'yicha ("O'zim
/// to'ldiraman", advokat, toza shablon, javoblar, to'lov, fayl); tarif
/// limiti tugagan bo'lsa (`feature_limit_exhausted`) — shu haqida.
/// "Tarifni tanlash" — «Shaxsiy advokat» tariflari ([Routes.plansPersonal]:
/// hujjat imkoniyatlari shu oilada).
///
/// Bir vaqtda faqat bitta oyna: ochiq turganda kelgan ikkinchi chaqiruv
/// e'tiborsiz (oyna ketma-ket chiqmaydi). Oyna yopilganda tugaydi.
Future<void> showDocPlanGate(
  BuildContext context,
  Object? error, {
  DocPlanReason reason = DocPlanReason.document,
}) async {
  final owner = _planGateOwner?.target;
  if (owner != null && owner.mounted) return;
  final token = Object();
  _planGateOwner = WeakReference(context);
  _planGateToken = token;
  bool? go;
  try {
    final limit = error is ApiError && error.errorCode == 'feature_limit_exhausted';
    go = await showRobotSheet(
      context,
      sheet: DocPlanSheet(reason: reason, limit: limit),
    );
  } finally {
    if (identical(_planGateToken, token)) {
      _planGateOwner = null;
      _planGateToken = null;
    }
  }
  if (go != true) return;
  if (!context.mounted) return;
  final router = GoRouter.maybeOf(context);
  if (router != null) unawaited(router.push<void>(Routes.plansPersonal));
}

/// Bearer bilan yuklangan faylni saqlab, ochadi ([FileOpener.open]).
Future<void> openDocFile(BuildContext context, DownloadedFile file, {String fallbackName = 'hujjat'}) async {
  final l = AppLocalizations.of(context);
  final ok = await FileOpener.open(file, fallbackName: fallbackName);
  if (!ok && context.mounted) showSnack(context, l.commonOpenFailed);
}

/// Bearer bilan yuklangan faylni saqlab, tizimning ulashish oynasini ochadi
/// ("Fayllarga saqlash" ham shu yerda).
Future<void> shareDocFile(BuildContext context, DownloadedFile file, {String fallbackName = 'hujjat'}) async {
  final l = AppLocalizations.of(context);
  var ok = false;
  try {
    ok = await FileOpener.share(file, fallbackName: fallbackName);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) showSnack(context, l.documentsShareFailed);
}
