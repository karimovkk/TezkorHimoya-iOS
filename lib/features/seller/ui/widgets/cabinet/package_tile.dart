import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/seller_package.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_packages_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_limits_card.dart';

/// Paketning bitta tarifi (web `spk__tier`): tarif belgisi va nomi, holati
/// (ko'k — faol, kulrang — qolgani), qat'iy narx, muddat, tarkibidan uchtasi,
/// Premium uchun kengaytirilgan tekshiruv holati; mos kelmasa — sababi
/// (nomuvofiqlik sabablari, yoqilmagan xizmatlar soni, tarif shartlari) va
/// tugma YO'Q; mos kelsa — bitta amal: "Yoqish", "Qayta yoqish" yoki
/// "To'xtatish". Amal 403 bilan rad etilgan bo'lsa ([denied]) — tugmasiz.
class PackageTile extends StatelessWidget {
  const PackageTile({
    super.key,
    required this.package,
    required this.busy,
    required this.denied,
    required this.onAction,
    this.failure,
    this.onDismissFailure,
  });

  final SellerPackage package;
  final bool busy;
  final bool denied;
  final ValueChanged<PackageAction> onAction;

  /// Oxirgi amal tarif shartlari sababli rad etilgan bo'lsa — sabablari.
  final TierFailure? failure;
  final VoidCallback? onDismissFailure;

  static String tierLabel(AppLocalizations l, String tariff) => switch (tariff) {
    'BASIC' => l.sellerPackagesTierBasic,
    'STANDARD' => l.sellerPackagesTierStandard,
    'PREMIUM' => l.sellerPackagesTierPremium,
    _ => tariff,
  };

  static IconData tierIcon(String tariff) => switch (tariff) {
    'STANDARD' => AppIcons.star,
    'PREMIUM' => AppIcons.premium,
    _ => AppIcons.layers,
  };

  /// Nomuvofiqlik sababi: taniqli kod — ilova matni, bo'lmasa backend matni.
  static String reasonText(BuildContext context, String r) {
    final l = AppLocalizations.of(context);
    return switch (r) {
      'extended_verification_required' => l.sellerPackagesReasonExtended,
      'base_verification_required' => l.sellerPackagesReasonBase,
      'required_services_disabled' => l.sellerPackagesReasonServices,
      'provider_tier_mismatch' => l.sellerPackagesReasonTier,
      'package_seller_profile_missing' => l.sellerPackagesReasonProfile,
      _ => serverText(context, r.contains(' ') ? r : r.replaceAll('_', ' ')),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final p = package;
    final state = p.state;
    final el = p.eligibility;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final listRules = el.eligible ? const <EligibilityRuleResult>[] : el.failedRules;
    final stateText = switch (state) {
      PackageState.active => l.sellerPackagesStateActive,
      PackageState.paused => l.sellerPackagesStatePaused,
      PackageState.available => l.sellerPackagesStateAvailable,
      PackageState.blocked => l.sellerPackagesStateBlocked,
    };
    final action = denied || state == PackageState.blocked || (state == PackageState.paused && !el.eligible)
        ? null
        : switch (state) {
            PackageState.active => PackageAction.disable,
            PackageState.paused => PackageAction.activate,
            _ => PackageAction.enable,
          };
    final lockShown = (!el.eligible || failure != null || listRules.isNotEmpty) && action == null;
    final hasContents = p.included.isNotEmpty || p.tariff == 'PREMIUM';
    // 2026-11-24 (egasi: "Xizmatlarim pageni to'liq tugatib to'g'irla"): tarif — ixcham qator. Tarkibi va
    // "nega yoqib bo'lmaydi" sahifada uzun ro'yxat emas, pastki oynada.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconTile(
              icon: tierIcon(p.tariff),
              size: 28,
              color: state == PackageState.blocked ? cs.onSurfaceVariant : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tierLabel(l, p.tariff),
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  // Narx nom ostida: tor ekranda katta matnda ham nom va narx bir-birini siqmaydi.
                  FitText(
                    somNb(p.price, lang),
                    minScale: 0.6,
                    style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stateText,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: state == PackageState.active ? blue : cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 38, top: 2),
          child: LayoutBuilder(
            builder: (context, c) {
              final info = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.duration.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(AppIcons.timer, size: 15, color: cs.onSurfaceVariant),
                          const SizedBox(width: 6),
                          Flexible(child: Text(serverText(context, p.duration), style: muted)),
                        ],
                      ),
                    ),
                  if (hasContents)
                    _LinkButton(label: l.sellerPackagesContents, onPressed: () => _showContents(context)),
                ],
              );
              if (action == null) return info;
              final button = _ActionButton(
                label: switch (action) {
                  PackageAction.disable => l.sellerPackagesDisable,
                  PackageAction.activate => l.sellerPackagesActivate,
                  PackageAction.enable => l.sellerPackagesEnable,
                },
                secondary: action == PackageAction.disable,
                busy: busy,
                onPressed: busy ? null : () => onAction(action),
              );
              // Tor joyda yoki katta matnda tugma o'z qatorida (nomi kesilmaydi, so'z bo'linmaydi).
              final stack = c.maxWidth < 280 || MediaQuery.textScalerOf(context).scale(1) > 1.15;
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    const SizedBox(height: 6),
                    SizedBox(width: double.infinity, child: button),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 8),
                  Flexible(child: button),
                ],
              );
            },
          ),
        ),
        if (lockShown || failure != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 38),
            child: _LockLine(
              text: l.sellerPackagesLockedShort,
              why: l.sellerPackagesWhy,
              onPressed: () => _showWhy(context, listRules),
            ),
          ),
      ],
    );
  }

  /// Tarif tarkibi — pastki oynada (sahifada uzun ro'yxat yo'q).
  void _showContents(BuildContext context) {
    final l = AppLocalizations.of(context);
    final el = package.eligibility;
    _showInfoSheet(context, '${tierLabel(l, package.tariff)} · ${l.sellerPackagesContents}', [
      for (final x in package.included) _bulletRow(context, AppIcons.check, serverText(context, x)),
      if (package.tariff == 'PREMIUM')
        _bulletRow(
          context,
          AppIcons.shieldCheck,
          el.extendedVerified ? l.sellerPackagesExtendedOk : l.sellerPackagesExtendedNeeded,
        ),
    ]);
  }

  /// Nega yoqib bo'lmaydi — to'liq sabablar pastki oynada; × — rad etish sabablarini yopadi.
  void _showWhy(BuildContext context, List<EligibilityRuleResult> listRules) {
    final l = AppLocalizations.of(context);
    final el = package.eligibility;
    final f = failure;
    final box = f != null
        ? _WhyBox(
            title: l.sellerPackagesTierTitle,
            message: f.message.isEmpty ? '' : serverText(context, f.message),
            rules: f.failedRules,
            reasons: [for (final r in f.reasons) reasonText(context, r)],
            hint: l.sellerPackagesTierHint,
            onDismiss: onDismissFailure == null
                ? null
                : () {
                    Navigator.of(context, rootNavigator: true).pop();
                    onDismissFailure!();
                  },
          )
        : listRules.isNotEmpty
        ? _WhyBox(
            title: l.sellerPackagesTierTitle,
            rules: listRules,
            reasons: [for (final r in el.reasons) reasonText(context, r)],
            note: el.missingServiceIds.isEmpty ? '' : l.sellerPackagesMissingServices(el.missingServiceIds.length),
            hint: l.sellerPackagesTierHint,
          )
        : _WhyBox(
            title: l.sellerPackagesNotEligible,
            reasons: [for (final r in el.reasons) reasonText(context, r)],
            note: el.missingServiceIds.isEmpty ? '' : l.sellerPackagesMissingServices(el.missingServiceIds.length),
          );
    _showInfoSheet(context, tierLabel(l, package.tariff), [box]);
  }

  static Widget _bulletRow(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 18, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.35))),
        ],
      ),
    );
  }

  static void _showInfoSheet(BuildContext context, String title, List<Widget> children) {
    final l = AppLocalizations.of(context);
    showActionSheet<void>(
      context,
      builder: (sheet) {
        final theme = Theme.of(sheet);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(fontFamily: AppText.display, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                onPressed: () => Navigator.of(sheet).pop(),
                child: Text(l.commonClose),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "Tarkibi ›" — kichik havola (≥ 48 pt).
class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.padded,
      alignment: AlignmentDirectional.centerStart,
    ),
    onPressed: onPressed,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tor joyda nom kesilmaydi — biroz kichrayadi.
        Flexible(child: FitText(label, minScale: 0.7, style: const TextStyle())),
        const Icon(AppIcons.chevronRight, size: 16),
      ],
    ),
  );
}

/// Yoqib bo'lmaydigan tarif: qulf, qisqa sabab va "Nega? ›" (to'liq sabablar oynada).
class _LockLine extends StatelessWidget {
  const _LockLine({required this.text, required this.why, required this.onPressed});

  final String text;
  final String why;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lead = Row(
      children: [
        Icon(AppIcons.lock, size: 15, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ),
      ],
    );
    // Tor joyda yoki katta matnda "Nega? ›" o'z qatorida — so'z bo'linmaydi.
    return LayoutBuilder(
      builder: (context, c) {
        final stack = c.maxWidth < 280 || MediaQuery.textScalerOf(context).scale(1) > 1.15;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 4), child: lead),
              _LinkButton(label: why, onPressed: onPressed),
            ],
          );
        }
        return Row(
          children: [
            Flexible(child: lead),
            const SizedBox(width: 6),
            Flexible(
              child: _LinkButton(label: why, onPressed: onPressed),
            ),
          ],
        );
      },
    );
  }
}

/// Paket amali — ixcham tugma (ko'k yoki — to'xtatishda — chegarali; 2026-11-24 dan to'liq enli emas);
/// nomi hech qachon kesilmaydi va so'z o'rtasidan bo'linmaydi: bitta uzun so'z
/// ("Приостановить") tor ekranda katta matnda sig'masa — shrift biroz
/// kichrayadi. Bosish joyi ≥ 48 pt; amal paytida — aylana.
class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.secondary, required this.busy, required this.onPressed});

  final String label;
  final bool secondary;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = ButtonStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
      minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
    );
    final child = busy
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: theme.colorScheme.onSurfaceVariant),
          )
        // Uslub va rang — tugmaning o'zidan (DefaultTextStyle).
        : FitText(label, textAlign: TextAlign.center, minScale: 0.6, style: const TextStyle());
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 112),
      child: secondary
          ? OutlinedButton(style: style, onPressed: onPressed, child: child)
          : FilledButton(style: style, onPressed: onPressed, child: child),
    );
  }
}

/// Nega yoqib bo'lmaydi: sarlavha, backend xabari, bajarilmagan shartlar
/// (nomi va sabablari), boshqa sabablar, izoh va maslahat. Kulrang fon,
/// qizil yo'q (bu xato emas — shart).
class _WhyBox extends StatelessWidget {
  const _WhyBox({
    required this.title,
    this.message = '',
    this.rules = const [],
    this.reasons = const [],
    this.note = '',
    this.hint = '',
    this.onDismiss,
  });

  final String title;
  final String message;
  final List<EligibilityRuleResult> rules;
  final List<String> reasons;
  final String note;
  final String hint;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final body = theme.textTheme.bodySmall?.copyWith(height: 1.35);
    Widget bullet(String text, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: style ?? body),
          Expanded(child: FitText(text, minScale: 0.7, style: (style ?? body)!)),
        ],
      ),
    );
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 12),
      decoration: BoxDecoration(color: insetColorOf(theme), borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(AppIcons.info, size: 18, color: cs.onSurfaceVariant),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                ),
              ),
              if (onDismiss != null)
                IconButton(
                  tooltip: l.commonClose,
                  onPressed: onDismiss,
                  icon: Icon(AppIcons.close, size: 18, color: cs.onSurfaceVariant),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 26, end: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (message.isNotEmpty) ...[const SizedBox(height: 4), Text(message, style: body)],
                for (final r in rules) ...[
                  const SizedBox(height: 6),
                  Text(
                    r.title.isNotEmpty ? serverText(context, r.title) : l.sellerPackagesTierRuleUntitled,
                    style: body?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (r.reasons.isEmpty)
                    bullet(l.sellerPackagesTierNoReason, style: muted)
                  else
                    for (final x in r.reasons) bullet(serverText(context, x)),
                ],
                for (final r in reasons) bullet(r),
                if (note.isNotEmpty) ...[const SizedBox(height: 6), Text(note, style: muted)],
                if (hint.isNotEmpty) ...[const SizedBox(height: 6), Text(hint, style: muted)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
