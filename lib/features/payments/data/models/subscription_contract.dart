import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Shartnomadagi imkoniyat sharti: `feature_key`, rejim (`limited` /
/// `unlimited` / `unavailable`), limit va qayta to'lish davri.
class ContractEntitlement {
  const ContractEntitlement({required this.key, required this.mode, this.limit, this.resetPeriod = ''});

  final String key;
  final String mode;
  final int? limit;

  /// `day` | `week` | `month` | `billing_period` | `year` | `rolling_30_days` | ''.
  final String resetPeriod;

  static List<ContractEntitlement> listOf(Object? v) => [
    for (final e in mapList(v, (j) => j))
      if (str(e['feature_key']).isNotEmpty)
        ContractEntitlement(
          key: str(e['feature_key']),
          mode: str(e['mode']),
          limit: numOrNull(e['limit'])?.round(),
          resetPeriod: str(e['reset_period']),
        ),
  ];
}

/// Yangilanishga rozilik (`renewal_consent`): berilganmi va qachon.
class RenewalConsent {
  const RenewalConsent({this.accepted, this.at});

  /// null — backend aytmagan.
  final bool? accepted;
  final DateTime? at;
}

/// Keyingi (joriy) tarif versiyasi — shartlar o'zgarganda (`current_plan_version`).
class ContractNextVersion {
  const ContractNextVersion({this.version, this.entitlements = const [], this.prices = const {}});

  final int? version;
  final List<ContractEntitlement> entitlements;
  final Map<String, int> prices;
}

/// Obuna shartnomasi: `GET /subscriptions/{id}/contract` (web
/// `subscriptionContract.ts` → `getSubscriptionContract`). Shartlar joriy
/// davr uchun qayd etilgan — tarif keyin o'zgarsa ham, yangilanishgacha
/// o'zgarmaydi. Tarif o'zgargan bo'lsa (`renewal_terms_changed`) yangi
/// versiya shartlari va narxlari keladi, yangilanish uchun rozilik so'raladi.
/// Hisoblagichlar bu yerda o'zgartirilmaydi — backend hal qiladi.
class SubscriptionContract {
  const SubscriptionContract({
    required this.subscriptionId,
    this.status = '',
    this.title = '',
    this.names = const {},
    this.version,
    this.prices = const {},
    this.entitlements = const [],
    this.termsChanged = false,
    this.consent,
    this.next,
  });

  final String subscriptionId;
  final String status;
  final String title;

  /// Tarif nomi tillar bo'yicha (`snapshot.meta.name`).
  final Map<String, String> names;

  /// Qayd etilgan tarif versiyasi.
  final int? version;

  /// Davr → narx (so'm): `monthly`, `six_month`, `yearly`, `prepaid_yearly`.
  final Map<String, int> prices;
  final List<ContractEntitlement> entitlements;
  final bool termsChanged;
  final RenewalConsent? consent;
  final ContractNextVersion? next;

  /// Yangi shartlarga rozilik allaqachon berilgan.
  bool get consentGiven => consent?.accepted == true;

  static Map<String, int> _prices(Object? v) => {
    for (final e in dict(v).entries)
      if (numOrNull(e.value) != null) e.key: numOrNull(e.value)!.round(),
  };

  factory SubscriptionContract.fromJson(Object? raw, {String fallbackId = ''}) {
    final d = dict(raw);
    final snap = dict(d['snapshot']);
    final meta = dict(snap['meta']);
    final names = <String, String>{
      for (final e in dict(meta['name']).entries)
        if (e.value is String && (e.value as String).trim().isNotEmpty) e.key: (e.value as String).trim(),
    };
    final consentRaw = d['renewal_consent'];
    final consent = consentRaw is Map ? dict(consentRaw) : null;
    final accepted = consent?['accepted'];
    final nextRaw = d['current_plan_version'];
    final next = nextRaw is Map ? dict(nextRaw) : null;
    final nextPayload = next == null ? null : (next['payload'] is Map ? dict(next['payload']) : next);
    return SubscriptionContract(
      subscriptionId: str(d['subscription_id']).isNotEmpty ? str(d['subscription_id']) : fallbackId,
      status: str(d['status']),
      title: str(snap['title']),
      names: names,
      version: numOrNull(snap['version'] ?? snap['plan_version'] ?? d['plan_version'])?.round(),
      prices: _prices(snap['prices']),
      entitlements: ContractEntitlement.listOf(d['entitlements'] ?? snap['entitlements']),
      termsChanged: d['renewal_terms_changed'] == true,
      consent: consent == null
          ? null
          : RenewalConsent(
              accepted: accepted is bool ? accepted : null,
              at: dateOf(consent['accepted_at'] ?? consent['created_at']),
            ),
      next: next == null
          ? null
          : ContractNextVersion(
              version: numOrNull(next['version'])?.round(),
              entitlements: ContractEntitlement.listOf(nextPayload?['entitlements']),
              prices: _prices(nextPayload?['prices']),
            ),
    );
  }

  /// Narxi o'zgaradigan davrlar (eski → yangi), shartnomadagi tartibda.
  List<({String period, int before, int after})> get priceChanges {
    final n = next;
    if (n == null) return const [];
    return [
      for (final e in n.prices.entries)
        if (prices.containsKey(e.key) && prices[e.key] != e.value)
          (period: e.key, before: prices[e.key]!, after: e.value),
    ];
  }

  /// Sharti o'zgaradigan imkoniyatlar (eski → yangi; yo'q bo'lsa null).
  List<({String key, ContractEntitlement? before, ContractEntitlement? after})> get termChanges {
    final n = next;
    if (n == null) return const [];
    final keys = <String>{for (final e in entitlements) e.key, for (final e in n.entitlements) e.key};
    ContractEntitlement? find(List<ContractEntitlement> list, String key) {
      for (final e in list) {
        if (e.key == key) return e;
      }
      return null;
    }

    return [
      for (final k in keys)
        if (!_sameShown(find(entitlements, k), find(n.entitlements, k)))
          (key: k, before: find(entitlements, k), after: find(n.entitlements, k)),
    ];
  }

  /// Ekranda bir xil ko'rinadimi (yo'q va "mavjud emas" — bir xil).
  static bool _sameShown(ContractEntitlement? a, ContractEntitlement? b) {
    bool off(ContractEntitlement? e) => e == null || e.mode == 'unavailable';
    if (off(a) || off(b)) return off(a) && off(b);
    if (a!.mode == 'unlimited' || b!.mode == 'unlimited') return a.mode == b!.mode;
    return a.limit == b.limit && (a.limit == null || a.resetPeriod == b.resetPeriod);
  }
}
