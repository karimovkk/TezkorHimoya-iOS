import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart' show AgentTarget;
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/contact_guard.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/agent_prefill_note.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import '../doc_request.dart';
import '../doc_request_errors.dart';
import '../doc_request_presets.dart';
import '../doc_requests_controller.dart';

/// Advokat mijozdan hujjat so'raydi (buyurtma sahifasi, "So'ralgan hujjatlar"
/// sahifasi). Muvaffaqiyat — yaratilgan so'rov; yopildi — null.
///
/// To'liq sahifa (2026-12-02 dan pastki oyna emas — [openFormPage]): tepada mijoz kartasi, "Qaysi hujjat kerak?" —
/// tanlash qatori ([FormSelect], 2026-12-03: katta glifli kartalar rad etilgan — "juda katta"; dizayn qoidasi 6):
/// bosilsa pastdan ro'yxat — tayyor nomlar va "Boshqa hujjat" (belgilari bilan); "Boshqa hujjat" — o'z nomi,
/// 120 belgigacha), ixtiyoriy izoh (500 belgi), pastda "So'rov yuborish". Shu
/// mijozdan shu hujjat allaqachon kutilayotgan bo'lsa — izoh va tugma "Yana so'rash". Nom va izohda telefon, havola
/// kabi kontaktlar bo'lsa — yuborilmaydi (nom backend tekshiruvidan o'tmaydi — shu yerda tekshiriladi). So'rov
/// ketayotganda orqaga qaytilmaydi; xato sahifada, yozilganlar saqlanadi. Yuborilgach — tugmada ✓, "So'rov
/// yuborildi" xabari va sahifa yopiladi.
Future<DocRequest?> showDocRequestSheet(
  BuildContext context, {
  required String clientUserId,
  required String clientName,
  String agentTitle = '',
  String agentMessage = '',
  bool byAgent = false,
}) => openFormPage<DocRequest>(
  context,
  builder: (_) => DocRequestSheet(
    clientUserId: clientUserId,
    clientName: clientName,
    agentTitle: agentTitle,
    agentMessage: agentMessage,
    byAgent: byAgent,
  ),
);

/// [showDocRequestSheet] sahifasi (testlar va ko'rinish uchun ochiq).
///
/// AI yordamchi tayyorlagan so'rov ([byAgent], MD §F/I.3 `document_request`): hujjat nomi tayyor nomlardan biriga
/// mos kelsa — o'sha, aks holda «Boshqa hujjat» va nomi; izoh — [agentMessage]; tepada "Agent tayyorladi, tekshirib
/// saqlang". So'rov o'zi yuborilmaydi.
class DocRequestSheet extends ConsumerStatefulWidget {
  const DocRequestSheet({
    super.key,
    required this.clientUserId,
    required this.clientName,
    this.agentTitle = '',
    this.agentMessage = '',
    this.byAgent = false,
  });

  final String clientUserId;
  final String clientName;
  final String agentTitle;
  final String agentMessage;
  final bool byAgent;

  static const titleMax = 120;
  static const noteMax = 500;

  /// "Boshqa hujjat" qiymati (qolganlari — `DocPreset.name`).
  static const other = 'other';

  /// Ro'yxatdagi hamma qiymat, tartibda: to'rtta tayyor nom, keyin "Boshqa hujjat".
  static List<String> get values => [for (final p in DocPreset.values) p.name, other];

  static DocPreset? _presetOf(String value) => DocPreset.values.where((p) => p.name == value).firstOrNull;

  /// Ro'yxatdagi nom (ilova tilida).
  static String labelOf(AppLocalizations l, String value) {
    final p = _presetOf(value);
    return p == null ? l.docRequestsPresetOther : DocRequestPresets.label(l, p);
  }

  /// Ro'yxatdagi belgi.
  static String glyphOf(String value) => DocRequestPresets.glyphFor(_presetOf(value));

  @override
  ConsumerState<DocRequestSheet> createState() => _DocRequestSheetState();
}

class _DocRequestSheetState extends ConsumerState<DocRequestSheet> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  String? _choice;
  bool _busy = false;
  String _titleError = '';
  String _noteError = '';
  String _error = '';
  DocRequest? _done;

  @override
  void initState() {
    super.initState();
    final title = widget.agentTitle.trim();
    if (title.isNotEmpty) {
      final preset = DocRequestPresets.match(title);
      if (preset != null) {
        _choice = preset.name;
      } else {
        _choice = DocRequestSheet.other;
        _title.text = title.length > DocRequestSheet.titleMax ? title.substring(0, DocRequestSheet.titleMax) : title;
      }
    }
    final note = widget.agentMessage.trim();
    if (note.isNotEmpty) {
      _note.text = note.length > DocRequestSheet.noteMax ? note.substring(0, DocRequestSheet.noteMax) : note;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Backendga ketadigan nom: tayyor nom — o'zbekcha, o'zi yozgani — o'zgarishsiz.
  String get _sendTitle {
    final c = _choice;
    if (c == null) return '';
    if (c == DocRequestSheet.other) return _title.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final preset = DocPreset.values.firstWhere((p) => p.name == c);
    return DocRequestPresets.canonical[preset]!;
  }

  /// Shu mijozdan shu nom bilan kutilayotgan so'rov bormi.
  bool _alreadyAsked(List<DocRequest> pending) {
    final t = _sendTitle;
    if (t.isEmpty) return false;
    final want = DocRequestPresets.match(t);
    final norm = t.toLowerCase();
    return pending.any(
      (r) => want != null ? DocRequestPresets.match(r.title) == want : r.title.trim().toLowerCase() == norm,
    );
  }

  void _pick(String v) {
    if (_busy || _done != null) return;
    setState(() {
      _choice = v;
      _titleError = '';
      _error = '';
    });
  }

  Future<void> _send() async {
    if (_busy || _done != null) return;
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    final title = _sendTitle;
    final note = _note.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = l.docRequestsTitleRequired);
      return;
    }
    final titleContacts = chatContacts(title).isNotEmpty;
    final noteContacts = chatContacts(note).isNotEmpty;
    if (titleContacts || noteContacts) {
      setState(() {
        _titleError = titleContacts ? l.commonContactBlocked : '';
        _noteError = noteContacts ? l.commonContactBlocked : '';
        _error = '';
      });
      return;
    }
    setState(() {
      _busy = true;
      _titleError = '';
      _noteError = '';
      _error = '';
    });
    try {
      final r = await ref
          .read(outgoingDocRequestsProvider.notifier)
          .create(clientUserId: widget.clientUserId, title: title, message: note);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _done = r;
      });
    } catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, lang);
      final own = docRequestErrorOf(l, e, op: DocRequestOp.create);
      setState(() {
        _busy = false;
        _titleError = own == null ? (fields['title'] ?? '') : '';
        _noteError = own == null ? (fields['message'] ?? '') : '';
        final quiet = _titleError.isNotEmpty || _noteError.isNotEmpty;
        _error = own ?? (quiet ? '' : (e is ApiError && e.isAborted ? '' : errorText(context, e)));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final done = _done;
    final locked = _busy || done != null;
    final pending = ref.watch(outgoingForClientProvider(widget.clientUserId)).value?.pending ?? const <DocRequest>[];
    final again = _alreadyAsked(pending);
    final name = widget.clientName.trim().isEmpty ? l.docRequestsClient : widget.clientName.trim();
    final other = _choice == DocRequestSheet.other;
    final motion = motionDurationOf(context, const Duration(milliseconds: 220));
    return FormPage(
      title: l.docRequestsAskTitle,
      head: FormHeadCard(icon: AppIcons.duoDocument, title: name, subtitle: l.docRequestsAskLead(name)),
      busy: _busy,
      done: done != null,
      onDone: () {
        showSnack(context, l.docRequestsSent);
        Navigator.of(context).pop(done);
      },
      dirty: _choice != null || _note.text.trim().isNotEmpty,
      error: _error,
      confirmLabel: again ? l.docRequestsAskAgain : l.docRequestsSend,
      onConfirm: _choice == null ? null : _send,
      framed: false,
      children: [
        if (widget.byAgent) AgentPrefillNote(text: l.agentPrefillBanner),
        FormCard(
          gap: 0,
          children: [
            AgentTarget(
              id: 'advocate.document-requests.form.title',
              child: FormSelect<String>(
                key: const ValueKey('doc-request-type'),
                label: l.docRequestsWhich,
                required: true,
                value: _choice,
                placeholder: l.docRequestsPickType,
                prefixIcon: AppIcons.document,
                error: !other && _titleError.isNotEmpty ? _titleError : null,
                onChanged: locked ? null : _pick,
                options: [
                  for (final v in DocRequestSheet.values)
                    SelectOption(
                      value: v,
                      label: DocRequestSheet.labelOf(l, v),
                      leading: TintedGlyph(image: DocRequestSheet.glyphOf(v), size: 24),
                    ),
                ],
              ),
            ),
            MotionSize(
              duration: motion,
              child: other
                  ? Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: FormInput(
                        controller: _title,
                        enabled: !locked,
                        autofocus: true,
                        required: true,
                        // Ko'p qatorli: uzun nom ham, misol (yo'riqnoma) ham kesilmaydi. Hisoblagichsiz
                        // (izoh maydonidagidek) — 120 belgi chegarasi qoladi.
                        minLines: 1,
                        maxLines: 3,
                        inputFormatters: [LengthLimitingTextInputFormatter(DocRequestSheet.titleMax)],
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        label: l.docRequestsTitleLabel,
                        hint: l.docRequestsTitleHint,
                        error: _titleError.isEmpty ? null : _titleError,
                        onChanged: (_) => setState(() {
                          _titleError = '';
                          _error = '';
                        }),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            if (again)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(AppIcons.hourglass, size: 16, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.docRequestsAlreadyAsked,
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        FormCard(
          children: [
            FormInput(
              controller: _note,
              enabled: !locked,
              minLines: 3,
              maxLines: 6,
              // Hisoblagichsiz (izoh qatori butun enni oladi — o'raladi, kesilmaydi); 500 belgi chegarasi qoladi.
              inputFormatters: [LengthLimitingTextInputFormatter(DocRequestSheet.noteMax)],
              textCapitalization: TextCapitalization.sentences,
              label: l.docRequestsNoteLabel,
              hint: l.docRequestsNoteHint,
              // "Ixtiyoriy…" — maydon ostida (katta matnda ham to'liq o'raladi).
              helper: l.docRequestsNoteHelper,
              error: _noteError.isEmpty ? null : _noteError,
              onChanged: (_) => setState(() => _noteError = ''),
            ),
          ],
        ),
      ],
    );
  }
}
