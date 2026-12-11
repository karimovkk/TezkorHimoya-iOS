import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/lawyers/logic/service_purchase_controller.dart';

/// Xarid formasining qoralamasi: muammo matni, bog'lanish tezligi va usuli.
/// To'lov usuli bu yerda emas (u har safar yoqilgan provayderlardan tanlanadi).
class PurchaseDraft {
  const PurchaseDraft({this.note = '', this.speed = '', this.channel = 'chat'});

  final String note;

  /// '' — tanlanmagan.
  final String speed;
  final String channel;

  PurchaseDraft copyWith({String? note, String? speed, String? channel}) =>
      PurchaseDraft(note: note ?? this.note, speed: speed ?? this.speed, channel: channel ?? this.channel);
}

/// Xarid formasi qoralamasi (2026-11-19). Xizmat sahifasi uni tirik tutadi:
/// mijoz formadan sahifaga qaytib (muddat, hujjatlar, sharhlarni ko'rib)
/// yana "Buyurtma berish"ni bossa — yozganlari joyida. Forma to'g'ridan-to'g'ri
/// ochilgan bo'lsa (profildagi "Sotib olish") — forma yopilishi bilan o'chadi.
/// Buyurtma muvaffaqiyatli yuborilgach tozalanadi. Faqat xotirada (diskka
/// yozilmaydi).
final purchaseDraftProvider = NotifierProvider.autoDispose.family<PurchaseDraftController, PurchaseDraft, PurchaseKey>(
  PurchaseDraftController.new,
);

class PurchaseDraftController extends Notifier<PurchaseDraft> {
  PurchaseDraftController(this.key);

  final PurchaseKey key;

  @override
  PurchaseDraft build() => const PurchaseDraft();

  void update({String? note, String? speed, String? channel}) =>
      state = state.copyWith(note: note, speed: speed, channel: channel);

  void clear() => state = const PurchaseDraft();
}
