import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/app_text_field.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/tick_checkbox.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_error.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/legacy_services_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/legacy_services_state.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/category_names.dart';

/// ESKI xizmat tanlovchi — tasdiqlanmagan yurist uchun (web `LegacyServicePicker`):
/// `GET/PUT /lawyers/me/services`, narx — katalog narxining 70–100 % i.
/// Faqat advokatga xos xizmatlar ko'rsatilmaydi.
///
/// Ko'rinish (2026-11-21, mijoz uslubi): tepada holat qatori (tekshiruvda),
/// qidiruv, "N ta tanlandi", ro'yxat (oq karta, katakchalar; topilmasa —
/// izoh), ostida tanlanganlar narxi — oq kartada (ro'yxatdan tanlangach
/// to'ldiriladi), pastda rozilik va "Saqlash".
class LegacyServicesView extends ConsumerStatefulWidget {
  const LegacyServicesView({super.key});

  @override
  ConsumerState<LegacyServicesView> createState() => _LegacyServicesViewState();
}

class _LegacyServicesViewState extends ConsumerState<LegacyServicesView> {
  /// Faqat pastga tortib yangilanganda oshadi: forma serverdagi tanlov bilan
  /// qaytadan ochiladi (saqlashda kiritilgan narxlar yo'qolmaydi).
  int _generation = 0;

  Future<void> _reload() async {
    try {
      ref.invalidate(legacyServicesProvider);
      await ref.read(legacyServicesProvider.future);
      if (mounted) setState(() => _generation++);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ref
        .watch(legacyServicesProvider)
        .when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          skipError: true,
          loading: () => const _LegacySkeleton(),
          error: (e, _) => Padding(
            padding: EdgeInsets.only(bottom: bottom),
            child: ErrorView(error: e, onRetry: () => ref.invalidate(legacyServicesProvider)),
          ),
          data: (s) => _LegacyForm(key: ValueKey(_generation), state: s, onRefresh: _reload),
        );
  }
}

class _LegacyForm extends ConsumerStatefulWidget {
  const _LegacyForm({super.key, required this.state, required this.onRefresh});

  final LegacyServicesState state;
  final Future<void> Function() onRefresh;

  @override
  ConsumerState<_LegacyForm> createState() => _LegacyFormState();
}

class _LegacyFormState extends ConsumerState<_LegacyForm> {
  late final List<String> _sel = [...widget.state.selected];
  final Map<String, TextEditingController> _prices = {};
  String _q = '';
  bool _agreed = false;
  bool _tried = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _prices.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _priceOf(String id) => _prices.putIfAbsent(id, TextEditingController.new);

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _tried = true);
    if (!_agreed) {
      showSnack(context, l.sellerCabinetLegacyPolicyRequired);
      return;
    }
    final prices = <String, int>{};
    for (final id in _sel) {
      final p = int.tryParse(_prices[id]?.text.trim() ?? '') ?? 0;
      if (p <= 0) continue;
      final band = widget.state.bandOf(id);
      if (band != null && (p < band.min || p > band.max)) {
        showSnack(context, l.sellerCabinetLegacyPriceOut(formatSom(band.max, lang), formatSom(band.min, lang)));
        return;
      }
      prices[id] = p;
    }
    setState(() => _saving = true);
    try {
      await ref.read(legacyServicesProvider.notifier).save([..._sel], prices);
      if (mounted) showSnack(context, l.sellerCabinetLegacySaved);
    } catch (e) {
      if (!mounted) return;
      // 422: server narx oralig'ini maydon xatolarida qaytaradi.
      final range = ServiceError.legacyRangeOf(e);
      if (range != null) {
        showSnack(context, l.sellerCabinetLegacyPriceOut(formatSom(range.max, lang), formatSom(range.min, lang)));
      } else {
        showErrorSnack(context, e);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final catalog = widget.state.catalog;
    final allowed = catalog.where((s) => !s.advocateOnly).toList();
    final hidden = catalog.length - allowed.length;
    final q = _q.trim().toLowerCase();
    // Qidiruv ekrandagi nom (ilova yozuvi) va backend nomi bo'yicha.
    bool hit(CatalogService s) =>
        catalogServiceName(l, s).toLowerCase().contains(q) || s.nameFor(lang).toLowerCase().contains(q);
    final shown = q.isEmpty ? allowed : allowed.where(hit).toList();
    final byId = {for (final s in catalog) s.id: s};
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    // Guruh nomi — qalin, oddiy yozuvda (2026-11-27, dizayn qoidasi 4).
    final groupLabel = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface);
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator.adaptive(
            onRefresh: widget.onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                StateBar(
                  icon: AppIcons.hourglass,
                  title: l.sellerCabinetServicesPendingTitle,
                  text: l.sellerCabinetLegacyNote,
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(l.sellerCabinetLegacyLead, style: muted),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  hint: l.commonSearch,
                  prefix: const Icon(AppIcons.search, size: 20),
                  onChanged: (v) => setState(() => _q = v),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Icon(AppIcons.checkSquare, size: 16, color: cs.primary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l.sellerCabinetAreasSelected(_sel.length),
                          style: theme.textTheme.labelLarge?.copyWith(color: cs.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hidden > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                    child: Text(l.sellerCabinetLegacyAdvocateOnlyHidden, style: muted),
                  ),
                const SizedBox(height: 10),
                if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      q.isEmpty ? l.sellerCabinetCatalogEmpty : l.sellerServicesV3SearchEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  )
                else
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                    child: Column(
                      children: [
                        for (final (i, s) in shown.indexed) ...[
                          if (i > 0) Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
                          TickCheckbox(
                            value: _sel.contains(s.id),
                            onChanged: (_) => setState(() => _sel.contains(s.id) ? _sel.remove(s.id) : _sel.add(s.id)),
                            label: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  catalogServiceName(l, s),
                                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                                ),
                                if (s.price != null && s.price! > 0) Text(formatSom(s.price!, lang), style: muted),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                if (_sel.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Text(l.sellerCabinetLegacyPrices, style: groupLabel),
                  ),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.sellerCabinetLegacyPricesBand, style: muted),
                        for (final id in _sel) ...[
                          const SizedBox(height: 14),
                          Text(
                            byId[id] == null ? id : catalogServiceName(l, byId[id]!),
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          AppTextField(
                            controller: _priceOf(id),
                            label: l.sellerCabinetServicePrice,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            prefix: const Icon(AppIcons.wallet, size: 20),
                            helperText: switch (widget.state.bandOf(id)) {
                              // 2026-11-23: "Tizim narxi" (shift) va "Eng past narx (50%)".
                              final b? => l.sellerServicesCfgBandLine(formatSom(b.max, lang), formatSom(b.min, lang)),
                              null => l.sellerCabinetLegacyNoRecommended,
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        CabinetBottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TickCheckbox(
                value: _agreed,
                error: _tried && !_agreed,
                onChanged: (v) => setState(() => _agreed = v),
                label: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.sellerCabinetLegacyPolicyAgree,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    Text(l.sellerCabinetLegacyPolicyHint, style: muted),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              WideButton(label: l.commonSave, icon: AppIcons.check, busy: _saving, onPressed: _saving ? null : _save),
            ],
          ),
        ),
      ],
    );
  }
}

/// Yuklanish: holat qatori, qidiruv va ro'yxat kartasi shaklida.
class _LegacySkeleton extends StatelessWidget {
  const _LegacySkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      const Skeleton(height: 64, radius: 14),
      const SizedBox(height: 16),
      const Skeleton(width: 260),
      const SizedBox(height: 20),
      const Skeleton(height: 52, radius: 14),
      const SizedBox(height: 16),
      AppCard(
        child: Column(
          children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) const SizedBox(height: 18),
              const Row(
                children: [
                  Skeleton(width: 22, height: 22, radius: 6),
                  SizedBox(width: 12),
                  Expanded(child: Skeleton()),
                ],
              ),
            ],
          ],
        ),
      ),
    ],
  );
}
