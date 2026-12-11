import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/click_pay_card.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';

import 'package:tezkor_himoya_app/features/lawyers/logic/private_chat_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/notice_banner.dart';

/// Pullik xususiy chat (buyurtmasiz) — pastdan chiqadigan oyna: narx, mavjud
/// xonani ochish yoki `POST /payments target_type=private_chat` bilan sotib
/// olish (faqat Click yoki ATMOS, MOBILE 2026-11-21 §1). To'lov sahifasini
/// Click/ATMOS kartasi ochadi va holatni kuzatadi; to'langach xona ochiladi.
/// Operator tasdig'i va tashqi brauzer yo'li yo'q.
///
/// Holat `privateChatProvider` da — profil ekrani uni kuzatib turadi, oyna
/// yopilsa ham to'lov holati yo'qolmaydi.
class PrivateChatPanel extends ConsumerWidget {
  const PrivateChatPanel({super.key, required this.sellerUserId, required this.onRoom});

  final String sellerUserId;

  /// Xona tayyor — chatni ochish kerak.
  final ValueChanged<String> onRoom;

  /// Oynani ochadi; xona tayyor bo'lsa oyna yopiladi va chat ochiladi.
  static Future<void> show(BuildContext context, {required String sellerUserId}) async {
    final roomId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => PrivateChatPanel(sellerUserId: sellerUserId, onRoom: (id) => Navigator.of(ctx).pop(id)),
    );
    if (roomId != null && context.mounted) await context.push(Routes.clientChat(roomId));
  }

  /// Click/ATMOS ([PrivateChatController.providerFor]); ro'yxat o'qilmasa — Click.
  Future<String> _provider(WidgetRef ref) async {
    try {
      return PrivateChatController.providerFor(await ref.read(paymentProvidersProvider.future));
    } catch (_) {
      return PrivateChatController.providerFor(null);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final state = ref.watch(privateChatProvider(sellerUserId));
    final ctrl = ref.read(privateChatProvider(sellerUserId).notifier);
    final payment = state.payment;
    final err = state.error;
    final errText = err is ApiError && err.isProviderUnavailable
        ? l.lawyersPaymentUnavailable
        : errorText(context, err);

    // Kutilayotgan yoki tasdiqlangan to'lov (rad etilgani — qayta sotib olish mumkin).
    final active = payment != null && !payment.isFailed ? payment : null;
    // Provayderi noma'lum to'lov — Click (backend standarti).
    final via = active == null || active.provider.isEmpty ? 'click' : active.provider;
    // Click/ATMOS hisobi: ochish, kutish, havolani yangilash va chek — to'lov kartasida.
    final card = active != null && active.id.isNotEmpty && hostedCheckoutProviders.contains(via);
    // To'lov kartasi o'z tekshiruvini qiladi; qolgan holatlarda (to'lov yozuvi to'liq
    // emas yoki to'landi-yu xona hali yo'q) — xonani qayta so'rash tugmasi.
    final recheck = active != null && (!card || state.paidNoRoom);

    return SingleChildScrollView(
      // Pastki tizim chizig'i (home indicator) ostida qolmasin.
      padding: EdgeInsets.fromLTRB(24, 0, 24, 20 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: IconBadge(icon: AppIcons.duoChatText, size: 76)),
          const SizedBox(height: 16),
          Text(
            l.lawyersPrivateChat,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            l.lawyersPrivateChatHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          // Narx — to'lov yaratilmaguncha (keyin summa xabar ichida).
          if (active == null) ...[
            const SizedBox(height: 14),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: theme.brightness == Brightness.dark ? 0.18 : 0.08),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(AppIcons.lock, size: 16, color: cs.primary),
                    const SizedBox(width: 6),
                    Text(
                      formatSom(PrivateChatController.priceUzs, lang),
                      style: theme.textTheme.titleSmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (card) ...[
            const SizedBox(height: 18),
            ClickPayCard(
              args: ClickPayArgs(
                payment: ClickPayment.fromInfo(active, provider: via),
                domainType: clickDomainPrivateChat,
                domainId: sellerUserId,
              ),
              autoOpen: true,
              onPaid: () async {
                final room = await ctrl.recheck();
                if (room != null) onRoom(room);
              },
              onRefresh: () => ctrl.recheck(),
            ),
          ] else if (active != null) ...[
            // To'lov yozuvi to'liq kelmadi (id yoki provayder yo'q): to'lov sahifasini
            // ochib bo'lmaydi — holatni tekshirish va "Yordam".
            const SizedBox(height: 18),
            NoticeBanner(
              tone: AppTone.info,
              icon: active.isPaid ? AppIcons.success : AppIcons.info,
              text: active.isPaid ? l.lawyersPaymentPaid : l.lawyersPaymentMissing,
              title: active.amount > 0 ? l.lawyersPaymentAmount(formatSom(active.amount, lang)) : null,
              child: active.isPaid
                  ? null
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => context.push(Routes.support),
                        icon: const Icon(AppIcons.support, size: 18),
                        label: Text(l.commonSupport),
                      ),
                    ),
            ),
          ],
          // To'lov tasdiqlandi, xona hali ochilmagan — kutish izohi (tekshiruv pastda).
          if (state.paidNoRoom) ...[
            const SizedBox(height: 12),
            NoticeBanner(tone: AppTone.info, icon: AppIcons.hourglass, text: l.lawyersPrivateChatPreparing),
          ],
          if (err != null && !state.busy) ...[
            const SizedBox(height: 12),
            NoticeBanner(tone: AppTone.danger, icon: AppIcons.warning, text: errText),
          ],
          if (!state.refused && (active == null || recheck)) ...[
            const SizedBox(height: 22),
            if (active == null)
              AppButton(
                label: l.lawyersPrivateChatOpen,
                icon: AppIcons.chat,
                loading: state.busy,
                onPressed: () async {
                  final provider = await _provider(ref);
                  final room = await ctrl.open(provider: provider);
                  if (room != null) onRoom(room);
                },
              )
            else
              AppButton(
                label: l.lawyersPaymentRecheck,
                icon: AppIcons.refresh,
                kind: AppButtonKind.secondary,
                loading: state.busy,
                onPressed: () async {
                  final room = await ctrl.recheck();
                  if (room != null) onRoom(room);
                },
              ),
          ],
        ],
      ),
    );
  }
}
