import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_reply_frame.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_typing_dots.dart';

/// Javob kutilmoqda: "yozmoqda" nuqtalari, [label] ("Javob tayyorlanmoqda…") va o'tgan
/// vaqt (mm:ss). Soat har soniyada faqat shu qatorni yangilaydi; sahifa
/// yashirin bo'lsa (ustida sahifa, boshqa tab) — yangilamaydi.
class AiChatThinking extends StatefulWidget {
  const AiChatThinking({
    super.key,
    required this.since,
    required this.name,
    required this.label,
    required this.elapsedLabel,
  });

  final DateTime since;

  /// Javob beruvchining nomi (avatar yonida).
  final String name;

  /// Kutish matni.
  final String label;

  /// Ekran o'quvchi uchun soat oldidagi so'z ("O'tgan vaqt").
  final String elapsedLabel;

  @override
  State<AiChatThinking> createState() => _AiChatThinkingState();
}

class _AiChatThinkingState extends State<AiChatThinking> {
  Timer? _timer;
  ValueListenable<TickerModeData>? _mode;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && (_mode?.value.enabled ?? true)) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mode = TickerMode.getValuesNotifier(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final sec = math.max(0, DateTime.now().difference(widget.since).inSeconds);
    final clock = '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')}';
    return AiChatReplyFrame(
      name: widget.name,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          const AiChatTypingDots(),
          const SizedBox(width: 12),
          // Katta matnda uzun so'z bo'linmasin — shrift biroz kichrayadi.
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: FitText(widget.label, minScale: 0.6, style: theme.textTheme.titleSmall!),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            clock,
            semanticsLabel: '${widget.elapsedLabel} $clock',
            style: theme.textTheme.labelMedium?.copyWith(
              color: cs.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
