import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

/// Qurilma hisobdan chiqarildi (2026-12-03 MD §1.4: `security.device_signed_out`, foydalanuvchi kanalida — hamma
/// qurilmaga keladi). Hodisa faqat signal: `/auth/me` qayta o'qiladi — chiqarilgan aynan shu qurilma bo'lsa, token
/// yangilanmaydi va ilova odatdagidek chiqadi (sessiya tugadi); boshqa qurilma bo'lsa — hech narsa o'zgarmaydi.
abstract final class DeviceEvents {
  static final _live = RegExp(r'^security\.device_(signed_out|not_me)$');
  static final _inner = RegExp(r'^(security[._])?device_(signed_out|not_me)$');

  static bool signedOut(Map<String, dynamic> ev) {
    final name = str(ev['event']);
    if (_live.hasMatch(name)) return true;
    if (name != 'notification.created') return false;
    final n = dict(ev['notification']);
    return _inner.hasMatch(str(dict(n['data'])['event'])) || _inner.hasMatch(str(n['type']));
  }
}

/// Har [DeviceEvents.signedOut] hodisasida bittaga oshadi — «Faol qurilmalar» ro'yxati shuni kuzatib qayta o'qiladi
/// (socketga o'zi ulanmaydi).
final deviceSignOutTickProvider = NotifierProvider<DeviceSignOutTick, int>(DeviceSignOutTick.new);

class DeviceSignOutTick extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

/// Hodisalar to'lqini — bitta so'rov ([deviceSignOutGap] da ko'pi bilan bir marta).
const deviceSignOutGap = Duration(seconds: 5);

final deviceSignOutWatchProvider = Provider.autoDispose<void>((ref) {
  final signedIn = ref.watch(sessionProvider.select((s) => s.isSignedIn));
  if (!signedIn) return;
  final socket = ref.watch(userSocketProvider);
  DateTime? last;
  final sub = socket.events.where(DeviceEvents.signedOut).listen((_) {
    ref.read(deviceSignOutTickProvider.notifier).bump();
    final now = DateTime.now();
    if (last != null && now.difference(last!) < deviceSignOutGap) return;
    last = now;
    // Xato jim: 401 bo'lsa chiqishni ApiClient / sessiya o'zi hal qiladi.
    unawaited(ref.read(sessionProvider.notifier).refreshUser().then<void>((_) {}, onError: (_) {}));
  });
  ref.onDispose(() => unawaited(sub.cancel()));
});
