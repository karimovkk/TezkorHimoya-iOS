import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/otp_field.dart';
import 'package:tezkor_himoya_app/core/widgets/otp_timer.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/otp_delivery_method.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/step_up_challenge.dart';
import 'package:tezkor_himoya_app/features/profile/logic/code_issue.dart';
import 'package:tezkor_himoya_app/features/profile/logic/flow_result.dart';
import 'package:tezkor_himoya_app/features/profile/logic/step_up.dart';

/// Qo'shimcha tasdiq sahifasini ochadi. true — kod tasdiqlandi (yangi token saqlandi), amalni qayta chaqirish mumkin.
Future<bool> openStepUpPage(BuildContext context) async {
  final ok = await openFormPage<bool>(context, builder: (_) => const StepUpPage());
  return ok == true;
}

/// [run] ni bajaradi; backend qo'shimcha tasdiq so'rasa ([FlowStepUp]) — [openStepUpPage], tasdiqlansa [run] bir
/// marta qayta. Yana so'rasa — umumiy xato (aylanib qolmasin); sahifa yopilsa — jim.
Future<FlowResult> runWithStepUp(BuildContext context, Future<FlowResult> Function() run) async {
  final first = await run();
  if (first is! FlowStepUp || !context.mounted) return first is FlowStepUp ? const FlowQuiet() : first;
  final ok = await openStepUpPage(context);
  if (!ok || !context.mounted) return const FlowQuiet();
  final again = await run();
  return again is FlowStepUp ? const FlowToast(CodeIssue(CodeIssueKind.startFailed)) : again;
}

/// Muhim amaldan oldin qo'shimcha tasdiq (2026-12-05 xavfsizlik relizi: Authenticator'ni ulash va 2FA'ni o'chirish
/// 428 `step_up_required` qaytaradi). Ochilishi bilan kod so'raladi (`POST /auth/step-up/start`): Authenticator
/// ulangan bo'lsa — ilovadagi kod, bo'lmasa — SMS / Telegram kodi. To'g'ri kod — ✓ va sahifa true bilan yopiladi.
/// Kod va token saqlanmaydi, log qilinmaydi.
class StepUpPage extends ConsumerStatefulWidget {
  const StepUpPage({super.key});

  @override
  ConsumerState<StepUpPage> createState() => _StepUpPageState();
}

class _StepUpPageState extends ConsumerState<StepUpPage> {
  final _code = TextEditingController();
  StepUpChallenge? _challenge;
  DateTime _sentAt = DateTime.now();
  bool _busy = true;
  bool _done = false;
  String _codeError = '';
  String _error = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_start());
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _codeError = '';
      _error = '';
    });
    try {
      final challenge = await ref.read(stepUpProvider).start();
      if (!mounted) return;
      _code.clear();
      setState(() {
        _challenge = challenge;
        _sentAt = DateTime.now();
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    final challenge = _challenge;
    if (challenge == null || _busy || _done) return;
    final l = AppLocalizations.of(context);
    if (_code.text.length < 6) {
      setState(() => _codeError = l.devicesStepUpInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _codeError = '';
      _error = '';
    });
    try {
      await ref.read(stepUpProvider).verify(challenge.id, _code.text);
      if (mounted) setState(() => _done = true);
    } on ApiError catch (e) {
      if (!mounted) return;
      _code.clear();
      setState(
        () => _codeError = switch (e.errorCode) {
          'step_up_expired' || 'step_up_not_found' => l.authOtpExpired,
          'step_up_code_invalid' => l.devicesStepUpInvalid,
          _ => errorText(context, e),
        },
      );
    } catch (e) {
      if (mounted) setState(() => _codeError = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _sentText(AppLocalizations l, StepUpChallenge? c) {
    if (c == null) return l.securityStepUpLead;
    if (c.totp) return l.devicesStepUpTotp;
    return switch (c.method) {
      OtpDeliveryMethod.telegramBot => l.securityStepUpSent(l.accountClosureMethodBot),
      OtpDeliveryMethod.sms => l.securityStepUpSent(l.accountClosureMethodSms),
      OtpDeliveryMethod.telegramGateway => l.securityStepUpSent(l.accountClosureMethodGateway),
      null => l.securityStepUpSentPlain,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final challenge = _challenge;
    return FormPage(
      title: l.securityStepUpTitle,
      head: FormHeadCard(icon: AppIcons.duoKey, title: l.authOtpTitle, subtitle: _sentText(l, challenge)),
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      error: _error,
      confirmLabel: challenge == null ? l.commonRetry : l.commonConfirm,
      onConfirm: challenge == null ? _start : _verify,
      children: [
        OtpField(
          key: const ValueKey('step-up-otp'),
          controller: _code,
          enabled: challenge != null && !_busy && !_done,
          hasError: _codeError.isNotEmpty,
          smsAutofill: challenge != null && !challenge.totp,
          onCompleted: (_) => _verify(),
        ),
        if (_codeError.isNotEmpty)
          Text(
            _codeError,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
          ),
        if (challenge != null && !challenge.totp)
          OtpTimer(
            key: ValueKey(_sentAt),
            resendAt: _sentAt.add(const Duration(seconds: 60)),
            expiresAt: challenge.expiresAt,
            busy: _busy,
            onResend: () => unawaited(_start()),
            resendLabel: l.authOtpResend,
            waitLabel: l.authOtpResendIn,
            expiredLabel: l.authOtpExpired,
          ),
      ],
    );
  }
}
