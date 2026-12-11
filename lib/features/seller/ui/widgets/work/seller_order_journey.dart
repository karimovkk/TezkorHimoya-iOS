import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_case.dart';

/// "Jarayon" qadamining holati.
enum JourneyState { done, current, next }

/// Bitta qadam: nom va (bo'lsa) ostida bitta kulrang yoki ko'k qator.
class JourneyStep {
  const JourneyStep({required this.title, required this.state, this.note = ''});

  final String title;
  final JourneyState state;
  final String note;
}

/// Advokat buyurtma sahifasidagi "Jarayon" (2026-12-02 qayta dizayn): oq karta, chapda tik yo'l, o'ng ustun yo'q —
/// har qadam bitta nom va ostida bitta qator (vaqt ham, muddat ham shu qatorda), shuning uchun hech narsa yonidagi
/// ustunga siqilib, yolg'iz so'z bo'lib pastga tushmaydi:
///
/// - o'tilgan qadam — hodisa ("Buyurtma berildi", "Ish boshlandi") va sanasi ("25.11.2026, 20:36");
/// - hozirgi — bosqich nomi ko'k, ostida muddat ("Muddat: 27.11.2026, 18:00") yoki "Hozirgi bosqich";
/// - oldindagilar — faqat nomi, kulrang (takroriy "Kutilmoqda" yo'q).
class SellerOrderJourney extends StatelessWidget {
  const SellerOrderJourney({super.key, required this.title, required this.steps});

  final String title;
  final List<JourneyStep> steps;

  /// Buyurtmadan qadamlar (Qabul · Boshlash · Bajarish · Topshirish).
  static List<JourneyStep> of(AppLocalizations l, SellerOrderCase c) {
    final o = c.order;
    final labels = SellerOrderCase.trackLabels(l);
    final current = c.kind == SellerOrderKind.rated ? 4 : (c.step <= 0 ? 0 : c.step - 1);
    JourneyState at(int i) =>
        i < current ? JourneyState.done : (i == current ? JourneyState.current : JourneyState.next);
    // Sana va vaqt — bitta bo'linmas bo'lak.
    String when(DateTime? d) => formatDateTime(d).replaceAll(' ', ' ');
    final due = o.expectedCompletedAt;
    String nowNote(DateTime? deadline) =>
        deadline == null ? l.sellerOrderPageNow : l.sellerOrderPageDue(when(deadline));
    JourneyStep step(int i, String doneTitle, DateTime? doneAt, {DateTime? deadline}) => switch (at(i)) {
      JourneyState.done => JourneyStep(title: doneTitle, note: when(doneAt), state: JourneyState.done),
      JourneyState.current => JourneyStep(title: labels[i], note: nowNote(deadline), state: JourneyState.current),
      JourneyState.next => JourneyStep(title: labels[i], state: JourneyState.next),
    };
    return [
      step(0, l.ordersHistoryCreated, o.createdAt),
      step(1, l.ordersHistoryStarted, o.startedAt),
      step(2, l.sellerOrderPageWorkDone, null, deadline: due),
      step(3, l.sellerOrderPageDelivered, o.completedAt),
    ];
  }

  static const _dot = 18.0;
  static const _rail = 26.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 14),
          for (final (i, s) in steps.indexed)
            Semantics(
              container: true,
              label: l.sellerOrderPageStepA11y(s.title, switch (s.state) {
                JourneyState.done => [l.sellerOrderPageStepDone, if (s.note.isNotEmpty) s.note].join(', '),
                JourneyState.current => s.note,
                JourneyState.next => l.sellerOrderPageStepNext,
              }),
              excludeSemantics: true,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: _rail,
                    child: _Rail(
                      state: s.state,
                      first: i == 0,
                      last: i == steps.length - 1,
                      downActive: i + 1 < steps.length && steps[i + 1].state != JourneyState.next,
                      color: cs.primary,
                      idle: cs.outlineVariant,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: _rail + 12, bottom: i == steps.length - 1 ? 0 : 16),
                    child: _Body(step: s),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.step});

  final JourneyStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final s = step;
    final current = s.state == JourneyState.current;
    final next = s.state == JourneyState.next;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LineFitText(
          s.title,
          maxLines: 1,
          minScale: 0.6,
          style: theme.textTheme.bodyLarge!.copyWith(
            fontWeight: next ? FontWeight.w500 : FontWeight.w700,
            color: next ? cs.onSurfaceVariant : (current ? blue : cs.onSurface),
          ),
        ),
        if (s.note.isNotEmpty) ...[
          const SizedBox(height: 2),
          LineFitText(
            s.note,
            maxLines: 1,
            minScale: 0.6,
            style: theme.textTheme.bodySmall!.copyWith(
              color: current ? blue : cs.onSurfaceVariant,
              fontWeight: current ? FontWeight.w600 : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}

/// Qadamning chap yo'li: doira va pastga chiziq (o'tilgan qism ko'k).
class _Rail extends StatelessWidget {
  const _Rail({
    required this.state,
    required this.first,
    required this.last,
    required this.downActive,
    required this.color,
    required this.idle,
  });

  final JourneyState state;
  final bool first;
  final bool last;
  final bool downActive;
  final Color color;
  final Color idle;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    const dot = SellerOrderJourney._dot;
    final current = state == JourneyState.current;
    final done = state == JourneyState.done;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        if (!last)
          Positioned(
            top: dot / 2 + 3,
            bottom: -3,
            child: Container(width: 2.5, color: downActive ? color : idle),
          ),
        if (!first)
          Positioned(top: 0, height: 4, child: Container(width: 2.5, color: state == JourneyState.next ? idle : color)),
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Container(
            width: dot,
            height: dot,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? color : surface,
              border: Border.all(color: done || current ? color : idle, width: current ? 5 : 2.5),
              boxShadow: current ? [BoxShadow(color: color.withValues(alpha: 0.28), blurRadius: 10)] : null,
            ),
          ),
        ),
      ],
    );
  }
}
