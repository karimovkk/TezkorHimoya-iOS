import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_switch.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_camera_settings.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/camera/widgets/scan_camera_painters.dart';

/// Kameradagi "⋯": "Kamera sozlamalari" oynasi — tepada glif va sarlavha, qisqa izoh, ikki kalit
/// ("Avtomatik suratga olish", "To'r chiziqlari"), pastda bitta "Tayyor". Kalitlar darhol saqlanadi.
Future<void> showScanCameraSettings(BuildContext context) =>
    showActionSheet<void>(context, builder: (sheet) => const ScanCameraSettingsSheet());

class ScanCameraSettingsSheet extends ConsumerWidget {
  const ScanCameraSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = ref.watch(scanCameraSettingsProvider);
    final c = ref.read(scanCameraSettingsProvider.notifier);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: IconBadge(icon: AppIcons.settings, size: ActionSheet.iconSize),
          ),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: FitText(l.scannerCameraSettings, textAlign: TextAlign.center, style: SheetTitle.styleOf(theme)),
          ),
          const SizedBox(height: 8),
          Text(
            l.scannerCameraSettingsLead,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 20),
          DecoratedBox(
            decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                _SwitchRow(
                  icon: AppIcons.scan,
                  title: l.scannerCameraAuto,
                  note: l.scannerCameraAutoNote,
                  value: s.auto,
                  onChanged: c.setAuto,
                ),
                Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.5)),
                _SwitchRow(
                  icon: AppIcons.gridFour,
                  title: l.scannerCameraGrid,
                  note: l.scannerCameraGridNote,
                  value: s.grid,
                  onChanged: c.setGrid,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          WideButton(label: l.scannerCameraDone, onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.note,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            child: Row(
              children: [
                TintedGlyph(icon: icon, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Katta matnda ham so'z bo'linmaydi (shrift kichrayadi).
                      FitText(title, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      FitText(note, style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AppSwitch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Birinchi ochilishda (bir marta): "Namuna bilan sinab ko'ring" — stol ustidagi namuna hujjat, ustidan
/// brend chizig'i o'tadi (uch marta, keyin to'xtaydi); "O'tkazib yuborish" va "Keyingi qadam". Natija:
/// true — namunani skanerlash.
Future<bool> showScanCameraTip(BuildContext context) async =>
    await showActionSheet<bool>(context, builder: (sheet) => const ScanCameraTipSheet()) ?? false;

class ScanCameraTipSheet extends StatefulWidget {
  const ScanCameraTipSheet({super.key});

  /// Namuna surati (ilova ichida).
  static const sample = 'assets/images/scanner/sample_doc.jpg';

  @override
  State<ScanCameraTipSheet> createState() => _ScanCameraTipSheetState();
}

class _ScanCameraTipSheetState extends State<ScanCameraTipSheet> with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Uch o'tish, so'ng tinch (kadr so'ralmaydi); "Harakatni kamaytirish"da — yo'q.
    if (!reduceMotionOf(context)) _sweep.repeat(count: 3);
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 11,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Semantics(
                    image: true,
                    label: l.scannerCameraTipImage,
                    child: Image.asset(
                      ScanCameraTipSheet.sample,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.55),
                    ),
                  ),
                  IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _sweep,
                      builder: (_, _) => CustomPaint(painter: ScanSweepPainter(_sweep.value, cs.primary)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: FitText(l.scannerCameraTipTitle, textAlign: TextAlign.center, style: SheetTitle.styleOf(theme)),
          ),
          const SizedBox(height: 8),
          Text(
            l.scannerCameraTipText,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 24),
          WideButton(label: l.scannerCameraTipNext, onPressed: () => Navigator.of(context).pop(true)),
          const SizedBox(height: 4),
          SizedBox(
            height: 48,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: FitText(l.scannerCameraTipSkip, style: theme.textTheme.labelLarge!.copyWith(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
