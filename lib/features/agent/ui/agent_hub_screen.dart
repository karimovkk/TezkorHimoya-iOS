import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_approval.dart';
import 'package:tezkor_himoya_app/core/agent/agent_insights.dart';
import 'package:tezkor_himoya_app/core/agent/agent_outreach.dart';
import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/lawyer_assist/lawyer_assist_providers.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_ask_field.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/hint_fit.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/menu_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';
import 'package:tezkor_himoya_app/core/widgets/section_header.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_window.dart';

import 'agent_labels.dart';

/// «AI yordamchi» (MD `kdoc.md`, 2026-12-07): tepada glifli bosh va «Ovoz bilan gaplashish», keyin faqat yoqilgan
/// bo'limlar — tasdiqlashlar, holat, reyting maslahatlari, agent qo'ng'iroqlari, sozlamalar va o'qitishga rozilik.
/// O'chiq bo'lim (server bayrog'i) chizilmaydi; hech biri yoqilmagan bo'lsa sahifaga kirish nuqtasi ham yo'q.
class AgentHubScreen extends ConsumerWidget {
  const AgentHubScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(agentAnalyticsProvider)
      ..invalidate(agentPendingApprovalsProvider)
      ..invalidate(ratingAdviceProvider)
      ..invalidate(agentCallsProvider)
      ..invalidate(outreachSettingsProvider)
      ..invalidate(trainingConsentProvider)
      ..invalidate(agentBriefingTodayProvider)
      ..invalidate(agentVoiceInfoProvider)
      ..invalidate(agentChatOffProvider)
      ..invalidate(replyOptionsProvider)
      ..invalidate(intakeOptionsProvider)
      ..invalidate(recordingsOpenProvider);
    await ref.read(agentAnalyticsProvider.future).catchError((_) => null);
  }

  /// Ovozli seansdan qaytgach — u yerda tasdiqlangan, rad etilgan yoki javob berilgan narsalar yangilanadi.
  static Future<void> _openVoice(BuildContext context, WidgetRef ref, String route) async {
    await context.push(route);
    if (!context.mounted) return;
    ref
      ..invalidate(agentPendingApprovalsProvider)
      ..invalidate(agentAnalyticsProvider)
      ..invalidate(agentCallsProvider);
  }

  /// Kirish kartasini ochadigan tekshiruvlarning hammasi javob berdi va hech biri xato emas: internet yo'q yoki
  /// vaqtincha xato bo'lsa sahifa yopilmaydi (o'z xatosini ko'rsatadi) — yopiq deb faqat backend aytsa.
  static bool _settled(WidgetRef ref) => [
    ref.watch(agentVoiceInfoProvider),
    ref.watch(agentChatAvailableProvider),
    ref.watch(agentAnalyticsProvider),
    ref.watch(outreachSettingsProvider),
    ref.watch(trainingConsentProvider),
    ref.watch(replyOptionsProvider),
    ref.watch(intakeOptionsProvider),
    ref.watch(recordingsOpenProvider),
  ].every((v) => v.hasValue && !v.isLoading && !v.hasError);

  /// Agent oynasi (yagona — har sahifadagi suzuvchi shar bilan bir xil): [ask] — darhol yuboriladigan savol,
  /// [voice] — ovozli suhbat. Oyna yopilgach tasdiqlashlar va holat qayta o'qiladi (oyna xosti).
  static void _openWindow(WidgetRef ref, {String ask = '', bool voice = false}) =>
      ref.read(agentWindowProvider.notifier).open(ask: ask, voice: voice);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Yordamchi shu hisobga yopiq (pilotda emas, o'chirildi — kd2.md §1; eski bildirishnoma bilan ochilgan bo'lsa
    // ham): tekshiruvlar tugagach sahifa hech narsa demay yopiladi. Faqat o'zi ko'rinib turganda — ustidagi sahifa
    // (ovozli seans, suhbat) o'zi yopiladi.
    final route = ModalRoute.of(context);
    if (!ref.watch(agentHubVisibleProvider) && _settled(ref) && (route?.isCurrent ?? false)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && (route?.isCurrent ?? false)) Navigator.of(context).maybePop();
      });
    }
    final voice = ref.watch(agentVoiceInfoProvider).value;
    final chat = ref.watch(agentChatAvailableProvider).value == true;
    final approvals = ref.watch(agentPendingApprovalsProvider);
    final analytics = ref.watch(agentAnalyticsProvider);
    final advice = ref.watch(ratingAdviceProvider).value;
    final calls = ref.watch(agentCallsProvider);
    final settings = ref.watch(outreachSettingsProvider);
    final consent = ref.watch(trainingConsentProvider);
    final briefingOn = settings.value?.briefingOptIn ?? false;
    final briefing = briefingOn ? ref.watch(agentBriefingTodayProvider).value : null;
    final bottom = MediaQuery.paddingOf(context).bottom;

    final children = <Widget>[
      FormHeadCard(key: const ValueKey('agent-hub-head'), title: '', subtitle: l.agentHubLead, icon: AppIcons.duoRobot),
      // Matnli suhbat: savol yozilsa — darhol yuboriladi, bo'sh maydon belgisi — tayyor savollar bilan sahifa.
      if (chat) ...[
        const SizedBox(height: 16),
        AiAskField(
          key: const ValueKey('agent-chat-field'),
          hints: HintFit.variants(l.agentChatHints),
          onSubmit: (q) => _openWindow(ref, ask: q),
          onOpen: () => _openWindow(ref),
        ),
      ],
      if (voice != null) ...[
        SizedBox(height: chat ? 12 : 16),
        WideButton(
          key: const ValueKey('agent-voice-start'),
          label: l.agentVoiceStart,
          icon: AppIcons.micFill,
          onPressed: () => _openWindow(ref, voice: true),
        ),
      ],
      ..._tools(context, ref, l),
      ..._approvals(context, ref, l, approvals),
      if (briefing != null && !briefing.isEmpty)
        ..._briefing(context, ref, l, briefing, listen: voice?.briefing ?? false),
      if (analytics.value case final a?) ..._status(context, ref, l, a),
      if (advice != null && advice.ok && !advice.isEmpty) ..._advice(context, l, advice),
      ..._calls(context, ref, l, calls),
      if (settings.value case final s?) ..._settings(context, ref, l, s),
      if (consent.value != null) ...[const SizedBox(height: 24), _TrainingCard(key: const ValueKey('agent-training'))],
    ];

    return Scaffold(
      appBar: AppBar(title: FormBarTitle(l.agentTitle)),
      body: RefreshIndicator.adaptive(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottom),
          children: [
            for (var i = 0; i < children.length; i++)
              FadeSlideIn(
                delay: Duration(milliseconds: 30 * math.min(i, 10)),
                child: children[i],
              ),
          ],
        ),
      ),
    );
  }

  /// Advokat vositalari (MD `LexGo_Lawyer_AI_Mobile.md`): faqat yoqilganlari — javob shablonlari, mijozga
  /// savollar, yozuv matnlari.
  List<Widget> _tools(BuildContext context, WidgetRef ref, AppLocalizations l) {
    final rows = [
      if (replyAssistOpen(ref))
        MenuTile(
          key: const ValueKey('agent-tool-templates'),
          icon: AppIcons.chatText,
          title: l.lawyerAssistTemplatesTitle,
          onTap: () => context.push(Routes.assistTemplates),
        ),
      if (intakeOpen(ref))
        MenuTile(
          key: const ValueKey('agent-tool-intake'),
          icon: AppIcons.lightbulb,
          title: l.lawyerAssistIntakeTitle,
          onTap: () => context.push(Routes.assistIntake),
        ),
      if (recordingsOpen(ref))
        MenuTile(
          key: const ValueKey('agent-tool-recordings'),
          icon: AppIcons.waveform,
          title: l.lawyerAssistRecTitle,
          onTap: () => context.push(Routes.assistRecordings),
        ),
    ];
    if (rows.isEmpty) return const [];
    return [const SizedBox(height: 24), SectionHeader(title: l.lawyerAssistToolsTitle), MenuGroup(children: rows)];
  }

  List<Widget> _approvals(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    AsyncValue<List<AgentApproval>?> value,
  ) {
    if (value.hasError && value.value == null) {
      return [
        const SizedBox(height: 24),
        SectionHeader(title: l.agentApprovals),
        ErrorView(error: value.error!, onRetry: () => ref.invalidate(agentPendingApprovalsProvider)),
      ];
    }
    final list = value.value;
    if (list == null) {
      if (!value.isLoading) return const [];
      return [const SizedBox(height: 24), const Skeleton(height: 72, radius: 20)];
    }
    return [
      const SizedBox(height: 24),
      SectionHeader(title: l.agentApprovals),
      if (list.isEmpty)
        _NoteCard(key: const ValueKey('agent-approvals-none'), icon: AppIcons.checkCircle, text: l.agentApprovalsNone)
      else
        MenuGroup(
          children: [
            for (final a in list)
              MenuTile(
                key: ValueKey('agent-approval-${a.id}'),
                icon: AgentLabels.actionIcon(a.actionType),
                title: switch (AgentLabels.summaryOf(l, a)) {
                  '' => AgentLabels.action(l, a.actionType),
                  final summary => serverText(context, summary),
                },
                // Amal nomi sarlavhada bo'lsa (xulosa yo'q) — bu yerda takrorlanmaydi.
                subtitle: switch ([
                  if (AgentLabels.summaryOf(l, a).isNotEmpty) AgentLabels.action(l, a.actionType),
                  if (a.expiresAt != null) l.agentApprovalUntil(AgentLabels.when(a.expiresAt!)),
                ]) {
                  [] => null,
                  final parts => parts.join(' · '),
                },
                onTap: () async {
                  await context.push(Routes.agentApproval(a.id));
                  ref
                    ..invalidate(agentPendingApprovalsProvider)
                    ..invalidate(agentAnalyticsProvider);
                },
              ),
          ],
        ),
    ];
  }

  /// Bugungi brifing (push hali yo'q — ilovada shu yerda o'qiladi): qatorlar, `- ` bandlari nuqtali ro'yxat.
  List<Widget> _briefing(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    AgentBriefing b, {
    required bool listen,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return [
      const SizedBox(height: 24),
      SectionHeader(title: l.agentBriefingToday),
      AppCard(
        key: const ValueKey('agent-briefing-today'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (bullet, text) in b.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: bullet
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8, right: 10),
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                              child: const SizedBox.square(dimension: 6),
                            ),
                          ),
                          Expanded(child: Text(serverText(context, text), style: theme.textTheme.bodyMedium)),
                        ],
                      )
                    : Text(
                        serverText(context, text),
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
              ),
            if (listen) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('agent-briefing-listen'),
                  onPressed: () => _openVoice(context, ref, Routes.agentVoiceFor(briefing: true)),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: Icon(AppIcons.volumeUp, color: cs.primary),
                  label: Text(l.agentBriefingListen),
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _status(BuildContext context, WidgetRef ref, AppLocalizations l, AgentAnalytics a) {
    final lang = ref.watch(langCodeProvider);
    final locale = Localizations.localeOf(context).toString();
    final rating = a.rating;
    final rows = <Widget>[
      if (a.awaitingOrders > 0)
        MenuTile(
          key: const ValueKey('agent-awaiting-pay'),
          icon: AppIcons.handCoins,
          title: l.agentAwaitingPay,
          subtitle: l.agentAwaitingPayValue(a.awaitingOrders, formatSom(a.awaitingAmount, lang)),
        ),
      if (rating != null && rating.ok && rating.overallScore != null)
        MenuTile(
          key: const ValueKey('agent-rating'),
          icon: AppIcons.star,
          title: l.agentRatingNow,
          subtitle: AgentLabels.score(rating.publicRating ?? rating.overallScore!, locale),
        ),
      if (a.scheduledReminders > 0)
        MenuTile(
          key: const ValueKey('agent-reminders'),
          icon: AppIcons.notifications,
          title: l.agentReminders,
          subtitle: '${a.scheduledReminders}',
        ),
    ];
    if (rows.isEmpty) return const [];
    return [const SizedBox(height: 24), SectionHeader(title: l.agentStatus), MenuGroup(children: rows)];
  }

  List<Widget> _advice(BuildContext context, AppLocalizations l, RatingAdvice advice) {
    final locale = Localizations.localeOf(context).toString();
    Widget item(RatingAdviceItem i, {required bool risk}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _AdviceCard(key: ValueKey('agent-advice-${i.key}'), item: i, risk: risk, locale: locale),
    );
    return [
      if (advice.improvements.isNotEmpty) ...[
        const SizedBox(height: 24),
        SectionHeader(title: l.agentAdvice),
        for (final i in advice.improvements.take(3)) item(i, risk: false),
      ],
      if (advice.risks.isNotEmpty) ...[
        const SizedBox(height: 12),
        SectionHeader(title: l.agentAdviceRisks),
        for (final i in advice.risks.take(2)) item(i, risk: true),
      ],
    ];
  }

  List<Widget> _calls(BuildContext context, WidgetRef ref, AppLocalizations l, AsyncValue<List<AgentCall>?> value) {
    final list = value.value;
    if (list == null) return const [];
    return [
      const SizedBox(height: 24),
      SectionHeader(title: l.agentCalls),
      if (list.isEmpty)
        _NoteCard(key: const ValueKey('agent-calls-none'), icon: AppIcons.phoneIncoming, text: l.agentCallsEmpty)
      else
        MenuGroup(
          children: [
            for (final c in list.take(agentCallsShown))
              MenuTile(
                key: ValueKey('agent-call-${c.id}'),
                icon: AgentLabels.ringIcon(c.kind),
                title: AgentLabels.ring(l, c.kind),
                subtitle: [
                  AgentLabels.callState(l, c.state),
                  formatDateTime(c.createdAt),
                ].where((s) => s.isNotEmpty).join(' · '),
                // Hali jiringlayotgan qo'ng'iroq (backend uni 10 daqiqagacha kutadi, oyna 60 s da yopiladi) — shu
                // yerdan javob beriladi: ovozli seans `?call=`.
                onTap: c.answerableAt(DateTime.now())
                    ? () => _openVoice(context, ref, Routes.agentVoiceFor(call: c.id))
                    : null,
              ),
          ],
        ),
    ];
  }

  List<Widget> _settings(BuildContext context, WidgetRef ref, AppLocalizations l, OutreachSettings s) {
    Future<void> save(OutreachSettings next) async {
      try {
        await ref.read(outreachSettingsProvider.notifier).save(next);
        if (next.briefingOptIn != s.briefingOptIn || next.briefingTime != s.briefingTime) {
          ref.invalidate(agentBriefingTodayProvider);
        }
      } catch (e) {
        if (context.mounted) showErrorSnack(context, e);
      }
    }

    List<SelectOption<String>> times(String current) => [
      for (final t in AgentLabels.timesWith(current)) SelectOption(value: t, label: t),
    ];
    final shift = AgentLabels.briefingShift(s.briefingTime, s.quietStart, s.quietEnd);
    final briefingHelper = shift == null
        ? null
        : (shift.isEmpty ? l.agentBriefingNever : l.agentBriefingDelayed(shift));

    return [
      const SizedBox(height: 24),
      SectionHeader(title: l.agentSettings),
      FormCard(
        key: const ValueKey('agent-settings'),
        children: [
          FormSwitch(
            key: const ValueKey('agent-calls-enabled'),
            label: l.agentCallsEnabled,
            subtitle: l.agentCallsEnabledNote,
            icon: AppIcons.phoneIncoming,
            value: s.callsEnabled,
            onChanged: (v) => save(s.copyWith(callsEnabled: v)),
          ),
          FormSelect<String>(
            key: const ValueKey('agent-quiet-start'),
            label: '${l.agentQuiet} · ${l.agentQuietStart}',
            helper: l.agentQuietNote,
            value: s.quietStart,
            options: times(s.quietStart),
            onChanged: (v) => save(s.copyWith(quietStart: v)),
          ),
          FormSelect<String>(
            key: const ValueKey('agent-quiet-end'),
            label: '${l.agentQuiet} · ${l.agentQuietEnd}',
            value: s.quietEnd,
            options: times(s.quietEnd),
            onChanged: (v) => save(s.copyWith(quietEnd: v)),
          ),
          // Brifing kaliti va uning qatorlari — bitta bo'lak: o'chiq bo'lsa ortiqcha oraliq qolmasin.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormSwitch(
                key: const ValueKey('agent-briefing'),
                label: l.agentBriefing,
                subtitle: l.agentBriefingNote,
                icon: AppIcons.sun,
                value: s.briefingOptIn,
                onChanged: (v) => save(s.copyWith(briefingOptIn: v)),
              ),
              MotionSize(
                child: !s.briefingOptIn
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FormSelect<String>(
                              key: const ValueKey('agent-briefing-time'),
                              label: l.agentBriefingTime,
                              helper: briefingHelper,
                              value: s.briefingTime,
                              options: times(s.briefingTime),
                              onChanged: (v) => save(s.copyWith(briefingTime: v)),
                            ),
                            // Ovozli brifing — yordamchi qo'ng'irog'i: qo'ng'iroqlar o'chiq bo'lsa kelmaydi.
                            if (s.callsEnabled) ...[
                              const SizedBox(height: 18),
                              FormSwitch(
                                key: const ValueKey('agent-briefing-voice'),
                                label: l.agentBriefingVoice,
                                subtitle: l.agentBriefingVoiceNote,
                                icon: AppIcons.volumeUp,
                                value: s.briefingVoice,
                                onChanged: (v) => save(s.copyWith(briefingVoice: v)),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          ),
          FormSelect<String>(
            key: const ValueKey('agent-lang'),
            label: l.agentLang,
            value: s.lang.startsWith('ru') ? 'ru' : 'uz',
            options: [
              SelectOption(value: 'uz', label: l.agentLangUz),
              SelectOption(value: 'ru', label: l.agentLangRu),
            ],
            onChanged: (v) => save(s.copyWith(lang: v)),
          ),
        ],
      ),
    ];
  }
}

/// Kichik glifli izoh kartasi (bo'sh ro'yxat o'rnida; yolg'iz suzib yurgan matn emas).
class _NoteCard extends StatelessWidget {
  const _NoteCard({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        children: [
          IconTile(icon: icon, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

/// Reyting maslahati: nom, nima qilish kerak, sababi va ta'siri ("+0,3 ball"). Matnlar backenddan, faqat o'zbekcha.
class _AdviceCard extends StatelessWidget {
  const _AdviceCard({super.key, required this.item, required this.risk, required this.locale});

  final RatingAdviceItem item;
  final bool risk;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final gain = !risk && AgentLabels.shownGain(item.delta)
        ? l.agentAdviceGain(AgentLabels.score(item.delta, locale))
        : '';
    final title = serverText(context, item.title);
    final titleStyle = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    final icon = IconTile(icon: risk ? AppIcons.warning : AppIcons.trendingUp, color: risk ? cs.error : null);
    return AppCard(
      child: LayoutBuilder(
        builder: (context, box) {
          // Sarlavhaning eng uzun so'zi belgi yonida sig'masa (tor ekran, katta matn) — belgi matn ustida.
          final p = TextPainter(
            text: TextSpan(text: title, style: titleStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final word = p.minIntrinsicWidth;
          p.dispose();
          final side = word <= box.maxWidth - 64;
          final text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: titleStyle),
              if (item.action.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(serverText(context, item.action), style: theme.textTheme.bodyMedium),
              ],
              for (final t in [item.reason, item.effect])
                if (t.isNotEmpty) ...[const SizedBox(height: 4), Text(serverText(context, t), style: muted)],
              if (gain.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  gain,
                  style: theme.textTheme.labelLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          );
          if (!side) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [icon, const SizedBox(height: 8), text],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              icon,
              const SizedBox(width: 12),
              Expanded(child: text),
            ],
          );
        },
      ),
    );
  }
}

/// O'qitishga rozilik: kalit, to'liq matn (backend bermaydi — ilovaniki, versiya "1") va qachondan yoqilgani.
class _TrainingCard extends ConsumerWidget {
  const _TrainingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = ref.watch(trainingConsentProvider).value;
    if (c == null) return const SizedBox.shrink();
    final lang = ref.watch(langCodeProvider);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return FormCard(
      children: [
        FormSwitch(
          key: const ValueKey('agent-training-switch'),
          label: l.agentTraining,
          subtitle: l.agentTrainingNote,
          icon: AppIcons.lightbulb,
          value: c.granted,
          onChanged: (v) async {
            try {
              await ref.read(trainingConsentProvider.notifier).set(v);
            } catch (e) {
              if (context.mounted) showErrorSnack(context, e);
            }
          },
        ),
        Text(l.agentTrainingText, style: muted),
        if (c.granted && c.grantedAt != null)
          Text(l.agentTrainingSince(formatLongDate(c.grantedAt, lang)), style: muted)
        else if (!c.granted && c.withdrawnAt != null)
          Text(l.agentTrainingOff(formatLongDate(c.withdrawnAt, lang)), style: muted),
      ],
    );
  }
}
