import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/camera/widgets/scan_camera_painters.dart';

/// Suratga olish tugmasi: oq halqa (~76 pt), ichida brend ko'k doira; bosilganda kichrayadi. Avtomatik
/// suratga olish kutilayotganda atrofida brend yoyi to'ladi ([hold], 0…1). [busy] — surat ishlanmoqda.
class ScanShutter extends StatefulWidget {
  const ScanShutter({super.key, required this.label, required this.onTap, required this.hold, this.busy = false});

  final String label;
  final VoidCallback? onTap;
  final Animation<double> hold;
  final bool busy;

  /// Tashqi o'lcham (yoy bilan).
  static const size = 88.0;

  @override
  State<ScanShutter> createState() => _ScanShutterState();
}

class _ScanShutterState extends State<ScanShutter> {
  bool _down = false;

  void _set(bool v) {
    if (_down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: widget.onTap,
        child: SizedBox.square(
          dimension: ScanShutter.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: widget.hold,
                  builder: (_, _) => CustomPaint(painter: ScanHoldArcPainter(widget.hold.value, cs.primary)),
                ),
              ),
              SizedBox.square(
                dimension: 76,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: AnimatedScale(
                      scale: _down ? 0.86 : 1,
                      duration: motionDurationOf(context, const Duration(milliseconds: 110)),
                      curve: Curves.easeOut,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          // Brend ko'ki to'ldirish (qorong'i temadagi tugmalar kabi — asl #0055F0).
                          color: enabled || widget.busy
                              ? AppColors.brandBlue
                              : AppColors.brandBlue.withValues(alpha: 0.4),
                        ),
                        child: widget.busy
                            ? const Padding(
                                padding: EdgeInsets.all(18),
                                child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                              )
                            : const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastki qatordagi yon tugma: 52 pt quti (belgi yoki rasm) va ostida qisqa nom (bir qator, sig'masa
/// kichrayadi — "…" yo'q).
class ScanSideButton extends StatelessWidget {
  const ScanSideButton({
    super.key,
    required this.label,
    required this.child,
    required this.onTap,
    this.semantics,
    this.boxKey,
  });

  final String label;
  final Widget child;
  final VoidCallback? onTap;

  /// Ekran o'quvchi uchun (bo'lmasa — [label]).
  final String? semantics;

  /// Quti joyi (sahifa "uchib" keladigan nishon).
  final Key? boxKey;

  static const box = 52.0;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppText.display,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: Colors.white.withValues(alpha: onTap == null ? 0.4 : 0.85),
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semantics ?? label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(key: boxKey, dimension: box, child: child),
              const SizedBox(height: 6),
              SizedBox(
                width: 84,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1, softWrap: false, style: style),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Belgili yumaloq quti (galereya, bitta / ko'p).
class ScanGlyphBox extends StatelessWidget {
  const ScanGlyphBox({super.key, required this.icon, this.dim = false});

  final IconData icon;
  final bool dim;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
    child: Center(
      child: AnimatedSwitcher(
        duration: motionDurationOf(context, const Duration(milliseconds: 180)),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: Tween(begin: 0.7, end: 1.0).animate(a), child: child),
        ),
        child: Icon(
          icon,
          key: ValueKey(icon),
          size: 26,
          color: Colors.white.withValues(alpha: dim ? 0.4 : 1),
        ),
      ),
    ),
  );
}

/// Olingan sahifalar to'plami: oxirgi sahifa (oq chegara), ortida bitta "varaq", burchakda soni (brend
/// doira). [bump] — yangi sahifa qo'shilganda nishon bir zum kattalashadi.
class ScanPagesStack extends StatelessWidget {
  const ScanPagesStack({super.key, required this.path, required this.count, required this.bump});

  final String path;
  final int count;
  final Animation<double> bump;

  @override
  Widget build(BuildContext context) {
    final scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1.28).chain(CurveTween(curve: Curves.easeOut)), weight: 45),
      TweenSequenceItem(tween: Tween<double>(begin: 1.28, end: 1).chain(CurveTween(curve: Curves.easeIn)), weight: 55),
    ]).animate(bump);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Transform.rotate(
            angle: 0.12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
        Positioned.fill(child: ScanThumb(path: path)),
        Positioned(
          right: -8,
          top: -8,
          child: ScaleTransition(
            scale: scale,
            child: Container(
              constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.brandBlue,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.black, width: 1.5),
              ),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontFamily: AppText.display,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Sahifa eskizi: oq chegara, yumaloq burchak (fayl o'qilmasa — kulrang quti).
class ScanThumb extends StatelessWidget {
  const ScanThumb({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white24,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 2))],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.file(
        File(path),
        fit: BoxFit.cover,
        cacheWidth: 240,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const ColoredBox(color: Colors.white24),
      ),
    ),
  );
}
