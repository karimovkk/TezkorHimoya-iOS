import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_state.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/checkout_invoice_view.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/checkout_review_view.dart';

/// Tarifni sotib olish: shartlar (to'lov usuli — Click yoki ATMOS) → to'lov
/// kartasi (sahifani ochadi va holatni kuzatadi) yoki darhol faollashgan tarif
/// → natija; bosqichlar yumshoq almashadi. Ilova qayta ochilganda (to'lov
/// sahifasidan qaytish) holat `GET /payments/{id}` bilan tekshiriladi.
/// Deep link va IAP yo'q.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.planId});

  final String planId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onResume() {
    final provider = checkoutProvider(widget.planId);
    final s = ref.read(provider).value;
    if (s != null && s.canCheckStatus) ref.read(provider.notifier).checkStatus(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final provider = checkoutProvider(widget.planId);
    final async = ref.watch(provider);
    final step = async.value?.step ?? CheckoutStep.review;
    final title = switch (step) {
      CheckoutStep.review => l.paymentsCheckoutTitle,
      CheckoutStep.invoice => l.paymentsInvoiceTitle,
      CheckoutStep.active => l.paymentsTitle,
    };
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: _BarTitle(title)),
      body: AsyncView<CheckoutState>(
        value: async,
        onRetry: () => ref.invalidate(provider),
        loading: const _CheckoutSkeleton(),
        data: (s) => AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeIn,
          child: KeyedSubtree(
            key: ValueKey(s.step),
            child: switch (s.step) {
              CheckoutStep.review => CheckoutReviewView(planId: widget.planId, state: s),
              CheckoutStep.invoice || CheckoutStep.active => CheckoutInvoiceView(planId: widget.planId, state: s),
            },
          ),
        ),
      ),
    );
  }
}

/// Sahifa sarlavhasi "…" bilan kesilmaydi: tor ekran va katta matnda shrift
/// kichrayadi, kerak bo'lsa ikki qatorga o'raladi (panel balandligida).
class _BarTitle extends StatelessWidget {
  const _BarTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = (theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge!).copyWith(height: 1.2);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: kToolbarHeight - 8),
        child: DefaultTextStyle.merge(
          softWrap: true,
          overflow: TextOverflow.clip,
          child: FitText(text, style: style, minScale: 0.5, fitHeight: true),
        ),
      ),
    );
  }
}

/// Shartlar yuklanayotganda: tarif, xulosa va yangilanish kartalari shakli.
class _CheckoutSkeleton extends StatelessWidget {
  const _CheckoutSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: const [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Skeleton(width: 48, height: 48, radius: 14),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Skeleton(width: 60, height: 11),
                        SizedBox(height: 8),
                        Skeleton(width: 190, height: 16),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18),
              Row(
                children: [
                  Skeleton(width: 80, height: 38, radius: 12),
                  SizedBox(width: 8),
                  Skeleton(width: 70, height: 38, radius: 12),
                  SizedBox(width: 8),
                  Skeleton(width: 80, height: 38, radius: 12),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              Row(children: [Skeleton(width: 80, height: 13), Spacer(), Skeleton(width: 70, height: 13)]),
              SizedBox(height: 18),
              Row(children: [Skeleton(width: 120, height: 16), Spacer(), Skeleton(width: 110, height: 22)]),
              SizedBox(height: 16),
              Skeleton(height: 44, radius: 14),
            ],
          ),
        ),
        SizedBox(height: 12),
        AppCard(
          child: Row(
            children: [
              Skeleton(width: 40, height: 40, radius: 12),
              SizedBox(width: 12),
              Skeleton(width: 160, height: 14),
              Spacer(),
              Skeleton(width: 44, height: 26, radius: 999),
            ],
          ),
        ),
      ],
    );
  }
}
