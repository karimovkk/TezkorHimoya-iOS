import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/public_profile.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_account_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_skeletons.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/page_title.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/practice_area_label.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/profile_options.dart';

/// "Profilni tahrirlash" → "Ko'rish": saqlanmagan o'zgarishlar bilan ommaviy
/// profil (web `MarketPreviewModal`). Ildiz navigatorida oddiy sahifa (yo'lsiz
/// — router yangilanganda qoralama yo'qolmaydi); orqaga — tahrirga.
Future<void> openPublicProfilePreview(BuildContext context, PublicProfileDraft draft) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        settings: const RouteSettings(name: SellerPublicProfileScreen.previewRouteName),
        builder: (_) => SellerPublicProfileScreen(draft: draft),
      ),
    );

/// "Mijozlar sizni qanday ko'radi": advokatning ommaviy profili — mijozning
/// mutaxassis sahifasidagi o'sha qismlar (2026-12-02, egasi: to'liq qayta
/// dizayn — "haqiqatan klientga advokat profilini professional qilib
/// qo'yish"; yadrodagi `core/widgets/lawyer_profile/`): bosh karta (avatar,
/// ism, "Advokat · Hudud", uch teng ko'rsatkich, "Tasdiqlangan" tasmasi),
/// "Mutaxassis haqida" (matn, yo'nalishlar, hudud, tillar, tashkilot),
/// "Xizmatlar" (narxi bilan), "Xavfsiz xarid", "Mijozlar fikri". Sotish
/// tugmalari yo'q — pastda "Profilni tahrirlash".
///
/// Avatar — bosh harflar: mijoz ko'radigan javobda rasm yo'q
/// (`GET /marketplace/lawyers/{id}`), ko'rinish haqiqatdagidek. Xizmat muddati
/// va reyting tarkibi, yutuqlar bu sahifada yo'q (ommaviy profil modelida
/// yo'q) — mijoz sahifasida ular bor.
///
/// Manba — `GET /marketplace/lawyers/{userId}` (mijoz ko'radigan javob).
/// Profil hali ro'yxatda bo'lmasa (tasdiqlanmagan) — tepada izoh va o'z kasbiy
/// profilidan yasalgan ko'rinish.
///
/// [draft] berilsa — **qoralama ko'rinishi** ("Profilni tahrirlash" →
/// "Ko'rish", [openPublicProfilePreview]): tahrirdagi saqlanmagan qiymatlar
/// (ism, rasm, hudud, yo'nalishlar, tillar, matn, tuzilma) joriy profil
/// ustiga qo'yiladi — tasdiq belgisi, baho, xizmatlar va sharhlar o'zgarmaydi
/// ([PublicProfile.withDraft]). Joriy profil kutilmaydi: o'qilguncha (yoki
/// o'qib bo'lmasa) faqat qoralama. Tepada "Saqlanmagan o'zgarishlar bilan",
/// pastda "Tahrirga qaytish"; hech narsa saqlanmaydi va so'ralmaydi
/// (joriy profildan tashqari).
class SellerPublicProfileScreen extends ConsumerWidget {
  const SellerPublicProfileScreen({super.key, this.draft});

  /// Saqlanmagan tahrir (null — oddiy ko'rinish).
  final PublicProfileDraft? draft;

  /// Qoralama sahifasining yo'l nomi (testlar va navigatsiya kuzatuvchilari uchun).
  static const previewRouteName = 'seller-public-profile-preview';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final d = draft;
    if (d != null) return _DraftView(draft: d);
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: PageTitle(l.sellerProfileV3PublicView)),
      bottomNavigationBar: CabinetBottomBar(
        child: WideButton(
          label: l.profileEditTitle,
          kind: WideButtonKind.tonal,
          icon: AppIcons.edit,
          onPressed: () => openRoute(context, Routes.sellerProfileEdit),
        ),
      ),
      body: AsyncView<PublicProfileView>(
        value: ref.watch(publicProfileProvider),
        onRetry: () => ref.invalidate(publicProfileProvider),
        loading: const CardListSkeleton(count: 3),
        data: (v) => RefreshIndicator.adaptive(
          onRefresh: () => ref.refresh(publicProfileProvider.future),
          child: _Body(view: v),
        ),
      ),
    );
  }
}

/// Qoralama ko'rinishi: joriy profil (bo'lsa) ustiga tahrirdagi qiymatlar.
class _DraftView extends ConsumerWidget {
  const _DraftView({required this.draft});

  final PublicProfileDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final base = ref.watch(publicProfileProvider).value;
    final view = PublicProfileView(
      profile: base == null ? PublicProfile.fromDraft(draft) : base.profile.withDraft(draft),
      listed: base?.listed ?? false,
    );
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: PageTitle(l.sellerProfileV3PublicView)),
      bottomNavigationBar: CabinetBottomBar(
        child: WideButton(
          key: const ValueKey('profile-preview-back'),
          label: l.sellerProfileV3PreviewBack,
          kind: WideButtonKind.primary,
          icon: AppIcons.edit,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: _Body(view: view, draft: true),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.view, this.draft = false});

  final PublicProfileView view;

  /// Saqlanmagan tahrir ko'rinishi — tepada shu haqda izoh.
  final bool draft;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = view.profile;
    // Tepadagi izohlar: qoralama — "Saqlanmagan o'zgarishlar bilan"; profil
    // ro'yxatda bo'lmasa — "hali ko'rinmaydi" (qoralamada ham); aks holda —
    // "Mijozlar profilingizni shunday ko'radi".
    final notes = <Widget>[
      if (draft)
        _PreviewNote(
          key: const ValueKey('profile-preview-draft'),
          icon: AppIcons.edit,
          title: l.sellerProfileV3PreviewDraftTitle,
          text: l.sellerProfileV3PreviewDraftText,
        ),
      if (!view.listed)
        _PreviewNote(
          icon: AppIcons.visibilityOff,
          muted: true,
          title: l.sellerProfileV3PublicHiddenTitle,
          text: l.sellerProfileV3PublicHiddenText,
        )
      else if (!draft)
        _PreviewNote(icon: AppIcons.visibility, title: l.sellerProfileV3PublicLead),
    ];
    final sections = <Widget>[
      ...notes,
      _hero(context, l, p),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LawyerProfileHeading(title: l.lawyersAboutTitle),
          LawyerProfileAbout(bio: p.bio, emptyBio: l.lawyersDetailNoBio, info: _info(context, l, p)),
        ],
      ),
      _ServicesSection(services: p.services),
      const LawyerProfileSafeCard(),
      _ReviewsSection(reviews: p.reviews),
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        for (final (i, s) in sections.indexed) ...[
          if (i > 0) SizedBox(height: i < notes.length ? 10 : (i == notes.length ? 14 : 22)),
          FadeSlideIn(
            delay: Duration(milliseconds: 40 * (i < 6 ? i : 6)),
            child: s,
          ),
        ],
      ],
    );
  }

  /// Bosh karta — mijoz sahifasidagi o'sha [LawyerProfileHero] va o'sha
  /// ko'rsatkichlar (reyting, tajriba, bajargan buyurtmalari).
  static Widget _hero(BuildContext context, AppLocalizations l, PublicProfile p) {
    final lang = Localizations.localeOf(context).languageCode;
    final cs = Theme.of(context).colorScheme;
    final rating = _rating(p.rating, lang);
    return LawyerProfileHero(
      name: p.name.isEmpty ? l.profileNotSet : p.name,
      photoUrl: p.avatarUrl,
      roleLine: [
        p.advocate ? l.lawyersRoleAdvokat : l.lawyersRoleYurist,
        if (p.region.isNotEmpty) regionLabel(l, p.region),
      ].join(' · '),
      verified: p.verified,
      facts: [
        if (p.rated)
          LawyerProfileFact(
            value: rating,
            label: l.lawyersCardReviews(p.reviewsCount.round()),
            icon: AppIcons.starFill,
            iconColor: AppColors.rating(cs),
            a11y: l.lawyerProfileRatingA11y(rating, l.lawyersCardReviews(p.reviewsCount.round())),
          )
        else
          LawyerProfileFact(value: l.lawyerProfileNew, label: l.lawyersCardNewSeller, accent: true),
        if (p.experienceYears > 0)
          LawyerProfileFact(
            value: l.lawyersStatYears(p.experienceYears.round()),
            label: p.advocate ? l.lawyersStatAdvocacy : l.lawyersStatExperience,
          ),
        LawyerProfileFact(value: '${p.completedOrders.round()}', label: l.lawyersStatCompleted),
      ],
    );
  }

  /// Ma'lumot qatorlari — mijoz sahifasidagi tartibda.
  static List<LawyerProfileInfo> _info(BuildContext context, AppLocalizations l, PublicProfile p) {
    final place = [
      if (p.region.isNotEmpty) regionLabel(l, p.region),
      if (p.district.isNotEmpty) serverText(context, p.district),
    ].join(', ');
    final languages = {for (final k in p.languages) _language(l, k)}.join(', ');
    // Advokatlik tuzilmasi va hay'at — ikkalasi ham (bittasi yo'qolmasin).
    final org = [p.organizationName, p.barAssociation].where((x) => x.isNotEmpty).toSet().join(' · ');
    final areas = {for (final a in p.specializations) practiceAreaLabel(l, a)}.toList();
    return [
      if (areas.isNotEmpty) LawyerProfileInfo(icon: AppIcons.scales, label: l.lawyerProfileAreas, items: areas),
      if (place.isNotEmpty) LawyerProfileInfo(icon: AppIcons.place, label: l.lawyerProfilePlace, value: place),
      if (languages.isNotEmpty)
        LawyerProfileInfo(icon: AppIcons.translate, label: l.lawyerProfileLanguages, value: languages),
      if (org.isNotEmpty)
        LawyerProfileInfo(icon: AppIcons.organization, label: l.lawyerProfileOrganization, value: org),
    ];
  }

  /// Til nomi — mijoz sahifasidagi yozuvda ("O'zbek tili" va h.k.).
  static String _language(AppLocalizations l, String key) => switch (key.trim().toLowerCase()) {
    'uz' => l.lawyersLangUz,
    'ru' => l.lawyersLangRu,
    'en' => l.lawyersLangEn,
    'kaa' => l.lawyersLangKaa,
    'tr' => l.lawyersLangTr,
    'ar' => l.lawyersLangAr,
    _ => languageLabel(l, key),
  };

  static String _rating(num v, String lang) {
    final s = v.toStringAsFixed(1);
    return lang == 'en' ? s : s.replaceAll('.', ',');
  }
}

/// Sahifa tepasidagi izoh: fonsiz belgi va matn, och ko'k (yoki kulrang —
/// [muted]) yumshoq kartada.
class _PreviewNote extends StatelessWidget {
  const _PreviewNote({super.key, required this.icon, required this.title, this.text = '', this.muted = false});

  final IconData icon;
  final String title;
  final String text;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final bg = muted
        ? (dark ? cs.surfaceContainer : cs.surfaceContainerHigh)
        : (dark ? cs.primaryContainer.withValues(alpha: 0.55) : cs.primary.withValues(alpha: 0.07));
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 14, 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
        child: Row(
          crossAxisAlignment: text.isEmpty ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            IconTile(icon: icon, size: 34, color: muted ? cs.onSurfaceVariant : null),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BalancedText(
                    title,
                    textAlign: TextAlign.start,
                    minScale: 0.8,
                    style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (text.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    BalancedText(
                      text,
                      textAlign: TextAlign.start,
                      minScale: 0.8,
                      style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Xizmatlar": mijoz sahifasidagi qatorlar (nom, kategoriya, narx), sotib
/// olish tugmasisiz.
class _ServicesSection extends StatelessWidget {
  const _ServicesSection({required this.services});

  final List<PublicService> services;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LawyerProfileHeading(title: l.lawyersServicesTitle, count: services.length, lead: l.lawyersServicesLead),
        if (services.isEmpty)
          LawyerProfileEmptyCard(icon: AppIcons.store, title: l.lawyersServicesEmpty)
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, s) in services.indexed) ...[
                  if (i > 0) Divider(height: 1, indent: 64, color: cs.outlineVariant.withValues(alpha: 0.6)),
                  LawyerProfileServiceRow(
                    title: serverText(context, s.title),
                    category: s.categoryTitle.isEmpty ? '' : serverText(context, s.categoryTitle),
                    price: s.price > 0 ? formatSom(s.price, lang) : l.lawyersPriceAsk,
                    priceMuted: s.price <= 0,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// "Mijozlar fikri": mijoz sahifasidagi sharh kartalari.
class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection({required this.reviews});

  final List<PublicReview> reviews;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LawyerProfileHeading(title: l.lawyersReviewsTitle, count: reviews.length),
        if (reviews.isEmpty)
          LawyerProfileEmptyCard(icon: AppIcons.star, title: l.lawyersReviewsEmpty, text: l.lawyersReviewsEmptyText)
        else
          for (final (i, r) in reviews.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            LawyerProfileReviewCard(
              author: r.author,
              anonymous: l.lawyersReviewAnonymous,
              rating: r.rating,
              date: r.createdAt == null ? '' : formatDate(r.createdAt),
              comment: r.comment,
              reply: r.reply,
              replyLabel: l.lawyersReviewSellerReply,
            ),
          ],
      ],
    );
  }
}
