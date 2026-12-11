import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_negotiation.dart';

/// Narx kelishuvi holati.
///
/// Web: `negotiationStateOf`, `negotiationGate`, `counterProblem`,
/// `negotiationErrorKey` (`components/marketplace/order/negotiationRules.ts`).
enum NegotiationState { none, proposed, countered, accepted, rejected, expired }

NegotiationState negotiationStateOf(OrderNegotiation? n, {DateTime? now}) {
  if (n == null) return NegotiationState.none;
  final s = n.status.trim().toLowerCase();
  NegotiationState st;
  if (s.startsWith('counter')) {
    st = NegotiationState.countered;
  } else if (s.startsWith('accept')) {
    st = NegotiationState.accepted;
  } else if (s.startsWith('reject') || s.startsWith('declin')) {
    st = NegotiationState.rejected;
  } else if (s.startsWith('expir')) {
    st = NegotiationState.expired;
  } else {
    st = NegotiationState.proposed;
  }
  if ((st == NegotiationState.proposed || st == NegotiationState.countered) && now != null) {
    final at = n.expiresAt;
    if (at != null && !at.isAfter(now)) return NegotiationState.expired;
  }
  return st;
}

/// Sotuvchi bajara oladigan amallar.
class NegotiationGate {
  const NegotiationGate({required this.accept, required this.reject, required this.counter});

  /// Server ham, navbat ham aytmasa — hammasi ochiq (web `sellerMay`).
  static const open = NegotiationGate(accept: true, reject: true, counter: true);

  final bool accept;
  final bool reject;
  final bool counter;

  bool get any => accept || reject || counter;
}

/// Server bergan amallar, bo'lmasa navbat: taklif mijozdan bo'lsa — navbat
/// sotuvchida. Hech biri aniq bo'lmasa [NegotiationGate.open].
NegotiationGate sellerNegotiationGate(OrderNegotiation n, {String viewerId = ''}) {
  if (n.availableActions.isNotEmpty) {
    return NegotiationGate(
      accept: n.availableActions.contains('accept'),
      reject: n.availableActions.contains('reject'),
      counter: n.availableActions.contains('counter'),
    );
  }
  final who = n.currentProposer.trim();
  if (who.isEmpty) return NegotiationGate.open;
  final side = viewerId.isNotEmpty && who == viewerId
      ? 'seller'
      : OrderNegotiation.sideOf(who, clientUserId: n.clientUserId, sellerUserId: n.sellerUserId);
  if (side == null) return NegotiationGate.open;
  final mine = side != 'seller';
  return NegotiationGate(accept: mine, reject: mine, counter: mine);
}

/// Narx chegarasi: kelishuvdagi eng yuqori narx, bo'lmasa xizmat
/// sozlamasidagi (`runtime-configuration` → `pricing.maximum_price`,
/// [runtimeMax]); ikkalasi ham noma'lum — null (web `negotiationCap`).
num? negotiationCap(OrderNegotiation n, {num runtimeMax = 0}) =>
    n.maxAmount > 0 ? n.maxAmount : (runtimeMax > 0 ? runtimeMax : null);

/// Qarshi narx muammosi: `required`, `positive`, `aboveMax`, `belowMin` yoki
/// null. [minPrice] — ruxsat etilgan eng past narx (2026-11-21: backend
/// `counter_price_invalid` bilan aytgan `minimum_price`; noma'lum — null).
String? counterProblem(num? amount, num? maxPrice, {num? minPrice}) {
  if (amount == null) return 'required';
  if (amount <= 0) return 'positive';
  if (maxPrice != null && amount > maxPrice) return 'aboveMax';
  if (minPrice != null && minPrice > 0 && amount < minPrice) return 'belowMin';
  return null;
}

/// Server xato kodidan ma'lum kalit (`range`, `belowMin`, `notLower`,
/// `aboveMax`, `expired`, `notAvailable`, `alreadyOpen`, `alreadyResolved`)
/// yoki null.
///
/// 2026-11-21 (MOBILE §9): `counter_price_invalid` — advokat narxi ruxsat
/// etilgan oraliqdan tashqarida (`minimum_price` va `maximum_price` bilan —
/// [negotiationRangeOf]) → `range`; `negotiation_amount_below_minimum` —
/// taklif eng past narxdan kam (`minimum_price`) → `belowMin`.
String? negotiationErrorKey(String code) {
  final c = code.trim().toLowerCase();
  if (c.isEmpty) return null;
  if (c == 'counter_price_invalid') return 'range';
  if (c == 'negotiation_amount_below_minimum') return 'belowMin';
  if (RegExp('lower|below|less|must_decrease').hasMatch(c)) return 'notLower';
  if (c.contains('max')) return 'aboveMax';
  if (c.contains('expir')) return 'expired';
  if (RegExp('not_available|disabled|not_allowed|negotiation_off').hasMatch(c)) return 'notAvailable';
  if (RegExp(r'already_(open|pending|exists|active)|pending_exists').hasMatch(c)) return 'alreadyOpen';
  if (RegExp('already|resolved|closed|answered').hasMatch(c)) return 'alreadyResolved';
  return null;
}

/// Kelishuv xatosidagi narx oralig'i (`counter_price_invalid`,
/// `negotiation_amount_below_minimum`): `minimum_price` va `maximum_price` —
/// `detail` da, `detail.context` da yoki tepada (birinchi musbati). Ikkalasi
/// ham yo'q — null; bittasi yo'q — o'sha null.
({num? min, num? max})? negotiationRangeOf(Object? e) {
  if (e is! ApiError) return null;
  final detail = dict(e.data['detail']);
  final sources = [detail, dict(detail['context']), dict(e.data['context']), e.data];
  num? first(String key) {
    for (final s in sources) {
      final v = numOrNull(s[key]);
      if (v != null && v > 0) return v;
    }
    return null;
  }

  final min = first('minimum_price');
  final max = first('maximum_price');
  if (min == null && max == null) return null;
  return (min: min, max: max);
}
