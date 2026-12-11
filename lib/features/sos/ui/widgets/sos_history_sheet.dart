import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/features/sos/data/models/sos_request.dart';
import 'package:tezkor_himoya_app/features/sos/data/sos_repository.dart';
import 'package:tezkor_himoya_app/features/sos/logic/sos_history_controller.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_history_tile.dart';

/// "Murojaatlarim" — pastdan chiqadigan oyna (2026-11-23, `GET /sos/me`).
/// [onOpenChat] — oyna yopilgach chatni ochadi (sahifa navigatori bilan).
Future<void> showSosHistorySheet(BuildContext context, {required ValueChanged<String> onOpenChat}) =>
    showActionSheet<void>(context, builder: (_) => SosHistorySheet(onOpenChat: onOpenChat));

/// Murojaatlar ro'yxati: yuklanmoqda (skelet), xato ("Qayta urinish"), bo'sh
/// va ro'yxat ([SosHistoryTile]). Bekor qilish — tasdiq oynasi, keyin `PATCH
/// /sos/{id} {status: cancelled}`; 409 (`sos_not_cancellable`) va 403
/// (`sos_status_forbidden`) — tushunarli xabar.
class SosHistorySheet extends ConsumerStatefulWidget {
  const SosHistorySheet({super.key, required this.onOpenChat});

  final ValueChanged<String> onOpenChat;

  @override
  ConsumerState<SosHistorySheet> createState() => _SosHistorySheetState();
}

class _SosHistorySheetState extends ConsumerState<SosHistorySheet> {
  String? _cancelling;

  void _chat(String roomId) {
    Navigator.of(context).pop();
    widget.onOpenChat(roomId);
  }

  Future<void> _cancel(SosRequest r) async {
    if (_cancelling != null) return;
    final l = AppLocalizations.of(context);
    final ok = await showActionSheet<bool>(
      context,
      builder: (sheet) => ActionSheet(
        icon: AppIcons.duoWarning,
        danger: true,
        title: l.sosHistoryCancelTitle,
        lead: l.sosHistoryCancelLead,
        confirmLabel: l.sosHistoryCancelConfirm,
        onConfirm: () => Navigator.of(sheet).pop(true),
        cancelLabel: l.commonBack,
        onCancel: () => Navigator.of(sheet).pop(false),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _cancelling = r.id);
    try {
      await ref.read(sosHistoryProvider.notifier).cancel(r.id);
      if (mounted) showSnack(context, l.sosHistoryCancelled);
    } catch (e) {
      if (!mounted) return;
      final text = SosRepository.isNotCancellable(e)
          ? l.sosHistoryNotCancellable
          : SosRepository.isForbidden(e)
          ? l.sosHistoryCancelForbidden
          : errorText(context, e);
      if (text.isNotEmpty && !(e is ApiError && e.isAborted)) showSnack(context, text);
    } finally {
      if (mounted) setState(() => _cancelling = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(sosHistoryProvider);
    final Widget body = switch (async) {
      AsyncValue(:final value?) when value.isEmpty => _Message(icon: AppIcons.duoEmpty, text: l.sosHistoryEmpty),
      AsyncValue(:final value?) => ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: value.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final r = value[i];
          final room = r.roomId;
          return SosHistoryTile(
            key: ValueKey('sos-history-${r.id}'),
            request: r,
            cancelling: _cancelling == r.id,
            onChat: room == null || room.isEmpty ? null : () => _chat(room),
            onCancel: r.canCancel ? () => _cancel(r) : null,
          );
        },
      ),
      AsyncValue(:final error?) => _Message(
        icon: AppIcons.duoWarning,
        text: errorText(context, error),
        action: InlineAction(
          label: l.commonRetry,
          icon: AppIcons.refresh,
          chevron: false,
          onPressed: () => ref.invalidate(sosHistoryProvider),
        ),
      ),
      _ => const Padding(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          children: [Skeleton(height: 92, radius: 18), SizedBox(height: 10), Skeleton(height: 92, radius: 18)],
        ),
      ),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(l.sosHistoryTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        ),
        Flexible(child: body),
      ],
    );
  }
}

/// Bo'sh yoki xato holati: belgi, matn va (bo'lsa) amal.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = action;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        children: [
          IconBadge(icon: icon, size: 64),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4),
          ),
          if (a != null) ...[const SizedBox(height: 12), a],
        ],
      ),
    );
  }
}
