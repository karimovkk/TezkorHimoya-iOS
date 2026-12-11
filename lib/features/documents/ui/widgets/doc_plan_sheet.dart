import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/robot/robot_sheet.dart';

/// Tarif darvozasi (402) qaysi amalda uchradi — oyna sarlavhasi va matni
/// shunga qarab (2026-11-20, foydalanuvchi: "g'alati modalkalarni olib
/// tashlab, o'zimizning dizaynga moslash" — avval hamma joyda "Qo'lda hujjat
/// to'ldirish uchun paket" deyilardi).
enum DocPlanReason {
  /// Umumiy (sabab aytilmagan).
  document,

  /// "O'zim to'ldiraman" — konstruktorni ochish (so'rov yaratish).
  fill,

  /// "Navbatchi advokat bilan tayyorlash".
  lawyer,

  /// "Toza shablonni yuklab olish" (Word).
  cleanFile,

  /// Anketa javoblarini saqlash.
  answers,

  /// Hujjat uchun to'lov.
  payment,

  /// Tayyor hujjat fayli.
  file,
}

/// Tarif kerakligi haqidagi pastki oyna (Material `AlertDialog` o'rniga,
/// 2026-11-20): SOS'dagi qulfli oyna ([RobotSheet], robot o'rnida jonli
/// qulf) — brend ko'ki panel, sabab bo'yicha sarlavha va matn, oq "Tarifni
/// tanlash" tugmasi va ×. [limit] — tarif bor, lekin hujjatlar limiti tugagan
/// (402 `feature_limit_exhausted`).
///
/// Ochish va "Tarifni tanlash" dan keyingi yo'l — `showDocPlanGate`
/// (`doc_feedback.dart`).
class DocPlanSheet extends StatelessWidget {
  const DocPlanSheet({super.key, this.reason = DocPlanReason.document, this.limit = false});

  final DocPlanReason reason;
  final bool limit;

  /// Sarlavha va matn.
  static ({String title, String text}) textsOf(AppLocalizations l, DocPlanReason reason, {bool limit = false}) {
    if (limit) return (title: l.documentsGatePlanLimitTitle, text: l.documentsGatePlanLimitText);
    return switch (reason) {
      DocPlanReason.document => (title: l.documentsGatePlanTitle, text: l.documentsGatePlanText),
      DocPlanReason.fill => (title: l.documentsGatePlanFillTitle, text: l.documentsGatePlanFillText),
      DocPlanReason.lawyer => (title: l.documentsGatePlanLawyerTitle, text: l.documentsGatePlanLawyerText),
      DocPlanReason.cleanFile => (title: l.documentsGatePlanCleanTitle, text: l.documentsGatePlanCleanText),
      DocPlanReason.answers => (title: l.documentsGatePlanAnswersTitle, text: l.documentsGatePlanAnswersText),
      DocPlanReason.payment => (title: l.documentsGatePlanPaymentTitle, text: l.documentsGatePlanPaymentText),
      DocPlanReason.file => (title: l.documentsGatePlanFileTitle, text: l.documentsGatePlanFileText),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = textsOf(l, reason, limit: limit);
    return RobotSheet(icon: AppIcons.duoLock, title: t.title, text: t.text, action: l.documentsGatePlanAction);
  }
}
