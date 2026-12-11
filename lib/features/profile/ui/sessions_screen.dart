import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/user_device.dart';
import 'package:tezkor_himoya_app/features/profile/logic/devices_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/action_error.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/device_rename_page.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/device_tile.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/scrollable_fill.dart';

enum _DeviceAction { rename, signOut, notMe }

/// Faol qurilmalar (2026-12-03 MD §1: `GET /auth/devices`; eski backendda `GET /auth/sessions`). Bitta karta ichida,
/// shu qurilma birinchi. Qator bosilsa — amallar: nomlash, hisobdan chiqarish, «Bu men emasman» (keyin parolni
/// yangilash sahifasi). Eski backendda faqat chiqarish.
///
/// [focusDevice] — "Yangi qurilmadan kirildi" bildirishnomasidan: o'sha qurilmaning amallari o'zi ochiladi.
class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key, this.focusDevice});

  final String? focusDevice;

  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen> {
  final _busy = <String>{};
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    if ((widget.focusDevice ?? '').isEmpty) _focused = true;
  }

  void _maybeFocus(DeviceList list) {
    if (_focused) return;
    final match = list.items.where((d) => d.id == widget.focusDevice && !d.current).firstOrNull;
    _focused = true;
    if (match == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_actions(match, list.legacy));
    });
  }

  Future<void> _actions(UserDevice d, bool legacy) async {
    if (_busy.isNotEmpty) return;
    final l = AppLocalizations.of(context);
    final options = [
      if (!legacy) SelectOption(value: _DeviceAction.rename, label: l.devicesRename, icon: AppIcons.edit),
      SelectOption(
        value: _DeviceAction.signOut,
        label: d.current ? l.devicesSignOutSelf : l.devicesSignOut,
        icon: AppIcons.logout,
        destructive: true,
      ),
      if (!legacy && !d.current)
        SelectOption(
          value: _DeviceAction.notMe,
          label: l.devicesNotMe,
          subtitle: l.devicesNotMeHint,
          icon: AppIcons.shieldWarning,
          destructive: true,
        ),
    ];
    final picked = options.length == 1
        ? options.single.value
        : await showSelectSheet<_DeviceAction>(
            context,
            title: d.name.isNotEmpty ? d.name : l.profileSessionDevice,
            options: options,
          );
    if (!mounted || picked == null) return;
    switch (picked) {
      case _DeviceAction.rename:
        await showDeviceRenamePage(context, d);
      case _DeviceAction.signOut:
        await _signOut(d);
      case _DeviceAction.notMe:
        await _notMe(d);
    }
  }

  Future<void> _signOut(UserDevice d) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      icon: AppIcons.duoDevices,
      title: d.current ? l.devicesSignOutSelfTitle : l.profileSessionRevokeTitle,
      message: d.current ? l.profileSessionRevokeCurrentText : l.profileSessionRevokeText,
      confirmLabel: l.profileSessionRevoke,
      danger: true,
    );
    if (!ok || !mounted) return;
    await _run(d, () => ref.read(devicesProvider.notifier).signOut(d), l.profileSessionRevokeFailed);
  }

  Future<void> _notMe(UserDevice d) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      icon: AppIcons.duoShield,
      title: l.devicesNotMeTitle,
      message: l.devicesNotMeText,
      confirmLabel: l.profileSessionRevoke,
      danger: true,
    );
    if (!ok || !mounted) return;
    final done = await _run(
      d,
      () => ref.read(devicesProvider.notifier).notMe(d),
      l.profileSessionRevokeFailed,
      codes: {'current_device_not_me': l.devicesNotMeCurrent},
    );
    if (!done || !mounted) return;
    showSnack(context, l.devicesNotMeDone);
    unawaited(context.push(Routes.settingsPassword));
  }

  Future<bool> _run(UserDevice d, Future<void> Function() action, String failed, {Map<String, String>? codes}) async {
    setState(() => _busy.add(d.id));
    try {
      await action();
      return true;
    } catch (e) {
      if (mounted) showActionError(context, failed, e, codes: codes);
      return false;
    } finally {
      if (mounted) setState(() => _busy.remove(d.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: FormBarTitle(l.profileMenuSessions)),
      body: RefreshIndicator.adaptive(
        // Xato ekranda ko'rsatiladi.
        onRefresh: () => ref.refresh(devicesProvider.future).then<void>((_) {}, onError: (_) {}),
        child: AsyncView<DeviceList>(
          value: ref.watch(devicesProvider),
          onRetry: () => ref.invalidate(devicesProvider),
          loading: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              AppCard(
                child: Column(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(height: 18),
                      const Row(
                        children: [
                          Skeleton(width: 42, height: 42, radius: 12),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [Skeleton(width: 180), SizedBox(height: 8), Skeleton(width: 130, height: 12)],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          isEmpty: (list) => list.items.isEmpty,
          empty: ScrollableFill(
            child: EmptyView(message: l.profileSessionsEmpty, icon: AppIcons.duoDevices),
          ),
          data: (list) {
            _maybeFocus(list);
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                // Maslahat — glifli bosh, ro'yxat tepasida (karta ostida yolg'iz matn bo'lmasin).
                FadeSlideIn(
                  child: FormHeadCard(
                    key: const ValueKey('devices-hint'),
                    title: '',
                    subtitle: l.profileSessionsHint,
                    icon: AppIcons.duoShieldCheck,
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 40),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, d) in list.items.indexed) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              thickness: 1,
                              indent: 72,
                              color: cs.outlineVariant.withValues(alpha: 0.6),
                            ),
                          DeviceTile(
                            key: ValueKey('device-${d.id}'),
                            device: d,
                            busy: _busy.contains(d.id),
                            onTap: _busy.isEmpty ? () => _actions(d, list.legacy) : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
