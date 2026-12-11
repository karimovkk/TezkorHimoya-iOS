import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/payment_method.dart';
import 'package:tezkor_himoya_app/features/profile/logic/payment_cards_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/action_error.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/add_card_sheet.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/bottom_action_bar.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/info_note.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/payment_card_tile.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/scrollable_fill.dart';

/// Saqlangan kartalar (faqat metama'lumot yozuvlari, to'lov vositasi emas):
/// "bank kartasi" ko'rinishidagi ro'yxat, qo'shish (pastdagi tugma) va
/// o'chirish. Tahrirlash backendda yo'q.
class PaymentCardsScreen extends ConsumerStatefulWidget {
  const PaymentCardsScreen({super.key});

  @override
  ConsumerState<PaymentCardsScreen> createState() => _PaymentCardsScreenState();
}

class _PaymentCardsScreenState extends ConsumerState<PaymentCardsScreen> {
  final _busy = <String>{};

  Future<void> _add() async {
    final added = await showAddCardPage(context);
    if (added == true && mounted) showSnack(context, AppLocalizations.of(context).profileSaved);
  }

  Future<void> _remove(PaymentMethod c) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      title: l.profileCardRemoveTitle,
      message: l.profileCardRemoveText(paymentCardLabel(l, c)),
      confirmLabel: l.commonDelete,
      danger: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy.add(c.id));
    try {
      await ref.read(paymentCardsProvider.notifier).remove(c.id);
    } catch (e) {
      if (mounted) showActionError(context, l.profileRemoveFailed, e);
    } finally {
      if (mounted) setState(() => _busy.remove(c.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: Text(l.profileMenuCards)),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(label: l.profileCardsAdd, icon: AppIcons.addCard, onPressed: _add),
      ),
      body: RefreshIndicator.adaptive(
        // Xato ekranda ko'rsatiladi.
        onRefresh: () => ref.refresh(paymentCardsProvider.future).then<void>((_) {}, onError: (_) {}),
        child: AsyncView<List<PaymentMethod>>(
          value: ref.watch(paymentCardsProvider),
          onRetry: () => ref.invalidate(paymentCardsProvider),
          loading: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: const [
              Skeleton(height: 138, radius: 20),
              SizedBox(height: 12),
              Skeleton(height: 138, radius: 20),
            ],
          ),
          isEmpty: (list) => list.isEmpty,
          empty: ScrollableFill(
            child: EmptyView(icon: AppIcons.duoCard, title: l.profileCardsEmpty, message: l.profileCardsEmptyText),
          ),
          data: (list) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              for (final (i, c) in list.indexed) ...[
                if (i > 0) const SizedBox(height: 12),
                FadeSlideIn(
                  delay: Duration(milliseconds: 40 * math.min(i, 6)),
                  child: PaymentCardTile(
                    card: c,
                    busy: _busy.contains(c.id),
                    onRemove: _busy.contains(c.id) ? null : () => _remove(c),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FadeSlideIn(
                delay: Duration(milliseconds: 40 * math.min(list.length, 6)),
                child: InfoNote(text: l.profileCardsSafeNote, icon: AppIcons.lock, tone: AppTone.neutral),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
