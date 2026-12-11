import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';

/// `/ws/users/me` dagi marketplace buyurtma hodisasi (buyurtma yaratildi,
/// to'landi, yakunlandi yoki bekor qilindi): `marketplace.*`, nomida `order_`
/// bo'lganlari, `support.assist_marketplace_purchase_requested` va buyurtma
/// yoki uning to'lovi haqidagi `notification.created`.
///
/// Web: `law/lib/useBoughtServices.ts` (`/^marketplace\.|order_/`),
/// `marketplace.ts` → `marketSignalOf`.
bool isMarketOrderEvent(Map<String, dynamic> ev) {
  final name = str(ev['event']);
  if (name.startsWith('marketplace.') || name.contains('order_')) return true;
  if (name == 'support.assist_marketplace_purchase_requested') return true;
  if (name != 'notification.created') return false;
  final data = dict(dict(ev['notification'])['data']);
  final inner = str(data['event']);
  return inner.startsWith('marketplace_') ||
      inner.contains('order_') ||
      (inner == 'payment_paid' && str(data['target_type']) == 'marketplace_order');
}

/// Provayderni buyurtma hodisasida va socket qayta ulanganda qayta o'qiydi
/// (hodisalar to'plamiga bir marta, 600 ms dan keyin). Provayder `build`
/// ichida chaqiriladi; obuna har qayta qurishda yangilanadi.
void refreshOnMarketOrderEvents(Ref ref) {
  final socket = ref.read(userSocketProvider);
  Timer? later;
  void soon() {
    later?.cancel();
    later = Timer(const Duration(milliseconds: 600), () => ref.invalidateSelf());
  }

  final events = socket.events.where(isMarketOrderEvent).listen((_) => soon());
  final reconnects = socket.reconnected.listen((_) => soon());
  ref.onDispose(() {
    later?.cancel();
    events.cancel();
    reconnects.cancel();
  });
}
