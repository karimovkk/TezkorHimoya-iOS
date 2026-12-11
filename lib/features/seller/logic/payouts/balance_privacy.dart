import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/providers.dart';

/// Balans kartasida summa yashirilganmi (2026-12-02; kartadagi ko'z belgisi, bank ilovalaridagidek). Tanlov
/// telefonda saqlanadi ([Prefs.balanceHidden]) — bosh sahifa va "Hisob-kitob" kartasi bir xil ko'rinadi.
final balanceHiddenProvider = NotifierProvider<BalanceHidden, bool>(BalanceHidden.new);

class BalanceHidden extends Notifier<bool> {
  @override
  bool build() {
    try {
      return ref.read(prefsProvider).balanceHidden;
    } catch (_) {
      // Telefon xotirasi ulanmagan (vidjet testlari) — summa ko'rinadi.
      return false;
    }
  }

  Future<void> toggle() async {
    state = !state;
    try {
      await ref.read(prefsProvider).setBalanceHidden(state);
    } catch (_) {
      // Saqlab bo'lmadi — tanlov shu ochilish davomida qoladi.
    }
  }
}
