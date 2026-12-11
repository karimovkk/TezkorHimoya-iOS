import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/robot/robot_sheet.dart';

/// 402 oynasidan tanlov. Oynada bitta tugma bor ([single] — yakka fikr bo'lsa,
/// aks holda [services]); qolgan qiymatlar avvalgi chaqiruvlar uchun saqlanadi
/// (sahifa ularni ham to'g'ri bajaradi).
enum UrgentGateChoice { single, video, chat, document, services }

/// 402 `previous_lexgo_advokat_service_required`: advokatlar guruhi bo'yicha
/// ikkinchi fikr hali ochilmagan. Bu tarif to'lovi EMAS — tariflar ochilmaydi.
///
/// SOS'dagi tasdiqlangan qulf oynasining o'zi (2026-11-21 v3, `sos_plan_sheet.png`):
/// ko'k panel, jonli oq qulf, qoida-sarlavha ("Advokatlar guruhi avval xizmat
/// olganlar uchun ochiq"), guruh qanday ochilishi — matnda (muqobil qatorlar
/// ro'yxati yo'q) va BITTA oq tugma: "Yakka advokat fikrini olish" (yakka fikr
/// katalogda bo'lmasa, o'zi ham avvalgi xizmatni talab qilsa yoki sahifaning
/// o'zi shu xizmat bo'lsa — "Xizmatlarni ko'rish").
///
/// Matn: o'zbekcha interfeysda (uch yozuvda ham — [serverText]) backendning o'z
/// jumlasi bo'lsa — u (qoida backendniki: Tezkor Himoya orqali istalgan advokat
/// yoki yurist xizmati), bo'lmasa va boshqa tillarda — ilova matni
/// (`urgentGateText`); yakka fikr bo'lsa — "Hozircha yakka advokat fikrini
/// olishingiz mumkin."
///
/// Yozilgan matn va tanlangan sohalar sahifada saqlanadi (yakka fikr shular
/// bilan ochiladi).
class UrgentGateSheet extends StatelessWidget {
  const UrgentGateSheet({super.key, required this.hasSingle, this.message = '', this.animate = true});

  /// Yakka advokat fikri mavjud, o'zi avvalgi xizmatni talab qilmaydi va
  /// sahifaning o'z xizmati emas.
  final bool hasSingle;

  /// Backend matni (402 javobidan; faqat o'zbekcha keladi; '' — yo'q).
  final String message;

  /// false — kirish harakatisiz (ko'rinish rasmlari).
  final bool animate;

  /// Tanlangan yo'l; ×, oyna tashqarisi yoki "orqaga" — null.
  static Future<UrgentGateChoice?> show(BuildContext context, {required bool hasSingle, String message = ''}) =>
      showRobotSheetChoice<UrgentGateChoice>(
        context,
        sheet: UrgentGateSheet(hasSingle: hasSingle, message: message),
        action: hasSingle ? UrgentGateChoice.single : UrgentGateChoice.services,
      );

  /// Oyna matni: guruh qanday ochiladi ([message] — o'zbekcha interfeysda
  /// ko'rsatiladigan backend jumlasi, ilova yozuvida) va bo'lsa — hozircha yakka fikr.
  static String textOf(AppLocalizations l, {required bool hasSingle, String message = ''}) {
    var rule = message.trim();
    if (rule.isEmpty) {
      rule = l.urgentGateText;
    } else if (!RegExp(r'[.!?…]$').hasMatch(rule)) {
      // Keyingi jumla bilan qo'shilib ketmasin.
      rule = '$rule.';
    }
    return hasSingle ? '$rule ${l.urgentGateSingle}' : rule;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Backend matni faqat o'zbekcha: ruscha va inglizcha interfeysda — ilova matni.
    final uz = Localizations.localeOf(context).languageCode == 'uz';
    return RobotSheet(
      icon: AppIcons.duoLock,
      animate: animate,
      title: l.urgentGateTitle,
      text: textOf(l, hasSingle: hasSingle, message: uz ? serverText(context, message) : ''),
      action: hasSingle ? l.urgentCtaSingleOpinion : l.urgentBrowseServices,
    );
  }
}
