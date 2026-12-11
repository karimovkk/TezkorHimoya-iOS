import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/recording/meeting_recording.dart';
import 'package:tezkor_himoya_app/core/recording/recording_files.dart';
import 'package:tezkor_himoya_app/core/recording/recording_text.dart';
import 'package:tezkor_himoya_app/core/recording/recording_upload.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/redirect.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/share/share_outbox.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/core/widgets/transcript/call_transcript_screen.dart';
import 'package:tezkor_himoya_app/features/recordings/logic/recording_days.dart';
import 'package:tezkor_himoya_app/features/recordings/logic/recording_upload_rules.dart';
import 'package:tezkor_himoya_app/features/recordings/logic/recordings_controller.dart';
import 'package:tezkor_himoya_app/features/recordings/ui/widgets/recording_player_sheet.dart';
import 'package:tezkor_himoya_app/features/recordings/ui/widgets/recording_tile.dart';

enum _Act { play, files, openFiles, share, delete }

/// "Uchrashuv yozuvlari" (`Routes.recordings` = `/recordings`; ildiz
/// navigatorida, hamma rol — tasdiqlanmagan advokat ham): qo'ng'iroqda yozilgan
/// yozuvlar. Kunlar bo'yicha (Bugun, Kecha, 12 noyabr), har yozuvni tinglash
/// (ilova ichida), ulashish va o'chirish (yana so'raladi). Qo'ng'iroq yozuvi
/// to'xtagach Tezkor Himoyaga yuboriladi (2026-12-03 MD §3.1): qatorda holati,
/// advokatda «Matnini ko'rish» va «Fayllarimda ochish». 4 holat: skelet, xato
/// ("Qayta urinish"), bo'sh, ro'yxat.
class RecordingsScreen extends ConsumerWidget {
  const RecordingsScreen({super.key});

  /// Testlar uchun "bugun" (ilovada null — `DateTime.now`).
  static DateTime Function()? debugClock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(recordingsProvider);
    final ctrl = ref.read(recordingsProvider.notifier);
    final value = async.value;
    final Widget body;
    if (value == null && async.hasError) {
      body = ErrorView(error: async.error, onRetry: () => unawaited(ctrl.refresh()));
    } else if (value == null) {
      body = const _Loading();
    } else {
      body = RefreshIndicator.adaptive(
        onRefresh: ctrl.refresh,
        child: _List(view: value),
      );
    }
    return Scaffold(
      // Nom kesilmaydi: juda katta matnda bir qatorga sig'guncha kichrayadi.
      appBar: AppBar(
        actions: const [HelpAction()],
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(l.recordingsTitle),
        ),
      ),
      body: body,
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.view});

  final RecordingsView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pad = EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.paddingOf(context).bottom);
    if (view.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: pad,
        children: [
          const SizedBox(height: 24),
          EmptyView(icon: AppIcons.duoFolder, title: l.recordingsEmptyTitle, message: l.recordingsEmptyText),
        ],
      );
    }
    final now = RecordingsScreen.debugClock?.call() ?? DateTime.now();
    final uploading = ref.watch(recordingUploaderProvider);
    final seller = ref.watch(sessionProvider.select((s) => s.isSeller && !s.sellerLimited));
    final lang = Localizations.localeOf(context).languageCode;
    final header = theme.textTheme.titleSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: pad,
      children: [
        for (final g in groupRecordingsByDay(view.items)) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Text(recordingDayLabel(l, g.day, lang, now), style: header),
          ),
          for (final r in g.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RecordingTile(
                key: ValueKey(r.id),
                recording: r,
                onTap: () => unawaited(_actions(context, ref, r)),
                onPlay: () => unawaited(_play(context, ref, r)),
                uploading: uploading.contains(r.id),
                onRetryUpload: () => unawaited(ref.read(recordingsProvider.notifier).upload(r)),
                // Yuborilgan yozuvning matni — faqat advokat/yurist (mijoz matnni ko'rmaydi, MD §3.2).
                onTranscript: seller && RecUploadRules.hasTranscript(r) ? () => _transcript(context, r) : null,
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            l.recordingsTotal(view.items.length, RecordingText.size(view.totalBytes)),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  static String _name(AppLocalizations l, MeetingRecording r) =>
      RecordingText.shareName(r, fallbackTitle: l.recordingsUntitled);

  Future<void> _actions(BuildContext context, WidgetRef ref, MeetingRecording r) async {
    final l = AppLocalizations.of(context);
    final files = _canFiles(ref) ? RecUploadRules.filesAction(r) : RecFilesAction.none;
    final act = await showSelectSheet<_Act>(
      context,
      title: RecordingTile.titleOf(l, r),
      options: [
        SelectOption(value: _Act.play, label: l.recordingsPlay, icon: AppIcons.play),
        if (files == RecFilesAction.upload)
          SelectOption(
            value: _Act.files,
            label: l.recordingsToFiles,
            subtitle: l.recordingsToFilesHint,
            icon: AppIcons.folder,
          ),
        if (files == RecFilesAction.open)
          SelectOption(value: _Act.openFiles, label: l.recordingsOpenInFiles, icon: AppIcons.folder),
        SelectOption(value: _Act.share, label: l.recordingsShare, icon: AppIcons.share),
        SelectOption(value: _Act.delete, label: l.recordingsDelete, icon: AppIcons.delete, destructive: true),
      ],
    );
    if (act == null || !context.mounted) return;
    switch (act) {
      case _Act.play:
        await _play(context, ref, r);
      case _Act.files:
        await _toFiles(context, ref, r);
      case _Act.openFiles:
        openRoute(context, Routes.sellerFileTranscript(r.workspaceFileId));
      case _Act.share:
        await _share(context, ref, r);
      case _Act.delete:
        await _delete(context, ref, r);
    }
  }

  Future<void> _play(BuildContext context, WidgetRef ref, MeetingRecording r) async {
    final l = AppLocalizations.of(context);
    final ctrl = ref.read(recordingsProvider.notifier);
    final file = await ctrl.audioOf(r.id);
    if (!context.mounted) return;
    if (file == null) {
      showSnack(context, l.recordingsMissing);
      unawaited(ctrl.refresh());
      return;
    }
    // 2026-11-30: ilova ichida, "podkastdek" — qulf ekranida ham (avval tizim ilovasida ochilardi).
    await showRecordingPlayer(context, r, file.path);
  }

  /// "Fayllarim" ochiq advokat/yurist (28215: yozuvni mijoz papkasiga qo'yish).
  static bool _canFiles(WidgetRef ref) {
    final session = ref.read(sessionProvider);
    return session.isSeller && appRedirect(session: session, consentRequired: false, path: Routes.sellerFiles) == null;
  }

  /// «Matnini ko'rish»: fayl id si bor — «Fayllarim»dagi matn sahifasi (pleer, vaqtni bosib o'tish); yo'q bo'lsa
  /// (`409 recording_already_uploaded`, javob yo'qolgan) yoki u sahifa yopiq — qo'ng'iroq matni (MD §3.2).
  void _transcript(BuildContext context, MeetingRecording r) {
    final l = AppLocalizations.of(context);
    unawaited(
      openCallTranscript(
        context,
        roomId: r.roomId!,
        callId: r.callId!,
        subtitle: '${RecordingTile.titleOf(l, r)} · ${formatDateTime(r.createdAt)}',
        workspaceFileId: r.workspaceFileId,
      ),
    );
  }

  /// Yozuv "Fayllarim"ga (28215): fayl chiquvchi qutiga qo'yiladi va "Fayllarim" ochiladi — advokat mijoz papkasini
  /// tanlab «Shu papkaga yuklash»ni bosadi (`POST /workspace/files/upload`); u yerda audio faylni «Matnga o'girish»
  /// mumkin (`POST /workspace/files/transcribe`). Asl yozuv telefonda qoladi (`temp: false`).
  Future<void> _toFiles(BuildContext context, WidgetRef ref, MeetingRecording r) async {
    final l = AppLocalizations.of(context);
    final ctrl = ref.read(recordingsProvider.notifier);
    final file = await ctrl.audioOf(r.id);
    if (!context.mounted) return;
    if (file == null) {
      showSnack(context, l.recordingsMissing);
      unawaited(ctrl.refresh());
      return;
    }
    ref.read(shareOutboxProvider.notifier).put([
      OutboxFile(path: file.path, name: _name(l, r), size: r.sizeBytes, temp: false),
    ]);
    openRoute(context, Routes.sellerFiles);
  }

  Future<void> _share(BuildContext context, WidgetRef ref, MeetingRecording r) async {
    final l = AppLocalizations.of(context);
    final ctrl = ref.read(recordingsProvider.notifier);
    final file = await ctrl.audioOf(r.id);
    if (!context.mounted) return;
    if (file == null) {
      showSnack(context, l.recordingsMissing);
      unawaited(ctrl.refresh());
      return;
    }
    var ok = false;
    try {
      ok = await ref.read(recordingFilesProvider).share(file.path, name: _name(l, r));
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) showSnack(context, l.recordingsShareFailed);
  }

  /// O'chirish oynasidagi izoh: yuborilgan yozuvning nusxasi Tezkor Himoyada qoladi (o'chirish faqat telefondagisini
  /// o'chiradi) — advokatda «Fayllarim»dagi nusxa va matni, mijozda advokatga yuborilgani. Hozir yuborilayotgani —
  /// odatdagi izoh: o'chirilsa yuborish to'xtatiladi va ochiq sessiya ham o'chiriladi (nusxa qolmaydi).
  static String _deleteLead(AppLocalizations l, MeetingRecording r) {
    if (r.upload != RecUpload.uploaded) return l.recordingsDeleteLead;
    return r.role == RecorderRole.client ? l.recordingsDeleteLeadSentClient : l.recordingsDeleteLeadSent;
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, MeetingRecording r) async {
    final l = AppLocalizations.of(context);
    final ok =
        await showActionSheet<bool>(
          context,
          builder: (sheet) => ActionSheet(
            icon: AppIcons.delete,
            title: l.recordingsDeleteTitle,
            lead: _deleteLead(l, r),
            danger: true,
            confirmLabel: l.recordingsDelete,
            onConfirm: () => Navigator.of(sheet).pop(true),
            cancelLabel: l.commonBack,
            onCancel: () => Navigator.of(sheet).pop(false),
          ),
        ) ??
        false;
    if (!ok || !context.mounted) return;
    try {
      await ref.read(recordingsProvider.notifier).delete(r.id);
      if (context.mounted) showSnack(context, l.recordingsDeleted);
    } catch (_) {
      if (context.mounted) showSnack(context, l.recordingsDeleteFailed);
    }
  }
}

/// Yuklanish: ro'yxat shaklidagi skelet (3 ta karta).
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const AppCard(child: Skeleton(height: 44)),
        const SizedBox(height: 20),
        const Skeleton(width: 90, height: 14),
        const SizedBox(height: 10),
        for (var i = 0; i < 3; i++) ...[
          const AppCard(
            child: Row(
              children: [
                Skeleton(width: 44, height: 44, radius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Skeleton(width: 160, height: 14), SizedBox(height: 8), Skeleton(width: 120, height: 12)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
