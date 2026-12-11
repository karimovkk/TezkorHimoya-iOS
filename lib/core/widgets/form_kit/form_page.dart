import 'dart:math' as math;

import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart' show AgentTarget;
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/app_switch.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_save_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_route_mark.dart';

/// Qo'lda to'ldiriladigan formani TO'LIQ SAHIFA qilib ochadi (2026-12-02, egasi: "mijoz yoki advokatda pastdan
/// forma chiqmasin — qo'lda to'ldirish kerak bo'ladigan joy bo'lsa, to'liq mana bunaqa chiqsin", namuna
/// `design/references/2026-12-02/12.png`). Sahifa ildiz navigatorida (pastki menyu ostida qoladi), o'ngdan kiradi
/// — pastdan emas; iPhone'da chetdan surib orqaga qaytiladi (yozilgan narsa bo'lsa — avval so'raladi, [FormPage]).
/// Natija — `Navigator.pop(natija)`; orqaga qaytilsa — null.
///
/// Faqat TANLASH (ro'yxat, qidiruvli katalog) va TASDIQLASH oynalari pastki oyna bo'lib qoladi (`showActionSheet`).
Future<T?> openFormPage<T>(BuildContext context, {required WidgetBuilder builder, bool useRootNavigator = true}) {
  // Oldingi sahifaning qisqa xabari forma tugmasini yopib turmasin (u pastda, xabar ham pastda).
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    MaterialPageRoute<T>(
      builder: builder,
      settings: const RouteSettings(name: FormPage.routeName),
    ),
  );
}

/// Forma sahifasi (namuna — `design/references/2026-12-02/12.png`, ranglar — ilovaniki):
///
/// - tepada `AppBar`: orqaga va sarlavha ([title], "…" siz — sig'masa kichrayadi);
/// - [steps] — bir necha qadamli formada qadamlar chizig'i ([FormStepBar], joriysi — [step]);
/// - [head] — kontekst kartasi ([FormHeadCard]: glif yoki avatar, nom, bir qator izoh). Berilmasa va [lead]
///   bo'lsa — [icon] va [lead] dan (sarlavhasiz: [title] faqat `AppBar` da, ikki marta yozilmaydi);
/// - [children] — maydonlar ([FormInput], [FormLabeled]); [framed] = true — bitta oq kartada ([FormCard],
///   sarlavhasi [cardTitle]), false — har biri o'zi karta ([FormCard] lar);
/// - [error] — umumiy xato (karta ostida, qizil, silliq ochiladi);
/// - pastda BITTA asosiy tugma ([FormSaveBar]: [confirmLabel], [busy] — aylana, [done] — ✓ ga aylanib [onDone]);
///   klaviatura chiqsa — uning ustida.
///
/// Harakat: ochilganda bosh, qadamlar va kartalar navbat bilan yengil so'nib, pastdan ko'tarilib chiqadi;
/// qadam almashganda mazmun silliq almashadi, qadamlar chizig'i to'ladi; "Harakatni kamaytirish"da — darhol.
///
/// Orqaga: [busy]/[done] paytida — yo'q; [onBack] (`true` — o'zi hal qildi, masalan oldingi qadam); [dirty] —
/// "O'zgarishlar saqlanmasinmi?" ([showDiscardSheet]).
class FormPage extends StatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.confirmLabel,
    required this.onConfirm,
    this.children = const [],
    this.framed = true,
    this.cardTitle,
    this.cardCaption,
    this.head,
    this.icon,
    this.lead = '',
    this.steps,
    this.step = 0,
    this.contentKey,
    this.error = '',
    this.busy = false,
    this.done = false,
    this.onDone,
    this.danger = false,
    this.confirmIcon,
    this.confirmIconAfter = false,
    this.caption,
    this.dirty = false,
    this.canLeave = true,
    this.onBack,
    this.actions,
    this.help = true,
    this.controller,
    this.confirmKey,
    this.confirmTarget = '',
  });

  /// Ildiz navigatoridagi yo'l nomi (testlar va kuzatuvchilar uchun).
  static const routeName = 'form-page';

  final String title;
  final String confirmLabel;

  /// null — asosiy tugma nofaol.
  final VoidCallback? onConfirm;
  final List<Widget> children;
  final bool framed;
  final String? cardTitle;
  final String? cardCaption;
  final Widget? head;
  final IconData? icon;
  final String lead;
  final List<String>? steps;
  final int step;

  /// Mazmun almashuvi kaliti (qadamdan tashqari holat — masalan, to'siqlar ro'yxati): o'zgarsa mazmun so'nib,
  /// ko'tarilib almashadi ([FilterSwitcher]). Berilmasa — [step].
  final Object? contentKey;
  final String error;
  final bool busy;
  final bool done;
  final VoidCallback? onDone;
  final bool danger;
  final IconData? confirmIcon;
  final bool confirmIconAfter;

  /// Tugma ustidagi kichik izoh (masalan, nega nofaol).
  final String? caption;
  final bool dirty;

  /// false — sahifadan chiqib bo'lmaydi (orqaga tugmasi yo'q): masalan, javobi yo'qolgan so'rov o'zgarishsiz
  /// qayta yuborilishi shart.
  final bool canLeave;

  /// Orqaga bosilganda birinchi so'raladi: `true` — o'zi hal qildi (sahifa yopilmaydi).
  final bool Function()? onBack;
  final List<Widget>? actions;

  /// Sarlavhada «?» ([HelpAction]).
  final bool help;
  final ScrollController? controller;

  /// Pastdagi tugma ([FormSaveBar]) kaliti — testlar va sayohatlar uchun (ixtiyoriy).
  final Key? confirmKey;

  /// AI yordamchi yo'riqnomasi shu tugmani ko'rsata oladi (web `data-ai-id`, masalan `advocate.tasks.form.submit`).
  final String confirmTarget;

  /// Bo'limlarning navbat bilan chiqishi: har biri shuncha keyin.
  static const stagger = Duration(milliseconds: 60);

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> with FormRouteMark<FormPage> {
  var _asking = false;

  bool get _locked => widget.busy || widget.done || !widget.canLeave;

  Future<void> _back(bool didPop, Object? _) async {
    if (didPop || _locked || _asking) return;
    if (widget.onBack?.call() ?? false) return;
    if (widget.dirty) {
      _asking = true;
      final leave = await showDiscardSheet(context);
      _asking = false;
      if (!leave || !mounted) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  Widget _target(Widget bar) => widget.confirmTarget.isEmpty ? bar : AgentTarget(id: widget.confirmTarget, child: bar);

  @override
  Widget build(BuildContext context) {
    final reduce = reduceMotionOf(context);
    Widget enter(int i, Widget child) =>
        reduce ? child : FadeSlideIn(delay: FormPage.stagger * math.min(i, 6), offset: 16, child: child);

    // Sarlavha `AppBar` da — kartada takrorlanmaydi: standart bosh — glif va izoh ([lead]); izohsiz — bosh yo'q.
    final head =
        widget.head ??
        (widget.lead.isNotEmpty
            ? FormHeadCard(icon: widget.icon, title: '', subtitle: widget.lead, danger: widget.danger)
            : null);
    final sections = <Widget>[
      ?head,
      if (widget.framed)
        FormCard(title: widget.cardTitle, caption: widget.cardCaption, children: widget.children)
      else
        ...widget.children,
    ];
    final steps = widget.steps;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, s) in sections.indexed) ...[if (i > 0) const SizedBox(height: 14), enter(i + 1, s)],
        MotionSize(
          child: widget.error.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(padding: const EdgeInsets.only(top: 14), child: FormErrorNote(widget.error)),
        ),
      ],
    );

    return PopScope(
      canPop: !_locked && !widget.dirty && widget.onBack == null,
      onPopInvokedWithResult: _back,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: widget.canLeave,
          title: FormBarTitle(widget.title),
          actions: [...?widget.actions, if (widget.help) const HelpAction()],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                controller: widget.controller,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                children: [
                  if (steps != null && steps.length > 1) ...[
                    enter(0, FormStepBar(steps: steps, current: widget.step)),
                    const SizedBox(height: 16),
                  ],
                  if (steps != null || widget.contentKey != null)
                    FilterSwitcher(filterKey: widget.contentKey ?? widget.step, child: content)
                  else
                    content,
                ],
              ),
            ),
            _target(
              FormSaveBar(
                key: widget.confirmKey,
                label: widget.confirmLabel,
                onPressed: widget.onConfirm,
                icon: widget.confirmIcon,
                iconAfter: widget.confirmIconAfter,
                danger: widget.danger,
                caption: widget.caption,
                state: widget.done ? FormSaveState.done : (widget.busy ? FormSaveState.busy : FormSaveState.idle),
                onDone: widget.onDone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `AppBar` dagi sahifa nomi: "…" bilan kesilmaydi — sig'masa kichrayadi va kerak bo'lsa ikki qatorga o'raladi
/// (`AppBar` nomni bir qatorda kesadi). Tizim matni ×1,3 gacha o'sadi, panel balandligi o'zgarmaydi.
class FormBarTitle extends StatelessWidget {
  const FormBarTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge!;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: kToolbarHeight - 8),
        child: DefaultTextStyle.merge(
          softWrap: true,
          overflow: TextOverflow.clip,
          child: FitText(text, style: style.copyWith(height: 1.2), fitHeight: true),
        ),
      ),
    );
  }
}

/// Forma sahifasi boshidagi kontekst kartasi (namunadagi "logo, nom, yuridik nom"): chapda jonli fonsiz glif
/// ([icon], `IconBadge`) yoki [leading] (avatar), o'ngda qalin nom va bir-ikki qator kulrang izoh. [title] bo'sh
/// bo'lsa — faqat izoh, asosiy matn rangida (sahifa nomi `AppBar` da bo'lganda). To'rtburchak fon yo'q; matn "…"
/// bilan kesilmaydi; eng uzun so'z glif yonida sig'masa (tor ekran, katta matn) — glif matn ustiga chiqadi.
class FormHeadCard extends StatelessWidget {
  const FormHeadCard({
    super.key,
    required this.title,
    this.subtitle = '',
    this.icon,
    this.leading,
    this.danger = false,
    this.footer,
  });

  final String title;
  final String subtitle;
  final IconData? icon;
  final Widget? leading;

  /// Izoh ostida, matn ustunida (masalan, son yoki havola) — kartadan tashqarida yolg'iz qator qolmasin.
  final Widget? footer;

  /// Glif qizil (qaytarib bo'lmaydigan amal).
  final bool danger;

  /// Glif o'lchami.
  static const glyphSize = 48.0;

  /// [text] ning eng uzun so'zi [width] ga sig'adimi (shu shrift va tizim matni kattaligida).
  static bool _wordsFit(BuildContext context, String text, TextStyle? style, double width) {
    if (text.isEmpty) return true;
    final painter = TextPainter(
      text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final word = painter.minIntrinsicWidth;
    painter.dispose();
    return word <= width;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final mark = icon;
    final lead =
        leading ??
        (mark == null ? null : IconBadge(icon: mark, size: glyphSize, color: danger ? cs.error : null, popIn: false));
    final titleStyle = (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
      fontWeight: FontWeight.w700,
      height: 1.25,
    );
    final subtitleStyle = (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: title.isEmpty ? cs.onSurface : cs.onSurfaceVariant,
      height: 1.4,
    );
    // Glif ustiga o'tgandan keyin ham eng uzun so'z sig'masa (320 pt, katta matn, kirill) — shrift kichrayadi:
    // so'z o'rtasidan bo'linmaydi.
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty) Semantics(header: true, child: FitText(title, style: titleStyle, minScale: 0.6)),
        if (subtitle.isNotEmpty) ...[
          if (title.isNotEmpty) const SizedBox(height: 4),
          FitText(subtitle, style: subtitleStyle, minScale: 0.6),
        ],
        if (footer case final f?) ...[if (title.isNotEmpty || subtitle.isNotEmpty) const SizedBox(height: 8), f],
      ],
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: lead == null
          ? SizedBox(width: double.infinity, child: texts)
          : LayoutBuilder(
              builder: (context, c) {
                // Tor ekran yoki katta matnda eng uzun so'z glif yonida sig'masa — glif matn ustida (so'z
                // bo'linmaydi).
                final side = c.maxWidth - glyphSize - 14;
                final beside =
                    _wordsFit(context, title, titleStyle, side) && _wordsFit(context, subtitle, subtitleStyle, side);
                if (!beside) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [lead, const SizedBox(height: 12), texts],
                  );
                }
                return Row(
                  children: [
                    lead,
                    const SizedBox(width: 14),
                    Expanded(child: texts),
                  ],
                );
              },
            ),
    );
  }
}

/// Forma kartasi: oq karta, tepada qalin sarlavha ([title], namunadagi "To'lov ma'lumotlari") va kerak bo'lsa
/// izoh ([caption]), ostida maydonlar orasida [gap].
class FormCard extends StatelessWidget {
  const FormCard({super.key, required this.children, this.title, this.caption, this.trailing, this.gap = 18});

  final List<Widget> children;
  final String? title;
  final String? caption;

  /// Sarlavha o'ngida kichik amal.
  final Widget? trailing;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final head = title;
    final note = caption;
    final hasHead = (head != null && head.isNotEmpty) || (note != null && note.isNotEmpty);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (head != null && head.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(head, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ),
                ?trailing,
              ],
            ),
          if (note != null && note.isNotEmpty) ...[
            if (head != null && head.isNotEmpty) const SizedBox(height: 4),
            Text(note, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
          ],
          if (hasHead && children.isNotEmpty) const SizedBox(height: 16),
          for (final (i, child) in children.indexed) ...[if (i > 0) SizedBox(height: gap), child],
        ],
      ),
    );
  }
}

/// Qadamlar chizig'i (namunadagi "Ma'lumotlar · To'lov"): har qadam — ingichka yumaloq chiziq va ostida nomi;
/// o'tilgan va joriy qadam chizig'i ko'k (joriysi chapdan to'lib chiqadi), keyingilari kulrang; joriy nom — to'q
/// va qalin. Nomlar "…" siz (kerak bo'lsa ikki qatorda).
class FormStepBar extends StatelessWidget {
  const FormStepBar({super.key, required this.steps, required this.current});

  final List<String> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final at = current.clamp(0, steps.length - 1);
    final motion = motionDurationOf(context, const Duration(milliseconds: 360));
    return Semantics(
      label: '${at + 1}/${steps.length} · ${steps[at]}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, name) in steps.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: SizedBox(
                      height: 5,
                      child: ColoredBox(
                        color: cs.outlineVariant.withValues(alpha: 0.8),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AnimatedFractionallySizedBox(
                            duration: motion,
                            curve: Curves.easeOutCubic,
                            widthFactor: i <= at ? 1 : 0,
                            heightFactor: 1,
                            child: ColoredBox(color: cs.primary),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedDefaultTextStyle(
                    duration: motion,
                    style: (theme.textTheme.labelLarge ?? const TextStyle()).copyWith(
                      fontWeight: i == at ? FontWeight.w700 : FontWeight.w600,
                      color: i <= at ? cs.onSurface : cs.onSurfaceVariant,
                    ),
                    // Qadam nomi — sarlavhadek matn ≤ ×1,3 (2 ustunda 320 pt × 2 da so'z bo'linib ketardi).
                    child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: Text(name)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Maydon yorlig'i: kulrang qalin yozuv, majburiy bo'lsa qizil «*» (namunadagidek); xatoda — qizil. [trailing] —
/// o'ngda kichik qism (masalan, hisoblagich).
class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key, this.required = false, this.error = false, this.trailing});

  final String text;
  final bool required;
  final bool error;
  final Widget? trailing;

  static TextStyle styleOf(ThemeData theme) =>
      (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(fontWeight: FontWeight.w600, height: 1.3);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final style = styleOf(theme).copyWith(color: error ? cs.error : cs.onSurfaceVariant);
    final label = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text),
          if (required)
            // Bo'linmas bo'shliq: tor ekranda «*» yorliqdan ajralib keyingi qatorga yolg'iz tushmaydi.
            TextSpan(
              text: '\u00A0*',
              style: TextStyle(color: cs.error),
            ),
        ],
      ),
      style: style,
    );
    final end = trailing;
    if (end == null) return label;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: label),
        const SizedBox(width: 8),
        end,
      ],
    );
  }
}

/// Forma maydonlarining yagona ko'rinishi: och kulrang to'ldirilgan, burchagi 14, ingichka chegara; fokusda —
/// ko'k, xatoda — qizil chegara. [FormInput] va o'zi `TextField` chizadigan joylar uchun.
InputDecoration formInputDecoration(
  BuildContext context, {
  String? hint,
  String? helper,
  String? error,
  Widget? prefix,
  Widget? suffix,
  String? prefixText,
  String? suffixText,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final dark = theme.brightness == Brightness.dark;
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    hintText: hint,
    // Yo'riqnoma, izoh va xato kesilmaydi: tor ekran va katta matnda ham to'liq o'raladi (maydon o'sadi).
    hintMaxLines: 12,
    helperText: helper,
    helperMaxLines: 12,
    errorText: error == null || error.isEmpty ? null : error,
    errorMaxLines: 12,
    filled: true,
    fillColor: dark ? cs.surfaceContainer : cs.surfaceContainerLow,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: border(cs.outlineVariant),
    enabledBorder: border(cs.outlineVariant),
    focusedBorder: border(cs.primary, 1.6),
    errorBorder: border(cs.error),
    focusedErrorBorder: border(cs.error, 1.6),
    disabledBorder: border(cs.outlineVariant.withValues(alpha: 0.5)),
    prefixIcon: prefix,
    suffixIcon: suffix,
    prefixText: prefixText,
    suffixText: suffixText,
  );
}

/// Yorliqli matn maydoni (namunadagidek): ustida [label] (majburiy — qizil «*»), ostida to'ldirilgan maydon
/// ([formInputDecoration]), ostida izoh ([helper]) yoki xato ([error]). Ekran o'quvchida yorliq va maydon — bitta.
class FormInput extends StatelessWidget {
  const FormInput({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.required = false,
    this.hint,
    this.helper,
    this.error,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.autofocus = false,
    this.obscure = false,
    this.prefix,
    this.suffix,
    this.prefixText,
    this.suffixText,
    this.autofillHints,
    this.labelTrailing,
    this.style,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool required;
  final String? hint;
  final String? helper;
  final String? error;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? minLines;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final bool autofocus;
  final bool obscure;
  final Widget? prefix;
  final Widget? suffix;
  final String? prefixText;
  final String? suffixText;
  final Iterable<String>? autofillHints;
  final Widget? labelTrailing;
  final TextStyle? style;

  /// Yo'riqnomaning eng uzun so'zi maydonga sig'masa (tor ekran, katta matn) — yo'riqnoma shrifti kichrayadi
  /// (0,6 gacha): so'z o'rtasidan bo'linmaydi. Sig'sa — null (odatiy shrift).
  TextStyle? _hintFit(BuildContext context, double width) {
    final text = hint;
    if (text == null || text.isEmpty || !width.isFinite) return null;
    final base = (Theme.of(context).textTheme.bodyLarge ?? const TextStyle(fontSize: 16)).merge(style);
    // Ichki chekinish 16 + chegaraning 4 pt oralig'i; belgi bo'lsa — uning 48 pt joyi.
    final room = width - (prefix != null ? 52 : 20) - (suffix != null ? 52 : 20) - 2;
    final k = FitText.fit(
      text,
      base,
      scaler: MediaQuery.textScalerOf(context),
      direction: Directionality.of(context),
      maxWidth: room,
      minScale: 0.6,
    ).scale;
    if (k >= 1) return null;
    final fit = FitText.scaled(base, k);
    return TextStyle(fontSize: fit.fontSize, letterSpacing: fit.letterSpacing);
  }

  @override
  Widget build(BuildContext context) {
    final failed = error != null && error!.isNotEmpty;
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label.isNotEmpty) ...[
            FormLabel(label, required: required, error: failed, trailing: labelTrailing),
            const SizedBox(height: 8),
          ],
          LayoutBuilder(
            builder: (context, c) => TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              autofocus: autofocus,
              obscureText: obscure,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textCapitalization: textCapitalization,
              inputFormatters: inputFormatters,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              minLines: obscure ? 1 : minLines,
              maxLines: obscure ? 1 : maxLines,
              maxLength: maxLength,
              autofillHints: autofillHints,
              style: style,
              decoration: formInputDecoration(
                context,
                hint: hint,
                helper: helper,
                error: error,
                prefix: prefix,
                suffix: suffix,
                prefixText: prefixText,
                suffixText: suffixText,
              ).copyWith(hintStyle: _hintFit(context, c.maxWidth)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Matn bo'lmagan boshqaruv (kapsulalar, kartalar, tanlov qatori) uchun yorliq: ustida [label], ostida [child],
/// so'ng xato ([error], qizil) yoki izoh ([helper]) — silliq ochiladi.
class FormLabeled extends StatelessWidget {
  const FormLabeled({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
    this.error = '',
    this.helper = '',
    this.trailing,
  });

  final String label;
  final Widget child;
  final bool required;
  final String error;
  final String helper;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final note = error.isNotEmpty ? error : helper;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label.isNotEmpty) ...[
          FormLabel(label, required: required, error: error.isNotEmpty, trailing: trailing),
          const SizedBox(height: 10),
        ],
        child,
        MotionSize(
          child: note.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: error.isNotEmpty ? cs.error : cs.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Yorliqli tanlash maydoni (namunadagi "Karta turi ⌄"): ustida [label], ostida [formInputDecoration] ko'rinishidagi
/// quti — tanlangan qiymat (yoki kulrang [placeholder]) o'raladi, "…" bilan kesilmaydi; bosilsa pastdan tanlash
/// oynasi ([showSelectSheet], ko'p variantda qidiruv bilan). [onChanged] null — o'chiq.
class FormSelect<T> extends StatelessWidget {
  const FormSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = '',
    this.required = false,
    this.helper,
    this.error,
    this.prefixIcon,
    this.sheetTitle,
  });

  final String label;
  final T? value;
  final List<SelectOption<T>> options;
  final ValueChanged<T>? onChanged;

  /// Ochiladigan ro'yxat sarlavhasi; null — [label].
  final String? sheetTitle;
  final String placeholder;
  final bool required;
  final String? helper;
  final String? error;
  final IconData? prefixIcon;

  Future<void> _pick(BuildContext context) async {
    final picked = await showSelectSheet<T>(context, title: sheetTitle ?? label, options: options, selected: value);
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final enabled = onChanged != null && options.isNotEmpty;
    final current = options.where((o) => o.value == value).firstOrNull;
    final hasError = error != null && error!.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label.isNotEmpty) ...[FormLabel(label, required: required, error: hasError), const SizedBox(height: 8)],
        Semantics(
          button: true,
          enabled: enabled,
          label: label,
          value: current?.label,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: enabled ? () => _pick(context) : null,
            child: InputDecorator(
              isEmpty: false,
              decoration: formInputDecoration(
                context,
                helper: helper,
                error: error,
                prefix: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
                suffix: Icon(AppIcons.expand, size: 20, color: cs.onSurfaceVariant),
              ).copyWith(enabled: enabled),
              // Eng uzun so'z sig'masa (tor ekran, katta matn) — shrift kichrayadi, so'z bo'linmaydi.
              child: FitText(
                current?.label ?? placeholder,
                minScale: 0.6,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: current == null || !enabled ? cs.onSurfaceVariant : cs.onSurface,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Yoqib-o'chiriladigan qator (2026-12-02): forma maydonlaridek quti, ichida matn va o'ngda [AppSwitch]; qatorning
/// hammasi bosiladi. Yolg'iz suzib yurgan kapsula ("Foydali" kabi) o'rniga — formada yetim element qolmasin.
class FormSwitch extends StatelessWidget {
  const FormSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.icon,
    this.subtitle = '',
  });

  final String label;
  final bool value;

  /// Nom ostidagi kulrang izoh (nom qisqa qolsin — uzun nom kalit yonida bitta so'z bilan o'ralardi).
  final String subtitle;

  /// null — nofaol.
  final ValueChanged<bool>? onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final enabled = onChanged != null;
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? () => onChanged!(!value) : null,
        child: InputDecorator(
          isEmpty: false,
          decoration: formInputDecoration(
            context,
            prefix: icon == null ? null : Icon(icon, size: 20),
          ).copyWith(enabled: enabled, contentPadding: const EdgeInsets.fromLTRB(16, 8, 10, 8)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                // Eng uzun so'z sig'masa (tor ekran, katta matn) — shrift kichrayadi, so'z bo'linmaydi.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FitText(
                        label,
                        minScale: 0.6,
                        style: theme.textTheme.bodyLarge!.copyWith(color: enabled ? cs.onSurface : cs.onSurfaceVariant),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        FitText(
                          subtitle,
                          minScale: 0.6,
                          style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AppSwitch(value: value, onChanged: onChanged, shrinkWrap: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Umumiy xato qatori (forma kartasi ostida): qizil ogohlantirish belgisi va matn; ekran o'quvchi o'qib beradi.
class FormErrorNote extends StatelessWidget {
  const FormErrorNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(AppIcons.warning, size: 18, color: cs.error),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: cs.error, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
