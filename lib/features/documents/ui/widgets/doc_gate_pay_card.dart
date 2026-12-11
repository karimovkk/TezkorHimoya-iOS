import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/click_pay_card.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_payment_gate.dart';

/// Advokat tekshiruvi to'lovi (darvoza) — Click yoki ATMOS kartasi
/// (MOBILE 2026-11-21 §1.2): to'lov id si darvozadan (`payment_gate.payment_id`
/// yoki javob tepasidagi `payment.id` — [DocPaymentGate.merge]), provayder —
/// darvozadan, bo'lmasa so'rovdan ([fallbackProvider]).
///
/// Havola faqat hozirgina yuborilgan javobdagi darvozada ishlatiladi
/// ([DocPaymentGate.linkAt]); karta uni shu javobdan keyin [freshFor] ichida
/// o'zi ochadi. `GET` dan o'qilgan darvozada havola ishlatilmaydi — bosilganda
/// o'sha to'lovga yangisi so'raladi (`POST /payments/{id}/{click|atmos}/checkout`).
/// "To'landi" faqat backenddan; to'langach so'rov advokatlarga o'zi boradi
/// ([onChanged] — so'rov qayta o'qiladi).
///
/// Darvoza yoki uning to'lov id si yo'q — kartani ochib bo'lmaydi: izoh va
/// "Yordam" (so'rov bosqichga kirganda bir marta qayta o'qiladi — controller).
class DocGatePayCard extends ConsumerWidget {
  const DocGatePayCard({
    super.key,
    required this.requestId,
    required this.gate,
    required this.onChanged,
    this.fallbackProvider = '',
  });

  final String requestId;

  /// null — darvoza hali ma'lum emas (to'lov id si ham yo'q).
  final DocPaymentGate? gate;

  /// To'landi yoki holat eskirdi — so'rov qayta o'qiladi.
  final VoidCallback onChanged;

  /// Darvozada provayder bo'lmasa — so'rovdagisi (`DocRequest.paymentProvider`).
  final String fallbackProvider;

  /// Yuborilgan javobdan keyin karta to'lov sahifasini o'zi ochadigan vaqt.
  static const freshFor = Duration(minutes: 2);

  /// Darvozaning to'lovi (id bo'lmasa — null).
  static ClickPayment? paymentOf(DocPaymentGate gate, {String fallbackProvider = ''}) {
    final id = gate.paymentId.trim();
    if (id.isEmpty) return null;
    final named = gate.provider.isNotEmpty ? gate.provider : fallbackProvider.trim().toLowerCase();
    // Faqat Click/ATMOS; noma'lum — Click (backend standarti).
    final provider = hostedCheckoutProviders.contains(named) ? named : 'click';
    return ClickPayment(
      id: id,
      status: PayStatus.of(gate.status),
      amount: gate.amount.round(),
      currency: gate.currency.isEmpty ? 'UZS' : gate.currency,
      provider: provider,
      url: gate.linkAt != null ? checkoutUrlOf(gate.paymentUrl, provider: provider) : null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final g = gate;
    final pay = g == null ? null : paymentOf(g, fallbackProvider: fallbackProvider);
    if (g == null || pay == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StateBar(icon: AppIcons.info, title: '', text: l.documentsGatePayMissing),
          const SizedBox(height: 10),
          WideButton(
            label: l.commonSupport,
            icon: AppIcons.support,
            kind: WideButtonKind.secondary,
            onPressed: () => context.push(Routes.support),
          ),
        ],
      );
    }
    final at = g.linkAt;
    final now = ref.read(clickClockProvider)();
    final fresh = at != null && now.difference(at) < freshFor;
    return ClickPayCard(
      args: ClickPayArgs(payment: pay, domainType: clickDomainDocument, domainId: requestId, issuedAt: at),
      autoOpen: fresh,
      onPaid: onChanged,
      onRefresh: onChanged,
    );
  }
}
