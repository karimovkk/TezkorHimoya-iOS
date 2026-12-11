import 'package:tezkor_himoya_app/core/network/api_error.dart';

/// AI agent imkoniyatlari (backend `517cf9b`, MD `kdoc.md` 2026-12-07) server bayroqlari bilan yoqiladi; o'chiq
/// bayroq — 404 `*_disabled` (yoki `agent_core_required`). Pilot ro'yxatida yo'q foydalanuvchi (`905f316`, MD
/// `kd2.md`) — 404 `agent_not_in_pilot`. Rol mos kelmasa — 403 `agent_lawyer_required` /
/// `agent_outreach_sellers_only` / `lawyer_only`. Eski backendda yo'l yo'q — 404/405 kodsiz. Bularning hammasida
/// ilova imkoniyatni CHIZMAYDI (7-qoida: "hali yo'q" deb yozilmaydi).
bool agentUnavailable(Object e) {
  if (e is! ApiError) return false;
  final code = e.code ?? '';
  if (code == agentNotInPilot) return true;
  if (e.status == 404 || e.status == 405) {
    return code.isEmpty || code.endsWith('_disabled') || code == 'agent_core_required';
  }
  if (e.status == 403) {
    return const {'agent_lawyer_required', 'agent_outreach_sellers_only', 'lawyer_only'}.contains(code);
  }
  return false;
}

/// Pilot ro'yxatida yo'q (`/agent/*` — 404, `/ws/agent/*` — qabuldan oldin yopiladi).
const agentNotInPilot = 'agent_not_in_pilot';

/// Pilot darvozasi (kd2.md §1): hisob pilot ro'yxatida emasligi bir marta aniqlansa (`agent_not_in_pilot`), shu
/// hisob uchun boshqa `/agent` so'rovi tarmoqqa chiqmaydi — darhol o'sha javob. Ro'yxat faqat backend qayta ishga
/// tushganda o'zgaradi (`get_settings` keshi), deyarli hamma advokat esa hozir pilotdan tashqarida: aks holda har
/// sahifada bekorga so'rov ketardi. Hisob almashsa, TH AI tabini tortib yangilaganda va ilova qayta ochilganda —
/// yana ochiq.
class AgentPilotGate {
  bool _closed = false;

  bool get closed => _closed;

  void close() => _closed = true;

  /// Yopiq darvoza javobi — tarmoqsiz, backendnikidek.
  static ApiError notInPilot() => ApiError(404, code: agentNotInPilot);
}

/// Server o'chirgan yoki tiqilgan (`agent_kill_switch` 503, kunlik token chegarasi 429): imkoniyat bor, hozir emas.
bool agentBusy(Object e) =>
    e is ApiError &&
    (e.code == 'agent_kill_switch' ||
        e.code == 'kill_switch' ||
        e.code == 'agent_daily_token_limit' ||
        e.status == 503);
