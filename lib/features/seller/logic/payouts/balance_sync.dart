import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_stats.dart';

/// Balansga ta'sir qiladigan socket hodisalari (web `useOrderPayouts`
/// `PAYOUT_LIVE` va `marketSignalOf`): to'lov bosqichi yaratildi yoki
/// o'tkazildi (`marketplace.payout_created`, `marketplace.payout_paid`) va
/// buyurtma yakunlandi (yakunda oxirgi bosqich va komissiya). Bildirishnoma
/// ichidagi xuddi shu hodisalar ham (`notification.created` →
/// `data.event`). Hodisa faqat qayta o'qish signali — summa undan olinmaydi.
abstract final class MoneyEvents {
  static final _live = RegExp(r'^marketplace\.(payout_|order_completed)');
  static final _inner = RegExp(r'^(marketplace_)?(payout_|order_completed)');

  static bool affectsBalance(Map<String, dynamic> ev) {
    final name = str(ev['event']);
    if (_live.hasMatch(name)) return true;
    if (name != 'notification.created') return false;
    return _inner.hasMatch(str(dict(dict(ev['notification'])['data'])['event']));
  }
}

/// Balans yangiligi: [MoneyEvents.affectsBalance] hodisasida kabinet qayta
/// o'qiladi — bosh sahifadagi karta va "Hisob-kitob" sahifasi o'zi yangilanadi.
/// Socket qayta ulanganda va ilova fondan qaytganda kabinetni javob muddati
/// kuzatuvchisi (`DeadlineLiveTracker`) allaqachon qayta o'qiydi — bu yerda
/// takrorlanmaydi (ikki so'rov ketmasin).
///
/// Balans ko'rinadigan joy (bosh sahifa, "Hisob-kitob") shu provayderni
/// kuzatadi — boshqa paytda tinglovchi yo'q. Tasdiqlanmagan hisobda hech narsa
/// qilinmaydi. Hodisalar to'lqini bitta so'rovga birlashadi: [balanceSyncSettle]
/// kutiladi, oldingi o'qishdan kamida [balanceSyncMinGap] o'tadi (production'ga
/// so'rovlar to'lqini ketmaydi). Xato jim — keyingi yangilash tuzatadi.
final sellerBalanceSyncProvider = Provider.autoDispose<void>((ref) {
  final open = ref.watch(sessionProvider.select((s) => s.isSeller && !s.sellerLimited));
  if (!open) return;
  final socket = ref.watch(userSocketProvider);
  final sync = _BalanceSync(ref);
  final events = socket.events.where(MoneyEvents.affectsBalance).listen((_) => sync.schedule());
  ref.onDispose(() {
    sync.dispose();
    unawaited(events.cancel());
  });
});

/// Hodisa kelgach shuncha kutiladi (bir nechta hodisa ketma-ket keladi).
const balanceSyncSettle = Duration(milliseconds: 1500);

/// Ikki qayta o'qish orasida kamida shuncha vaqt.
const balanceSyncMinGap = Duration(seconds: 10);

class _BalanceSync {
  _BalanceSync(this._ref);

  final Ref _ref;

  /// Hodisadan keyingi kutish ([balanceSyncSettle]).
  Timer? _settle;

  /// O'qishdan keyingi tanaffus ([balanceSyncMinGap]); bu paytdagi hodisa
  /// tanaffus tugagach bitta o'qishga aylanadi.
  Timer? _cooldown;
  bool _wanted = false;

  void schedule() {
    if (_cooldown?.isActive ?? false) {
      _wanted = true;
      return;
    }
    if (_settle?.isActive ?? false) return;
    _settle = Timer(balanceSyncSettle, _reload);
  }

  void _reload() {
    if (!_ref.mounted) return;
    _wanted = false;
    _ref.read(sessionProvider.notifier).reloadSellerAccess().ignore();
    // «To'lovlar holati» (o'tkazilgan / kutilmoqda) ham shu yig'madan — u ham yangilanadi.
    _ref.invalidate(sellerStatsReportProvider);
    _cooldown = Timer(balanceSyncMinGap, () {
      if (_wanted) _reload();
    });
  }

  void dispose() {
    _settle?.cancel();
    _cooldown?.cancel();
  }
}
