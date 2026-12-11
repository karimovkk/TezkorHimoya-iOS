import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/validators.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/otp_field.dart';
import 'package:tezkor_himoya_app/core/widgets/otp_timer.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/otp_delivery_method.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/step_up_challenge.dart';
import 'package:tezkor_himoya_app/features/profile/logic/password_change.dart';

/// Parolni o'zgartirish (2026-12-03 MD §1.6, kirgan foydalanuvchi): joriy parol, yangi parol va takrori, «Boshqa
/// qurilmalardan chiqish» → `POST /auth/password/change`. Backend qo'shimcha tasdiq so'rasa (428 `step_up_required`)
/// — ikkinchi qadam: SMS / Telegram yoki Authenticator kodi (`/auth/step-up/start`, `/auth/step-up/verify`), keyin
/// parol o'zi qayta yuboriladi. Muvaffaqiyatda backend bergan yangi access token saqlanadi.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  final _code = TextEditingController();
  bool _signOutOthers = true;
  bool _show = false;
  bool _busy = false;
  bool _done = false;
  int _signedOut = 0;
  StepUpChallenge? _challenge;
  DateTime _sentAt = DateTime.now();
  String? _currentError;
  String? _nextError;
  String? _repeatError;
  String _codeError = '';
  String _error = '';

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    _code.dispose();
    super.dispose();
  }

  bool get _dirty => _current.text.isNotEmpty || _next.text.isNotEmpty || _repeat.text.isNotEmpty;

  bool _validate(AppLocalizations l) {
    setState(() {
      _error = '';
      _currentError = _current.text.isEmpty ? l.commonRequired : null;
      _nextError =
          Validators.password(l, _next.text) ??
          (_next.text == _current.text && _next.text.isNotEmpty ? l.devicesPwSame : null);
      _repeatError = _repeat.text != _next.text ? l.authResetMismatch : null;
    });
    return _currentError == null && _nextError == null && _repeatError == null;
  }

  Future<void> _submit() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    if (_challenge == null && !_validate(l)) return;
    setState(() => _busy = true);
    try {
      _signedOut = await ref
          .read(passwordChangeProvider)
          .change(current: _current.text, next: _next.text, signOutOthers: _signOutOthers);
      if (mounted) setState(() => _done = true);
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.status == 428 || e.errorCode == 'step_up_required') {
        await _startStepUp();
        return;
      }
      if (e.errorCode == 'current_password_invalid') {
        setState(() {
          _challenge = null;
          _currentError = l.devicesPwCurrentInvalid;
        });
        return;
      }
      final fields = fieldErrorsOf(e, Localizations.localeOf(context).languageCode);
      setState(() {
        _nextError = fields['new_password'];
        _currentError = fields['current_password'] ?? _currentError;
        if (_nextError != null || fields.containsKey('current_password')) _challenge = null;
        if (fields.isEmpty) _error = errorText(context, e);
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Kod yuboriladi (Authenticator ulangan bo'lsa — yuborilmaydi, ilovadagi kod so'raladi).
  Future<void> _startStepUp() async {
    setState(() {
      _busy = true;
      _codeError = '';
      _error = '';
    });
    try {
      final challenge = await ref.read(passwordChangeProvider).startStepUp();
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
    });
    try {
      await ref.read(passwordChangeProvider).verifyStepUp(challenge.id, _code.text);
    } on ApiError catch (e) {
      if (!mounted) return;
      _code.clear();
      setState(() {
        _busy = false;
        _codeError = switch (e.errorCode) {
          'step_up_expired' || 'step_up_not_found' => l.authOtpExpired,
          'step_up_code_invalid' => l.devicesStepUpInvalid,
          _ => errorText(context, e),
        };
      });
      return;
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _codeError = errorText(context, e);
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _submit();
  }

  void _finish() {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop(true);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(_signedOut > 0 ? l.devicesPwDoneOthers(_signedOut) : l.devicesPwDone)));
  }

  String _sentText(AppLocalizations l, StepUpChallenge c) {
    if (c.totp) return l.devicesStepUpTotp;
    return switch (c.method) {
      // Kanal nomlari — hisobni o'chirishdagi bilan bir xil; gap — parol haqida.
      OtpDeliveryMethod.telegramBot => l.devicesStepUpSent(l.accountClosureMethodBot),
      OtpDeliveryMethod.sms => l.devicesStepUpSent(l.accountClosureMethodSms),
      OtpDeliveryMethod.telegramGateway => l.devicesStepUpSent(l.accountClosureMethodGateway),
      null => l.devicesStepUpSentPlain,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final steps = [l.devicesPwStepPassword, l.devicesPwStepCode];
    final challenge = _challenge;
    if (challenge != null) {
      return FormPage(
        key: const ValueKey('password-change-code'),
        title: l.devicesPwTitle,
        steps: steps,
        step: 1,
        head: FormHeadCard(icon: AppIcons.duoKey, title: l.authOtpTitle, subtitle: _sentText(l, challenge)),
        busy: _busy,
        done: _done,
        onDone: _finish,
        error: _error,
        onBack: () {
          if (_busy) return true;
          setState(() {
            _challenge = null;
            _codeError = '';
          });
          return true;
        },
        confirmLabel: l.devicesPwSave,
        onConfirm: _verify,
        children: [
          OtpField(
            key: const ValueKey('password-change-otp'),
            controller: _code,
            enabled: !_busy && !_done,
            hasError: _codeError.isNotEmpty,
            smsAutofill: !challenge.totp,
            onCompleted: (_) => _verify(),
          ),
          if (_codeError.isNotEmpty)
            Text(
              _codeError,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          if (!challenge.totp)
            OtpTimer(
              key: ValueKey(_sentAt),
              resendAt: _sentAt.add(const Duration(seconds: 60)),
              expiresAt: challenge.expiresAt,
              busy: _busy,
              onResend: () => unawaited(_startStepUp()),
              resendLabel: l.authOtpResend,
              waitLabel: l.authOtpResendIn,
              expiredLabel: l.authOtpExpired,
            ),
        ],
      );
    }
    final locked = _busy || _done;
    final eye = IconButton(
      tooltip: _show ? l.devicesPwHide : l.devicesPwShow,
      onPressed: () => setState(() => _show = !_show),
      icon: Icon(_show ? AppIcons.visibilityOff : AppIcons.visibility, size: 20),
    );
    return FormPage(
      key: const ValueKey('password-change-form'),
      title: l.devicesPwTitle,
      steps: steps,
      icon: AppIcons.duoKey,
      lead: l.devicesPwLead,
      busy: _busy,
      done: _done,
      onDone: _finish,
      error: _error,
      dirty: _dirty,
      confirmLabel: l.devicesPwSave,
      onConfirm: _submit,
      children: [
        FormInput(
          key: const ValueKey('password-current'),
          controller: _current,
          label: l.devicesPwCurrent,
          required: true,
          obscure: !_show,
          enabled: !locked,
          error: _currentError,
          suffix: eye,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.next,
          prefix: const Icon(AppIcons.lock, size: 20),
          inputFormatters: [LengthLimitingTextInputFormatter(128)],
          onChanged: (_) => setState(() => _currentError = null),
        ),
        FormInput(
          key: const ValueKey('password-new'),
          controller: _next,
          label: l.devicesPwNew,
          required: true,
          obscure: !_show,
          enabled: !locked,
          helper: l.authPasswordHint,
          error: _nextError,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.next,
          prefix: const Icon(AppIcons.key, size: 20),
          inputFormatters: [LengthLimitingTextInputFormatter(128)],
          onChanged: (_) => setState(() => _nextError = null),
        ),
        FormInput(
          key: const ValueKey('password-repeat'),
          controller: _repeat,
          label: l.devicesPwRepeat,
          required: true,
          obscure: !_show,
          enabled: !locked,
          error: _repeatError,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          prefix: const Icon(AppIcons.key, size: 20),
          inputFormatters: [LengthLimitingTextInputFormatter(128)],
          onChanged: (_) => setState(() => _repeatError = null),
          onSubmitted: (_) => _submit(),
        ),
        FormSwitch(
          key: const ValueKey('password-sign-out-others'),
          label: l.devicesPwSignOutOthers,
          subtitle: l.devicesPwSignOutOthersHint,
          icon: AppIcons.devices,
          value: _signOutOthers,
          onChanged: locked ? null : (v) => setState(() => _signOutOthers = v),
        ),
      ],
    );
  }
}
