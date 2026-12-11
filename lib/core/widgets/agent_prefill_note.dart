import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../utils/reduce_motion.dart';
import 'fade_slide_in.dart';

/// Agent to'ldirgan forma tepasidagi belgi: "✦ Agent tayyorladi, tekshirib saqlang". Ko'k shisha karta, chapda
/// yorqin uchqun; paydo bo'lganda ustidan bir marta nur o'tadi, keyin tinch (kadr yo'q). "Harakatni kamaytirish"da
/// harakatsiz. Forma hech qachon o'zi saqlanmaydi — bu belgi foydalanuvchiga shuni eslatadi.
class AgentPrefillNote extends StatefulWidget {
  const AgentPrefillNote({super.key, required this.text, this.onClose, this.closeLabel = ''});

  final String text;

  /// Belgini yopish ("×", 48 pt); null — yopilmaydi.
  final VoidCallback? onClose;
  final String closeLabel;

  @override
  State<AgentPrefillNote> createState() => _AgentPrefillNoteState();
}

class _AgentPrefillNoteState extends State<AgentPrefillNote> with SingleTickerProviderStateMixin {
  late final _shine = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context)) return;
    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (mounted) _shine.forward();
    });
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? Color.lerp(cs.primary, cs.onSurface, 0.35)! : cs.primary;
    final card = Container(
      key: const ValueKey('agent-prefill-note'),
      padding: EdgeInsetsDirectional.fromSTEB(12, widget.onClose == null ? 12 : 0, widget.onClose == null ? 14 : 0, widget.onClose == null ? 12 : 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [cs.primary.withValues(alpha: dark ? 0.24 : 0.12), cs.primary.withValues(alpha: dark ? 0.10 : 0.04)],
        ),
        border: Border.all(color: cs.primary.withValues(alpha: dark ? 0.5 : 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [cs.primary, Color.lerp(cs.primary, cs.surface, 0.2)!]),
              boxShadow: [BoxShadow(color: cs.primary.withValues(alpha: 0.35), blurRadius: 10)],
            ),
            child: Icon(AppIcons.sparkle, size: 17, color: cs.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.text,
              style: theme.textTheme.bodyMedium?.copyWith(color: ink, fontWeight: FontWeight.w600, height: 1.3),
            ),
          ),
          if (widget.onClose case final close?)
            Semantics(
              button: true,
              label: widget.closeLabel,
              excludeSemantics: true,
              child: InkResponse(
                key: const ValueKey('agent-prefill-note-close'),
                onTap: close,
                radius: 24,
                child: SizedBox.square(dimension: 48, child: Icon(AppIcons.close, size: 18, color: ink)),
              ),
            ),
        ],
      ),
    );
    return Semantics(
      liveRegion: true,
      child: FadeSlideIn(
        child: AnimatedBuilder(
          animation: _shine,
          builder: (context, child) {
            final t = _shine.value;
            if (t <= 0 || t >= 1) return child!;
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (r) => LinearGradient(
                begin: const Alignment(-1, -0.4),
                end: const Alignment(1, 0.4),
                colors: [Colors.transparent, Colors.white.withValues(alpha: dark ? 0.16 : 0.42), Colors.transparent],
                stops: [(t - 0.25).clamp(0.0, 1.0), t, (t + 0.25).clamp(0.0, 1.0)],
              ).createShader(r),
              child: child,
            );
          },
          child: card,
        ),
      ),
    );
  }
}
