import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/calls/call_session.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/features/calls/data/models/call_limits.dart';
import 'package:tezkor_himoya_app/features/calls/logic/modules/call_host_tools.dart';
import 'package:tezkor_himoya_app/features/calls/ui/modules/call_floating_sheet.dart';

/// Pullik uzaytirish oynasi natijasi.
enum CallExtendResult {
  /// So'rov yuborildi — uchrashuv pauzaga o'tdi, mijoz javobi kutilmoqda.
  requested,

  /// Uzaytirish bu hisobga yopiq (403/404/405).
  gone,
}

/// "Uchrashuvni uzaytirish" — pullik uzaytirish oynasi (tashkilotchi).
/// HAQIQIY PUL: so'rov faqat "To'lovni so'rash" bosilganda yuboriladi.
Future<CallExtendResult?> showCallExtendSheet(BuildContext context, {required CallSession session}) =>
    showCallFloatingSheet<CallExtendResult>(
      context,
      // Pul so'rovi: tasodifan sudrab yopilmasin (yuborilayotganda ham).
      enableDrag: false,
      builder: (_) => CallExtendSheet(session: session),
    );

/// Daqiqa tanlovi (5 / 10 / 15 / 30 — tanlash qatori), daqiqa narxi va jami summa (faqat
/// ko'rsatish — backendga faqat daqiqalar boradi), "To'lovni so'rash".
/// Xato oynaning o'zida ko'rsatiladi.
class CallExtendSheet extends ConsumerStatefulWidget {
  const CallExtendSheet({super.key, required this.session, this.initialMinutes = 10});

  final CallSession session;
  final int initialMinutes;

  @override
  ConsumerState<CallExtendSheet> createState() => _CallExtendSheetState();
}

class _CallExtendSheetState extends ConsumerState<CallExtendSheet> {
  late int _minutes = CallLimits.paidMinuteOptions.contains(widget.initialMinutes)
      ? widget.initialMinutes
      : CallLimits.paidMinuteOptions[1];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(callHostToolsProvider(widget.session).notifier).clearError();
    });
  }

  Future<void> _request() async {
    final r = await ref.read(callHostToolsProvider(widget.session).notifier).extendPaid(_minutes);
    if (!mounted) return;
    if (r == CallHostResult.done) Navigator.of(context).pop(CallExtendResult.requested);
    if (r == CallHostResult.gone) Navigator.of(context).pop(CallExtendResult.gone);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    final host = ref.watch(callHostViewProvider(widget.session));
    final tools = ref.watch(callHostToolsProvider(widget.session));
    final busy = tools.isBusy(CallHostAction.paidExtend);
    final error = tools.errorOf(CallHostAction.paidExtend);
    final price = host.pricePerMinute;
    return CallFloatingSheet(
      handle: false,
      child: CallSheetBody(
        icon: AppIcons.duoClock,
        title: l.callRoomExtendTitle,
        lead: l.callRoomExtendLead,
        busy: busy,
        error: error == null ? '' : '${l.callRoomExtendError} ${errorText(context, error)}',
        confirmLabel: l.callRoomExtendAsk,
        onConfirm: host.paused || host.pendingExtension ? null : () => unawaited(_request()),
        cancelLabel: l.commonBack,
        onCancel: () => Navigator.of(context).pop(),
        children: [
          CallMinuteSelect(
            options: CallLimits.paidMinuteOptions,
            selected: _minutes,
            label: l.callRoomMinutes,
            title: l.callRoomExtendTitle,
            onSelect: busy ? null : (m) => setState(() => _minutes = m),
          ),
          const SizedBox(height: 14),
          Text(
            l.callRoomPricePerMinute(CallSheetText.money(price, lang)),
            textAlign: TextAlign.center,
            style: CallSheetText.small(alpha: 0.66),
          ),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(
              l.callRoomTotal(CallSheetText.money(_minutes * price, lang)),
              textAlign: TextAlign.center,
              style: CallSheetText.title.copyWith(fontSize: 19, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Daqiqa tanlovi — tanlash qatori (2026-12-03, egasi: formada kapsula tanlov yo'q, bosilsa ochiladigan ro'yxat):
/// qorong'i oynadagi shisha qator — soat belgisi, tanlangan daqiqa va "⌄"; bosilsa pastdan ro'yxat ([showSelectSheet]).
/// Bitta qator — tor ekranda yolg'iz kapsula pastga tushib qolmaydi. Kamida 52 pt.
class CallMinuteSelect extends StatelessWidget {
  const CallMinuteSelect({
    super.key,
    required this.options,
    required this.selected,
    required this.label,
    required this.title,
    required this.onSelect,
  });

  final List<int> options;
  final int selected;
  final String Function(int minutes) label;

  /// Ro'yxat sarlavhasi.
  final String title;

  /// null — nofaol (so'rov ketmoqda).
  final ValueChanged<int>? onSelect;

  Future<void> _open(BuildContext context) async {
    final picked = await showSelectSheet<int>(
      context,
      title: title,
      selected: selected,
      options: [for (final m in options) SelectOption(value: m, label: label(m), icon: AppIcons.timer)],
    );
    if (picked != null && picked != selected) onSelect?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onSelect != null;
    final fg = AppColors.callOnDark.withValues(alpha: enabled ? 1 : 0.5);
    return Semantics(
      button: true,
      enabled: enabled,
      label: title,
      value: label(selected),
      excludeSemantics: true,
      child: Material(
        color: AppColors.callOnDark.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.callOnDark.withValues(alpha: 0.1), width: 0.8),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? () => unawaited(_open(context)) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(AppIcons.timer, size: 22, color: fg),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label(selected),
                      style: CallSheetText.row(weight: FontWeight.w600, color: fg),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(AppIcons.expand, size: 20, color: fg.withValues(alpha: enabled ? 0.7 : 0.5)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
