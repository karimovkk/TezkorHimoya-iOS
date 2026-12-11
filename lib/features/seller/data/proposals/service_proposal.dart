import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Xizmat taklifi turi (2026-12-03 MD §3.1): yangi xizmat yoki mavjud xizmatni yaxshilash.
enum ProposalKind {
  newService('new_service'),
  improvement('improvement');

  const ProposalKind(this.wire);

  final String wire;

  static ProposalKind parse(Object? v) => str(v).trim() == 'improvement' ? improvement : newService;
}

/// Taklif holati (MD §3.1 jadvali).
enum ProposalStatus {
  draft('draft'),
  submitted('submitted'),
  changesRequested('changes_requested'),
  rejected('rejected'),
  approved('approved'),
  withdrawn('withdrawn');

  const ProposalStatus(this.wire);

  final String wire;

  static ProposalStatus parse(Object? v) {
    final s = str(v).trim().toLowerCase();
    return values.where((e) => e.wire == s).firstOrNull ?? draft;
  }

  /// Ochiq (limitga — 10 ta — kiradi): qoralama, ko'rib chiqilmoqda, qaytarilgan.
  bool get open => this == draft || this == submitted || this == changesRequested;

  /// Muallif o'zgartira oladi va yubora oladi.
  bool get editable => this == draft || this == changesRequested;
}

/// Muddat birligi (`duration_unit`). [minutes] — `delivery_minutes` hisobi uchun.
enum DurationUnit {
  minute('minute', 1),
  hour('hour', 60),
  day('day', 1440);

  const DurationUnit(this.wire, this.minutes);

  final String wire;
  final int minutes;

  static DurationUnit parse(Object? v) => values.where((e) => e.wire == str(v).trim()).firstOrNull ?? day;
}

/// Kim bajaradi (`executor_types`, backend K02 qiymatlari): faqat advokat, faqat yurist yoki ikkalasi
/// (`yurist_advokat`).
enum ExecutorChoice {
  advokat('advokat'),
  yurist('yurist'),
  either('yurist_advokat');

  const ExecutorChoice(this.wire);

  final String wire;

  static ExecutorChoice? parse(List<String> types) {
    if (types.contains('yurist_advokat') || (types.contains('advokat') && types.contains('yurist'))) return either;
    if (types.contains('advokat')) return advokat;
    if (types.contains('yurist')) return yurist;
    return null;
  }
}

/// Nazorat bandini tasdiqlash usullari: belgilash doim bor, qo'shimcha — izoh, rasm, fayl.
abstract final class CheckMethods {
  static const checkbox = 'checkbox';
  static const comment = 'comment';
  static const image = 'image';
  static const file = 'file';
  static const extras = [comment, image, file];
}

/// Nazorat ro'yxati bandi: ijrochi ko'radigan nom, mijoz ko'radigan nom, majburiyligi, tasdiqlash usullari va
/// qaysi to'lov bosqichiga tegishli ([sectionKey]).
class ChecklistDraft {
  const ChecklistDraft({
    required this.key,
    required this.executorTitle,
    required this.clientTitle,
    this.required = true,
    this.methods = const {CheckMethods.checkbox},
    this.sectionKey = '',
  });

  final String key;
  final String executorTitle;
  final String clientTitle;
  final bool required;
  final Set<String> methods;
  final String sectionKey;

  ChecklistDraft copyWith({
    String? executorTitle,
    String? clientTitle,
    bool? required,
    Set<String>? methods,
    String? sectionKey,
  }) => ChecklistDraft(
    key: key,
    executorTitle: executorTitle ?? this.executorTitle,
    clientTitle: clientTitle ?? this.clientTitle,
    required: required ?? this.required,
    methods: methods ?? this.methods,
    sectionKey: sectionKey ?? this.sectionKey,
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'executor_title': executorTitle.trim(),
    'client_title': clientTitle.trim(),
    'required': required,
    // Belgilash doim birinchi (backend talabi — `checkbox_required`).
    'verification_methods': [CheckMethods.checkbox, ...CheckMethods.extras.where(methods.contains)],
    'section_key': sectionKey,
  };

  factory ChecklistDraft.fromJson(Map<String, dynamic> j) => ChecklistDraft(
    key: str(j['key']).trim(),
    executorTitle: str(pick(j, const ['executor_title', 'title'])).trim(),
    clientTitle: str(j['client_title']).trim(),
    required: boolOf(j['required'], true),
    methods: {CheckMethods.checkbox, ...strList(j['verification_methods'])},
    sectionKey: str(j['section_key']).trim(),
  );
}

/// To'lov bosqichi: nom, foiz va qachon to'lanadi — bosqich bajarilganda yoki xizmat yakunlangach 15 daqiqadan
/// keyin ([delayed] — `after_completion_window`).
class PayoutSectionDraft {
  const PayoutSectionDraft({required this.key, required this.title, required this.percent, this.delayed = false});

  final String key;
  final String title;
  final int percent;
  final bool delayed;

  static const onComplete = 'on_section_complete';
  static const afterWindow = 'after_completion_window';

  PayoutSectionDraft copyWith({String? title, int? percent, bool? delayed}) => PayoutSectionDraft(
    key: key,
    title: title ?? this.title,
    percent: percent ?? this.percent,
    delayed: delayed ?? this.delayed,
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title.trim(),
    'percent': percent,
    'release': delayed ? afterWindow : onComplete,
  };

  factory PayoutSectionDraft.fromJson(Map<String, dynamic> j) => PayoutSectionDraft(
    key: str(j['key']).trim(),
    title: str(j['title']).trim(),
    percent: intOf(j['percent']),
    delayed: str(j['release']).trim() == afterWindow,
  );
}

/// To'lov rejasidagi muammo (backend ham 422 bilan tekshiradi — ilova oldindan ko'rsatadi).
enum PayoutIssue {
  /// Bosqichlar yig'indisi 60 % emas.
  total,

  /// Yakundan keyin to'lanadigan bosqich yo'q.
  noDelayed,

  /// Yakundan keyingi bosqichlar komissiyani (18 %) qoplamaydi.
  commission,

  /// Bosqich nomi bo'sh yoki foizi 0.
  emptySection,
}

/// To'lov rejasi: qabul qilinganda 40 % (o'zgarmaydi) va bosqichlar — jami 60 %.
class PayoutPlan {
  const PayoutPlan({required this.sections});

  final List<PayoutSectionDraft> sections;

  static const acceptance = 40;
  static const sectionsTotal = 60;

  /// Platforma komissiyasi (MD: "18% today") — yakundan keyingi bosqichlar shuni qoplashi kerak.
  static const commission = 18;

  int get used => sections.fold(0, (a, s) => a + s.percent);
  int get remaining => sectionsTotal - used;
  int get delayedPercent => sections.where((s) => s.delayed).fold(0, (a, s) => a + s.percent);

  List<PayoutIssue> get issues => [
    if (sections.any((s) => s.title.trim().isEmpty || s.percent <= 0)) PayoutIssue.emptySection,
    if (used != sectionsTotal) PayoutIssue.total,
    if (!sections.any((s) => s.delayed)) PayoutIssue.noDelayed,
    if (sections.any((s) => s.delayed) && delayedPercent < commission) PayoutIssue.commission,
  ];

  Map<String, dynamic> toJson() => {
    'acceptance_percent': acceptance,
    'sections': [for (final s in sections) s.toJson()],
  };

  factory PayoutPlan.fromJson(Object? v) =>
      PayoutPlan(sections: mapList(dict(v)['sections'], PayoutSectionDraft.fromJson));

  /// Yangi taklif uchun boshlang'ich reja (MD namunasi): 1-bosqich 30 % va yakuniy natija 30 % — yakundan keyin.
  static PayoutPlan starter({required String first, required String last}) => PayoutPlan(
    sections: [
      PayoutSectionDraft(key: 'part1', title: first, percent: 30),
      PayoutSectionDraft(key: 'final', title: last, percent: 30, delayed: true),
    ],
  );
}

/// Yangi xizmat tavsifi (`definition`).
class ServiceDefinition {
  const ServiceDefinition({
    this.categoryId = '',
    this.categoryTitle = '',
    this.title = '',
    this.description = '',
    this.basePrice = 0,
    this.durationValue = 1,
    this.durationUnit = DurationUnit.day,
    this.executorTypes = const [],
    this.requiredDocuments = const [],
    this.discoveryTerms = const [],
    this.checklist = const [],
    this.payout = const PayoutPlan(sections: []),
  });

  final String categoryId;

  /// Javobda kelsa (`category_title` / `category.title`) — faqat ko'rsatish uchun.
  final String categoryTitle;
  final String title;
  final String description;
  final int basePrice;
  final int durationValue;
  final DurationUnit durationUnit;
  final List<String> executorTypes;
  final List<String> requiredDocuments;
  final List<String> discoveryTerms;
  final List<ChecklistDraft> checklist;
  final PayoutPlan payout;

  int get deliveryMinutes => durationValue * durationUnit.minutes;

  Map<String, dynamic> toJson() => {
    'category_id': categoryId,
    'title': title.trim(),
    'description': description.trim(),
    'base_price': basePrice,
    'currency': 'UZS',
    'delivery_minutes': deliveryMinutes,
    'duration_value': durationValue,
    'duration_unit': durationUnit.wire,
    'executor_types': executorTypes,
    'seller_requirements': const <String, dynamic>{},
    'required_documents': requiredDocuments,
    'discovery_terms': discoveryTerms,
    'checklist': [for (final c in checklist) c.toJson()],
    'payout_plan': payout.toJson(),
  };

  factory ServiceDefinition.fromJson(Map<String, dynamic> j) {
    final category = dict(j['category']);
    return ServiceDefinition(
      categoryId: str(pick(j, const ['category_id']) ?? category['id']).trim(),
      categoryTitle: str(pick(j, const ['category_title', 'category_name']) ?? category['title']).trim(),
      title: str(j['title']).trim(),
      description: str(j['description']).trim(),
      basePrice: intOf(j['base_price']),
      durationValue: intOf(j['duration_value'], 1),
      durationUnit: DurationUnit.parse(j['duration_unit']),
      executorTypes: strList(j['executor_types']),
      requiredDocuments: strList(j['required_documents']),
      discoveryTerms: strList(j['discovery_terms']),
      checklist: mapList(j['checklist'], ChecklistDraft.fromJson),
      payout: PayoutPlan.fromJson(j['payout_plan']),
    );
  }
}

/// Yaxshilash taklifidagi o'zgarishlar (`changes`): faqat o'zgargan maydonlar saqlanadi — null — o'zgarmagan.
class ImprovementChanges {
  const ImprovementChanges({this.description, this.requiredDocuments, this.checklist});

  final String? description;
  final List<String>? requiredDocuments;
  final List<ChecklistDraft>? checklist;

  bool get isEmpty => description == null && requiredDocuments == null && checklist == null;

  Map<String, dynamic> toJson() => {
    if (description != null) 'description': description!.trim(),
    if (requiredDocuments != null) 'required_documents': requiredDocuments,
    if (checklist != null) 'checklist': [for (final c in checklist!) c.toJson()],
  };

  factory ImprovementChanges.fromJson(Object? v) {
    final j = dict(v);
    return ImprovementChanges(
      description: j.containsKey('description') ? str(j['description']).trim() : null,
      requiredDocuments: j.containsKey('required_documents') ? strList(j['required_documents']) : null,
      checklist: j.containsKey('checklist') ? mapList(j['checklist'], ChecklistDraft.fromJson) : null,
    );
  }
}

/// Taklif tarixidagi hodisa (`history` / `events`): yaratildi, yuborildi, qaytarildi …
class ProposalEvent {
  const ProposalEvent({required this.action, this.status, this.note = '', this.at});

  final String action;
  final ProposalStatus? status;
  final String note;
  final DateTime? at;

  factory ProposalEvent.fromJson(Map<String, dynamic> j) {
    final status = strOrNull(pick(j, const ['to_status', 'status']));
    return ProposalEvent(
      action: str(pick(j, const ['action', 'event', 'type'])).trim(),
      status: status == null ? null : ProposalStatus.parse(status),
      note: str(pick(j, const ['note', 'comment', 'review_note'])).trim(),
      at: dateOf(pick(j, const ['created_at', 'at'])),
    );
  }
}

/// Xizmat taklifi (`GET /marketplace/me/service-proposals/{id}`).
class ServiceProposal {
  const ServiceProposal({
    required this.id,
    required this.kind,
    required this.status,
    this.number = '',
    this.lockVersion = 0,
    this.serviceId = '',
    this.serviceTitle = '',
    this.definition,
    this.changes = const ImprovementChanges(),
    this.aiNote = '',
    this.rationale = '',
    this.reviewNote = '',
    this.baseOutdated = false,
    this.createdAt,
    this.updatedAt,
    this.history = const [],
  });

  final String id;
  final ProposalKind kind;
  final ProposalStatus status;

  /// Ko'rinadigan raqam (bo'lsa — `number` / `code`).
  final String number;
  final int lockVersion;
  final String serviceId;
  final String serviceTitle;
  final ServiceDefinition? definition;
  final ImprovementChanges changes;
  final String aiNote;
  final String rationale;
  final String reviewNote;

  /// Xizmat o'zgargan — yaxshilashni yangi versiyaga ko'chirish kerak ("Yangilash").
  final bool baseOutdated;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ProposalEvent> history;

  /// Sarlavha: yangi xizmat nomi yoki yaxshilanayotgan xizmat nomi.
  String get title => kind == ProposalKind.newService ? (definition?.title ?? '') : serviceTitle;

  factory ServiceProposal.fromJson(Map<String, dynamic> j) {
    final service = dict(j['service']);
    final def = j['definition'];
    return ServiceProposal(
      id: str(j['id']).trim(),
      kind: ProposalKind.parse(j['kind']),
      status: ProposalStatus.parse(j['status']),
      number: str(pick(j, const ['number', 'code', 'public_id'])).trim(),
      lockVersion: intOf(j['lock_version']),
      serviceId: str(pick(j, const ['service_id']) ?? service['id']).trim(),
      serviceTitle: str(pick(j, const ['service_title', 'service_name']) ?? service['title']).trim(),
      definition: def is Map ? ServiceDefinition.fromJson(dict(def)) : null,
      changes: ImprovementChanges.fromJson(j['changes']),
      aiNote: str(j['ai_assistance_note']).trim(),
      rationale: str(j['improvement_rationale']).trim(),
      reviewNote: str(j['review_note']).trim(),
      baseOutdated: boolOf(j['base_outdated']),
      createdAt: dateOf(j['created_at']),
      updatedAt: dateOf(pick(j, const ['updated_at', 'submitted_at', 'created_at'])),
      history: mapList(pick(j, const ['history', 'events']), ProposalEvent.fromJson),
    );
  }
}

/// Takliflar ro'yxati va ochiq takliflar chegarasi (`open_count` / `open_limit`, odatda 10).
class ProposalPage {
  const ProposalPage({required this.items, this.openCount = 0, this.openLimit = 10});

  final List<ServiceProposal> items;
  final int openCount;
  final int openLimit;

  bool get atLimit => openLimit > 0 && openCount >= openLimit;

  factory ProposalPage.fromBody(Object? body) {
    final j = dict(body);
    final items = mapList(listFrom(body, const ['items', 'data', 'proposals']), ServiceProposal.fromJson);
    return ProposalPage(
      items: items,
      openCount: intOf(j['open_count'], items.where((p) => p.status.open).length),
      openLimit: intOf(j['open_limit'], 10),
    );
  }
}

/// Taklif qila olamanmi (`GET …/eligibility`): tasdiqlangan 3+ yil yuridik tajriba yoki 1+ yil advokatlik.
class ProposalEligibility {
  const ProposalEligibility({
    required this.eligible,
    this.legalYears = 0,
    this.advokatYears = 0,
    this.minLegalYears = 3,
    this.minAdvokatYears = 1,
    this.reasons = const [],
  });

  final bool eligible;
  final double legalYears;
  final double advokatYears;
  final num minLegalYears;
  final num minAdvokatYears;

  /// `external_seller_required` | `account_not_active` | `profile_not_verified` | `verified_experience_insufficient`.
  final List<String> reasons;

  factory ProposalEligibility.fromJson(Object? body) {
    final j = dict(body);
    final req = dict(j['required']);
    return ProposalEligibility(
      eligible: boolOf(j['eligible']),
      legalYears: numOf(j['verified_legal_years']).toDouble(),
      advokatYears: numOf(j['verified_advokat_years']).toDouble(),
      minLegalYears: numOf(req['minimum_verified_legal_years'], 3),
      minAdvokatYears: numOf(req['minimum_advokat_years'], 1),
      reasons: strList(j['reasons']),
    );
  }
}
