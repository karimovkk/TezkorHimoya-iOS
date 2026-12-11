import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/utils/phone_format.dart';

/// Advokatlik tuzilmasi rekvizitlari (2026-11-28, 11-band; egasi: "rekvizitlar to'liq va majburiy, faqat advokat").
///
/// Backendda hali maydon yo'q (`GET/PUT /lawyers/me` faqat `advocate_structure` va `organization_name` ni biladi) —
/// yakuniy MD'da `organization_requisites` obyekti so'ralgan. Ilova uni javobda ko'rgandagina ([supportedIn]: kalit
/// bor, null bo'lsa ham) ko'rsatadi, majburiy qiladi va yuboradi; kalit yo'q eski backendga hech narsa yuborilmaydi
/// (noma'lum maydon butun profilni saqlashni buzmasin).
class StructureRequisites {
  const StructureRequisites({
    this.inn = '',
    this.address = '',
    this.director = '',
    this.phone = '',
    this.bankName = '',
    this.account = '',
    this.mfo = '',
  });

  factory StructureRequisites.fromJson(Object? raw) {
    final j = dict(raw);
    return StructureRequisites(
      inn: _digits(str(pick(j, const ['inn', 'stir']))),
      address: str(pick(j, const ['legal_address', 'address'])).trim(),
      director: str(pick(j, const ['director_name', 'director'])).trim(),
      phone: str(j['phone']).trim(),
      bankName: str(j['bank_name']).trim(),
      account: _digits(str(pick(j, const ['bank_account', 'account']))),
      mfo: _digits(str(pick(j, const ['bank_mfo', 'mfo']))),
    );
  }

  /// `GET/PUT /lawyers/me` dagi kalit (yakuniy MD taklifi).
  static const key = 'organization_requisites';

  static const innLength = 9;
  static const accountLength = 20;
  static const mfoLength = 5;

  /// Backend maydonni biladimi: javobda kalit bor (qiymati null bo'lsa ham).
  static bool supportedIn(Map<String, dynamic> j) => j.containsKey(key);

  final String inn;
  final String address;
  final String director;
  final String phone;
  final String bankName;
  final String account;
  final String mfo;

  Map<String, dynamic> toJson() => {
    'inn': _digits(inn),
    'legal_address': address.trim(),
    'director_name': director.trim(),
    'phone': phone.trim().isEmpty ? '' : normUzPhone(phone),
    'bank_name': bankName.trim(),
    'bank_account': _digits(account),
    'bank_mfo': _digits(mfo),
  };

  /// Har maydonning muammosi (bo'sh xarita — hammasi to'g'ri). Hammasi majburiy.
  Map<RequisiteField, RequisiteProblem> problems() => {
    if (_digits(inn).isEmpty)
      RequisiteField.inn: RequisiteProblem.missing
    else if (_digits(inn).length != innLength)
      RequisiteField.inn: RequisiteProblem.format,
    if (address.trim().isEmpty)
      RequisiteField.address: RequisiteProblem.missing
    else if (address.trim().length < 5)
      RequisiteField.address: RequisiteProblem.format,
    if (director.trim().isEmpty)
      RequisiteField.director: RequisiteProblem.missing
    else if (director.trim().length < 3)
      RequisiteField.director: RequisiteProblem.format,
    if (phone.trim().isEmpty)
      RequisiteField.phone: RequisiteProblem.missing
    else if (!isValidUzPhone(phone))
      RequisiteField.phone: RequisiteProblem.format,
    if (bankName.trim().isEmpty) RequisiteField.bankName: RequisiteProblem.missing,
    if (_digits(account).isEmpty)
      RequisiteField.account: RequisiteProblem.missing
    else if (_digits(account).length != accountLength)
      RequisiteField.account: RequisiteProblem.format,
    if (_digits(mfo).isEmpty)
      RequisiteField.mfo: RequisiteProblem.missing
    else if (_digits(mfo).length != mfoLength)
      RequisiteField.mfo: RequisiteProblem.format,
  };

  /// Backend 422 maydon nomi ([toJson] kalitlari) → forma maydoni.
  static RequisiteField? fieldOf(String apiKey) => switch (apiKey.replaceFirst('$key.', '')) {
    'inn' => RequisiteField.inn,
    'legal_address' => RequisiteField.address,
    'director_name' => RequisiteField.director,
    'phone' => RequisiteField.phone,
    'bank_name' => RequisiteField.bankName,
    'bank_account' => RequisiteField.account,
    'bank_mfo' => RequisiteField.mfo,
    _ => null,
  };

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');
}

enum RequisiteField { inn, address, director, phone, bankName, account, mfo }

enum RequisiteProblem { missing, format }
