import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_approval.dart';
import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/agent/client_update_draft.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/loading_view.dart';
import 'package:tezkor_himoya_app/core/widgets/section_header.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'agent_labels.dart';

/// Agent amalini tasdiqlash (MD §5.4, kdoc §5): agent nima qilmoqchi, aniq matn va ma'lumot (`payload`), kimga
/// ko'rinishi, qachongacha. Pastda [Rad etish] [Tasdiqlash]. Ilova hech narsani o'zi tasdiqlamaydi; qaror ko'rilgan
/// obyektning `payload_hash` i bilan yuboriladi, kanal — `in_app`.
///
/// Mijozga xabar (`agent.client_message.send`) tasdiqlashida `payload` da faqat qoralama id'si va xeshi bor: matn
/// qoralamadan o'qiladi (`GET /agent/client-updates/drafts/{id}`) va [Tasdiqlash] faqat aynan shu matn ko'rinib
/// turganda ochiq (qoralama hali `draft`, xeshi `payload.content_hash` bilan bir xil). O'qib bo'lmasa — faqat
/// [Rad etish]: ko'rilmagan matn mijozga ketmaydi.
class AgentApprovalScreen extends ConsumerStatefulWidget {
  const AgentApprovalScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AgentApprovalScreen> createState() => _AgentApprovalScreenState();
}

class _AgentApprovalScreenState extends ConsumerState<AgentApprovalScreen> {
  bool? _busy;

  /// Qarordan keyingi obyekt (ro'yxatni qayta o'qimasdan ko'rsatiladi).
  AgentApproval? _decided;

  bool _leaving = false;

  /// Yordamchi bu hisobga yopiq (pilotda emas, o'chirildi — kd2.md §1): sahifa hech narsa demay yopiladi.
  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  Future<void> _decide(AgentApproval a, {required bool approve}) async {
    final l = AppLocalizations.of(context);
    if (!approve) {
      final ok = await confirmDialog(
        context,
        title: l.agentRejectTitle,
        message: l.agentRejectText,
        confirmLabel: l.agentReject,
        danger: true,
      );
      if (!ok || !mounted) return;
    }
    setState(() => _busy = approve);
    try {
      final next = await ref.read(agentApiProvider).decide(a, approve: approve);
      if (!mounted) return;
      setState(() => _decided = next);
      ref
        ..invalidate(agentPendingApprovalsProvider)
        ..invalidate(agentAnalyticsProvider);
      if (next.status == 'executed') showSnack(context, l.agentApprovalExecuted);
      if (next.status == 'rejected') showSnack(context, l.agentApprovalRejected);
    } on ApiError catch (e) {
      if (!mounted) return;
      final refresh = const {
        'approval_already_decided',
        'approval_already_executed',
        'approval_expired',
        'payload_hash_mismatch',
        'payload_changed',
        'approval_integrity_failed',
        'action_forbidden',
      }.contains(e.code);
      if (refresh) {
        setState(() => _decided = null);
        ref
          ..invalidate(agentApprovalProvider(widget.id))
          ..invalidate(agentPendingApprovalsProvider)
          ..invalidate(agentAnalyticsProvider);
        final draftId = _draftIdOf(a);
        if (draftId.isNotEmpty) ref.invalidate(agentClientDraftProvider(draftId));
        final changed = e.code == 'payload_hash_mismatch' || e.code == 'payload_changed';
        showSnack(context, changed ? l.agentApprovalChanged : l.agentApprovalDecided);
      } else {
        showErrorSnack(context, e);
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  /// Mijozga xabar tasdiqlashining qoralama id'si (boshqa turda — bo'sh).
  static String _draftIdOf(AgentApproval a) =>
      a.actionType == _Body.clientMessage ? str(a.payload['draft_id']).trim() : '';

  /// Xabar tasdiqlanishi mumkinmi: qoralama o'qilgan, hali `draft` va aynan tasdiqlanayotgan matn.
  static bool _messageReady(AgentApproval a, ClientUpdateDraft? d) {
    if (d == null || !d.editable) return false;
    final hash = str(a.payload['content_hash']).trim();
    return hash.isEmpty || hash == d.contentHash;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(agentApprovalProvider(widget.id));
    final a = _decided ?? value.value;
    final draftId = a == null ? '' : _draftIdOf(a);
    final message = a != null && a.actionType == _Body.clientMessage;
    final draft = draftId.isEmpty ? null : ref.watch(agentClientDraftProvider(draftId));
    final Widget body;
    if (a != null) {
      body = _Body(
        approval: a,
        message: message,
        draft: draft,
        onRetryDraft: draftId.isEmpty ? null : () => ref.invalidate(agentClientDraftProvider(draftId)),
      );
    } else if (value.hasError) {
      body = ErrorView(error: value.error!, onRetry: () => ref.invalidate(agentApprovalProvider(widget.id)));
    } else if (value.isLoading) {
      body = const LoadingView();
    } else {
      // Yordamchi bu hisobga yopiq (`agentProbe` — null): aytiladigan narsa yo'q.
      _leave();
      body = const SizedBox.shrink();
    }
    final now = DateTime.now();
    final open = a != null && a.pending && !a.expiredAt(now);
    // Mijozga xabar: ko'rinmagan yoki o'zgargan matn tasdiqlanmaydi (rad etish — doim mumkin).
    final approvable = open && (!message || _messageReady(a, draft?.value));
    return Scaffold(
      appBar: AppBar(title: FormBarTitle(l.agentApprovalTitle)),
      body: body,
      bottomNavigationBar: !open
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _DecisionRow(
                reject: WideButton(
                  key: const ValueKey('agent-reject'),
                  label: l.agentReject,
                  kind: WideButtonKind.secondary,
                  busy: _busy == false,
                  onPressed: _busy != null ? null : () => _decide(a, approve: false),
                ),
                approve: WideButton(
                  key: const ValueKey('agent-approve'),
                  label: l.agentApprove,
                  busy: _busy == true,
                  onPressed: _busy != null || !approvable ? null : () => _decide(a, approve: true),
                ),
                labels: (l.agentReject, l.agentApprove),
              ),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.approval, this.message = false, this.draft, this.onRetryDraft});

  final AgentApproval approval;

  /// Mijozga xabar tasdiqlashi: matn [draft] dan.
  final bool message;
  final AsyncValue<ClientUpdateDraft?>? draft;
  final VoidCallback? onRetryDraft;

  static const clientMessage = 'agent.client_message.send';
  static const _artifact = 'agent.artifact.save';
  static const _lawyerDraft = 'agent.lawyer_draft.confirm';

  /// Ichki maydonlar (id, xesh, matn) — qatorlarda ko'rsatilmaydi.
  static const _hidden = {'content', 'final_content', 'text', 'body_text', 'title', 'request_id'};

  static String _entity(AppLocalizations l, String type) => switch (type) {
    'service_order' || 'marketplace_order' || 'order' => l.agentApprovalEntityOrder,
    'legal_case' || 'case' => l.agentApprovalEntityCase,
    _ => '',
  };

  /// Qiymat matni: sana — mahalliy vaqt, ro'yxat/obyekt — ixcham JSON.
  static String _value(Object? v) {
    if (v is Map || v is List) {
      try {
        return jsonEncode(v);
      } catch (_) {
        return str(v);
      }
    }
    final text = str(v).trim();
    final date = RegExp(r'^\d{4}-\d{2}-\d{2}T').hasMatch(text) ? dateOf(text) : null;
    return date != null ? formatDateTime(date) : text;
  }

  /// Tafsilot qatorlari: ma'lum amallarda — ilova tilidagi nomlar (id va xeshlarsiz), noma'lumida — `payload` ning
  /// o'zi (backend talabi: noma'lum turda xulosa, xavf va xom ma'lumot).
  static List<(String, String)> details(
    AppLocalizations l,
    AgentApproval a, {
    ClientUpdateDraft? draft,
    String Function(String)? server,
  }) {
    final p = a.payload;
    String text(String s) => server == null ? s : server(s);
    switch (a.actionType) {
      case _artifact:
        // Qoralama turi — bosh kartada ([AgentLabels.summaryOf]).
        final entity = _entity(l, str(p['entity_type']).trim());
        return [if (entity.isNotEmpty) (l.agentApprovalLinked, entity)];
      case _lawyerDraft:
        final note = str(p['note']).trim();
        return [if (note.isNotEmpty) (l.agentApprovalNote, text(note))];
      case clientMessage:
        if (draft == null) return const [];
        return [
          (l.agentUpdateLanguage, AgentLabels.lang(l, draft.language)),
          (l.agentUpdateTone, AgentLabels.tone(l, draft.tone)),
        ];
    }
    return [
      for (final e in p.entries)
        if (!_hidden.contains(e.key) && !e.key.endsWith('_hash') && _value(e.value).isNotEmpty)
          (e.key.replaceAll('_', ' '), _value(e.value)),
    ];
  }

  /// Bajarilmagan amal sababi (`result.error`).
  static String failure(AppLocalizations l, String code) => switch (code) {
    'draft_stale' || 'content_hash_mismatch' || 'draft_expired' || 'client_changed' => l.agentApprovalFailedStale,
    'platform_contact_blocked' => l.agentApprovalFailedContact,
    'chat_room_missing' || 'client_missing' => l.agentUpdateNoChat,
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final a = approval;
    final now = DateTime.now();
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final d = draft?.value;
    final rows = details(l, a, draft: d, server: (s) => serverText(context, s));
    final reason = a.failed ? failure(l, a.error) : '';
    final status = switch (a.status) {
      'executed' => (AppIcons.checkCircle, l.agentApprovalExecuted, cs.primary),
      'rejected' => (AppIcons.cancel, l.agentApprovalRejected, cs.onSurfaceVariant),
      _ when a.failed => (
        AppIcons.warning,
        reason.isEmpty ? l.agentApprovalFailed : '${l.agentApprovalFailed} $reason',
        cs.error,
      ),
      _ when a.expiredAt(now) => (AppIcons.timerOff, l.agentApprovalExpired, cs.onSurfaceVariant),
      _ when !a.pending => (AppIcons.info, l.agentApprovalDecided, cs.onSurfaceVariant),
      _ => null,
    };
    // Mijozga xabar hali kutilayotgan bo'lsa: nega tasdiqlab bo'lmasligi.
    final hash = str(a.payload['content_hash']).trim();
    final gate = !message || status != null || draft == null || draft!.isLoading
        ? null
        : d == null
        ? (AppIcons.warning, l.agentApprovalMessageUnreadable, true)
        : d.status == 'sent' || d.status == 'sending'
        ? (AppIcons.info, l.agentApprovalMessageSent, false)
        : !d.editable || (hash.isNotEmpty && hash != d.contentHash)
        ? (AppIcons.warning, l.agentApprovalMessageChanged, false)
        : null;
    final content = message ? (d?.body.trim() ?? '') : a.content;
    var i = 0;
    Widget enter(Widget w) => FadeSlideIn(
      delay: Duration(milliseconds: 40 * i++),
      child: w,
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        enter(
          FormHeadCard(
            key: const ValueKey('agent-approval-head'),
            title: AgentLabels.action(l, a.actionType),
            subtitle: switch (AgentLabels.summaryOf(l, a)) {
              '' => '',
              final summary => serverText(context, summary),
            },
            icon: AgentLabels.actionIcon(a.actionType),
          ),
        ),
        const SizedBox(height: 16),
        enter(
          AppCard(
            key: const ValueKey('agent-approval-risk'),
            child: Row(
              children: [
                IconTile(
                  icon: a.external ? AppIcons.shieldWarning : AppIcons.shieldCheck,
                  color: a.external ? cs.error : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.external ? l.agentApprovalRiskExternal : l.agentApprovalRiskDraft,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (a.pending && a.expiresAt != null && !a.expiredAt(now)) ...[
                        const SizedBox(height: 2),
                        Text(l.agentApprovalUntil(AgentLabels.when(a.expiresAt!)), style: muted),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final note in [
          if (status != null) (status.$1, status.$2, status.$3, 'agent-approval-status'),
          if (gate != null) (gate.$1, gate.$2, gate.$3 ? cs.error : cs.onSurfaceVariant, 'agent-approval-gate'),
        ]) ...[
          const SizedBox(height: 12),
          enter(
            AppCard(
              key: ValueKey(note.$4),
              child: Row(
                children: [
                  IconTile(icon: note.$1, color: note.$3),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(note.$2, style: theme.textTheme.bodyMedium?.copyWith(color: note.$3)),
                  ),
                ],
              ),
            ),
          ),
          if (note.$4 == 'agent-approval-gate' && d == null && onRetryDraft != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const ValueKey('agent-approval-draft-retry'),
                onPressed: onRetryDraft,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(l.commonRetry),
              ),
            ),
        ],
        if (message && draft != null && draft!.isLoading && d == null) ...[
          const SizedBox(height: 24),
          const Skeleton(height: 120, radius: 20),
        ] else if (content.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionHeader(
            title: message ? l.agentApprovalMessage : (a.title.isNotEmpty ? a.title : l.agentApprovalContent),
          ),
          enter(
            AppCard(
              key: const ValueKey('agent-approval-content'),
              child: SelectableText(content, style: theme.textTheme.bodyMedium),
            ),
          ),
        ],
        if (rows.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionHeader(title: l.agentApprovalDetails),
          enter(
            AppCard(
              key: const ValueKey('agent-approval-details'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (k, v) in rows)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k, style: muted),
                          Text(v, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// [Rad etish] [Tasdiqlash] — sig'sa yonma-yon teng, sig'masa (tor ekran, katta matn) ustma-ust, asosiysi tepada.
/// `EvenActions` emas: [WideButton] ichida `LayoutBuilder` bor (o'lchab bo'lmaydi).
class _DecisionRow extends StatelessWidget {
  const _DecisionRow({required this.reject, required this.approve, required this.labels});

  final Widget reject;
  final Widget approve;
  final (String, String) labels;

  static const _gap = 8.0;

  static bool _fits(BuildContext context, String label, double width) {
    final theme = Theme.of(context);
    final style =
        theme.filledButtonTheme.style?.textStyle?.resolve(const <WidgetState>{}) ?? theme.textTheme.labelLarge;
    final p = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = p.width;
    p.dispose();
    return w + 40 <= width;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final half = (c.maxWidth - _gap) / 2;
      if (!_fits(context, labels.$1, half) || !_fits(context, labels.$2, half)) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            approve,
            const SizedBox(height: _gap),
            reject,
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: reject),
          const SizedBox(width: _gap),
          Expanded(child: approve),
        ],
      );
    },
  );
}
