import 'package:tezkor_himoya_app/core/calls/call_session.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_request.dart';
import 'package:tezkor_himoya_app/features/urgent/data/urgent_livekit_url.dart';

/// `POST /urgent-advokat/requests` javobi.
///
/// Web: `createUrgentRequest` (`lib/services/backend.ts`), report urgent-2/3.
/// - Yozuv top-level'da; `urgent_request` faqat top-level `id` bo'lmasa olinadi.
/// - `immediate_call` (top-level yoki payload) + `call_session` (LiveKit) —
///   mijoz darhol qo'ng'iroqqa kiradi (u chaqiruvchi).
/// - `immediate_call` bor, `call_session` yo'q — navbatchi advokat bo'sh emas,
///   so'rov navbatga qo'yildi (`message`).
class UrgentCreated {
  const UrgentCreated({
    required this.request,
    required this.immediateCall,
    required this.callType,
    required this.assignmentMode,
    required this.callSession,
    required this.message,
    this.immediateChat = false,
    this.chatRoom = '',
  });

  /// YTH chat turi (`traffic_accident_chat_consultation`, MD 2026-12-06): navbatchi advokat bilan chat darhol
  /// ochilgan (qo'ng'iroqsiz) — xona `secure_chat_room_id` da.
  final bool immediateChat;

  /// Chat darhol ochiladimi (xona ma'lum).
  bool get opensChat => immediateChat && chatRoomId.isNotEmpty;

  /// Javob ildizidagi xona (so'rov yozuvida bo'lmasa).
  final String chatRoom;

  /// Ochiladigan chat xonasi: so'rov yozuvidagi, bo'lmasa javob ildizidagi.
  String get chatRoomId => request.secureChatRoomId.isNotEmpty ? request.secureChatRoomId : chatRoom;

  final UrgentRequest request;
  final bool immediateCall;

  /// `audio` (express xizmati nomida video bo'lsa ham).
  final String callType;

  /// `direct_on_duty_call` | `callcenter_pool`.
  final String assignmentMode;

  /// `call_session` (CallSessionOut) — qo'ng'iroq ochilgan bo'lsa.
  final Map<String, dynamic>? callSession;

  /// Backend tayyor o'zbekcha matni (navbat holati uchun).
  final String message;

  bool get opensCall => immediateCall && callSession != null;
  bool get queued => immediateCall && callSession == null;

  /// Qo'ng'iroq ekrani uchun sessiya (mijoz — chaqiruvchi).
  ///
  /// Web `normCall` LiveKit ma'lumotini faqat `livekit_url`, `livekit_token`,
  /// `livekit_room` dan o'qiydi (CallSessionOut'dagi `join_url` — backend
  /// havolasi, LiveKit emas), shuning uchun ular qisqa nomlardan oldin olinadi.
  /// Token bo'lmasa sessiya `canJoin == false` — join-token bilan to'ldiriladi.
  CallSession? callWith({required String title}) {
    final raw = callSession;
    if (raw == null) return null;
    return CallSession.fromJson(
      {
        ...raw,
        'url': urgentLivekitUrl(pick(raw, const ['livekit_url', 'url'])),
        'token': pick(raw, const ['livekit_token', 'token']),
        'room': pick(raw, const ['livekit_room', 'room']),
      },
      title: title,
      isCaller: true,
    );
  }

  factory UrgentCreated.fromJson(Object? body) {
    final d = dict(body);
    final nested = d['urgent_request'];
    final root = nested is Map && strOrNull(d['id']) == null ? dict(nested) : d;
    final request = UrgentRequest.fromJson(root);
    final rawCall = d['call_session'];
    final call = rawCall is Map && rawCall.isNotEmpty ? dict(rawCall) : null;
    return UrgentCreated(
      request: request,
      immediateCall: boolOf(d['immediate_call']) || request.immediateCall,
      callType: strOrNull(d['call_type']) ?? (call != null ? str(call['call_type']).trim() : ''),
      assignmentMode: strOrNull(d['assignment_mode']) ?? request.assignmentMode,
      callSession: call,
      message: str(d['message']).trim(),
      immediateChat: boolOf(d['immediate_chat']) || (nested is Map && boolOf(dict(nested)['immediate_chat'])),
      chatRoom: str(d['secure_chat_room_id']).trim(),
    );
  }
}
