import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import '../lawyer_assist_api.dart';
import '../lawyer_assist_models.dart';
import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';
import 'assist_widgets.dart';

/// «Yozuv yuklash» (MD §3): audio fayl (≤ 100 MB), mijoz (platformadagi), sarlavha, suhbat tili va MAJBURIY
/// rozilik — belgilanmasa yuborilmaydi. Yuklangach yozuv qaytadi; matnga aylantirish backendda boshlanadi.
class RecordingUploadPage extends ConsumerStatefulWidget {
  const RecordingUploadPage({super.key, this.clientId = '', this.clientName = ''});

  final String clientId;
  final String clientName;

  @override
  ConsumerState<RecordingUploadPage> createState() => _RecordingUploadPageState();
}

class _RecordingUploadPageState extends ConsumerState<RecordingUploadPage> {
  final _title = TextEditingController();
  PickedAudio? _file;
  late String _client = widget.clientId;
  late String _lang = ref.read(langCodeProvider) == 'ru' ? 'ru' : 'uz';
  bool _consent = false;
  bool _busy = false;
  bool _done = false;
  bool _tried = false;
  double _progress = 0;
  String _error = '';
  LawyerRecording? _saved;
  CancelToken? _cancel;

  @override
  void dispose() {
    _cancel?.cancel();
    _title.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final f = await ref.read(recordingFilePickerProvider)();
    if (f == null || !mounted) return;
    setState(() {
      _file = f;
      _error = f.size > LawyerAssistApi.maxUploadBytes ? AppLocalizations.of(context).lawyerAssistRecErrTooLarge : '';
    });
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    setState(() => _tried = true);
    final f = _file;
    if (f == null || !_consent) return;
    if (f.size > LawyerAssistApi.maxUploadBytes) {
      setState(() => _error = l.lawyerAssistRecErrTooLarge);
      return;
    }
    final cancel = _cancel = CancelToken();
    setState(() {
      _busy = true;
      _error = '';
      _progress = 0;
    });
    try {
      final r = await ref
          .read(lawyerAssistApiProvider)
          .upload(
            path: f.path,
            fileName: f.name,
            consent: _consent,
            clientId: _client,
            title: _title.text,
            language: _lang,
            cancel: cancel,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      if (!mounted) return;
      _saved = r;
      setState(() {
        _busy = false;
        _done = true;
      });
    } catch (e) {
      if (!mounted || cancel.isCancelled) return;
      setState(() {
        _busy = false;
        _error = assistErrorText(context, e);
      });
    }
  }

  static String _size(int bytes) {
    if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / 1024).ceil()} KB';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final clients = widget.clientId.isNotEmpty ? null : ref.watch(assistClientsProvider).value;
    final f = _file;
    return FormPage(
      title: l.lawyerAssistRecUpload,
      icon: AppIcons.waveform,
      lead: l.lawyerAssistRecLead,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(_saved),
      error: _error,
      dirty: f != null || _title.text.trim().isNotEmpty,
      confirmKey: const ValueKey('recording-upload-send'),
      confirmLabel: l.lawyerAssistRecUpload,
      confirmIcon: AppIcons.upload,
      onConfirm: _busy ? null : () => unawaited(_send()),
      children: [
        FormLabeled(
          label: l.lawyerAssistRecFile,
          required: true,
          error: _tried && f == null ? l.lawyerAssistRecErrFile : '',
          child: Semantics(
            button: true,
            child: InkWell(
              key: const ValueKey('recording-upload-file'),
              borderRadius: BorderRadius.circular(14),
              onTap: _busy ? null : () => unawaited(_pick()),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(f == null ? AppIcons.upload : AppIcons.waveformFill, size: 22, color: cs.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: f == null
                          ? Text(
                              l.lawyerAssistRecPickFile,
                              style: theme.textTheme.bodyLarge!.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f.name, style: theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                                Text(
                                  _size(f.size),
                                  style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                    ),
                    if (f != null) Icon(AppIcons.edit, size: 18, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
        ),
        FormSelect<String>(
          key: const ValueKey('recording-upload-client'),
          label: l.lawyerAssistRecClient,
          value: _client,
          options: widget.clientId.isNotEmpty
              ? [
                  SelectOption(
                    value: widget.clientId,
                    label: widget.clientName.isEmpty ? widget.clientId : widget.clientName,
                  ),
                ]
              : [
                  SelectOption(value: '', label: l.lawyerAssistRecClientNone),
                  for (final c in clients ?? const <({String id, String name})>[])
                    SelectOption(value: c.id, label: c.name),
                ],
          onChanged: widget.clientId.isNotEmpty ? null : (v) => setState(() => _client = v),
        ),
        FormInput(
          key: const ValueKey('recording-upload-title'),
          label: l.lawyerAssistRecName,
          controller: _title,
          hint: l.lawyerAssistRecNameHint,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
        ),
        FormSelect<String>(
          key: const ValueKey('recording-upload-language'),
          label: l.lawyerAssistRecLanguage,
          value: _lang,
          options: [
            for (final c in const ['uz', 'ru', 'auto']) SelectOption(value: c, label: AssistLabels.language(l, c)),
          ],
          onChanged: (v) => setState(() => _lang = v),
        ),
        FormSwitch(
          key: const ValueKey('recording-upload-consent'),
          label: l.lawyerAssistRecConsent,
          subtitle: l.lawyerAssistRecConsentNote,
          icon: AppIcons.shieldCheck,
          value: _consent,
          onChanged: _busy ? null : (v) => setState(() => _consent = v),
        ),
        if (_tried && !_consent) FormErrorNote(l.lawyerAssistRecConsentNote),
        if (_busy) AssistBusy(text: l.lawyerAssistRecUploading((_progress * 100).round())),
      ],
    );
  }
}
