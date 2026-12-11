import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/lawyers_repository.dart';

/// Pullik xususiy chat holati.
class PrivateChatState {
  const PrivateChatState({this.busy = false, this.refused = false, this.payment, this.error, this.paidNoRoom = false});

  final bool busy;

  /// Backend rad etdi (403) — tugma yashiriladi, sababi ko'rsatiladi.
  final bool refused;

  /// Yaratilgan to'lov (null — hali sotib olinmagan).
  final PaymentInfo? payment;
  final Object? error;

  /// To'lov tasdiqlangan, lekin xona hali ochilmagan.
  final bool paidNoRoom;

  PrivateChatState copyWith({
    bool? busy,
    bool? refused,
    PaymentInfo? payment,
    Object? error,
    bool clearError = false,
    bool? paidNoRoom,
  }) => PrivateChatState(
    busy: busy ?? this.busy,
    refused: refused ?? this.refused,
    payment: payment ?? this.payment,
    error: clearError ? null : (error ?? this.error),
    paidNoRoom: paidNoRoom ?? this.paidNoRoom,
  );
}

/// Sotuvchi bilan pullik xususiy chat (buyurtmasiz).
///
/// Oqim (web `PrivateChatButton.tsx`, `checkout.ts`; MOBILE 2026-11-21 §1):
/// 1. `GET /lawyers/{sellerUserId}/private-chat` — xona bo'lsa, o'sha ochiladi.
/// 2. Bo'lmasa `POST /payments {provider, amount: 10000, currency: UZS,
///    target_type: private_chat, target_id: sellerUserId,
///    provider_payload: {title}}` — provayder faqat Click yoki ATMOS
///    ([providerFor]; hech qachon Telegram — u 410 qaytaradi).
/// 3. To'lov sahifasini Click/ATMOS kartasi ochadi va holatni kuzatadi;
///    "Tekshirish" — `GET /payments/{id}` va xonani qayta so'rash.
/// 403 — tugma yashiriladi. 410/422 provayder xatosi — provayderlar ro'yxati
/// qayta o'qiladi.
final privateChatProvider = NotifierProvider.autoDispose.family<PrivateChatController, PrivateChatState, String>(
  PrivateChatController.new,
);

class PrivateChatController extends Notifier<PrivateChatState> {
  PrivateChatController(this.sellerUserId);

  final String sellerUserId;

  /// Bir martalik xususiy chat narxi (so'm), web standarti.
  static const priceUzs = 10000;

  /// Yuboriladigan provayder: yoqilgan Click/ATMOS ([PaymentProviders.preferred]);
  /// ro'yxat bo'sh yoki o'qilmagan — `click` (backendning `fallback_provider`
  /// standarti). Hech qachon `telegram_manual` emas.
  static String providerFor(PaymentProviders? providers) {
    final p = providers?.preferred ?? '';
    return hostedCheckoutProviders.contains(p) ? p : 'click';
  }

  @override
  PrivateChatState build() => const PrivateChatState();

  /// Mavjud xona ID'si (ochish kerak) yoki null (to'lov yaratildi / xato).
  Future<String?> open({required String provider}) async {
    if (state.busy || state.refused) return null;
    state = state.copyWith(busy: true, clearError: true);
    final repo = ref.read(lawyersRepositoryProvider);
    try {
      final room = await repo.privateChat(sellerUserId);
      if (!ref.mounted) return null;
      if (room != null) {
        state = state.copyWith(busy: false);
        return room.id;
      }
      // Faqat Click/ATMOS: boshqa qiymat (masalan, eski Telegram) yuborilmaydi.
      final via = hostedCheckoutProviders.contains(provider) ? provider : 'click';
      final bought = await repo.buyPrivateChat(provider: via, amount: priceUzs, sellerUserId: sellerUserId);
      if (!ref.mounted) return null;
      // Javobda provayder bo'lmasa — yuborilgani. Sahifani to'lov kartasi ochadi.
      final payment = bought.provider.isEmpty ? bought.withProvider(via) : bought;
      state = state.copyWith(busy: false, payment: payment);
      return null;
    } on ApiError catch (e) {
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, error: e, refused: e.isForbidden);
      // 410 `payment_provider_removed`, 422 `payment_provider_not_allowed` yoki
      // provayder sozlanmagan — ro'yxat yangilanadi (keyingi urinishda boshqasi).
      if (ClickErrorKey.of(e).staleProviders) ref.invalidate(paymentProvidersProvider);
      return null;
    }
  }

  /// To'lov holatini yangilaydi va xonani qayta so'raydi. Xona bo'lsa — ID.
  Future<String?> recheck() async {
    if (state.busy) return null;
    state = state.copyWith(busy: true, clearError: true);
    final repo = ref.read(lawyersRepositoryProvider);
    try {
      var payment = state.payment;
      if (payment != null && payment.id.isNotEmpty) {
        final read = await repo.payment(payment.id);
        // `GET /payments/{id}` da provayder bo'lmasa — avvalgisi saqlanadi.
        payment = read.provider.isEmpty && payment.provider.isNotEmpty ? read.withProvider(payment.provider) : read;
      }
      final room = await repo.privateChat(sellerUserId);
      if (!ref.mounted) return null;
      state = state.copyWith(busy: false, payment: payment, paidNoRoom: room == null && (payment?.isPaid ?? false));
      return room?.id;
    } on ApiError catch (e) {
      if (ref.mounted) state = state.copyWith(busy: false, error: e);
      return null;
    }
  }
}
