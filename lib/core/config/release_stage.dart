/// Play Market relizi bosqichma-bosqich (2026-12-10, egasi: 1.2 → 1.5 → 1.8 → 2.0).
///
/// Build: `flutter build appbundle --dart-define=RELEASE_STAGE=1.2 …`. Bosqich
/// berilmasa (ishlab chiqish, testlar, iPhone build'lari) — hamma bo'lim ochiq.
///
/// Keyingi bosqichga qoldirilgan advokat bo'limlari [appRedirect] da yopiladi,
/// shuning uchun ularning kirish joylari (bosh sahifa to'ri, yon menyu, profil,
/// bildirishnoma, TH AI havolasi) o'zi chizilmaydi.
abstract final class ReleaseStage {
  /// Joriy bosqich (`1.2`, `1.5`, `1.8`, `2.0`); bo'sh — cheklovsiz.
  static String current = const String.fromEnvironment('RELEASE_STAGE');

  /// Bo'lim yo'li → u ochiladigan birinchi bosqich.
  static const opensAt = <String, String>{
    // 1.5 — advokatning kun tartibi.
    '/s/calendar': '1.5',
    '/s/tasks': '1.5',
    '/s/meetings': '1.5',
    '/s/calls': '1.5',
    // 1.8 — qo'shimcha vositalar.
    '/s/templates': '1.8',
    '/s/organization': '1.8',
    '/s/proposals': '1.8',
  };

  static double _num(String v) => double.tryParse(v) ?? 0;

  /// [path] shu bosqichda hali yopiqmi.
  static bool hides(String path, {String? stage}) {
    final s = stage ?? current;
    if (s.isEmpty) return false;
    for (final e in opensAt.entries) {
      if ((path == e.key || path.startsWith('${e.key}/')) && _num(s) < _num(e.value)) return true;
    }
    return false;
  }
}
