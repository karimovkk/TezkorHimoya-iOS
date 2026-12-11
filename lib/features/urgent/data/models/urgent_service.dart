import 'dart:math' as math;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_kinds.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_service_variant.dart';

/// Katalogdagi bitta xizmat (`GET /urgent-advokat/catalog` → `services[]`).
///
/// Web: `normUrgentService`, `urgentPrice`, `urgentMinutes`, `urgentChannels`
/// (`lib/services/backend.ts`).
class UrgentService {
  const UrgentService({
    required this.key,
    required this.title,
    required this.delivery,
    required this.price,
    required this.meetingMinutes,
    required this.supportsChat,
    required this.supportsFiles,
    required this.supportsVoice,
    required this.variants,
    required this.requiresPriorPurchase,
    required this.lawyerCountMin,
    required this.lawyerCountMax,
    required this.variant,
    required this.immediateCall,
    this.kindVariants = const [],
    this.directionMain = '',
  });

  /// `service_kind` qiymati (`video_consultation`, ...).
  final String key;

  /// Backend nomi (faqat o'zbekcha). Ekranda tarjima qilingan nom afzal.
  final String title;

  /// `callcenter_pool` | `on_duty_lawyer_pool` | `callcenter_operator_schedules_group`.
  final String delivery;

  /// Variantsiz xizmat narxi, so'm.
  final int price;
  final int meetingMinutes;
  final bool supportsChat;
  final bool supportsFiles;
  final bool supportsVoice;
  final List<UrgentServiceVariant> variants;

  /// Avval Tezkor Himoya orqali advokat/yurist xizmatidan foydalangan bo'lish kerak.
  final bool requiresPriorPurchase;
  final int lawyerCountMin;
  final int lawyerCountMax;

  /// `ordinary` | `express` | `traffic_accident`.
  final String variant;

  /// Navbatchi advokatga darhol audio qo'ng'iroq ochiladi (express, YTH).
  final bool immediateCall;

  /// YTH turlari (`ytx_variants`, backend `cf1105a`…`23e0d28`): audio, video va chat — har biri o'z `service_kind`
  /// i va narxi bilan. Sahifa bitta (YTH), tugma tanlagan kanal o'z turini yuboradi ([kindFor]).
  final List<UrgentServiceVariant> kindVariants;

  /// Yo'nalish shu bo'limdan boshlanadi (`direction_main`, YTH — `ytx`): forma faqat uning ichidagi tanlovni so'raydi.
  final String directionMain;

  bool get isGroup => key == UrgentKinds.secondGroup;

  bool get isTraffic =>
      variant == 'traffic_accident' ||
      key == UrgentKinds.traffic ||
      key == UrgentKinds.trafficAudio ||
      key == UrgentKinds.trafficChat;

  /// Yo'nalishning qat'iy boshi: [directionMain], YTH da — `ytx` (eski katalogda ham); oddiy xizmatda bo'sh.
  String get fixedDirection => directionMain.isNotEmpty ? directionMain : (isTraffic ? 'ytx' : '');

  /// Kanalning o'z turi ([kindVariants]); bo'lmasa — shu xizmat.
  String kindFor(String channel) {
    for (final v in kindVariants) {
      if (v.channel == channel && v.key.isNotEmpty) return v.key;
    }
    return key;
  }

  UrgentServiceVariant? _kindVariant(String channel) {
    for (final v in kindVariants) {
      if (v.channel == channel) return v;
    }
    return null;
  }

  /// Guruhdagi advokatlar soni chegarasi — backend katalogidan (`lawyer_count_min/max`; web: `min || 2`, `max || 7`).
  /// 2026-11-27, egasi: ilova o'zi cheklamaydi — backend va web qanday bersa shunday.
  int get minLawyers => lawyerCountMin > 0 ? lawyerCountMin : 2;
  int get maxLawyers => math.max(minLawyers, lawyerCountMax > 0 ? lawyerCountMax : 7);

  /// Forma ochilganda advokatlar soni: `max(min, 3)`.
  int get defaultLawyers => math.min(maxLawyers, math.max(minLawyers, 3));

  int clampLawyers(int n) => n.clamp(minLawyers, maxLawyers);

  /// Buyurtma qilish mumkin bo'lgan kanallar: variantlar, bo'lmasa
  /// `meeting_minutes > 0` → video, aks holda chat.
  List<String> get channels {
    if (variants.isNotEmpty) {
      return variants.map((v) => v.channel).where((c) => c.isNotEmpty).toList();
    }
    return [meetingMinutes > 0 ? UrgentChannels.video : UrgentChannels.chat];
  }

  /// Darhol xizmatda (shoshilinch, YTH) qo'ng'iroqdan tashqari chat ham bormi — faqat katalog kanallari `chat` ni
  /// bersa (2026-12-04, egasi: "YTH chat orqali ham bo'lishi kerak"; backend hozir bu xizmatlarga doim qo'ng'iroq
  /// ochadi — chat varianti backenddan so'ralgan, kelmaguncha chizilmaydi).
  /// 2026-12-06: backend YTH ga chat turini berdi (`traffic_accident_chat_consultation`, `immediate_chat`).
  bool get offersChat =>
      immediateCall && (channels.contains(UrgentChannels.chat) || _kindVariant(UrgentChannels.chat) != null);

  /// Tanlangan kanal: xohlangani bo'lsa o'sha, bo'lmasa birinchisi.
  String channelFor(String preferred) {
    final list = channels;
    if (list.contains(preferred)) return preferred;
    return list.isNotEmpty ? list.first : UrgentChannels.video;
  }

  UrgentServiceVariant? variantFor(String channel) {
    for (final v in variants) {
      if (v.channel == channel) return v;
    }
    return null;
  }

  /// Narx (faqat ko'rsatish uchun): kanal varianti (bo'lmasa birinchisi);
  /// `price_per_lawyer` bo'lsa × advokatlar soni.
  int priceFor(String channel, {int lawyerCount = 1}) {
    final own = _kindVariant(channel);
    if (own != null && own.price > 0) return own.price;
    final v = variantFor(channel) ?? (variants.isNotEmpty ? variants.first : null);
    if (v == null) return price;
    return v.pricePerLawyer > 0 ? v.pricePerLawyer * math.max(1, lawyerCount) : v.price;
  }

  /// Uchrashuv daqiqalari: kanal varianti, bo'lmasa xizmatning o'zi.
  int minutesFor(String channel) =>
      _kindVariant(channel)?.meetingMinutes ?? variantFor(channel)?.meetingMinutes ?? meetingMinutes;

  factory UrgentService.fromJson(Map<String, dynamic> j) => UrgentService(
    key: str(j['key']).trim(),
    title: str(j['title']).trim(),
    delivery: str(j['delivery']).trim(),
    price: intOf(j['price']),
    meetingMinutes: intOf(j['meeting_minutes']),
    // Bayroq bo'lmasa — modul darajasidagi qiymat (true).
    supportsChat: boolOf(j['supports_chat'], true),
    supportsFiles: boolOf(j['supports_files'], true),
    supportsVoice: boolOf(j['supports_voice'], true),
    variants: mapList(j['variants'], UrgentServiceVariant.fromJson),
    // Web `requires_prior_lexgo_purchase` ni o'qiydi; production katalogi
    // (docs/backend_samples) `requires_prior_platform_purchase` yuboradi.
    requiresPriorPurchase: boolOf(pick(j, const ['requires_prior_lexgo_purchase', 'requires_prior_platform_purchase'])),
    lawyerCountMin: intOf(j['lawyer_count_min'], 2),
    lawyerCountMax: intOf(j['lawyer_count_max'], 7),
    variant: str(j['variant']).trim(),
    immediateCall: boolOf(j['immediate_call']),
    kindVariants: mapList(
      j['ytx_variants'],
      UrgentServiceVariant.fromJson,
    ).where((v) => v.key.isNotEmpty && v.channel.isNotEmpty).toList(),
    directionMain: str(j['direction_main']).trim(),
  );
}
