import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/sos_plan_access.dart';
import '../data/sos_repository.dart';

/// Shoshilinch yordam faqat "Shaxsiy advokat" tarifi bilan (2026-11-18,
/// foydalanuvchi qarori): ekran ochilganda tekshiriladi. Tarif yo'q bo'lsa —
/// forma o'rnida tarif taklifi ("Tarifni tanlash"), `POST /sos` yuborilmaydi.
/// Tarmoq/server xatosi — "Qayta urinish" ([SosPlanController.recheck]).
final sosPlanProvider = AsyncNotifierProvider.autoDispose<SosPlanController, SosPlanAccess>(SosPlanController.new);

class SosPlanController extends AsyncNotifier<SosPlanAccess> {
  @override
  Future<SosPlanAccess> build() => ref.read(sosRepositoryProvider).planAccess();

  /// Qayta tekshirish ("Qayta urinish", tariflar sahifasidan qaytilganda).
  void recheck() => ref.invalidateSelf();

  /// Server (`POST /sos` 402/403) tarif yo'qligini aytdi — ilovaning o'z
  /// tekshiruvidan qat'i nazar, tarif taklifi ko'rsatiladi.
  void denied() => state = const AsyncData(SosPlanAccess(hasPlan: false));
}
