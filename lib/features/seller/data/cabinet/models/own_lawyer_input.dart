import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/structure_requisites.dart';

/// `PUT /lawyers/me` tanasi — web `upsertMyLawyer` bilan aynan bir xil
/// maydonlar. Advokat (advokat, advokat_tashkiloti) litsenziya raqami va
/// advokatlik stajini YUBORMAYDI: ular faqat tasdiqlangan guvohnomadan olinadi.
class OwnLawyerInput {
  const OwnLawyerInput({
    required this.advocate,
    required this.region,
    required this.district,
    required this.licenseNumber,
    required this.barAssociation,
    required this.advocateStructure,
    required this.organizationName,
    required this.experienceYears,
    required this.lawyerYears,
    required this.specializations,
    required this.languages,
    required this.bio,
    required this.education,
    required this.totalCases,
    required this.winsCount,
    required this.partialWinsCount,
    required this.hourlyPrice,
    this.requisites,
  });

  final bool advocate;
  final String region;
  final String district;
  final String licenseNumber;
  final String barAssociation;
  final String advocateStructure;
  final String organizationName;
  final num experienceYears;
  final num lawyerYears;
  final List<String> specializations;
  final List<String> languages;
  final String bio;
  final String education;
  final int totalCases;
  final int winsCount;
  final int partialWinsCount;

  /// Butun so'm. GET dagi qiymat qaytariladi, aks holda o'chib ketadi.
  final int hourlyPrice;

  /// Tuzilma rekvizitlari — faqat advokat va faqat backend maydonni bilsa (aks holda null — yuborilmaydi).
  final StructureRequisites? requisites;

  Map<String, dynamic> toJson() => {
    'seller_type': advocate ? 'advokat' : 'yurist',
    'region': region,
    'district': district,
    if (!advocate) 'license_number': licenseNumber,
    'bar_association': barAssociation,
    'advocate_structure': advocateStructure,
    'organization_name': organizationName,
    if (!advocate) 'experience_years': experienceYears,
    'lawyer_experience_years': lawyerYears,
    'specializations': specializations,
    'languages': languages,
    'bio': bio,
    'education': education,
    'total_cases': totalCases,
    'wins_count': winsCount,
    'partial_wins_count': partialWinsCount,
    'base_hourly_price': hourlyPrice,
    if (advocate && requisites != null) StructureRequisites.key: requisites!.toJson(),
  };
}
