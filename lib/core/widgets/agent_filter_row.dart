import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_icons.dart';
import '../utils/reduce_motion.dart';
import 'fade_slide_in.dart';
import 'motion_size.dart';

/// Agent qo'ygan bitta filtr (kapsula): [id] — sahifa ichidagi nom (`date`, `payment`, `client`…).
@immutable
class AgentFilterChipData {
  const AgentFilterChipData({required this.id, required this.label});

  final String id;
  final String label;
}

/// Agent (yoki havola) qo'ygan filtrlar: kichik AI uchquni bilan ko'k kapsulalar ("✦ Bugun ×"), har biri bosilsa
/// olib tashlanadi. Doim BITTA qator (1-qoida): sig'masa yonga suriladi, o'ng cheti so'nadi. Kapsulalar yo'q — hech
/// narsa chizilmaydi (joy ham olinmaydi); paydo bo'lishi va yo'qolishi silliq.
class AgentFilterRow extends StatefulWidget {
  const AgentFilterRow({
    super.key,
    required this.chips,
    required this.onRemove,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<AgentFilterChipData> chips;
  final ValueChanged<String> onRemove;
  final EdgeInsets padding;

  @override
  State<AgentFilterRow> createState() => _AgentFilterRowState();
}

class _AgentFilterRowState extends State<AgentFilterRow> {
  final _scroll = ScrollController();
  bool _more = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _measure() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    final more = p.maxScrollExtent - p.pixels > 1;
    if (more != _more) setState(() => _more = more);
  }

  @override
  Widget build(BuildContext context) {
    final chips = widget.chips;
    final Widget row = chips.isEmpty
        ? const SizedBox(width: double.infinity)
        : SizedBox(
            height: 48,
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) {
                WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _measure() : null);
                return false;
              },
              child: NotificationListener<ScrollNotification>(
                onNotification: (_) {
                  _measure();
                  return false;
                },
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => LinearGradient(
                    colors: [Colors.white, Colors.white, if (_more) Colors.transparent else Colors.white],
                    stops: [0, r.width <= 0 ? 1 : (1 - 28 / r.width).clamp(0.0, 1.0), 1],
                  ).createShader(r),
                  child: ListView.separated(
                    key: const ValueKey('agent-filter-row'),
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    padding: widget.padding,
                    itemCount: chips.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => FadeSlideIn(
                      key: ValueKey('agent-filter-${chips[i].id}'),
                      delay: Duration(milliseconds: 60 * i),
                      child: _Chip(chip: chips[i], onRemove: () => widget.onRemove(chips[i].id)),
                    ),
                  ),
                ),
              ),
            ),
          );
    return MotionSize(duration: motionDurationOf(context, const Duration(milliseconds: 240)), child: row);
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.chip, required this.onRemove});

  final AgentFilterChipData chip;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? Color.lerp(cs.primary, cs.onSurface, 0.35)! : cs.primary;
    // Ko'rinishi 36 pt, bosiladigan joy — qator balandligi (48 pt).
    return Semantics(
      button: true,
      label: chip.label,
      hint: l.agentFilterRemove,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('agent-filter-remove-${chip.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onRemove,
        child: Center(
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              height: 36,
              padding: const EdgeInsetsDirectional.only(start: 10, end: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [cs.primary.withValues(alpha: dark ? 0.22 : 0.12), cs.primary.withValues(alpha: dark ? 0.12 : 0.05)],
                ),
                border: Border.all(color: cs.primary.withValues(alpha: dark ? 0.55 : 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(AppIcons.sparkle, size: 14, color: ink),
                  const SizedBox(width: 6),
                  Text(
                    chip.label,
                    maxLines: 1,
                    softWrap: false,
                    style: theme.textTheme.labelLarge?.copyWith(color: ink, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 6),
                  Icon(AppIcons.close, size: 16, color: ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
