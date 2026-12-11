import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/account_closure/account_closure.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/account_deletion.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/loading_view.dart';
import 'package:tezkor_himoya_app/core/widgets/process_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

/// Hisob o'chirish kutilmoqda (2026-11-28, 9-band; backend: `account_status == deletion_pending` — "show only the
/// account-closure status and cancel action"). Router boshqa hamma sahifani shu yerga yo'naltiradi, fon ishlari
/// (socket, chat, bildirishnoma) boshlanmaydi.
///
/// `GET /users/me/deletion-request`: kutilmoqda — qum soat, backend sanasi, «O'chirishni bekor qilish» va «Chiqish»;
/// yakuniy tekshiruvda to'xtagan (`processing`) — to'siqlar ro'yxati ham; bekor qilingan / yakunlangan / topilmadi —
/// izoh va «Chiqish». Bekor qilish — «Yuborilmoqda…» → «Hisobingiz tiklandi» oynasi, keyin backend sessiyani yopgani
/// uchun tokenlar tozalanadi va qayta kirish so'raladi; 409 `account_deletion_cannot_cancel` — izoh.
class AccountClosureScreen extends ConsumerStatefulWidget {
  const AccountClosureScreen({super.key});

  @override
  ConsumerState<AccountClosureScreen> createState() => _AccountClosureScreenState();
}

class _AccountClosureScreenState extends ConsumerState<AccountClosureScreen> {
  late Future<ClosureRequest?> _load = _fetch();
  String _error = '';
  bool _busy = false;

  Future<ClosureRequest?> _fetch() => ref.read(accountClosureRepositoryProvider).current();

  void _retry() => setState(() {
    _load = _fetch();
  });

  Future<void> _cancel() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final session = ref.read(sessionProvider.notifier);
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      await runProcessSheet<void>(
        context,
        task: () => ref.read(accountClosureRepositoryProvider).cancel(),
        text: l.accountClosureCancelProcess,
        doneTitle: l.accountClosureCancelDoneTitle,
        doneText: (_) => l.accountClosureCancelDoneText,
      );
      // Backend cheklangan sessiyani ham yopdi: tokenlar tozalanadi, qayta kirish.
      await session.signOut(revoke: false, notice: SessionNotice.closureCancelled);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = switch (e is ApiError ? e.errorCode : '') {
          // Muddat o'tgan (backend 2026-11-28: yakuniy ish hali ishlamagan bo'lsa ham).
          'account_deletion_cancellation_expired' => l.accountClosureCancelExpired,
          'account_deletion_cannot_cancel' => l.accountClosureCannotCancel,
          _ => errorText(context, e),
        };
        if (_error.isEmpty) _error = l.commonServerError;
      });
      if (e is ApiError && e.isConflict) _retry();
    }
  }

  Future<void> _signOut() => ref.read(sessionProvider.notifier).signOut();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<ClosureRequest?>(
          future: _load,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) return const LoadingView();
            if (snap.hasError) {
              return _Frame(
                children: [
                  ErrorView(error: snap.error, onRetry: _retry),
                  const SizedBox(height: 12),
                  _SignOutButton(onPressed: _signOut),
                ],
              );
            }
            return _body(context, snap.data);
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ClosureRequest? r) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final date = formatDate(r?.scheduledFor);
    final (IconData icon, String title, String text) = switch (r?.status) {
      null => (AppIcons.duoWarning, l.accountClosureMissingTitle, l.accountClosureMissingText),
      ClosureStatus.processing => (AppIcons.duoWarning, l.accountClosureHoldTitle, l.accountClosureHoldText),
      ClosureStatus.cancelled => (
        AppIcons.duoCheckCircle,
        l.accountClosureCancelDoneTitle,
        l.accountClosureCancelDoneText,
      ),
      ClosureStatus.completed => (AppIcons.duoWarning, l.accountClosureCompletedTitle, l.accountClosureCompletedText),
      ClosureStatus.pending || ClosureStatus.unknown => (
        AppIcons.duoHourglass,
        l.accountClosureStatusTitle,
        date.isNotEmpty ? l.accountClosureStatusText(date) : l.accountClosureStatusTextPlain,
      ),
    };
    final muted = theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45);
    final cancellable = r?.cancellable ?? false;
    return _Frame(
      children: [
        Center(child: IconBadge(icon: icon, size: 88)),
        SizedBox(height: IconBadge.gapBelow(88)),
        Semantics(
          header: true,
          child: FitText(
            title,
            minScale: 0.7,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        Text(text, textAlign: TextAlign.center, style: muted),
        if (r?.status == ClosureStatus.processing && date.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(l.accountClosureStatusText(date), textAlign: TextAlign.center, style: muted),
        ],
        if (r != null && r.status == ClosureStatus.processing && r.blockers.isNotEmpty) ...[
          const SizedBox(height: 20),
          for (final b in r.blockers) ClosureBlockerRow(blocker: b),
        ],
        const SizedBox(height: 28),
        if (_error.isNotEmpty) ...[
          Text(
            _error,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
          ),
          const SizedBox(height: 12),
        ],
        if (cancellable) ...[
          WideButton(
            key: const ValueKey('closure-cancel'),
            label: l.accountClosureCancel,
            icon: AppIcons.undo,
            busy: _busy,
            onPressed: _busy ? null : _cancel,
          ),
          const SizedBox(height: 10),
        ],
        _SignOutButton(onPressed: _busy ? null : _signOut),
      ],
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => WideButton(
    key: const ValueKey('closure-sign-out'),
    label: AppLocalizations.of(context).accountClosureSignOut,
    icon: AppIcons.logout,
    kind: WideButtonKind.secondary,
    onPressed: onPressed,
  );
}

/// Sahifa ramkasi: o'rtada, eng ko'pi 480 pt, suriladi.
class _Frame extends StatelessWidget {
  const _Frame({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}
