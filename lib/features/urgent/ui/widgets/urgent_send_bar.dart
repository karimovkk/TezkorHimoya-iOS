import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_service.dart';

/// Pastki paneldagi amal.
enum UrgentSendAction {
  /// Oddiy xizmat: "So'rov yuborish".
  send,

  /// Darhol xizmat: navbatchi advokatga audio qo'ng'iroq.
  audio,

  /// Darhol xizmat: video qo'ng'iroq (ovozli ochiladi, advokat javob berishi bilan kamera yoqiladi).
  video,

  /// Darhol xizmat: chat orqali (faqat katalog bersa — [UrgentService.offersChat]).
  chat,
}

/// Xizmat sahifasining pastki paneli (xizmat sahifasi uslubi, 2026-11-21 v3; narx "Narx va shartlar" kapsulasida):
/// - oddiy xizmatda — BITTA to'liq enli ko'k tugma "So'rov yuborish";
/// - darhol xizmatda (shoshilinch, YTH; 2026-12-04, egasi: "qo'ng'iroqni 2 xil qilish kerak — audio, video") — ikki
///   teng ko'k tugma yonma-yon: 📞 "Audio qo'ng'iroq" va 🎥 "Video qo'ng'iroq". Sig'masa — qisqa nom ("Audio", "Video"),
///   u ham sig'masa (tor ekran, katta matn) — ustma-ust, to'liq nom bilan. Katalog chatni bersa — ostida och ko'k
///   "Chat orqali yozish" butun enda.
///
/// Nom "…" bilan kesilmaydi ([WideButton]); ekran o'quvchiga doim to'liq nom. [busy] — bosilgan tugmada aylana,
/// hammasi nofaol (ikkinchi pullik so'rov ketmasin). Panel sahifa tanasida turadi — klaviatura ochilsa u bilan birga
/// ko'tariladi. Oq fon, yengil soya (qorong'ida — ingichka chiziq).
class UrgentSendBar extends StatelessWidget {
  const UrgentSendBar({super.key, required this.actions, required this.onAction, this.busy});

  /// Xizmat bo'yicha panel.
  factory UrgentSendBar.of(
    UrgentService s, {
    Key? key,
    required ValueChanged<UrgentSendAction>? onAction,
    UrgentSendAction? busy,
  }) => UrgentSendBar(key: key, actions: actionsOf(s), onAction: onAction, busy: busy);

  /// Ko'rinadigan amallar (tartibi — paneldagidek).
  final List<UrgentSendAction> actions;

  /// null — nofaol.
  final ValueChanged<UrgentSendAction>? onAction;

  /// Ketayotgan amal — o'sha tugmada aylana, hammasi nofaol.
  final UrgentSendAction? busy;

  static List<UrgentSendAction> actionsOf(UrgentService s) => s.immediateCall
      ? [UrgentSendAction.audio, UrgentSendAction.video, if (s.offersChat) UrgentSendAction.chat]
      : const [UrgentSendAction.send];

  /// Tugmaning to'liq nomi (testlar ham shu bilan topadi).
  static String labelOf(AppLocalizations l, UrgentSendAction a) => switch (a) {
    UrgentSendAction.send => l.urgentSubmit,
    UrgentSendAction.audio => l.urgentCallAudio,
    UrgentSendAction.video => l.urgentCallVideo,
    UrgentSendAction.chat => l.urgentConnectChat,
  };

  static String _shortOf(AppLocalizations l, UrgentSendAction a) => switch (a) {
    UrgentSendAction.audio => l.urgentCallAudioShort,
    UrgentSendAction.video => l.urgentCallVideoShort,
    _ => labelOf(l, a),
  };

  static IconData iconOf(UrgentSendAction a) => switch (a) {
    UrgentSendAction.send => AppIcons.send,
    UrgentSendAction.audio => AppIcons.callFill,
    UrgentSendAction.video => AppIcons.videoFill,
    UrgentSendAction.chat => AppIcons.chat,
  };

  static Key keyOf(UrgentSendAction a) => ValueKey('urgent-send-${a.name}');

  static const _gap = 10.0;
  static const _iconSize = 20.0;
  static const _iconGap = 8.0;
  static const _padding = 40.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        border: dark ? Border(top: BorderSide(color: cs.outlineVariant)) : null,
        boxShadow: dark
            ? null
            : [BoxShadow(color: cs.shadow.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: _actions(context)),
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final l = AppLocalizations.of(context);
    final calls = actions.where((a) => a == UrgentSendAction.audio || a == UrgentSendAction.video).toList();
    final rest = actions.where((a) => !calls.contains(a)).toList();
    final restButtons = [for (final a in rest) _button(l, a, short: false)];
    if (calls.length < 2) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, a) in [...calls, ...rest].indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            _button(l, a, short: false),
          ],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        bool fit(bool short, double width) =>
            calls.every((a) => _fits(context, short ? _shortOf(l, a) : labelOf(l, a), width));
        final Widget pair;
        final half = (box.maxWidth - _gap) / 2;
        final side = fit(false, half) ? false : (fit(true, half) ? true : null);
        if (side != null) {
          pair = Row(
            children: [
              Expanded(child: _button(l, calls[0], short: side)),
              const SizedBox(width: _gap),
              Expanded(child: _button(l, calls[1], short: side)),
            ],
          );
        } else {
          // Ustma-ust: belgi bilan bir qatorga sig'adigan eng to'liq nom; hech biri sig'masa — to'liq nom o'raladi
          // (WideButton belgini o'zi tashlaydi).
          final short = !fit(false, box.maxWidth) && fit(true, box.maxWidth);
          pair = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _button(l, calls[0], short: short),
              const SizedBox(height: 8),
              _button(l, calls[1], short: short),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            pair,
            for (final b in restButtons) ...[const SizedBox(height: 8), b],
          ],
        );
      },
    );
  }

  Widget _button(AppLocalizations l, UrgentSendAction a, {required bool short}) {
    final full = labelOf(l, a);
    final on = onAction;
    final onPressed = busy != null || on == null ? null : () => on(a);
    // Ekran o'quvchiga doim to'liq nom, qisqa yozuv emas.
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: full,
      onTap: onPressed,
      excludeSemantics: true,
      child: WideButton(
        key: keyOf(a),
        label: short ? _shortOf(l, a) : full,
        icon: iconOf(a),
        kind: a == UrgentSendAction.chat ? WideButtonKind.tonal : WideButtonKind.primary,
        busy: busy == a,
        onPressed: onPressed,
      ),
    );
  }

  /// [label] belgi bilan bir qatorga [width] ichida sig'adimi ([WideButton] ichki chetlari bilan).
  static bool _fits(BuildContext context, String label, double width) {
    final theme = Theme.of(context);
    final style =
        theme.filledButtonTheme.style?.textStyle?.resolve(const <WidgetState>{}) ?? theme.textTheme.labelLarge;
    final p = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = p.width;
    p.dispose();
    return w + _iconSize + _iconGap + _padding <= width;
  }
}
