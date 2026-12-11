import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/account_closure/account_closure.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/otp_field.dart';
import 'package:tezkor_himoya_app/core/widgets/otp_timer.dart';
import 'package:tezkor_himoya_app/core/widgets/tick_checkbox.dart';

/// «Hisobni o'chirish» (2026-11-28, 9-band; backend — [AccountClosureRepository], OTP + rozilik + 72 soat).
///
/// To'liq sahifa (2026-12-02 dan pastki oyna emas — [openFormPage]): tepada "Shartlar · Tasdiqlash" qadamlari, uch holat
/// (almashganda mazmun silliq almashadi, orqaga — oldingi holat):
/// 1. Tushuntirish: egasi matni ("ma'lumotlaringiz 3 kun ichida to'liq o'chiriladi, shu vaqt ichida bekor qilib,
///    tiklashingiz mumkin"), nima o'chadi va saqlanadi, faol ishlar, chiqish, muddatdan keyin tiklab bo'lmasligi,
///    rozilik belgisi (oldindan belgilanmaydi) va qizil «Tasdiqlash kodini olish».
/// 2. Kod: hisobning o'z usuli bilan yuborilgan 6 xonali kod, qayta yuborish sanog'i, qizil «Hisobni o'chirish».
///    Qabul qilinsa backend tokenlarni bekor qiladi — ilova tokenlar va lokal holatni tozalaydi (`signOut`,
///    `revoke: false`) va tasdiq sahifasi backend sanasi (`scheduled_for`) bilan ochiladi.
/// 3. 409 — to'siqlar ro'yxati (nomi ilovaniki, backend matni — izoh), obunada "Avtomatik yangilashni o'chirish"
///    (alohida tasdiq bilan).
/// Kod va `verification_id` saqlanmaydi, log qilinmaydi. Hamma rol, tasdiqlanmagan advokat ham.
Future<void> showAccountDeletionSheet(BuildContext context) =>
    openFormPage<void>(context, builder: (_) => const AccountDeletionSheet());

class AccountDeletionSheet extends ConsumerStatefulWidget {
  const AccountDeletionSheet({super.key});

  @override
  ConsumerState<AccountDeletionSheet> createState() => _AccountDeletionSheetState();
}

class _AccountDeletionSheetState extends ConsumerState<AccountDeletionSheet> {
  bool _agreed = false;
  bool _consentError = false;
  bool _busy = false;
  String _error = '';

  /// null — tushuntirish yoki kod; ro'yxat — 409 to'siqlari.
  List<ClosureBlocker>? _blockers;

  /// Yuborilgan kod (null — hali yo'q, tushuntirish holati).
  ClosureOtp? _otp;
  DateTime _sentAt = DateTime.now();
  final _code = TextEditingController();
  String _codeError = '';

  /// Rozilik katakchasi — belgilanmagan bo'lsa, unga suriladi (sahifa pastida, ekrandan tashqarida bo'lishi mumkin).
  final _consentKey = GlobalKey();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Avtomatik yangilash o'chirilayotgan obuna.
  String? _renewing;

  /// Kod yuboriladi (tushuntirishdan yoki "qayta yuborish"dan). 409 — to'siqlar.
  Future<void> _sendCode() async {
    if (_busy) return;
    if (!_agreed) {
      setState(() => _consentError = true);
      // Sabab ko'rinsin: katakcha va uning ostidagi yozuv ekranga suriladi.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _consentKey.currentContext;
        if (target == null || !target.mounted) return;
        Scrollable.ensureVisible(
          target,
          alignment: 0.5,
          duration: motionDurationOf(target, const Duration(milliseconds: 320)),
          curve: Curves.easeOutCubic,
        );
      });
      return;
    }
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = '';
      _codeError = '';
    });
    try {
      final otp = await ref.read(accountClosureRepositoryProvider).sendOtp();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _otp = otp;
        _sentAt = DateTime.now();
        _code.clear();
      });
    } on ClosureBlocked catch (b) {
      if (mounted) {
        setState(() {
          _busy = false;
          _otp = null;
          _blockers = b.blockers;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          final msg = errorText(context, e);
          if (_otp == null) {
            _error = msg.isEmpty ? l.commonServerError : msg;
          } else {
            _codeError = msg.isEmpty ? l.authOtpResendError : msg;
          }
        });
      }
    }
  }

  /// Kod va rozilik bilan so'rov.
  Future<void> _submit() async {
    final otp = _otp;
    if (_busy || otp == null) return;
    final l = AppLocalizations.of(context);
    final code = _code.text.trim();
    if (code.length != 6) {
      setState(() => _codeError = l.authOtpIncorrect);
      return;
    }
    final session = ref.read(sessionProvider.notifier);
    setState(() {
      _busy = true;
      _codeError = '';
    });
    try {
      final r = await ref
          .read(accountClosureRepositoryProvider)
          .request(verificationId: otp.verificationId, code: code);
      if (!mounted) return;
      Navigator.of(context).pop();
      // Backend sessiyani yopdi: tokenlar va lokal holat tozalanadi, router tasdiq sahifasini ochadi.
      await session.signOut(revoke: false, notice: SessionNotice.closureScheduled, closureAt: r.scheduledFor);
    } on ClosureBlocked catch (b) {
      if (mounted) {
        setState(() {
          _busy = false;
          _otp = null;
          _blockers = b.blockers;
        });
      }
    } catch (e) {
      if (!mounted) return;
      final code = e is ApiError ? e.errorCode : '';
      setState(() {
        _busy = false;
        _code.clear();
        _codeError = switch (code) {
          'otp_invalid' => l.authOtpIncorrect,
          'otp_expired_or_blocked' => l.accountClosureCodeBlocked,
          'account_deletion_verification_invalid' => l.accountClosureCodeStale,
          'account_deletion_consent_required' => l.accountClosureConsentNeeded,
          _ => errorText(context, e),
        };
        if (_codeError.isEmpty) _codeError = l.commonServerError;
      });
    }
  }

  String _sentText(AppLocalizations l, String method) => switch (method) {
    'telegram_bot' => l.accountClosureCodeSent(l.accountClosureMethodBot),
    'sms' => l.accountClosureCodeSent(l.accountClosureMethodSms),
    'telegram_gateway' => l.accountClosureCodeSent(l.accountClosureMethodGateway),
    _ => l.accountClosureCodeSentPlain,
  };

  Future<void> _disableRenew(ClosureBlocker b) async {
    if (_renewing != null) return;
    final l = AppLocalizations.of(context);
    final ok = await showActionSheet<bool>(
      context,
      builder: (sheet) => ActionSheet(
        icon: AppIcons.duoCalendar,
        title: l.accountClosureAutoRenewTitle,
        lead: l.accountClosureAutoRenewLead,
        confirmLabel: l.accountClosureAutoRenewAction,
        onConfirm: () => Navigator.of(sheet).pop(true),
        cancelLabel: l.commonBack,
        onCancel: () => Navigator.of(sheet).pop(false),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _renewing = b.id;
      _error = '';
    });
    try {
      final on = await ref.read(accountClosureRepositoryProvider).disableAutoRenew();
      if (!mounted) return;
      setState(() {
        _renewing = null;
        _blockers = [
          for (final x in _blockers ?? const <ClosureBlocker>[])
            x.kind == ClosureBlockerKind.activeSubscription ? x.withAutoRenew(on) : x,
        ];
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _renewing = null;
          _error = errorText(context, e);
          if (_error.isEmpty) _error = l.commonServerError;
        });
      }
    }
  }

  /// Orqaga: to'siqlar va kod — tushuntirishga qaytadi; tushuntirish — sahifa yopiladi.
  bool _stepBack() {
    if (_blockers == null && _otp == null) return false;
    setState(() {
      _blockers = null;
      _otp = null;
      _code.clear();
      _codeError = '';
      _error = '';
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final steps = [l.accountClosureStepTerms, l.accountClosureStepCode];
    final blockers = _blockers;
    if (blockers != null) {
      return FormPage(
        key: const ValueKey('account-deletion-blocked'),
        title: l.accountClosureConfirm,
        steps: steps,
        contentKey: 'blocked',
        icon: AppIcons.duoWarning,
        head: FormHeadCard(
          icon: AppIcons.duoWarning,
          title: l.accountClosureBlockedTitle,
          subtitle: l.accountClosureBlockedLead,
        ),
        error: _error,
        onBack: _stepBack,
        confirmLabel: l.accountClosureDoneButton,
        onConfirm: () => Navigator.of(context).pop(),
        children: [
          for (final b in blockers)
            ClosureBlockerRow(
              blocker: b,
              busy: _renewing == b.id,
              onDisableRenew: b.kind == ClosureBlockerKind.activeSubscription && b.autoRenew == true
                  ? () => _disableRenew(b)
                  : null,
            ),
        ],
      );
    }
    final otp = _otp;
    if (otp != null) {
      return FormPage(
        key: const ValueKey('account-deletion-code'),
        title: l.accountClosureConfirm,
        steps: steps,
        step: 1,
        head: FormHeadCard(
          icon: AppIcons.duoWarning,
          danger: true,
          title: l.authOtpTitle,
          subtitle: _sentText(l, otp.deliveryMethod),
        ),
        danger: true,
        busy: _busy,
        onBack: _stepBack,
        confirmLabel: l.accountClosureConfirm,
        onConfirm: _submit,
        children: [
          OtpField(
            key: const ValueKey('account-deletion-otp'),
            controller: _code,
            enabled: !_busy,
            hasError: _codeError.isNotEmpty,
            onCompleted: (_) => _submit(),
          ),
          if (_codeError.isNotEmpty)
            Text(
              _codeError,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          OtpTimer(
            key: ValueKey(_sentAt),
            resendAt: _sentAt.add(const Duration(seconds: 60)),
            expiresAt: _sentAt.add(otp.expiresIn),
            busy: _busy,
            onResend: _sendCode,
            resendLabel: l.authOtpResend,
            waitLabel: l.authOtpResendIn,
            expiredLabel: l.authOtpExpired,
          ),
        ],
      );
    }
    return FormPage(
      key: const ValueKey('account-deletion-sheet'),
      title: l.accountClosureConfirm,
      steps: steps,
      head: FormHeadCard(
        icon: AppIcons.duoWarning,
        danger: true,
        title: l.accountClosureSheetTitle,
        subtitle: l.accountClosureSheetLead(AccountClosure.graceDays),
      ),
      danger: true,
      error: _error,
      busy: _busy,
      confirmLabel: l.accountClosureSendCode,
      onConfirm: _sendCode,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Point(icon: AppIcons.delete, text: l.accountClosureRemoved),
            _Point(icon: AppIcons.receipt, text: l.accountClosureKept),
            _Point(icon: AppIcons.info, text: l.accountClosureActive),
            _Point(icon: AppIcons.logout, text: l.accountClosureSignOutNote),
            _Point(icon: AppIcons.warning, text: l.accountClosureAfterDeadline),
          ],
        ),
        Column(
          key: _consentKey,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TickCheckbox(
              key: const ValueKey('account-deletion-consent'),
              value: _agreed,
              error: _consentError && !_agreed,
              onChanged: _busy
                  ? null
                  : (v) => setState(() {
                      _agreed = v;
                      if (v) _consentError = false;
                    }),
              label: Text(l.accountClosureConsent),
            ),
            if (_consentError && !_agreed)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l.accountClosureConsentNeeded,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// To'siq qatori: tur belgisi va ilovadagi nomi, ostida backend izohi; obunada — tugash sanasi, avtomatik yangilanish
/// holati va (yoqilgan bo'lsa) "Avtomatik yangilashni o'chirish".
class ClosureBlockerRow extends StatelessWidget {
  const ClosureBlockerRow({super.key, required this.blocker, this.onDisableRenew, this.busy = false});

  final ClosureBlocker blocker;
  final VoidCallback? onDisableRenew;
  final bool busy;

  static IconData iconOf(ClosureBlockerKind k) => switch (k) {
    ClosureBlockerKind.activeOrder => AppIcons.ordersNav,
    ClosureBlockerKind.activeCase => AppIcons.gavel,
    ClosureBlockerKind.activeDocumentRequest => AppIcons.file,
    ClosureBlockerKind.activeCall => AppIcons.call,
    ClosureBlockerKind.activeSubscription => AppIcons.premium,
    ClosureBlockerKind.openPayment => AppIcons.wallet,
    ClosureBlockerKind.financialObligation => AppIcons.receipt,
    ClosureBlockerKind.other => AppIcons.info,
  };

  static String labelOf(AppLocalizations l, ClosureBlockerKind k) => switch (k) {
    ClosureBlockerKind.activeOrder => l.accountClosureKindActiveOrder,
    ClosureBlockerKind.activeCase => l.accountClosureKindActiveCase,
    ClosureBlockerKind.activeDocumentRequest => l.accountClosureKindActiveDocumentRequest,
    ClosureBlockerKind.activeCall => l.accountClosureKindActiveCall,
    ClosureBlockerKind.activeSubscription => l.accountClosureKindActiveSubscription,
    ClosureBlockerKind.openPayment => l.accountClosureKindOpenPayment,
    ClosureBlockerKind.financialObligation => l.accountClosureKindFinancialObligation,
    ClosureBlockerKind.other => l.accountClosureKindOther,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final b = blocker;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final sub = b.kind == ClosureBlockerKind.activeSubscription;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(iconOf(b.kind), size: 22, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(labelOf(l, b.kind), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                if (b.title.isNotEmpty) Text(serverText(context, b.title), style: muted),
                if (sub && b.endsAt != null) Text(l.accountClosureSubEnds(formatDate(b.endsAt)), style: muted),
                if (sub && b.autoRenew != null)
                  Text(b.autoRenew! ? l.accountClosureAutoRenewOn : l.accountClosureAutoRenewOff, style: muted),
                if (onDisableRenew != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      key: ValueKey('closure-renew-${b.id}'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 0),
                      ),
                      onPressed: busy ? null : onDisableRenew,
                      child: busy
                          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(l.accountClosureAutoRenewAction),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 20, color: cs.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4, color: cs.onSurface)),
          ),
        ],
      ),
    );
  }
}
