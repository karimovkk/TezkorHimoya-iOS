import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/org/models/org_member.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/org/org_invitations_controller.dart';

/// Tashkilotga a'zolik taklifi (2026-12-06, backend `dc210de`): bosh sahifada, javob kutayotgan buyurtmadan keyin.
/// Oq karta, holat qatori (tashkilot belgisi, sarlavha, kim taklif qilgani, lavozim) va ikki tugma — «Rad etish»
/// (tasdiq oynasi bilan) va «Qabul qilish». Bir nechta taklif bo'lsa — eng yangisi; javobdan keyin keyingisi.
class OrgInvitationCard extends ConsumerStatefulWidget {
  const OrgInvitationCard({super.key, required this.invitation});

  final OrgMember invitation;

  /// Ko'rsatiladigan taklif (bo'lmasa — null).
  static OrgMember? watch(WidgetRef ref) {
    final list = ref.watch(orgInvitationsProvider).value ?? const <OrgMember>[];
    return list.isEmpty ? null : list.first;
  }

  /// Izoh: kim taklif qildi va (bo'lsa) lavozim — har biri o'z gapi.
  static String textOf(AppLocalizations l, OrgMember m) => [
    m.organizationName.isNotEmpty ? l.organizationInviteTextNamed(m.organizationName) : l.organizationInviteText,
    if (m.title.isNotEmpty) l.organizationInviteRole(m.title),
  ].join('\n');

  @override
  ConsumerState<OrgInvitationCard> createState() => _OrgInvitationCardState();
}

class _OrgInvitationCardState extends ConsumerState<OrgInvitationCard> {
  /// Ketayotgan javob (true — qabul, false — rad); null — bo'sh.
  bool? _busy;

  static const _gap = 10.0;

  Future<void> _answer(bool accept) async {
    final l = AppLocalizations.of(context);
    if (!accept) {
      final ok = await showActionSheet<bool>(
        context,
        builder: (sheet) => ActionSheet(
          icon: AppIcons.duoWarning,
          title: l.organizationInviteDeclineTitle,
          lead: l.organizationInviteDeclineText,
          danger: true,
          confirmLabel: l.organizationInviteDecline,
          onConfirm: () => Navigator.of(sheet).pop(true),
          cancelLabel: l.commonBack,
          onCancel: () => Navigator.of(sheet).pop(false),
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => _busy = accept);
    try {
      await ref.read(orgInvitationsProvider.notifier).answer(widget.invitation, accept: accept);
      if (!mounted) return;
      showSnack(context, accept ? l.organizationInviteAccepted : l.organizationInviteDeclined);
      // A'zolik kabinetdagi ruxsatlarni o'zgartirishi mumkin.
      if (accept) unawaited(ref.read(cabinetProvider.notifier).refresh());
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  /// [label] tugmada bir qatorda [width] ga sig'adimi ([WideButton] ichki chetlari bilan).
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
    return w + 40 <= width;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = widget.invitation;
    final busy = _busy != null;
    final yes = WideButton(
      key: const ValueKey('org-invite-accept'),
      label: l.organizationInviteAccept,
      busy: _busy == true,
      onPressed: busy ? null : () => unawaited(_answer(true)),
    );
    final no = WideButton(
      key: const ValueKey('org-invite-decline'),
      label: l.organizationInviteDecline,
      kind: WideButtonKind.secondary,
      busy: _busy == false,
      onPressed: busy ? null : () => unawaited(_answer(false)),
    );
    return AppCard(
      key: ValueKey('org-invite-${m.organizationId}'),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StateBar(icon: AppIcons.organization, title: l.organizationInviteTitle, text: OrgInvitationCard.textOf(l, m)),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final half = (c.maxWidth - _gap) / 2;
              final side =
                  _fits(context, l.organizationInviteDecline, half) && _fits(context, l.organizationInviteAccept, half);
              if (!side) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [yes, const SizedBox(height: 8), no],
                );
              }
              return Row(
                children: [
                  Expanded(child: no),
                  const SizedBox(width: _gap),
                  Expanded(child: yes),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
