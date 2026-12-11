import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/user_device.dart';
import 'package:tezkor_himoya_app/features/profile/logic/devices_controller.dart';

/// Qurilmani nomlash sahifasi (`PATCH /auth/devices/{id}`, 2026-12-03 MD §1.3). Natija: true — saqlandi.
Future<bool?> showDeviceRenamePage(BuildContext context, UserDevice device) =>
    openFormPage<bool>(context, builder: (_) => DeviceRenamePage(device: device));

class DeviceRenamePage extends ConsumerStatefulWidget {
  const DeviceRenamePage({super.key, required this.device});

  final UserDevice device;

  /// MD chegarani aytmagan: qatorda o'qiladigan nom — 60 belgigacha (backend rad etsa — xatosi maydon ostida).
  static const maxLength = 60;

  @override
  ConsumerState<DeviceRenamePage> createState() => _DeviceRenamePageState();
}

class _DeviceRenamePageState extends ConsumerState<DeviceRenamePage> {
  late final _name = TextEditingController(text: widget.device.customName);
  bool _busy = false;
  bool _done = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(devicesProvider.notifier).rename(widget.device, _name.text, fallback: l.profileSessionDevice);
      if (mounted) setState(() => _done = true);
    } on ApiError catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, Localizations.localeOf(context).languageCode);
      setState(() => _error = fields['name'] ?? errorText(context, e));
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auto = widget.device.autoName.isNotEmpty ? widget.device.autoName : widget.device.name;
    return FormPage(
      title: l.devicesRenameTitle,
      icon: AppIcons.duoDevices,
      lead: l.devicesRenameLead,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      dirty: _name.text.trim() != widget.device.customName,
      confirmLabel: l.commonSave,
      onConfirm: _save,
      children: [
        FormInput(
          key: const ValueKey('device-name'),
          controller: _name,
          label: l.devicesRenameLabel,
          hint: auto,
          helper: l.devicesRenameHelper,
          error: _error,
          enabled: !_busy && !_done,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          prefix: const Icon(AppIcons.edit, size: 20),
          inputFormatters: [LengthLimitingTextInputFormatter(DeviceRenamePage.maxLength)],
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _save(),
        ),
      ],
    );
  }
}
