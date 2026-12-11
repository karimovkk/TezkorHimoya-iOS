/// Tezkor advokat xizmat turlari (`service_kind`) va guruh kalitlari.
///
/// Web: `components/portal/UrgentAdvocatePanel.tsx` (GROUP, TRAFFIC,
/// VIDEO_GROUP, CARD_ORDER) va `lib/services/backend.ts` (normUrgentService).
abstract final class UrgentKinds {
  static const video = 'video_consultation';
  static const express = 'express_video_consultation';
  static const traffic = 'traffic_accident_consultation';
  static const chat = 'chat_consultation';
  static const secondSingle = 'second_opinion_single';
  static const secondGroup = 'second_opinion_group';

  /// YTH'ning ovozli va chat turlari (backend `urgent_ytx.py`). 2026-12-05 dan sahifada alohida karta emas
  /// (egasi: "bu cardlarni olib tashlash kerak") — YTH sahifasida qo'ng'iroq turi tugmalarda tanlanadi.
  static const trafficAudio = 'traffic_accident_audio_consultation';
  static const trafficChat = 'traffic_accident_chat_consultation';

  /// Backendda hali yo'q xizmatlar (2026-12-05, egasi): berilgan qarzni undirish va kiberhujumdan (kartadan pul
  /// yechib olingan) jabrlanganlarga yordam. Kalitlar backendga taklif qilingan
  /// (`docs/TEZKOR_HIMOYA_MOBILE_BACKEND_QARZ_KIBER_2026_12_05.md`); katalogda paydo bo'lguncha karta bosilmaydi.
  static const debt = 'debt_recovery_consultation';
  static const cyber = 'cyber_fraud_consultation';

  /// Eski tur (faqat eski yozuvlarda uchraydi).
  static const legacy = 'urgent_consultation';

  /// Backend guruhi: yakka va guruh ikkinchi fikr.
  static const secondOpinionGroupKey = 'second_opinion';

  /// Web o'zi yasaydigan guruh: oddiy va shoshilinch videokonsultatsiya.
  static const videoGroupKey = 'video_consultation_kind';
  static const videoGroupItems = [video, express];

  /// Kartalar tartibi: video, chat, YTH, keyin qolganlari katalog tartibida.
  static const cardOrder = [video, chat, traffic];
}

/// So'rov kanali.
abstract final class UrgentChannels {
  static const video = 'video';
  static const chat = 'chat';
  static const audio = 'audio';
}
