import 'package:tezkor_himoya_app/core/recording/meeting_recording.dart';

/// Yozuv bilan «Fayllarim» amali (advokat/yurist, amallar oynasida).
enum RecFilesAction {
  /// Amal yo'q: yozuv o'zi «Fayllarim»ga tushadi (yoki tushgan, lekin fayl id si noma'lum).
  none,

  /// «Fayllarimga yuklash» — yozuv o'zi yuborilmaydi (qo'ng'iroqsiz, eski rozilik matni, juda katta yoki uzun,
  /// rad etilgan, qo'ng'iroqda yozish boshlanmagan deb qabul qilinmagan, bu qo'ng'iroqqa boshqa yozuv yuklangan).
  upload,

  /// «Fayllarimda ochish» — yuborilgan, fayl id si bor.
  open,
}

/// Yuborish rad etilganining sababi ([RecUpload.rejected], `MeetingRecording.uploadError` dagi backend kodi).
enum RecRejectReason {
  /// `recording_consent_denied`.
  consent,

  /// `not_participant`, `recording_upload_forbidden`, `recording_replace_forbidden`.
  forbidden,

  /// 415 va 422 (`file_*`, `media_*`, `executable_file_blocked`): fayl qabul qilinmadi.
  file,

  /// Noma'lum kod.
  other,
}

/// «Uchrashuv yozuvlari» qatoridagi yuborish holati va amallari (2026-12-03 MD §3.1–3.2): qo'ng'iroq yozuvi
/// to'xtagach Tezkor Himoyaga yuboriladi — advokatning «Fayllarim → Mijozlarim → mijoz» papkasiga tushadi va bir
/// marta matnga o'giriladi. Matnni faqat advokat/yurist ko'radi (mijoz — yo'q).
abstract final class RecUploadRules {
  /// Qatorda yuborish holati chiziladimi: faqat qo'ng'iroq yozuvida. Eski rozilik matni bilan yozilgani
  /// ([MeetingRecording.autoUploadable] emas) o'zi yuborilmaydi — holati faqat yuborilgan bo'lsa.
  static bool showsStatus(MeetingRecording r, {bool uploading = false}) {
    if (!r.uploadable) return false;
    return uploading || r.upload == RecUpload.uploaded || r.autoUploadable;
  }

  /// Rad etilish sababi.
  static RecRejectReason rejectReason(String code) {
    final c = code.trim().toLowerCase();
    if (c == 'recording_consent_denied') return RecRejectReason.consent;
    if (c == 'not_participant' || c == 'recording_upload_forbidden' || c == 'recording_replace_forbidden') {
      return RecRejectReason.forbidden;
    }
    if (c.startsWith('file_') || c.startsWith('media_') || c == 'executable_file_blocked') return RecRejectReason.file;
    return RecRejectReason.other;
  }

  /// «Matnini ko'rish» bormi: yuborilgan qo'ng'iroq yozuvi (fayl id si bo'lmasa ham — matn qo'ng'iroq bo'yicha
  /// ochiladi: `409 recording_already_uploaded` yoki javob yo'qolgan holat).
  static bool hasTranscript(MeetingRecording r) => r.upload == RecUpload.uploaded && r.uploadable;

  /// «Fayllarim» amali: yozuv o'zi tushadigan bo'lsa — yo'q (ikkinchi nusxa ochilmasin), tushgan bo'lsa — ochish,
  /// Tezkor Himoya uni hech qachon olmaydigan bo'lsa — qo'lda yuklash. Rozilik berilmagani uchun rad etilgan yozuv
  /// qo'lda ham qo'yilmaydi; yozuvni Tezkor Himoyaning o'zi olgan (`recording_upload_not_supported`) yoki ovozsiz
  /// yozuvda ham amal yo'q.
  static RecFilesAction filesAction(MeetingRecording r) {
    if (r.upload == RecUpload.uploaded) {
      return r.workspaceFileId.isNotEmpty ? RecFilesAction.open : RecFilesAction.none;
    }
    // Rozilik yo'qligi uchun rad etilgan — qachon yozilganidan qat'i nazar (eski rozilik matni bilan yozilgani ham).
    if (r.upload == RecUpload.rejected && rejectReason(r.uploadError) == RecRejectReason.consent) {
      return RecFilesAction.none;
    }
    if (!r.autoUploadable) return RecFilesAction.upload;
    return switch (r.upload) {
      RecUpload.tooLarge || RecUpload.tooLong || RecUpload.rejected => RecFilesAction.upload,
      // 409 `recording_not_started`: qo'ng'iroqda yozish boshlanmagan deb qabul qilinmadi; 409
      // `recording_already_uploaded`: bu qo'ng'iroqqa boshqa yozuv yuklangan — boshqa yo'l yo'q.
      RecUpload.skipped =>
        _manualAfterSkip.contains(r.uploadError.trim().toLowerCase()) ? RecFilesAction.upload : RecFilesAction.none,
      RecUpload.none || RecUpload.failed || RecUpload.uploaded => RecFilesAction.none,
    };
  }

  static const _manualAfterSkip = {'recording_not_started', 'recording_already_uploaded'};
}
