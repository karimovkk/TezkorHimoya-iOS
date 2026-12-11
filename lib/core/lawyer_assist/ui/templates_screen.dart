import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/app_text_field.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import '../lawyer_assist_models.dart';
import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';
import 'assist_widgets.dart';
import 'template_form_page.dart';
import 'template_page.dart';

/// «Javob shablonlari» (MD §1): kutubxona (42 ta, 8 bo'lim) va o'z shablonlarim. Kirishda «Hammasi»; bo'limlar
/// bitta qatorda; qidiruv nom va matn bo'yicha; til — tanlash qatori. [pickFor] berilsa — tanlash rejimi
/// (chatdagi «AI javob»dan): tayyor matn qaytadi.
class ReplyTemplatesScreen extends ConsumerStatefulWidget {
  const ReplyTemplatesScreen({super.key, this.pickFor});

  final AssistContext? pickFor;

  /// O'z shablonlarim filtri.
  static const mine = '__mine';

  @override
  ConsumerState<ReplyTemplatesScreen> createState() => _ReplyTemplatesScreenState();
}

class _ReplyTemplatesScreenState extends ConsumerState<ReplyTemplatesScreen> {
  final _search = TextEditingController();
  String _filter = '';
  String _query = '';
  late String _lang = assistLanguageOf(ref.read(langCodeProvider));

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(ReplyTemplate t) async {
    final text = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ReplyTemplatePage(template: t, pickFor: widget.pickFor),
      ),
    );
    if (text != null && mounted) Navigator.of(context).pop(text);
  }

  Future<void> _create() async {
    final saved = await openFormPage<ReplyTemplate>(context, builder: (_) => TemplateFormPage(language: _lang));
    if (saved == null || !mounted) return;
    ref.invalidate(replyTemplatesProvider(_lang));
    setState(() => _filter = ReplyTemplatesScreen.mine);
  }

  Future<void> _pickLanguage() async {
    final l = AppLocalizations.of(context);
    final langs = ref.read(replyOptionsProvider).value?.languages ?? const ['uz', 'ru', 'en'];
    final v = await showSelectSheet<String>(
      context,
      title: l.lawyerAssistTemplateLanguage,
      options: [for (final c in langs) SelectOption(value: c, label: AssistLabels.language(l, c))],
      selected: _lang,
    );
    if (v != null && v != _lang && mounted) setState(() => _lang = v);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final value = ref.watch(replyTemplatesProvider(_lang));
    final all = value.value ?? const <ReplyTemplate>[];
    final cats = <String>{
      for (final t in all)
        if (!t.custom) t.category,
    }.toList();
    final hasMine = all.any((t) => t.custom);
    final filter =
        (_filter == ReplyTemplatesScreen.mine && !hasMine) ||
            (_filter.isNotEmpty && _filter != ReplyTemplatesScreen.mine && !cats.contains(_filter))
        ? ''
        : _filter;
    final shown = [
      for (final t in all)
        if ((filter.isEmpty ||
                (filter == ReplyTemplatesScreen.mine ? t.custom : (!t.custom && t.category == filter))) &&
            t.matches(_query))
          t,
    ];
    final bottom = MediaQuery.paddingOf(context).bottom;

    Widget list;
    if (value.hasError && value.value == null) {
      list = ErrorView(error: value.error!, onRetry: () => ref.invalidate(replyTemplatesProvider(_lang)));
    } else if (value.value == null) {
      list = Column(
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(padding: EdgeInsets.only(bottom: 12), child: Skeleton(height: 92, radius: 20)),
        ],
      );
    } else if (shown.isEmpty) {
      list = EmptyView(
        key: const ValueKey('templates-empty'),
        icon: AppIcons.duoSearch,
        title: l.lawyerAssistTemplatesEmpty,
        message: l.lawyerAssistTemplatesEmptyText,
      );
    } else {
      list = Column(
        children: [
          for (var i = 0; i < shown.length; i++)
            FadeSlideIn(
              delay: Duration(milliseconds: 24 * (i < 10 ? i : 10)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TemplateTile(template: shown[i], onTap: () => _open(shown[i])),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: FormBarTitle(l.lawyerAssistTemplatesTitle)),
      body: RefreshIndicator.adaptive(
        onRefresh: () => ref.refresh(replyTemplatesProvider(_lang).future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + (widget.pickFor == null ? 0 : bottom)),
          children: [
            AppTextField(
              key: const ValueKey('templates-search'),
              controller: _search,
              hint: l.lawyerAssistTemplatesSearch,
              prefix: const Icon(AppIcons.search, size: 20),
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 10),
            InkWell(
              key: const ValueKey('templates-language'),
              borderRadius: BorderRadius.circular(12),
              onTap: _pickLanguage,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Icon(AppIcons.language, size: 20, color: cs.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${l.lawyerAssistTemplateLanguage}: ${AssistLabels.language(l, _lang)}',
                        style: theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
            ),
            if (value.value != null) ...[
              const SizedBox(height: 6),
              CapsuleFilterBar<String>(
                key: const ValueKey('templates-filter'),
                items: [
                  CapsuleFilter(value: '', label: l.commonAll),
                  for (final c in cats) CapsuleFilter(value: c, label: AssistLabels.category(l, c)),
                  if (hasMine) CapsuleFilter(value: ReplyTemplatesScreen.mine, label: l.lawyerAssistTemplatesMine),
                ],
                value: filter,
                onChanged: (v) => setState(() => _filter = v),
              ),
            ],
            const SizedBox(height: 14),
            FilterSwitcher(filterKey: '$_lang|$filter', child: list),
          ],
        ),
      ),
      bottomNavigationBar: widget.pickFor != null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: WideButton(
                key: const ValueKey('templates-new'),
                label: l.lawyerAssistTemplatesNew,
                icon: AppIcons.add,
                onPressed: () => unawaited(_create()),
              ),
            ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({required this.template, required this.onTap});

  final ReplyTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant);
    return AppCard(
      key: ValueKey('template-${template.key}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(template.title, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            template.custom ? l.lawyerAssistTemplatesMine : AssistLabels.category(l, template.category),
            style: muted,
          ),
          const SizedBox(height: 8),
          AssistRichText(
            template.body,
            maxLines: 3,
            style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.4),
          ),
        ],
      ),
    );
  }
}
