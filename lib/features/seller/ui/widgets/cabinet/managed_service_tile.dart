import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_groups.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_labels.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_status_rules.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/category_names.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_glyph.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_limits_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_status_block.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_status_glyph.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/managed_service_page.dart';

/// Holat yozuvining ohangi: ko'rinadi (ko'k), e'tibor kerak (to'q, ko'k
/// halqa), sokin (kulrang). Sariq/yashil yo'q.
enum ServiceTone { visible, attention, quiet }

/// "Xizmatlarim" qatori (2026-11-28 dan ixcham; 2026-12-04 dan papka tablari ostidagi oq kartada):
///
/// - chapda kategoriya belgisi (fonsiz, bir rangli), nom (kesilmaydi), ostida mijoz to'laydigan narx va holat —
///   holat belgisi ([ServiceStatusGlyph]: ko'rinadi — brend gradienti, e'tibor kerak — to'q, sokin — kulrang) va
///   nomi; o'ngda "›". Tuzatish kerak bo'lsa — ostida bitta ko'k havola ("Narx qo'yish ›").
/// - Bosilsa — xizmat sahifasi ([ServiceDetailsPage], o'ngdan kiradi; 2026-12-04, egasi: "pastdan chiqmasin").
///   Sahifa ochiq turganda [expanded] (ro'yxat qatorni o'sha guruhida ushlab turadi); sahifa yopilgach —
///   [onClosed] (ro'yxat qatorni yangi guruhiga shundan keyin o'tkazadi).
class ManagedServiceTile extends StatefulWidget {
  const ManagedServiceTile({
    super.key,
    required this.row,
    required this.onStatus,
    this.expanded = false,
    this.onToggle,
    this.onClosed,
    this.onEdit,
    this.onEditPrice,
    this.onFix,
    this.onUnlock,
    this.onRules,
    this.onRemove,
    this.onImprove,
    this.busy = false,
    this.showNegotiation = true,
    this.owner = false,
    this.quietRules = false,
    this.gateClosed = false,
    this.first = true,
    this.last = true,
    this.square = false,
  });

  /// Papka tablari ostidagi oq karta ichida (2026-12-04): qatorning o'z burchaklari yo'q — kartaning o'zi kesadi.
  final bool square;

  final ServiceRow row;

  /// Guruh kartasidagi o'rni (2026-11-28): burchaklar faqat chetlarda, qatorlar orasida ingichka chiziq.
  final bool first;
  final bool last;

  /// Holatni saqlaydi (tanlagichdan): `active` / `paused` / `inactive`.
  final Future<void> Function(String status) onStatus;

  /// Xizmat sahifasi ochiq (ro'yxat qatorni joyida ushlab turadi).
  final bool expanded;

  /// Karta bosildi (ochish yoki yopish).
  final VoidCallback? onToggle;

  /// Yopilish harakati tugadi.
  final VoidCallback? onClosed;

  /// Tahrirlash (null — katalogda to'xtatilgan yoki tahrirlab bo'lmaydi).
  final VoidCallback? onEdit;

  /// Narxni o'zgartirish (forma narx maydonida).
  final VoidCallback? onEditPrice;

  /// Ko'rinmaslik sababining (yoki yopiq "Faol" ning) bitta tuzatishi.
  final ValueChanged<ServiceFix>? onFix;

  /// Yopiq "Faol" bosildi — yo'lini ochish (qoidalar oynasi, narx formasi).
  final ValueChanged<StatusLock>? onUnlock;

  /// Xizmat qoidalari oynasi (egasi rejimida — null).
  final VoidCallback? onRules;

  /// O'chirish (qizil oynada so'raladi). [leave] — xizmat sahifasini yopadi: tasdiqlangach, o'chirishdan oldin
  /// chaqiriladi (o'chirilgan xizmatning sahifasi ochiq qolmasin).
  final void Function(VoidCallback leave)? onRemove;

  /// «Yaxshilashni taklif qilish» (2026-12-03 MD §3.1; null — backendda yo'q yoki egasi rejimi).
  final VoidCallback? onImprove;

  /// Amal bajarilmoqda (tugmalar nofaol).
  final bool busy;

  /// "Narx kelishuvi yoqilgan" qatori (egasi rejimida — yo'q).
  final bool showNegotiation;

  /// Tashkilot egasi rejimi (qoidalarni a'zo o'zi qabul qiladi).
  final bool owner;

  /// Tepada umumiy qoidalar qatori turibdi — kartadagi qoida tugmasi och.
  final bool quietRules;

  /// Umumiy qoidalar darvozasi yopiq ("Faol" — qulf).
  final bool gateClosed;

  static const duration = Duration(milliseconds: 260);

  /// Omil nomi: backend nomi, bo'lmasa taniqli kod; noma'lum — bo'sh (kalit
  /// hech qachon ko'rsatilmaydi).
  static String modifierLabel(BuildContext context, PriceModifier m) {
    if (m.label.isNotEmpty) return serverText(context, m.label);
    final l = AppLocalizations.of(context);
    return switch (m.code) {
      'region' => l.sellerServicesCfgModRegion,
      'experience' => l.sellerServicesCfgModExperience,
      'seller_premium' => l.sellerServicesCfgModSellerPremium,
      'client_rating_premium' => l.sellerServicesCfgModRatingPremium,
      'sector_experience_premium' => l.sellerServicesCfgModSectorPremium,
      'referral' => l.sellerServicesCfgModReferral,
      'discount' => l.sellerServicesCfgModDiscount,
      _ => '',
    };
  }

  /// Ta'sir yozuvi odam tilida: ko'paytuvchi "×1.20" → "+20%", "×0.90" →
  /// "−10%" (xom koeffitsient ko'rsatilmaydi, tekshiruv 2026-11-23); foiz —
  /// o'zicha; o'nlik vergul (inglizchadan boshqa tillarda).
  static String effectText(String effect, String lang) {
    final e = effect.trim();
    final m = RegExp(r'^[×xX]\s*(\d+(?:[.,]\d+)?)$').firstMatch(e);
    var out = e;
    if (m != null) {
      final k = double.tryParse(m[1]!.replaceAll(',', '.'));
      if (k != null) {
        final p = ((k - 1) * 1000).round() / 10;
        final abs = p.abs();
        final n = abs == abs.roundToDouble() ? '${abs.round()}' : '$abs';
        out = p > 0 ? '+$n%' : (p < 0 ? '−$n%' : '0%');
      }
    }
    return lang == 'en' ? out : out.replaceAll('.', ',');
  }

  /// "Narxga ta'sir: Hudud +20% · Tajriba +10%" (o'zgartirmaydiganlari,
  /// bajarilmaganlari va nomsizlari tashlanadi); ko'rsatadigan omil yo'q — bo'sh.
  static String modifiersLine(BuildContext context, List<PriceModifier> mods) {
    final lang = Localizations.localeOf(context).languageCode;
    final parts = [
      for (final m in mods)
        if (!m.neutral && modifierLabel(context, m).isNotEmpty && m.effect.isNotEmpty)
          '${modifierLabel(context, m)} ${effectText(m.effect, lang)}',
    ];
    return parts.isEmpty ? '' : AppLocalizations.of(context).sellerServicesCfgCardModifiers(parts.join(' · '));
  }

  /// Tuzatish tugmasining nomi.
  static String fixLabel(AppLocalizations l, ServiceFix fix) => ServiceStatusBlock.fixLabel(l, fix);

  /// Kartaning boshidagi holat yozuvi va ohangi. Faqat profil tasdiqlanmagani
  /// sababli yashirin xizmatda — "Mijozlarga ko'rinmaydi" (sababini tepadagi
  /// bitta eslatma aytadi).
  static (String, ServiceTone) statusOf(AppLocalizations l, ServiceRow row) => switch (row.group) {
    ServiceGroup.visible => (l.sellerServicesV3GroupVisible, ServiceTone.visible),
    ServiceGroup.paused => (l.sellerServicesV3GroupPaused, ServiceTone.quiet),
    ServiceGroup.hidden => switch (row.reason) {
      HiddenReason.rulesPending => (l.sellerServicesV3StateRules, ServiceTone.attention),
      HiddenReason.noPrice => (l.sellerServicesV3NoPrice, ServiceTone.attention),
      HiddenReason.inactive || HiddenReason.paused => (l.sellerServicesV3InactiveTitle, ServiceTone.quiet),
      HiddenReason.catalogOff => (l.sellerServicesV3CatalogOffTitle, ServiceTone.quiet),
      HiddenReason.unverified => (l.sellerServicesV3GroupHidden, ServiceTone.quiet),
      HiddenReason.other || null => (l.sellerServicesV3OtherTitle, ServiceTone.attention),
    },
  };

  /// Ixcham qatordagi holat (2026-11-28): saqlangan holat nomi — "Faol" / "Pauzada" / "Nofaol" ("Mijozlarga
  /// ko'rinadi" yozilmaydi — egasi 2026-11-24 da olib tashlatgan); xizmat sababli yashirin bo'lsa — sababi ("Narx
  /// qo'yilmagan", "Qoidalar qabul qilinmagan", katalogda to'xtatilgan). Profil tasdiqlanmagani — tepadagi bitta
  /// eslatmada, qatorda takrorlanmaydi.
  static (String, ServiceTone) rowStateOf(AppLocalizations l, ServiceRow row) {
    final saved = serviceStatusLabel(l, row.item.status);
    return switch (row.group) {
      ServiceGroup.visible => (saved, ServiceTone.visible),
      ServiceGroup.paused => (saved, ServiceTone.quiet),
      ServiceGroup.hidden => switch (row.reason) {
        HiddenReason.rulesPending => (l.sellerServicesV3StateRules, ServiceTone.attention),
        HiddenReason.noPrice => (l.sellerServicesV3NoPrice, ServiceTone.attention),
        HiddenReason.catalogOff => (l.sellerServicesV3CatalogOffTitle, ServiceTone.quiet),
        HiddenReason.other => (l.sellerServicesV3OtherTitle, ServiceTone.attention),
        HiddenReason.inactive || HiddenReason.paused || HiddenReason.unverified || null => (saved, ServiceTone.quiet),
      },
    };
  }

  @override
  State<ManagedServiceTile> createState() => _ManagedServiceTileState();
}

class _ManagedServiceTileState extends State<ManagedServiceTile> {
  /// Sahifa ochiq bo'lsa — undagi ma'lumot kartadagi bilan birga yangilanadi.
  late final _live = ValueNotifier<(ServiceRow, bool)>((widget.row, widget.busy));

  bool _pageOpen = false;

  /// Karta sahifa ochiq turganda ro'yxatdan olib tashlandi — [_live] sahifa yopilgach bo'shatiladi.
  bool _disposeLater = false;

  @override
  void didUpdateWidget(ManagedServiceTile old) {
    super.didUpdateWidget(old);
    // Qurish paytida emas — kadrdan keyin (sahifa boshqa yo'lda, yopilayotganda ham tinglaydi).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _live.value = (widget.row, widget.busy);
    });
  }

  @override
  void dispose() {
    if (_pageOpen) {
      _disposeLater = true;
    } else {
      _live.dispose();
    }
    super.dispose();
  }

  /// 2026-12-04 (egasi: "pastdan chiqmasin, to'g'ridan-to'g'ri yangi oyna ochilib, ichiga kirib ketsin"):
  /// tafsilotlar — alohida sahifada ([ServiceDetailsPage]). Sahifadagi amallar (tahrirlash, narx, qoidalar,
  /// tuzatish) uning ustida ochiladi; o'chirish tasdiqlansa sahifa yopiladi.
  Future<void> _openPage() async {
    if (_pageOpen) return;
    _pageOpen = true;
    if (!widget.expanded) widget.onToggle?.call();
    final navigator = Navigator.of(context, rootNavigator: true);
    void leave() {
      if (navigator.mounted) navigator.popUntil((r) => r.settings.name != ServiceDetailsPage.routeName || r.isFirst);
    }

    // Quruvchi har yangilanishda chaqiriladi — qayta qurilgan kartaning eng yangi amallari olinadi.
    await openServiceDetailsPage(
      context,
      live: _live,
      builder: (row, busy) => ServiceDetailsPage(
        row: row,
        busy: busy,
        owner: widget.owner,
        quietRules: widget.quietRules,
        gateClosed: widget.gateClosed,
        showNegotiation: widget.showNegotiation,
        onStatus: widget.onStatus,
        onUnlock: widget.onUnlock,
        onFix: widget.onFix,
        onEdit: widget.onEdit,
        onEditPrice: widget.onEditPrice,
        onRules: widget.onRules,
        onImprove: widget.onImprove,
        onRemove: switch (widget.onRemove) {
          final remove? => () => remove(leave),
          null => null,
        },
      ),
    );
    _pageOpen = false;
    if (_disposeLater) {
      _live.dispose();
      return;
    }
    if (!mounted) return;
    if (widget.expanded) widget.onToggle?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onClosed?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final row = widget.row;
    final item = row.item;
    final name = catalogServiceName(l, item.service);
    final price = item.effectivePrice > 0 ? somNb(item.effectivePrice, lang) : '';
    final (statusText, tone) = ManagedServiceTile.rowStateOf(l, row);
    final toneColor = switch (tone) {
      ServiceTone.visible => cs.primary,
      ServiceTone.attention => cs.onSurface,
      ServiceTone.quiet => cs.onSurfaceVariant,
    };
    // "Faollashtirish" tugmasi yo'q (egasi 2026-11-24: holat tanlagichning o'zi yoqadi) — qatorda faqat narx,
    // qoidalar va yordam havolasi.
    // Tashkilot egasi a'zoning qoidalarini qabul qila olmaydi — unga qoidalar havolasi yo'q.
    final fix = row.fix == ServiceFix.activate || (widget.owner && row.fix == ServiceFix.rules) ? null : row.fix;
    final onFix = widget.onFix;
    final radius = widget.square
        ? BorderRadius.zero
        : BorderRadius.vertical(
            top: Radius.circular(widget.first ? 18 : 0),
            bottom: Radius.circular(widget.last ? 18 : 0),
          );

    // 2026-11-28 (egasi: "tushunarli, oddiy, kichik, standart emas"): ixcham qator — belgi, nom, "narx · holat",
    // "›"; bosilsa — xizmat sahifasi. Tuzatish kerak bo'lsa — ostida bitta ko'k havola ("Narx qo'yish ›").
    final main = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(14, 12, 10, fix != null && onFix != null ? 2 : 12),
      child: Row(
        children: [
          ServiceGlyph(service: item.service, width: 40, muted: row.reason == HiddenReason.catalogOff),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LineFitText(
                  name,
                  maxLines: 3,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.25),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Summa bitta "so'z" (raqam guruhlari bo'linmaydi) — sig'masa shrift kichrayadi.
                    if (price.isNotEmpty)
                      FitText(
                        price,
                        minScale: 0.6,
                        style: theme.textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface),
                      ),
                    Row(
                      key: ValueKey('svc-state-${item.id}'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ServiceStatusGlyph(ServiceStatusMark.ofRow(row), size: 14, color: toneColor),
                        const SizedBox(width: 4),
                        Flexible(
                          child: LineFitText(
                            statusText,
                            maxLines: 2,
                            style: theme.textTheme.bodySmall!.copyWith(color: toneColor, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          widget.busy
              ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary))
              : Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
        ],
      ),
    );
    final fixLink = fix == null || onFix == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(start: 60, bottom: 4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: ValueKey('svc-fix-${item.id}'),
                // Ko'rinishda ixcham, bosish joyi ≥ 48 pt (padded).
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 30),
                  tapTargetSize: MaterialTapTargetSize.padded,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                onPressed: widget.busy ? null : () => onFix(fix),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: LineFitText(
                        ServiceStatusBlock.fixLabel(l, fix),
                        maxLines: 2,
                        style: theme.textTheme.labelLarge!.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Icon(AppIcons.chevronRight, size: 16, color: cs.primary),
                  ],
                ),
              ),
            ),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        borderRadius: radius,
        border: dark && !widget.square ? Border.all(color: cs.outlineVariant) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.first) Divider(height: 1, thickness: 0.6, indent: 66, color: cs.outlineVariant),
            MergeSemantics(
              child: Semantics(
                button: true,
                child: InkWell(
                  key: ValueKey('svc-open-${item.id}'),
                  onTap: () => unawaited(_openPage()),
                  child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 56), child: main),
                ),
              ),
            ),
            ?fixLink,
          ],
        ),
      ),
    );
  }
}
