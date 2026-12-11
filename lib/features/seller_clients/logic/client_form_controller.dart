import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/client_input.dart';
import 'package:tezkor_himoya_app/features/seller_clients/data/seller_clients_repository.dart';

/// Forma bosqichi.
enum ClientFormStep { idle, saving, saved }

/// Yangi mijoz formasining holati (maydonlar sahifada — bu yerda faqat oqim).
@immutable
class ClientFormState {
  const ClientFormState({this.step = ClientFormStep.idle, this.error});

  final ClientFormStep step;

  /// Saqlash xatosi (422 — maydonlar ostida, boshqasi — forma oxirida).
  final Object? error;

  bool get busy => step == ClientFormStep.saving;
}

/// Saqlash urinishining natijasi.
sealed class ClientSaveOutcome {
  const ClientSaveOutcome();
}

/// Mijoz saqlandi; [id] — yangi yozuv ('' — aniqlab bo'lmadi).
class ClientSaved extends ClientSaveOutcome {
  const ClientSaved([this.id = '']);

  final String id;
}

/// Saqlab bo'lmadi.
class ClientSaveFailed extends ClientSaveOutcome {
  const ClientSaveFailed(this.error);

  final Object error;
}

/// Band paytidagi takroriy bosish — e'tiborsiz.
class ClientSaveIgnored extends ClientSaveOutcome {
  const ClientSaveIgnored();
}

/// Qo'lda mijoz qo'shish oqimi (web `NewClientModal`): `POST /lawyers/me/clients`. Saqlashdan oldingi ziddiyat
/// tekshiruvi (`POST /conflicts/check`) yo'q (2026-12-03, egasi: "to'liq olib tashla, umuman qolmasin").
///
/// JShShIR va telefon holatda saqlanmaydi (faqat so'rov tanasida ketadi).
final clientFormProvider = NotifierProvider.autoDispose<ClientFormController, ClientFormState>(
  ClientFormController.new,
);

class ClientFormController extends Notifier<ClientFormState> {
  @override
  ClientFormState build() => const ClientFormState();

  /// [needId] — yangi yozuv id'si kerak (hujjatlar mijoz papkasiga yuklanadi): javobda bo'lmasa, ro'yxatdan
  /// shu nomli yangi qo'lda qo'shilgan mijoz qidiriladi.
  Future<ClientSaveOutcome> submit(ClientInput input, {bool needId = false}) async {
    if (state.busy || state.step == ClientFormStep.saved) return const ClientSaveIgnored();
    final repo = ref.read(sellerClientsRepositoryProvider);
    state = const ClientFormState(step: ClientFormStep.saving);
    String id;
    try {
      id = await repo.create(input);
    } catch (e) {
      if (ref.mounted) state = ClientFormState(error: e);
      return ClientSaveFailed(e);
    }
    if (id.isEmpty && needId) id = await _findNew(repo, input.name);
    if (ref.mounted) state = const ClientFormState(step: ClientFormStep.saved);
    return ClientSaved(id);
  }

  /// Javobda id yo'q: ro'yxatdagi shu nomli qo'lda qo'shilgan mijozlardan eng yangisi (yaratilgan vaqti
  /// bo'yicha; bittasi bo'lsa — o'sha). Aniqlab bo'lmasa — '' (hujjatlar «Fayllarim» qutisida kutadi).
  static Future<String> _findNew(SellerClientsRepository repo, String name) async {
    try {
      final key = name.trim().toLowerCase();
      final same = (await repo.list()).where((c) => c.manual && c.name.trim().toLowerCase() == key).toList();
      if (same.length == 1) return same.single.id;
      final dated = same.where((c) => c.createdAt != null).toList()
        ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
      if (dated.isEmpty) return '';
      if (dated.length > 1 && dated[0].createdAt == dated[1].createdAt) return '';
      return dated.first.id;
    } catch (_) {
      return '';
    }
  }

  /// Maydon o'zgardi: eski xato endi tegishli emas.
  void edited() {
    if (state.busy || state.error == null) return;
    state = const ClientFormState();
  }
}
