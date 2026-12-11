import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';
import 'package:tezkor_himoya_app/core/widgets/quote_block.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_coefficient.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_config.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_statuses.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_config_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_groups.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_status_rules.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_link_row.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_price_panel.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_status_glyph.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_status_selector.dart';

/// Xizmat kartasi ochilganda uning tagida chiqadigan blok (2026-11-23, egasi:
/// "card ustiga bosganda xizmat holatini cardning tagini o'zida chiqarsin";
/// 2026-11-24: "holatlarni cardning o'ziga ham chiqarish kerak edi, dizayn
/// premiumroq"):
///
/// 1. Holat tanlagichi — Faol · Pauzada · Nofaol ([ServiceStatusSelector]):
///    bosilgan holat darhol tanlanadi (tabletka sirpanadi, so'rov ketayotganda
///    unda aylana); server rad etsa — oldingi holatga qaytadi, sababi qisqa
///    xabarda (chaqiruvchi aytadi). "Faol" yopiq bo'lishi mumkin
///    ([ServiceStatusRules.lockOf]): qoidalar, narx yoki katalog — qulf belgisi;
///    bosilsa yo'li ochiladi ([onUnlock]) yoki tanlagich chayqaladi.
/// 2. Ostida bitta qator: tanlangan holat nimani anglatadi yoki xizmat nega
///    ko'rinmaydi / nega yoqib bo'lmaydi (holat belgisi bilan); kerak bo'lsa
///    bitta tuzatish tugmasi ("Narx qo'yish", "Qoidalarni ko'rish va qabul
///    qilish", "Yordamga yozish").
/// 3. "Narx" — [ServicePricePanel] (tizim narxi, eng past narx, oshirish yo'li).
/// 4. Tajriba izohi va "ro'yxat tepasida" (bo'lsa).
/// 5. "Qoidalarni ko'rish", pastda "Tahrirlash" va qizil "O'chirish".
///
/// Oshirish yo'li xizmat chegarasida kelmasa — sotuvchi sozlamasidan
/// (`GET …/configuration`, faqat o'zimnikida va faqat blok birinchi ochilganda).
class ServiceStatusBlock extends ConsumerStatefulWidget {
  const ServiceStatusBlock({
    super.key,
    required this.row,
    required this.onStatus,
    this.onUnlock,
    this.busy = false,
    this.self = true,
    this.owner = false,
    this.quietRules = false,
    this.gateClosed = false,
    this.showNegotiation = true,
    this.onFix,
    this.onEdit,
    this.onEditPrice,
    this.onRules,
    this.onRemove,
    this.showStatus = true,
    this.showDetails = true,
    this.page = false,
  });

  /// Xizmat sahifasi (2026-12-04, egasi: "pastdan chiqmasin, ichiga kirib ketsin"): bo'limlar alohida oq
  /// kartalarda, sarlavhasi bilan — «Holat», «Narx», «Tajriba izohi». Qoidalar havolasi, tahrirlash va o'chirish
  /// bu blokda chizilmaydi — sahifaning o'zida ([rulesLinkShown]).
  final bool page;

  /// Holat qismi (tanlagich, uning qatori, tuzatish) — 2026-11-24 dan kartaning pastida doim ko'rinadi.
  final bool showStatus;

  /// Tafsilotlar (narx, izoh, qoidalar, amallar) — karta bosilganda ochiladi.
  final bool showDetails;

  final ServiceRow row;

  /// Holatni saqlaydi; tugagach (muvaffaqiyatli yoki yo'q) kartadagi holat
  /// serverdagisini ko'rsatadi.
  final Future<void> Function(String status) onStatus;

  /// Yopiq "Faol" yo'li (qoidalar oynasi yoki narx formasi).
  final ValueChanged<StatusLock>? onUnlock;
  final bool busy;

  /// Sotuvchining o'z xizmati (sozlama o'qiladi).
  final bool self;

  /// Tashkilot egasi rejimi (qoidalarni a'zo o'zi qabul qiladi).
  final bool owner;

  /// Tepada umumiy qoidalar qatori turibdi — qoida tugmasi och.
  final bool quietRules;

  /// Umumiy qoidalar darvozasi yopiq ("Faol" — qulf).
  final bool gateClosed;
  final bool showNegotiation;

  /// Tuzatish tugmasi bosildi.
  final ValueChanged<ServiceFix>? onFix;
  final VoidCallback? onEdit;
  final VoidCallback? onEditPrice;
  final VoidCallback? onRules;
  final VoidCallback? onRemove;

  /// Sozlamadan oshirish yo'li: koeffitsientlar, bo'lmasa bajarilmagan
  /// mezonlar (eski shakl).
  static PriceBand? growthOf(ServiceConfig? c) {
    if (c == null) return null;
    final coefficients = c.coefficients.isNotEmpty
        ? c.coefficients
        : [
            for (final r in c.requirements)
              PriceCoefficient(
                id: '',
                title: r.label,
                criterionType: r.key,
                operator: '',
                current: r.current is Map ? null : r.current,
                threshold: r.required is Map ? null : r.required,
                increasePercent: null,
                met: r.met,
              ),
          ];
    if (coefficients.isEmpty && c.serviceMaximumPrice <= 0) return null;
    return PriceBand(
      recommended: c.recommendedPrice,
      min: c.minimumListingPrice,
      max: c.maximumPrice,
      base: null,
      currency: 'UZS',
      potentialMax: c.serviceMaximumPrice,
      currentIncreasePercent: c.currentIncreasePercent,
      maxIncreasePercent: c.maxIncreasePercent,
      coefficients: coefficients,
    );
  }

  /// Tuzatish tugmasining nomi.
  static String fixLabel(AppLocalizations l, ServiceFix fix) => switch (fix) {
    ServiceFix.rules => l.sellerServicesV3RulesFix,
    ServiceFix.price => l.sellerServicesV3PriceFix,
    ServiceFix.activate => l.sellerServicesV3Activate,
    ServiceFix.support => l.sellerServicesV3Support,
  };

  /// Holat qatorining matni.
  static String noteText(AppLocalizations l, StatusNote note, {bool owner = false}) => switch (note) {
    StatusNote.active => l.sellerServicesV3StatusActiveHint,
    StatusNote.paused => l.sellerServicesV3StatusPausedHint,
    StatusNote.inactive => l.sellerServicesV3StatusInactiveHint,
    StatusNote.lockRules => l.sellerServicesV3LockRules,
    StatusNote.lockOwnerRules => l.sellerServicesCfgOwnerRulesNote,
    StatusNote.lockPrice => l.sellerServicesV3LockPrice,
    StatusNote.lockCatalogPrice || StatusNote.noPriceCatalog => l.sellerServicesV3PriceCatalogText,
    StatusNote.catalogOff => l.sellerServicesV3CatalogOffText,
    StatusNote.noPrice => l.sellerServicesV3PriceText,
    StatusNote.rulesPending => owner ? l.sellerServicesCfgOwnerRulesNote : l.sellerServicesV3RulesText,
    StatusNote.unverified => l.sellerServicesV3UnverifiedText,
    StatusNote.other => l.sellerServicesV3OtherText,
  };

  /// Diqqat qatorining belgisi.
  static ServiceStatusMark? noteMark(StatusNote note) => switch (note) {
    StatusNote.lockRules || StatusNote.lockOwnerRules || StatusNote.rulesPending => ServiceStatusMark.rules,
    StatusNote.lockPrice ||
    StatusNote.lockCatalogPrice ||
    StatusNote.noPrice ||
    StatusNote.noPriceCatalog => ServiceStatusMark.noPrice,
    StatusNote.catalogOff => ServiceStatusMark.stopped,
    StatusNote.unverified => ServiceStatusMark.review,
    StatusNote.other => ServiceStatusMark.unknown,
    StatusNote.active || StatusNote.paused || StatusNote.inactive => null,
  };

  /// «Qoidalarni ko'rish» qatori kerakmi: tuzatish havolasi yoki "yangi qoidalar" ogohlantirishi qoidalarni
  /// allaqachon taklif qilgan bo'lsa — takrorlanmaydi (blokdagi qoida bilan bir xil).
  static bool rulesLinkShown(ServiceRow row, {bool self = true, bool gateClosed = false}) {
    final lock = ServiceStatusRules.lockOf(row, status: row.item.status, self: self, gateClosed: gateClosed);
    final fix = switch (lock) {
      StatusLock.rules => ServiceFix.rules,
      StatusLock.price => ServiceFix.price,
      _ => row.group == ServiceGroup.hidden && row.fix != ServiceFix.activate ? row.fix : null,
    };
    final rulesSoon = row.group != ServiceGroup.hidden && row.fix == ServiceFix.rules && lock == null;
    return fix != ServiceFix.rules && !rulesSoon;
  }

  @override
  ConsumerState<ServiceStatusBlock> createState() => _ServiceStatusBlockState();
}

class _ServiceStatusBlockState extends ConsumerState<ServiceStatusBlock> {
  /// Saqlanayotgan tanlov (javob kelguncha tanlagichda shu ko'rinadi).
  String? _pending;

  Future<void> _pick(String status) async {
    if (_pending != null) return;
    setState(() => _pending = status);
    try {
      await widget.onStatus(status);
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final row = widget.row;
    final item = row.item;
    final limits = item.limits;
    final busy = widget.busy || _pending != null;
    // Oshirish yo'li xizmat chegarasida yo'q — sotuvchi sozlamasidan (bir marta).
    final needConfig =
        widget.self && !(limits?.canGrow ?? false) && !(limits?.isZero ?? false) && item.service.isActive;
    final fallback = needConfig ? ServiceStatusBlock.growthOf(ref.watch(serviceConfigProvider(item.id)).value) : null;
    final note = item.experienceNote.trim();
    final shown = _pending ?? item.status;
    final lock = ServiceStatusRules.lockOf(row, status: shown, self: widget.self, gateClosed: widget.gateClosed);
    final statusNote = ServiceStatusRules.noteOf(row, status: shown, lock: lock);
    // Bitta tuzatish: yopiq "Faol" yo'li yoki ko'rinmaslik sababi ("Faollashtirish" —
    // tanlagichning o'zi, alohida tugma yo'q).
    final fix = switch (lock) {
      StatusLock.rules => ServiceFix.rules,
      StatusLock.price => ServiceFix.price,
      _ => row.group == ServiceGroup.hidden && row.fix != ServiceFix.activate ? row.fix : null,
    };
    final canFix =
        fix != null &&
        widget.onFix != null &&
        switch (fix) {
          ServiceFix.rules => !widget.owner,
          ServiceFix.price => widget.onEditPrice != null,
          ServiceFix.support => true,
          ServiceFix.activate => false,
        };
    final unlock = widget.onUnlock;
    final canUnlock =
        unlock != null &&
        switch (lock) {
          StatusLock.rules => !widget.owner,
          StatusLock.price => widget.onEditPrice != null,
          _ => false,
        };
    // Ko'rinadigan xizmat, lekin yangi qoidalar chiqqan — ogohlantirish.
    final rulesSoon = row.group != ServiceGroup.hidden && row.fix == ServiceFix.rules && lock == null;

    final statusPanel = _StatusPanel(
      selector: ServiceStatusSelector(
        value: shown,
        // Aylana — faqat so'rov ketayotganda (qoidalar oynasi yoki forma ochiq turganda — yo'q).
        saving: _pending != null && widget.busy,
        enabled: !widget.busy,
        keyPrefix: 'svc-status-${item.id}',
        locked: lock == null ? const {} : const {ServiceStatuses.active},
        lockReason: lock == null ? '' : ServiceStatusBlock.noteText(l, statusNote, owner: widget.owner),
        onLocked: canUnlock ? (_) => unlock(lock!) : null,
        onChanged: _pick,
      ),
      // 2026-11-27 (egasi: "soddaroq"): sabab va uning tuzatishi — bitta yengil qator (belgi, matn va ostida
      // ko'k havola); avval och quti va to'liq enli katta ko'k tugma edi — har kartada takrorlanib og'ir edi.
      note: _StatusNoteLine(
        key: ValueKey('$statusNote#${canFix ? fix.name : ''}'),
        note: statusNote,
        text: ServiceStatusBlock.noteText(l, statusNote, owner: widget.owner),
        action: canFix ? ServiceStatusBlock.fixLabel(l, fix) : null,
        busy: widget.busy && canFix,
        onAction: canFix && !busy ? () => widget.onFix!(fix) : null,
      ),
    );
    final rulesWarning = <Widget>[
      if (rulesSoon) ...[
        StateBar(
          icon: AppIcons.policy,
          title: l.sellerServicesV3RulesTitle,
          text: widget.owner ? l.sellerServicesCfgOwnerRulesNote : l.sellerServicesV3RulesSoonText,
        ),
        if (widget.onFix != null && !widget.owner)
          _FixButton(
            label: ServiceStatusBlock.fixLabel(l, ServiceFix.rules),
            busy: widget.busy,
            tonal: widget.quietRules,
            onPressed: busy ? null : () => widget.onFix!(ServiceFix.rules),
          ),
      ],
    ];
    // "Narx qo'yish" tuzatishi turganda "Narxni o'zgartirish" takrorlanmaydi.
    final pricePanel = ServicePricePanel(
      item: item,
      fallback: fallback,
      onEditPrice: fix == ServiceFix.price || busy ? null : widget.onEditPrice,
      showNegotiation: widget.showNegotiation,
      framed: !widget.page,
      // Holat qatori "katalogda narx yo'q" ni aytgan — takrorlanmaydi.
      catalogNote: statusNote != StatusNote.noPriceCatalog && statusNote != StatusNote.lockCatalogPrice,
    );

    if (widget.page) {
      final theme = Theme.of(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PageSection(
            key: const ValueKey('svc-page-status'),
            title: l.sellerServicesV3StatusTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                statusPanel,
                for (final w in rulesWarning) ...[const SizedBox(height: 12), w],
                if (item.promoted) ...[const SizedBox(height: 12), _Promoted(days: item.promotionDaysLeft)],
              ],
            ),
          ),
          const SizedBox(height: 20),
          _PageSection(
            key: const ValueKey('svc-page-price'),
            title: l.sellerServicesV3PriceTitle,
            padding: EdgeInsets.zero,
            child: pricePanel,
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 20),
            _PageSection(
              key: const ValueKey('svc-page-note'),
              title: l.sellerCabinetServiceNote,
              child: Text(note, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
            ),
          ],
        ],
      );
    }

    final children = <Widget>[
      if (widget.showStatus) statusPanel,
      if (widget.showDetails) ...[
        ...rulesWarning,
        pricePanel,
        if (note.isNotEmpty) QuoteBlock(note, maxLines: 3),
        if (item.promoted) _Promoted(days: item.promotionDaysLeft),
        if (widget.onRules != null && fix != ServiceFix.rules && !rulesSoon)
          ServiceLinkRow(
            label: l.sellerServicesV3RulesView,
            icon: AppIcons.policy,
            onPressed: busy ? null : widget.onRules,
          ),
        if (widget.onEdit != null || widget.onRemove != null)
          _Actions(onEdit: busy ? null : widget.onEdit, onRemove: busy ? null : widget.onRemove),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(height: i == 1 ? 16 : 12), w],
      ],
    );
  }
}

/// Xizmat sahifasidagi bo'lim: qalin sarlavha (kulrang katta harf emas — 4-qoida) va oq karta.
class ServicePageSection extends StatelessWidget {
  const ServicePageSection({
    super.key,
    required this.title,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final String title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ),
        AppCard(padding: padding, child: child),
      ],
    );
  }
}

typedef _PageSection = ServicePageSection;

/// Tanlagich va uning ostidagi qator (sabab bo'lsa — tuzatish havolasi bilan) — bitta guruh; qator almashganda
/// balandlik silliq o'zgaradi.
class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.selector, required this.note});

  final Widget selector;
  final Widget note;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      selector,
      const SizedBox(height: 10),
      // Qator almashganda: eskisi so'nadi, yangisi biroz pastdan ko'tariladi.
      MotionSize(
        child: FilterSwitcher(filterKey: note.key, rise: 6, duration: const Duration(milliseconds: 240), child: note),
      ),
    ],
  );
}

/// Holat qatori (2026-11-27, "soddaroq"): oddiy ma'no — kulrang matn; sabab yoki yopiq "Faol" — holat belgisi
/// va matn (qutisiz), tuzatsa bo'ladigan sababda ostida ko'k havola ([action], masalan "Narx qo'yish ›",
/// ≥ 44 pt). Hech narsa "…" bilan kesilmaydi.
class _StatusNoteLine extends StatelessWidget {
  const _StatusNoteLine({
    super.key,
    required this.note,
    required this.text,
    this.action,
    this.onAction,
    this.busy = false,
  });

  final StatusNote note;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final mark = ServiceStatusBlock.noteMark(note);
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final label = action;
    Widget? link;
    if (label != null) {
      link = Semantics(
        button: true,
        enabled: onAction != null,
        child: InkWell(
          key: const ValueKey('svc-fix'),
          onTap: onAction,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Flexible(
                  child: FitText(
                    label,
                    minScale: 0.7,
                    style: theme.textTheme.labelLarge!.copyWith(color: blue, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 4),
                busy
                    ? SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2, color: blue))
                    : Icon(AppIcons.chevronRight, size: 16, color: blue),
              ],
            ),
          ),
        ),
      );
    }
    if (mark == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              // Eng uzun so'z sig'masa (tor ekran, katta matn) — shrift biroz kichrayadi, so'z bo'linmaydi.
              child: FitText(
                text,
                minScale: 0.7,
                style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35),
              ),
            ),
            ?link,
          ],
        ),
      );
    }
    final fixable = switch (note) {
      StatusNote.lockRules || StatusNote.lockPrice || StatusNote.noPrice || StatusNote.rulesPending => true,
      StatusNote.unverified => true,
      _ => false,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ServiceStatusGlyph(mark, size: 20, color: fixable ? blue : cs.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: MergeSemantics(
                    child: FitText(
                      text,
                      minScale: 0.7,
                      style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurface, height: 1.35),
                    ),
                  ),
                ),
                ?link,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tuzatish tugmasi — to'liq enli ko'k tugma, nomi kesilmaydi va so'z
/// o'rtasidan bo'linmaydi (bitta uzun so'z sig'masa — shrift biroz
/// kichrayadi). [tonal] — och (tepada umumiy qoidalar qatori turganda).
class _FixButton extends StatelessWidget {
  const _FixButton({required this.label, required this.busy, required this.onPressed, this.tonal = false});

  final String label;
  final bool busy;
  final VoidCallback? onPressed;
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: tonal
            ? AppButton.tonalStyle(context, minimumSize: const Size(0, 48), padding: padding)
            : FilledButton.styleFrom(padding: padding, minimumSize: const Size(0, 48)),
        onPressed: onPressed,
        child: busy
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: theme.colorScheme.onSurfaceVariant),
              )
            : FitText(label, textAlign: TextAlign.center, minScale: 0.6, style: const TextStyle()),
      ),
    );
  }
}

/// "Ro'yxat tepasida · yana N kun" (raketa belgisi, kulrang).
class _Promoted extends StatelessWidget {
  const _Promoted({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      children: [
        const IconTile(icon: AppIcons.rocket, size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).sellerServicesV3Promoted(days),
            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
          ),
        ),
      ],
    );
  }
}

/// "Tahrirlash" (asosiy, ko'k) va "O'chirish" (qizil chegarali) — sig'sa
/// yonma-yon, sig'masa (tor ekran, katta matn) ustma-ust. Nomlar kesilmaydi.
class _Actions extends StatelessWidget {
  const _Actions({required this.onEdit, required this.onRemove});

  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  static const _gap = 10.0;

  /// Tugma ichidagi bo'shliq ([WideButton]: 20 + 20) va chegara.
  static const _inset = 20.0 * 2 + 4;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final buttons = [
      if (onEdit != null)
        (
          l.commonEdit,
          WideButton(
            label: l.commonEdit,
            icon: AppIcons.edit,
            // Oynadagi yagona asosiy amal (2026-11-24).
            kind: WideButtonKind.primary,
            height: 48,
            onPressed: onEdit,
          ),
        ),
      if (onRemove != null)
        (
          l.commonDelete,
          WideButton(
            label: l.commonDelete,
            icon: AppIcons.delete,
            kind: WideButtonKind.dangerOutline,
            height: 48,
            onPressed: onRemove,
          ),
        ),
    ];
    if (buttons.length < 2) return buttons.isEmpty ? const SizedBox.shrink() : buttons.single.$2;
    // [WideButton] nomi uslubi (chegarali tugma temasidan).
    final style =
        theme.outlinedButtonTheme.style?.textStyle?.resolve(const <WidgetState>{}) ??
        theme.textTheme.labelLarge ??
        const TextStyle();
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final half = (c.maxWidth - _gap) / 2 - _inset;
        var fits = true;
        for (final (label, _) in buttons) {
          final painter = TextPainter(
            text: TextSpan(text: label, style: style),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          if (painter.width > half) fits = false;
          painter.dispose();
        }
        if (!fits) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buttons[0].$2,
              const SizedBox(height: _gap),
              buttons[1].$2,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: buttons[0].$2),
            const SizedBox(width: _gap),
            Expanded(child: buttons[1].$2),
          ],
        );
      },
    );
  }
}
