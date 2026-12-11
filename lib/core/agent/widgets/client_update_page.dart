import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import '../agent_api.dart';
import '../agent_providers.dart';
import '../client_update_draft.dart';

/// Mijozga holat xabari (kdoc §7, MD §10.8; advokat buyurtma sahifasining «Holat xabari» amali). Ikki qadam:
/// 1) ohang, til va "keyingi qadam" → «Xabarni tayyorlash» (`POST /agent/client-updates/drafts`);
/// 2) tayyor matn — tahrirlanadi (10–2000 belgi; o'zgarsa `PATCH`, yangi `content_hash`) → «Chatga yuborish»
///    (`…/send {approved: true, content_hash}` — aynan ko'rilgan matn).
/// Holat o'zgargan (`draft_stale`, `content_hash_mismatch`, `client_changed`) — birinchi qadamga, qaytadan
/// tayyorlash; qoralama endi tahrirlanmasa (`draft_not_editable`/`draft_not_sendable`) — u qayta o'qiladi: yuborilgan
/// bo'lsa — tayyor. Yuborilmay chiqilsa qoralama bekor qilinadi (`…/discard`). "Keyingi qadam" faqat buyurtmaga
/// bog'langan ish ([caseId]) bo'lsa (backend uni ishdan oladi). Natija: true — yuborildi.
Future<bool> showClientUpdatePage(BuildContext context, {required String orderId, String caseId = ''}) async {
  final sent = await openFormPage<bool>(
    context,
    builder: (_) => ClientUpdatePage(orderId: orderId, caseId: caseId),
  );
  return sent ?? false;
}

class ClientUpdatePage extends ConsumerStatefulWidget {
  const ClientUpdatePage({super.key, required this.orderId, this.caseId = ''});

  final String orderId;
  final String caseId;

  static const minLength = 10;
  static const maxLength = 2000;

  /// `sending` (backend hali yubormoqda) — shuncha marta, oralig'i [settleGap], qayta o'qiladi.
  static const settleTries = 4;
  static const settleGap = Duration(seconds: 2);

  @override
  ConsumerState<ClientUpdatePage> createState() => _ClientUpdatePageState();
}

class _ClientUpdatePageState extends ConsumerState<ClientUpdatePage> {
  String _tone = 'neutral';
  late String _lang = Localizations.localeOf(context).languageCode == 'ru' ? 'ru' : 'uz';
  bool _next = true;
  ClientUpdateDraft? _draft;
  final _text = TextEditingController();
  bool _busy = false;
  bool _done = false;
  String _error = '';
  String _fieldError = '';

  /// Yopilishda ham kerak (`dispose` da `ref` ishlatib bo'lmaydi).
  late final AgentApi _api;

  static const _stale = {'draft_stale', 'content_hash_mismatch', 'draft_expired', 'client_changed'};

  @override
  void initState() {
    super.initState();
    _api = ref.read(agentApiProvider);
  }

  @override
  void dispose() {
    _discard();
    _text.dispose();
    super.dispose();
  }

  void _discard() {
    final d = _draft;
    if (d == null || _done || !d.editable) return;
    _draft = null;
    unawaited(_api.discardClientUpdate(d.id).catchError((_) {}));
  }

  String _errorOf(Object e) {
    final l = AppLocalizations.of(context);
    if (e is ApiError) {
      switch (e.code) {
        case 'draft_stale' || 'content_hash_mismatch' || 'draft_expired' || 'client_changed':
          return l.agentUpdateStale;
        case 'chat_room_missing' || 'client_missing':
          return l.agentUpdateNoChat;
      }
    }
    return errorText(context, e);
  }

  Future<void> _prepare() async {
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final d = await _api.createClientUpdate(
        orderId: widget.orderId,
        caseId: widget.caseId,
        language: _lang,
        tone: _tone,
        includeNextAction: _next,
      );
      if (!mounted) return;
      setState(() {
        _draft = d;
        _text.text = d.body;
        _fieldError = '';
      });
    } catch (e) {
      if (mounted) setState(() => _error = _errorOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final first = _draft;
    if (first == null) return;
    var d = first;
    if (!d.editable) {
      // Hali yuborilmoqda: tugma faqat holatni qayta tekshiradi — matn o'zgarmaydi, qayta yuborilmaydi.
      setState(() {
        _busy = true;
        _error = '';
      });
      await _settle(d);
      if (mounted) setState(() => _busy = false);
      return;
    }
    final text = _text.text.trim();
    if (text.length < ClientUpdatePage.minLength) {
      setState(() => _fieldError = l.agentUpdateTooShort);
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
      _fieldError = '';
    });
    final api = _api;
    try {
      if (text != d.body.trim()) {
        d = await api.editClientUpdate(d.id, text);
        if (!mounted) return;
        _draft = d;
      }
      await api.sendClientUpdate(d);
      if (!mounted) return;
      setState(() => _done = true);
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.code == 'draft_not_editable' || e.code == 'draft_not_sendable') {
        // Qayta o'qish tugaguncha sahifa band (tugmalar va "orqaga" yopiq).
        await _settle(d);
        return;
      }
      final stale = _stale.contains(e.code);
      setState(() {
        _error = _errorOf(e);
        if (stale) _draft = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = _errorOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Qoralama endi tahrirlanmaydi yoki yuborilmaydi (oldingi yuborishning javobi yo'qolgan bo'lishi mumkin): holati
  /// qayta o'qiladi. Faqat `sent` — tayyor. `sending` — backend hali yubormoqda: [ClientUpdatePage.settleGap] dan
  /// keyin yana o'qiladi; yuborish o'tmasa backend qoralamani `draft` ga qaytaradi — matn joyida, yana yuborish
  /// mumkin. Uzoq `sending` — "hali yuborilmoqda" (yuborish tugmasi yana tekshiradi). Boshqa holat yoki o'qib
  /// bo'lmadi — birinchi qadamga.
  Future<void> _settle(ClientUpdateDraft d) async {
    final l = AppLocalizations.of(context);
    try {
      for (var i = 0; i < ClientUpdatePage.settleTries; i++) {
        if (i > 0) {
          await Future<void>.delayed(ClientUpdatePage.settleGap);
          if (!mounted) return;
        }
        final fresh = await _api.clientUpdate(d.id);
        if (!mounted) return;
        switch (fresh.status) {
          case 'sent':
            setState(() => _done = true);
            return;
          case 'draft':
            setState(() {
              _draft = fresh;
              _error = l.agentUpdateNotSent;
            });
            return;
          case 'sending':
            if (i < ClientUpdatePage.settleTries - 1) continue;
            setState(() {
              _draft = fresh;
              _error = l.agentUpdateStillSending;
            });
            return;
        }
        break;
      }
    } catch (_) {
      // O'qib bo'lmadi — qaytadan tayyorlash.
    }
    if (!mounted) return;
    setState(() {
      _draft = null;
      _error = l.agentUpdateStale;
    });
  }

  /// Orqaga: matn tahrirlangan bo'lsa — avval so'raladi, keyin birinchi qadamga (qoralama bekor qilinadi).
  bool _back() {
    final d = _draft;
    // Yuborilayotgan qoralamaga tegilmaydi — sahifa yopiladi.
    if (d == null || _busy || !d.editable) return false;
    if (_text.text.trim() != d.body.trim()) {
      unawaited(() async {
        if (!await showDiscardSheet(context) || !mounted) return;
        _discard();
        setState(() => _error = '');
      }());
      return true;
    }
    _discard();
    setState(() => _error = '');
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = ref.watch(clientUpdateOptionsProvider).value ?? const ClientUpdateOptions();
    final d = _draft;
    String tone(String t) => switch (t) {
      'warm' => l.agentToneWarm,
      'formal' => l.agentToneFormal,
      'brief' => l.agentToneBrief,
      _ => l.agentToneNeutral,
    };
    String lang(String c) => c == 'ru' ? l.agentLangRu : l.agentLangUz;
    final langs = options.languages.where((c) => c == 'uz' || c == 'ru').toList();
    return FormPage(
      title: l.agentUpdateTitle,
      icon: AppIcons.duoChatText,
      lead: l.agentUpdateLead,
      steps: null,
      contentKey: d == null ? 'settings' : 'text',
      confirmKey: const ValueKey('client-update-confirm'),
      confirmLabel: d == null ? l.agentUpdatePrepare : l.agentUpdateSend,
      onConfirm: _busy ? null : (d == null ? _prepare : _send),
      busy: _busy,
      done: _done,
      onDone: () {
        showSnack(context, l.agentUpdateSent);
        Navigator.of(context).pop(true);
      },
      error: _error,
      // Yuborilayotgan qoralamada yo'qotiladigan narsa yo'q: "orqaga" — sahifa yopiladi, oyna so'ralmaydi.
      dirty: d != null && d.editable && !_done,
      onBack: _back,
      children: d == null
          ? [
              FormSelect<String>(
                key: const ValueKey('client-update-tone'),
                label: l.agentUpdateTone,
                value: _tone,
                options: [for (final t in options.tones) SelectOption(value: t, label: tone(t))],
                onChanged: _busy ? null : (v) => setState(() => _tone = v),
              ),
              if (langs.length > 1)
                FormSelect<String>(
                  key: const ValueKey('client-update-lang'),
                  label: l.agentUpdateLanguage,
                  value: langs.contains(_lang) ? _lang : langs.first,
                  options: [for (final c in langs) SelectOption(value: c, label: lang(c))],
                  onChanged: _busy ? null : (v) => setState(() => _lang = v),
                ),
              // "Keyingi qadam" ishdan olinadi: bog'langan ish bo'lmasa kalit hech narsani o'zgartirmaydi — yo'q.
              if (widget.caseId.isNotEmpty)
                FormSwitch(
                  key: const ValueKey('client-update-next'),
                  label: l.agentUpdateNextStep,
                  value: _next,
                  onChanged: _busy ? null : (v) => setState(() => _next = v),
                ),
            ]
          : [
              FormInput(
                key: const ValueKey('client-update-text'),
                label: l.agentUpdateText,
                controller: _text,
                minLines: 6,
                maxLines: 14,
                maxLength: ClientUpdatePage.maxLength,
                // Yuborilayotgan qoralama tahrirlanmaydi (tahrir jim tashlanib, asl matn ketardi).
                enabled: !_busy && !_done && d.editable,
                textCapitalization: TextCapitalization.sentences,
                error: _fieldError.isEmpty ? null : _fieldError,
                helper: d.expiresAt == null ? null : l.agentUpdateUntil(formatDateTime(d.expiresAt)),
                onChanged: (_) {
                  if (_fieldError.isNotEmpty) setState(() => _fieldError = '');
                },
              ),
            ],
    );
  }
}
