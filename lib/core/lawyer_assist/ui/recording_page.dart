import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_player.dart';
import 'package:tezkor_himoya_app/core/voice_note/widgets/voice_note_player_view.dart';
import 'package:tezkor_himoya_app/core/voice_text/voice_playback.dart' show voicePlayableOnIos;
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/menu_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import '../lawyer_assist_models.dart';
import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';
import 'assist_widgets.dart';
import 'recording_text_page.dart';
import 'recording_tile.dart';

/// Bitta yozuv (MD §3): holat va kerakli bitta amal (taklif — «Matnga aylantirish», rozilik, xato — qayta
/// urinish), pleer (Fayllarimdagi audio), matn (tahrir, versiyalar), xulosa (bajarish kerak bo'lganlar, asosiy
/// faktlar). «⋮» — nomini o'zgartirish, qayta matnga aylantirish, faqat audioni yoki butun yozuvni o'chirish.
class LawyerRecordingPage extends ConsumerStatefulWidget {
  const LawyerRecordingPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<LawyerRecordingPage> createState() => _LawyerRecordingPageState();
}

class _LawyerRecordingPageState extends ConsumerState<LawyerRecordingPage> {
  bool _acting = false;
  bool _summarizing = false;
  bool _fullText = false;

  /// Matn oldindan shu qadar ko'rinadi, qolgani — «Batafsil».
  static const preview = 1500;

  LawyerRecordingController get _ctl => ref.read(lawyerRecordingProvider(widget.id).notifier);

  Future<void> _act(Future<LawyerRecording?> Function() run, {String done = ''}) async {
    if (_acting) return;
    setState(() => _acting = true);
    try {
      final r = await run();
      if (!mounted) return;
      if (r != null) {
        _ctl.set(r);
        ref.invalidate(lawyerRecordingsProvider);
      }
      if (done.isNotEmpty) showSnack(context, done);
    } catch (e) {
      if (mounted) showSnack(context, assistErrorText(context, e));
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _accept() async {
    if (_acting) return;
    setState(() => _acting = true);
    try {
      final r = await ref.read(lawyerAssistApiProvider).accept(widget.id);
      ref.invalidate(lawyerRecordingsProvider);
      if (!mounted) return;
      // Backend taklifni yangi yozuv bilan almashtiradi (yangi id).
      if (r.id == widget.id) {
        _ctl.set(r);
        setState(() => _acting = false);
      } else {
        await Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LawyerRecordingPage(id: r.id)));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _acting = false);
      showSnack(context, assistErrorText(context, e));
    }
  }

  Future<void> _summary() async {
    final r = ref.read(lawyerRecordingProvider(widget.id)).value;
    if (r == null || _summarizing) return;
    setState(() => _summarizing = true);
    try {
      final lang = assistLanguageOf(ref.read(langCodeProvider));
      final s = await ref.read(lawyerAssistApiProvider).summarize(widget.id, language: lang);
      if (!mounted) return;
      _ctl.set(r.withSummary(s));
    } catch (e) {
      if (mounted) showSnack(context, assistErrorText(context, e));
    } finally {
      if (mounted) setState(() => _summarizing = false);
    }
  }

  Future<void> _menu(LawyerRecording r) async {
    final l = AppLocalizations.of(context);
    final pick = await showSelectSheet<String>(
      context,
      title: r.name,
      options: [
        SelectOption(value: 'rename', label: l.lawyerAssistRecRename, icon: AppIcons.edit),
        if (r.hasAudio && !r.status.working && r.status != RecordingStatus.offered)
          SelectOption(value: 'again', label: l.lawyerAssistRecRetranscribe, icon: AppIcons.refresh),
        if (r.hasAudio && r.status.hasText)
          SelectOption(value: 'audio', label: l.lawyerAssistRecDeleteAudio, icon: AppIcons.delete, destructive: true),
        SelectOption(value: 'delete', label: l.lawyerAssistRecDeleteAll, icon: AppIcons.delete, destructive: true),
      ],
    );
    if (!mounted || pick == null) return;
    final api = ref.read(lawyerAssistApiProvider);
    switch (pick) {
      case 'rename':
        final name = await openFormPage<String>(context, builder: (_) => _RenamePage(initial: r.title));
        if (name == null || !mounted) return;
        await _act(() => api.rename(r.id, name));
      case 'again':
        await _act(() => api.retranscribe(r.id), done: l.lawyerAssistRecRetranscribing);
      case 'audio':
        final ok = await confirmDialog(
          context,
          title: l.lawyerAssistRecDeleteAudio,
          message: l.lawyerAssistRecDeleteAudioText,
          confirmLabel: l.commonDelete,
          danger: true,
        );
        if (!ok || !mounted) return;
        await _act(() async {
          await api.delete(r.id, audioOnly: true);
          return api.recording(r.id);
        }, done: l.lawyerAssistRecAudioDeleted);
      case 'delete':
        final ok = await confirmDialog(
          context,
          title: l.lawyerAssistRecDeleteAll,
          message: l.lawyerAssistRecDeleteAllText,
          confirmLabel: l.commonDelete,
          danger: true,
        );
        if (!ok || !mounted) return;
        try {
          await api.delete(r.id, audioOnly: false);
          ref.invalidate(lawyerRecordingsProvider);
          if (!mounted) return;
          showSnack(context, l.lawyerAssistRecDeleted);
          Navigator.of(context).pop();
        } catch (e) {
          if (mounted) showSnack(context, assistErrorText(context, e));
        }
    }
  }

  Future<void> _edit(RecordingTranscript t) async {
    final saved = await openFormPage<bool>(
      context,
      builder: (_) => RecordingTextPage(id: widget.id, text: t.text, version: t.version),
    );
    ref.invalidate(recordingTranscriptProvider(widget.id));
    if (saved == true && mounted) {
      unawaited(_ctl.reload());
      showSnack(context, AppLocalizations.of(context).lawyerAssistRecTextSaved);
    }
  }

  Future<void> _versions(RecordingTranscript t) async {
    final l = AppLocalizations.of(context);
    final v = await showSelectSheet<int>(
      context,
      title: l.lawyerAssistRecVersions,
      options: [
        for (final x in t.versions)
          SelectOption(
            value: x.version,
            label: l.lawyerAssistRecVersion(x.version),
            subtitle: [
              switch (x.kind) {
                'edit' => l.lawyerAssistRecVersionEdit,
                'import' => l.lawyerAssistRecVersionImport,
                _ => l.lawyerAssistRecVersionAuto,
              },
              if (x.at != null) formatDateTime(x.at),
              l.lawyerAssistRecChars(x.chars),
            ].join(' · '),
          ),
      ],
      selected: t.version,
    );
    if (v == null || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _VersionPage(id: widget.id, version: v),
      ),
    );
  }

  Future<VoiceClip> _clip(LawyerRecording r) async {
    final got = await ref.read(lawyerAssistApiProvider).audio(r.audioFileId);
    final playable = await voicePlayableOnIos(got, fallbackName: '${r.name}.m4a');
    final bytes = playable.bytes is Uint8List ? playable.bytes as Uint8List : Uint8List.fromList(playable.bytes);
    final name = playable.fileName.isNotEmpty ? playable.fileName : '${r.name}.m4a';
    return VoiceClip(bytes: bytes, hint: voiceHintOf(name), duration: r.duration);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(lawyerRecordingProvider(widget.id));
    final r = value.value;
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget body;
    if (r == null) {
      body = value.hasError
          ? ListView(
              children: [
                ErrorView(error: value.error!, onRetry: () => ref.invalidate(lawyerRecordingProvider(widget.id))),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                Skeleton(height: 110, radius: 20),
                SizedBox(height: 12),
                Skeleton(height: 220, radius: 20),
              ],
            );
    } else {
      final children = <Widget>[
        _Head(recording: r),
        ..._status(l, r),
        if (r.hasAudio && r.status != RecordingStatus.offered) ...[
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: LayoutBuilder(
              builder: (context, c) => VoiceNotePlayerView(
                key: const ValueKey('recording-player'),
                id: 'lawyer-recording-${r.id}',
                load: () => _clip(r),
                duration: r.duration,
                width: c.maxWidth,
                title: r.name,
              ),
            ),
          ),
        ],
        if (r.status.hasText) ..._text(l, r),
        if (r.status.hasText) ..._summaryCard(l, r),
        const SizedBox(height: 16),
        const AssistNote(),
      ];
      body = RefreshIndicator.adaptive(
        onRefresh: () async {
          await _ctl.reload();
          ref.invalidate(recordingTranscriptProvider(widget.id));
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottom),
          children: [
            for (var i = 0; i < children.length; i++)
              FadeSlideIn(
                delay: Duration(milliseconds: 30 * (i < 8 ? i : 8)),
                child: children[i],
              ),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: FormBarTitle(r?.name ?? l.lawyerAssistRecTitle),
        actions: [
          if (r != null)
            IconButton(
              key: const ValueKey('recording-menu'),
              tooltip: l.commonMenu,
              icon: const Icon(AppIcons.moreVertical),
              onPressed: _acting ? null : () => unawaited(_menu(r)),
            ),
        ],
      ),
      body: body,
    );
  }

  List<Widget> _status(AppLocalizations l, LawyerRecording r) {
    final (String text, String label, VoidCallback? action)? s = switch (r.status) {
      RecordingStatus.offered => (l.lawyerAssistRecOfferedText, l.lawyerAssistRecAccept, () => unawaited(_accept())),
      RecordingStatus.consentRequired => (
        l.lawyerAssistRecConsentAsk,
        l.lawyerAssistRecConsentGiven,
        () => unawaited(_act(() => ref.read(lawyerAssistApiProvider).consent(r.id))),
      ),
      RecordingStatus.failed => (
        l.lawyerAssistRecFailedText,
        l.commonRetry,
        r.hasAudio ? () => unawaited(_act(() => ref.read(lawyerAssistApiProvider).retranscribe(r.id))) : null,
      ),
      _ => null,
    };
    if (r.status.working) {
      return [
        const SizedBox(height: 12),
        AppCard(
          child: AssistBusy(key: const ValueKey('recording-working'), text: l.lawyerAssistRecWorkingText),
        ),
      ];
    }
    if (s == null) return const [];
    return [
      const SizedBox(height: 12),
      AppCard(
        key: const ValueKey('recording-action'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.$1, style: Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.4)),
            if (s.$3 != null) ...[
              const SizedBox(height: 14),
              WideButton(
                key: const ValueKey('recording-action-button'),
                label: s.$2,
                busy: _acting,
                onPressed: _acting ? null : s.$3,
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _text(AppLocalizations l, LawyerRecording r) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = ref.watch(recordingTranscriptProvider(r.id));
    final value = t.value;
    Widget content;
    if (value == null) {
      content = t.hasError
          ? ErrorView(error: t.error!, onRetry: () => ref.invalidate(recordingTranscriptProvider(r.id)))
          : const Column(
              children: [
                Skeleton(height: 14),
                SizedBox(height: 8),
                Skeleton(height: 14),
                SizedBox(height: 8),
                Skeleton(height: 14, width: 180),
              ],
            );
    } else {
      final long = value.text.length > preview && !_fullText;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectableText(
            value.text.isEmpty
                ? l.lawyerAssistRecTextEmpty
                : (long ? '${value.text.substring(0, preview)}…' : value.text),
            key: const ValueKey('recording-text'),
            style: theme.textTheme.bodyMedium!.copyWith(
              height: 1.5,
              color: value.text.isEmpty ? cs.onSurfaceVariant : null,
            ),
          ),
          if (long)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(onPressed: () => setState(() => _fullText = true), child: Text(l.commonDetails)),
            ),
        ],
      );
    }
    return [
      const SizedBox(height: 12),
      AppCard(
        key: const ValueKey('recording-text-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.lawyerAssistRecText, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
            if (value != null && value.version > 0)
              Text(
                '${l.lawyerAssistRecVersion(value.version)} · ${l.lawyerAssistRecChars(value.text.length)}',
                style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
              ),
            const SizedBox(height: 10),
            content,
          ],
        ),
      ),
      if (value != null) ...[
        const SizedBox(height: 12),
        MenuGroup(
          children: [
            MenuTile(
              key: const ValueKey('recording-edit'),
              icon: AppIcons.editNote,
              title: l.lawyerAssistRecEditText,
              onTap: () => unawaited(_edit(value)),
            ),
            if (value.versions.length > 1)
              MenuTile(
                key: const ValueKey('recording-versions'),
                icon: AppIcons.history,
                title: l.lawyerAssistRecVersions,
                value: '${value.versions.length}',
                onTap: () => unawaited(_versions(value)),
              ),
          ],
        ),
      ],
    ];
  }

  List<Widget> _summaryCard(AppLocalizations l, LawyerRecording r) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = r.summary;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant);
    if (s == null || s.isEmpty) {
      return [
        const SizedBox(height: 12),
        _summarizing
            ? AppCard(child: AssistBusy(text: l.lawyerAssistRecSummaryWorking))
            : WideButton(
                key: const ValueKey('recording-summary-make'),
                label: l.lawyerAssistRecSummaryMake,
                icon: AppIcons.sparkle,
                kind: WideButtonKind.tonal,
                onPressed: () => unawaited(_summary()),
              ),
      ];
    }
    return [
      const SizedBox(height: 12),
      AppCard(
        key: const ValueKey('recording-summary'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.lawyerAssistRecSummary, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
            if (s.summary.isNotEmpty) ...[
              const SizedBox(height: 8),
              SelectableText(s.summary, style: theme.textTheme.bodyMedium!.copyWith(height: 1.45)),
            ],
            if (s.actions.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(l.lawyerAssistRecActions, style: theme.textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final a in s.actions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(AppIcons.checkSquare, size: 18, color: cs.primary),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.title, style: theme.textTheme.bodyMedium!.copyWith(height: 1.35)),
                            if (a.due.isNotEmpty || a.owner.isNotEmpty)
                              Text([a.owner, a.due].where((x) => x.isNotEmpty).join(' · '), style: muted),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            if (s.facts.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(l.lawyerAssistRecKeyFacts, style: theme.textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final f in s.facts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.fact, style: muted),
                      Text(f.value, style: theme.textTheme.bodyMedium!.copyWith(height: 1.35)),
                    ],
                  ),
                ),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _summarizing
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: AssistBusy(text: l.lawyerAssistRecSummaryWorking),
                    )
                  : TextButton.icon(
                      key: const ValueKey('recording-summary-again'),
                      onPressed: () => unawaited(_summary()),
                      icon: const Icon(AppIcons.refresh, size: 18),
                      label: Text(l.lawyerAssistRecSummaryAgain),
                    ),
            ),
          ],
        ),
      ),
    ];
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.recording});

  final LawyerRecording recording;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = recording;
    final accent = r.status == RecordingStatus.failed ? cs.error : cs.primary;
    final meta = RecordingTile.metaOf(l, r);
    return AppCard(
      key: const ValueKey('recording-head'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.waveformFill, size: 34, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.name, style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700, height: 1.3)),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(meta, style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant)),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(AssistLabels.statusIcon(r.status), size: 16, color: accent),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        AssistLabels.status(l, r.status),
                        key: const ValueKey('recording-status'),
                        style: theme.textTheme.labelLarge!.copyWith(color: accent, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RenamePage extends StatefulWidget {
  const _RenamePage({required this.initial});

  final String initial;

  @override
  State<_RenamePage> createState() => _RenamePageState();
}

class _RenamePageState extends State<_RenamePage> {
  late final _ctl = TextEditingController(text: widget.initial);
  bool _tried = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = _ctl.text.trim();
    final bad = name.length < 2 || name.length > 120;
    return FormPage(
      title: l.lawyerAssistRecRename,
      dirty: name != widget.initial.trim(),
      confirmKey: const ValueKey('recording-rename-save'),
      confirmLabel: l.commonSave,
      onConfirm: () {
        setState(() => _tried = true);
        if (!bad) Navigator.of(context).pop(name);
      },
      children: [
        FormInput(
          key: const ValueKey('recording-rename'),
          label: l.lawyerAssistRecName,
          controller: _ctl,
          required: true,
          autofocus: true,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          error: _tried && bad ? l.lawyerAssistTemplateErrName : null,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

/// Eski versiya matni (faqat o'qish).
class _VersionPage extends ConsumerWidget {
  const _VersionPage({required this.id, required this.version});

  final String id;
  final int version;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: FormBarTitle(l.lawyerAssistRecVersion(version))),
      body: switch (ref.watch(recordingVersionProvider((id, version)))) {
        AsyncValue(:final value?) => ListView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
          children: [
            AppCard(child: SelectableText(value, style: Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.5))),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(recordingVersionProvider((id, version))),
        ),
        _ => const Padding(padding: EdgeInsets.all(16), child: Skeleton(height: 200, radius: 20)),
      },
    );
  }
}
