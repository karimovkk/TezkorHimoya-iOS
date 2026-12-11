import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';
import 'package:tezkor_himoya_app/core/widgets/even_actions.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import '../doc_file_size.dart';
import '../doc_request.dart';
import '../doc_request_presets.dart';

/// Bitta so'rov (ikkala tomon) — ixcham karta (2026-12-03, egasi: "card dizaynlari juda xunuk, g'alati, tushunarsiz,
/// juda katta"; avvalgi "So'raldi ── Kutilmoqda" qadamlari, fayl qutisi va katta «Ko'rish» tugmasi rad etilgan).
///
/// - Chapda fonsiz hujjat glifi (tayyor nom bo'lsa — o'z belgisi: pasport — odam, ijara — uy…), o'rtada qalin nom
///   (o'raladi, kesilmaydi) va ostida kulrang qator: mijozga — kim so'ragani, keyin sana; o'ngda kichik holat
///   kapsulasi ([statusLabel]: "Kutilmoqda" — och ko'k, "Yuborildi" — ko'k, "Yopilgan" — kulrang; faqat advokatda —
///   mijoz sahifasida guruh sarlavhalari aytadi). Nomning eng uzun so'zi kapsula yonida sig'masa — kapsula nom ostiga
///   tushadi ([RowOrStack]: yolg'iz qolmaydi, so'z bo'linmaydi).
/// - Yuborilgan so'rov: fayl o'sha kartada — nom, ostida "PDF · 1.9 MB", o'ngda «Ko'rish ›»; kartaning hammasi bosiladi
///   ([onOpen], Bearer bilan). Tekshiruvdan o'tmagan fayl — qizil qator, bosilmaydi; tekshirilayotgani — kulrang izoh.
/// - Mijozda kutilayotgan so'rov: advokat izohi (bo'lsa) va bitta ko'k «Hujjatni yuklash» ([onUpload]).
///
/// [compact] — kartasiz qator (buyurtma sahifasidagi oyna ichida). [highlight] — bildirishnomadan kelganda bir marta
/// ko'k chegara bilan "yonib" o'chadi (1,2 s). [who] — advokat sahifasida mijoz nomi kerak bo'lsa (guruhsiz ro'yxat).
class DocRequestCard extends StatelessWidget {
  const DocRequestCard({
    super.key,
    required this.request,
    required this.seller,
    this.onUpload,
    this.onOpen,
    this.opening = false,
    this.compact = false,
    this.highlight = false,
    this.who = '',
  });

  final DocRequest request;

  /// Advokat ko'rinishi.
  final bool seller;
  final VoidCallback? onUpload;
  final VoidCallback? onOpen;

  /// Fayl yuklanmoqda («Ko'rish» o'rnida aylana).
  final bool opening;
  final bool compact;
  final bool highlight;

  /// Advokatga: kulrang qatorda sanadan oldin (masalan, mijoz nomi). Mijozga — kim so'ragani o'zi qo'shiladi.
  final String who;

  /// Glif o'lchami.
  static const glyph = 30.0;

  /// Glif va matn orasi.
  static const gap = 12.0;

  /// "PDF · 1.9 MB" (bilingani).
  static String fileMeta(DocRequestFile f) {
    final name = f.fileName.toLowerCase();
    final dot = name.lastIndexOf('.');
    var kind = dot < 0 || dot == name.length - 1 ? '' : name.substring(dot + 1).toUpperCase();
    if (kind.isEmpty || kind.length > 5) {
      kind = switch (f.mimeType.split(';').first.trim().toLowerCase()) {
        'application/pdf' => 'PDF',
        'image/jpeg' => 'JPG',
        'image/png' => 'PNG',
        'image/webp' => 'WEBP',
        _ => '',
      };
    }
    return [kind, formatDocFileSize(f.size)].where((s) => s.isNotEmpty).join(' · ');
  }

  /// Ekrandagi fayl nomi: "_" o'rnida bo'shliq — uzun nom so'zlar orasida o'raladi (faylning o'z nomi o'zgarmaydi).
  static String fileName(String name) => name.replaceAll('_', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  /// "21 noyabr, 05:35": kun va oy orasida bo'linmas bo'shliq — tor ekranda sana bir qatorda.
  static String whenOf(DateTime d, String lang) =>
      '${formatDatePattern(d, 'd MMMM', lang).replaceAll(' ', ' ')}, ${formatDatePattern(d, 'HH:mm', lang)}';

  /// Holat kapsulasi matni.
  static String statusLabel(AppLocalizations l, DocRequest r) => r.fulfilled
      ? l.docRequestsStepSent
      : (r.status == DocRequestStatus.other ? l.docRequestsClosed : l.docRequestsStepWaiting);

  /// Kapsula faqat advokatda: mijoz sahifasida holatni guruh sarlavhasi ("Yuborish kerak", "Yuborilganlar",
  /// "Yopilganlar") va «Hujjatni yuklash» tugmasi aytadi — takror yo'q.
  bool get _pill => seller;

  /// Kulrang qator: kim (bo'lsa) va oxirgi voqea sanasi (yuborilgan — yuborilgan vaqti, qolgani — so'ralgan vaqti).
  String _meta(AppLocalizations l, String lang) {
    final r = request;
    final from = seller
        ? who.trim()
        : (r.requestedByName.isNotEmpty ? l.docRequestsFrom(r.requestedByName) : l.docRequestsFromYourLawyer);
    final at = r.fulfilled ? (r.fulfilledAt ?? r.createdAt) : r.createdAt;
    final date = at == null ? '' : whenOf(at, lang);
    // "·" oldingi bo'lakka yopishadi — qator bo'linsa, yolg'iz qolmaydi.
    return [from, date].where((s) => s.isNotEmpty).join(' · ');
  }

  bool get _openable {
    final f = request.file;
    return request.fulfilled && f != null && f.scan != DocScanState.blocked && onOpen != null && !opening;
  }

  @override
  Widget build(BuildContext context) {
    final duration = motionDurationOf(context, const Duration(milliseconds: 260));
    // Holat o'zgarsa (mijoz yubordi — ro'yxat yangilandi) karta sakramaydi: eski ko'rinish so'nadi, yangisi chiqadi,
    // balandlik silliq o'zgaradi ("Harakatni kamaytirish"da — darhol).
    final body = MotionSize(
      duration: duration,
      child: AnimatedSwitcher(
        duration: duration,
        layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
        child: KeyedSubtree(key: ValueKey(request.status), child: _content(context)),
      ),
    );
    final l = AppLocalizations.of(context);
    final tap = _openable ? onOpen : null;
    final Widget card = compact
        ? Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: tap,
              borderRadius: BorderRadius.circular(14),
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: body),
            ),
          )
        // Daraxt bosiladigan bo'lsa ham, bo'lmasa ham bir xil (AppCard(onTap:) bosiladiganida PressScale qo'shadi —
        // so'rov "yuborildi"ga o'tganda holat o'tishi uzilib, karta sakrardi).
        : PressScale(
            enabled: tap != null,
            child: AppCard(
              padding: EdgeInsets.zero,
              child: InkWell(
                onTap: tap,
                child: Padding(padding: const EdgeInsets.all(14), child: body),
              ),
            ),
          );
    final semantic = Semantics(
      button: tap != null,
      hint: tap != null ? l.docRequestsView : null,
      child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: card),
    );
    if (!highlight) return semantic;
    return _Highlight(radius: compact ? 14 : 20, child: semantic);
  }

  Widget _content(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).toString();
    final r = request;
    final meta = _meta(l, lang);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DocRequestPresets.display(l, r.title),
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(meta, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.3)),
        ],
      ],
    );
    final head = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: TintedGlyph(image: DocRequestPresets.glyphOf(r.title), size: glyph),
        ),
        const SizedBox(width: gap),
        Expanded(
          child: _pill
              ? RowOrStack(
                  lead: text,
                  trail: Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: _StatusPill(request: r, label: statusLabel(l, r)),
                  ),
                  gap: 10,
                  stackGap: 8,
                )
              : text,
        ),
      ],
    );
    final f = r.file;
    final scan = f?.scan ?? DocScanState.none;
    final below = <Widget>[
      if (r.fulfilled && f != null)
        _FileLine(
          name: f.fileName.isNotEmpty ? fileName(f.fileName) : DocRequestPresets.display(l, r.title),
          meta: fileMeta(f),
          image: f.mimeType.startsWith('image/'),
          view: scan == DocScanState.blocked ? null : l.docRequestsView,
          opening: opening,
        ),
      if (r.fulfilled && scan == DocScanState.blocked)
        _Note(icon: AppIcons.warning, text: l.docRequestsFileBlocked, color: cs.error),
      // "Tekshirilmoqda" — faqat izoh: fayl baribir ochiladi (2026-11-25 — holat yangilanmay qolsa ham).
      if (r.fulfilled && scan == DocScanState.pending)
        _Note(icon: AppIcons.shieldWarning, text: l.docRequestsScanPending, color: cs.onSurfaceVariant),
      if (r.pending && r.message.isNotEmpty) _Message(label: l.docRequestsNote, text: r.message),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        head,
        for (final w in below)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: glyph + gap, top: 10),
            child: w,
          ),
        if (!seller && r.pending) ...[
          const SizedBox(height: 14),
          WideButton(label: l.docRequestsUpload, icon: AppIcons.upload, onPressed: onUpload),
        ],
      ],
    );
  }
}

/// Kichik holat kapsulasi: kutilmoqda — och ko'k, yuborildi — ko'k (oq yozuv), yopilgan — kulrang.
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.request, required this.label});

  final DocRequest request;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final (Color fill, Color ink) = request.fulfilled
        ? (dark ? AppColors.brandBlue : cs.primary, dark ? Colors.white : cs.onPrimary)
        : request.pending
        ? (cs.primary.withValues(alpha: dark ? 0.22 : 0.10), blue)
        : (cs.onSurfaceVariant.withValues(alpha: dark ? 0.18 : 0.10), cs.onSurfaceVariant);
    return Semantics(
      label: AppLocalizations.of(context).docRequestsStatusA11y(label),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(999)),
        child: Text(
          label,
          softWrap: false,
          style: theme.textTheme.labelMedium?.copyWith(color: ink, fontWeight: FontWeight.w700, height: 1.25),
        ),
      ),
    );
  }
}

/// Yuborilgan fayl qatori: kichik belgi, nom va ostida "PDF · 1.9 MB", o'ngda «Ko'rish ›» (sig'masa — ostida).
class _FileLine extends StatelessWidget {
  const _FileLine({required this.name, required this.meta, required this.image, this.view, this.opening = false});

  final String name;
  final String meta;
  final bool image;

  /// «Ko'rish» yozuvi; null — fayl ochilmaydi.
  final String? view;
  final bool opening;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final small = theme.textTheme.bodySmall;
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          style: small?.copyWith(color: cs.onSurface, fontWeight: FontWeight.w600, height: 1.35),
        ),
        if (meta.isNotEmpty) Text(meta, style: small?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
      ],
    );
    final Widget? trail = view == null
        ? null
        : opening
        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                view!,
                softWrap: false,
                style: theme.textTheme.labelLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.w700),
              ),
              Icon(AppIcons.chevronRight, size: 16, color: cs.primary),
            ],
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(image ? AppIcons.gallery : AppIcons.attach, size: 16, color: cs.onSurfaceVariant),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: trail == null ? label : RowOrStack(lead: label, trail: trail, gap: 10, stackGap: 6),
        ),
      ],
    );
  }
}

/// Advokat izohi (kutilayotgan so'rovda): kulrang "Izoh:" va matn — to'liq, kesilmaydi.
class _Message extends StatelessWidget {
  const _Message({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: text.trim()),
        ],
      ),
      style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
    );
  }
}

/// Kulrang (yoki qizil) izoh qatori: kichik belgi va matn.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: color, height: 1.35)),
        ),
      ],
    );
  }
}

/// Bir marta ko'k chegara bilan "yonib" o'chadi (bildirishnomadan kelgan so'rov).
class _Highlight extends StatelessWidget {
  const _Highlight({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final still = reduceMotionOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: still ? const Duration(milliseconds: 1) : const Duration(milliseconds: 1200),
      curve: Curves.easeInCubic,
      builder: (context, t, child) => Container(
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: cs.primary.withValues(alpha: still ? 0 : t), width: 2),
        ),
        child: child,
      ),
      child: child,
    );
  }
}
