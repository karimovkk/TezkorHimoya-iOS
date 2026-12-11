import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../session/session_controller.dart';
import '../widgets/dialogs.dart';
import 'redirect.dart';
import 'routes.dart';

/// Ilova ichidagi havolani to'g'ri usulda ochadi (navigatsiya tekshiruvi,
/// 2026-11-18):
///
/// - Hisob ocha olmaydigan sahifa ([appRedirect] uni boshqa joyga
///   yo'naltiradi — masalan, `secure_chat` yopiq advokatning chati) ochilmaydi,
///   "Bu bo'lim hisobingiz uchun yopilgan" deyiladi. Sababi: `push` qilingan
///   yo'l pastki menyu ildiziga (kabinet) yo'naltirilsa, go_router qobiq
///   sahifasini ikkinchi marta qo'yadi va navigator buziladi (takroriy kalit).
/// - Pastki menyu bo'limining ildizi ([Routes.isTabRoot]) — `go`.
/// - Shu sahifa joriy sahifaning aynan ostida turgan bo'lsa — unga qaytadi
///   (`pop`): bir-birini ochadigan ikki sahifa (hujjatlar katalogi ↔
///   "Yuridik hujjatlarim", Tezkor ↔ "Mening so'rovlarim", so'rov ↔ chat)
///   stekni cheksiz o'stirmasin.
/// - Qolgani — ustiga (`push`, orqaga yo'l bilan).
void openRoute(BuildContext context, String location) {
  final session = ProviderScope.containerOf(context, listen: false).read(sessionProvider);
  final target = Uri.parse(location);
  if (appRedirect(session: session, consentRequired: false, path: target.path) != null) {
    showSnack(context, AppLocalizations.of(context).commonPageClosed);
    return;
  }
  final router = GoRouter.of(context);
  if (Routes.isTabRoot(location)) {
    router.go(location);
    return;
  }
  final below = routeBelowTop(router.routerDelegate.currentConfiguration);
  if (below != null && Uri.parse(below) == target) {
    router.pop();
  } else {
    unawaited(router.push(location));
  }
}

/// Agent (va uning kartalari) sahifani ochadi — [openRoute] qoidalari bilan, qo'shimcha: ustidagi sahifa xuddi shu
/// yo'l bo'lsa (masalan, Fayllarim ochiq, agent boshqa papkani ko'rsatadi) — u almashtiriladi (stek o'smaydi). Hisob
/// ocha olmaydigan yoki ilova bilmaydigan yo'l — false (agent buni serverga aytadi).
bool openRouteFor(GoRouter router, SessionState session, String location) {
  final target = Uri.tryParse(location);
  // Faqat ilova ichidagi yo'l: sxema yoki host bilan kelgani (`https://…`, `//boshqa.host/…`) ochilmaydi.
  if (target == null || target.hasScheme || target.hasAuthority || !target.path.startsWith('/')) return false;
  if (appRedirect(session: session, consentRequired: false, path: target.path) != null) return false;
  final RouteMatchList match;
  try {
    match = router.configuration.findMatch(target);
  } catch (_) {
    return false;
  }
  if (match.isError || match.isEmpty) return false;
  if (Routes.isTabRoot(location)) {
    router.go(location);
    return true;
  }
  final config = router.routerDelegate.currentConfiguration;
  final below = routeBelowTop(config);
  if (below != null && Uri.parse(below) == target) {
    router.pop();
    return true;
  }
  final top = routeTop(config);
  if (top != null && top.path == target.path) {
    // Shu sahifa ochiq — yangi parametrlar bilan almashtiriladi (stek o'smaydi).
    if (config.matches.last is ImperativeRouteMatch) {
      unawaited(router.pushReplacement(location));
    } else if (top == target) {
      // Aynan shu manzil (`go` bilan ochilgan): `go` hech narsani o'zgartirmaydi — sahifa yangi havolani olmasdi
      // (masalan, ikkinchi "yangi vazifa"). Ustiga yangi nusxasi ochiladi.
      unawaited(router.push(location));
    } else {
      router.go(location);
    }
  } else {
    unawaited(router.push(location));
  }
  return true;
}

/// Eng ustki sahifa manzili (so'rov parametrlari bilan): ustiga qo'yilgan sahifa yoki asosiy manzil.
Uri? routeTop(RouteMatchList config) {
  final matches = config.matches;
  if (matches.isEmpty) return null;
  final top = matches.last;
  if (top is ImperativeRouteMatch) return top.matches.uri;
  return config.uri;
}

/// Eng ustki sahifaning ostidagi sahifa manzili (ildiz navigatorida); u
/// pastki menyu (qobiq) yoki stekda bitta sahifa bo'lsa — null.
@visibleForTesting
String? routeBelowTop(RouteMatchList config) {
  final matches = config.matches;
  if (matches.length < 2) return null;
  final below = matches[matches.length - 2];
  if (below is ImperativeRouteMatch) return below.matches.uri.toString();
  if (below is RouteMatch) return below.matchedLocation;
  return null;
}
