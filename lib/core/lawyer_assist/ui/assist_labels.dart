import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';

import '../lawyer_assist_models.dart';

/// Backend kalitlari → ilova matni (noma'lum kalit — kalitning o'zi, chiziqlarsiz).
abstract final class AssistLabels {
  static String _raw(String key) => key.replaceAll('_', ' ');

  static String intent(AppLocalizations l, String key) => switch (key) {
    '' => l.lawyerAssistIntentAuto,
    'greeting' => l.lawyerAssistIntentGreeting,
    'first_contact' => l.lawyerAssistIntentFirstContact,
    'request_documents' => l.lawyerAssistIntentRequestDocuments,
    'fee_quote' => l.lawyerAssistIntentFeeQuote,
    'payment_reminder' => l.lawyerAssistIntentPaymentReminder,
    'status_update' => l.lawyerAssistIntentStatusUpdate,
    'deadline_reminder' => l.lawyerAssistIntentDeadlineReminder,
    'follow_up' => l.lawyerAssistIntentFollowUp,
    'meeting_schedule' => l.lawyerAssistIntentMeetingSchedule,
    'decline' => l.lawyerAssistIntentDecline,
    'explain_law_basics' => l.lawyerAssistIntentExplainLawBasics,
    'closing' => l.lawyerAssistIntentClosing,
    'confidentiality' => l.lawyerAssistIntentConfidentiality,
    _ => _raw(key),
  };

  static String tone(AppLocalizations l, String key) =>
      key == 'friendly' ? l.lawyerAssistToneFriendly : (key == 'formal' ? l.lawyerAssistToneFormal : _raw(key));

  static String language(AppLocalizations l, String key) => switch (key) {
    'uz' => l.lawyerAssistLangUz,
    'ru' => l.lawyerAssistLangRu,
    'en' => l.lawyerAssistLangEn,
    'auto' => l.lawyerAssistLangAuto,
    _ => key,
  };

  static String category(AppLocalizations l, String key) => switch (key) {
    'first_contact' => l.lawyerAssistCatFirstContact,
    'documents' => l.lawyerAssistCatDocuments,
    'fee_payment' => l.lawyerAssistCatFeePayment,
    'reminders' => l.lawyerAssistCatReminders,
    'status' => l.lawyerAssistCatStatus,
    'closing' => l.lawyerAssistCatClosing,
    'difficult' => l.lawyerAssistCatDifficult,
    'confidentiality' => l.lawyerAssistCatConfidentiality,
    'custom' => l.lawyerAssistCatCustom,
    _ => _raw(key),
  };

  static String variable(AppLocalizations l, String key) => switch (key) {
    'client_name' => l.lawyerAssistVarClientName,
    'lawyer_name' => l.lawyerAssistVarLawyerName,
    'order_title' => l.lawyerAssistVarOrderTitle,
    'case_number' => l.lawyerAssistVarCaseNumber,
    'deadline' => l.lawyerAssistVarDeadline,
    'hearing_date' => l.lawyerAssistVarHearingDate,
    'amount' => l.lawyerAssistVarAmount,
    'document_list' => l.lawyerAssistVarDocumentList,
    'meeting_time' => l.lawyerAssistVarMeetingTime,
    'meeting_place' => l.lawyerAssistVarMeetingPlace,
    'next_step' => l.lawyerAssistVarNextStep,
    'contact_phone' => l.lawyerAssistVarContactPhone,
    _ => _raw(key),
  };

  static String variables(AppLocalizations l, Iterable<String> keys) => keys.map((k) => variable(l, k)).join(', ');

  static String status(AppLocalizations l, RecordingStatus s) => switch (s) {
    RecordingStatus.queued => l.lawyerAssistRecStatusQueued,
    RecordingStatus.processing => l.lawyerAssistRecStatusProcessing,
    RecordingStatus.done => l.lawyerAssistRecStatusDone,
    RecordingStatus.failed => l.lawyerAssistRecStatusFailed,
    RecordingStatus.offered => l.lawyerAssistRecStatusOffered,
    RecordingStatus.consentRequired => l.lawyerAssistRecStatusConsent,
    RecordingStatus.audioDeleted => l.lawyerAssistRecStatusAudioDeleted,
  };

  static IconData statusIcon(RecordingStatus s) => switch (s) {
    RecordingStatus.queued => AppIcons.hourglass,
    RecordingStatus.processing => AppIcons.waveform,
    RecordingStatus.done || RecordingStatus.audioDeleted => AppIcons.checkCircle,
    RecordingStatus.failed => AppIcons.warning,
    RecordingStatus.offered => AppIcons.sparkle,
    RecordingStatus.consentRequired => AppIcons.shield,
  };

  /// Matndagi `{client_name}` joylarini ilova tilidagi nom bilan ko'rsatish uchun (`«Mijoz ismi»`).
  static String readable(AppLocalizations l, String text) =>
      text.replaceAllMapped(assistPlaceholder, (m) => '«${variable(l, m.group(1)!)}»');
}

/// Advokat AI so'rovlari xatosi: soatlik chegara, vaqtincha o'chirilgan, yozuv kodlari; qolgani — [errorText].
String assistErrorText(BuildContext context, Object e) {
  final l = AppLocalizations.of(context);
  if (e is ApiError) {
    switch (e.code) {
      case 'rate_limit_exceeded':
        final secs = intOf(dict(e.data['detail'])['retry_after_seconds'], e.retryAfterSec(600));
        return l.lawyerAssistRateLimited((secs / 60).ceil().clamp(1, 600));
      case 'agent_kill_switch' || 'summary_unavailable':
        return e.code == 'summary_unavailable' ? l.lawyerAssistRecErrSummary : l.lawyerAssistPaused;
      case 'recording_too_large':
        return l.lawyerAssistRecErrTooLarge;
      case 'recording_too_long':
        return l.lawyerAssistRecErrTooLong;
      case 'not_audio':
        return l.lawyerAssistRecErrNotAudio;
      case 'already_processing':
        return l.lawyerAssistRecErrBusy;
      case 'audio_missing':
        return l.lawyerAssistRecErrNoAudio;
      case 'transcript_missing':
        return l.lawyerAssistRecErrNoText;
      case 'title_invalid':
        return l.lawyerAssistTemplateErrName;
      case 'body_invalid':
        return l.lawyerAssistTemplateErrBody;
      case 'template_limit':
        return l.lawyerAssistTemplateErrLimit;
    }
  }
  return errorText(context, e);
}
