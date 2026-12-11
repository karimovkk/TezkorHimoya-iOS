import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/phone_format.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/chats_button.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/notification_bell.dart';
import 'package:tezkor_himoya_app/core/widgets/photo_avatar.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

/// Panel ostidagi tasmadagi dumaloq tugma ([ProfilePanel.buttons]).
class ProfilePanelButton {
  const ProfilePanelButton({required this.icon, required this.label, required this.onTap, this.key});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Key? key;
}

/// Profil tabining ko'k boshi — qayta ishlatiladigan (advokat/yurist "Profil" tabi).
///
/// 2026-12-02 (egasi: profil boshi va bosh sahifadagi balans kartasi "mana shu rasmdagidek chiqishi kerak" —
/// `design/references/2026-12-02/6.png`): namunadagi ikki qavat, ranglar o'zimizniki.
/// - Butun blok — och ko'k tasma ([AppColors.balanceBand]); ekran tepasidan boshlanadi, pastki burchaklari dumaloq.
/// - Uning ustida to'q ko'k panel (yon menyu gradienti, ortida xira TH qalqoni), pastki burchaklari dumaloq va
///   ostidagi tasmaga yumshoq soya tushadi: sarlavha qatori — chapda [title] ("Profil"), o'ngda fonsiz
///   oq belgilar ([actions]; standart — "Xabarlar", bildirishnomalar va «?»); oq halqali avatar va kamera
///   ([onCamera]); ism va muhr ([verified]); [subtitle], o'z telefoni ([phone]), "ID …" kapsulasi ([userId],
///   nusxalanadi) va ko'rsatkichlar ([stats]).
/// - Tasmada — namunadagidek oq dumaloq tugmalar va ostida oq nomlari ([buttons]: "Tahrirlash", "Ulashish",
///   "Sozlamalar" …). Hammasi teng ustunlarda; nom kesilmaydi (kerak bo'lsa ikki qator, eng uzun so'z sig'masa —
///   hamma nom birga biroz kichrayadi).
///
/// Bosiladigan joylar ≥ 48 pt (ID kapsulasi va kamera — ko'rinishi kichik, bosish maydoni 48 pt).
class ProfilePanel extends StatelessWidget {
  const ProfilePanel({
    super.key,
    required this.name,
    required this.buttons,
    this.stats,
    this.title,
    this.verified = false,
    this.subtitle = '',
    this.phone = '',
    this.userId = '',
    this.avatarUrl = '',
    this.onCamera,
    this.cameraBusy = false,
    this.actions,
    this.footer,
  });

  /// Ism ('' — "Kiritilmagan").
  final String name;

  /// Sarlavha (null — "Profil").
  final String? title;

  /// Tasdiqlangan hisob: ism yonida oq muhr.
  final bool verified;

  /// Ism ostidagi qator ("Advokat · Toshkent shahri"); '' — yo'q.
  final String subtitle;

  /// O'z telefoni (to'liq; O'zbekiston raqami `+998 93 555 11 22` ko'rinishida); '' — yo'q.
  final String phone;

  /// Tezkor Himoya ID'si (`lexgo_id`): "ID …" kapsulasi; '' — yo'q.
  final String userId;

  /// Avatar rasmi: `data:image/…;base64` yoki https; boshqasi yoki ochilmasa —
  /// ism bosh harflari.
  final String avatarUrl;

  /// Kamera tugmasi (rasmni almashtirish); null — tugma yo'q.
  final VoidCallback? onCamera;

  /// Rasm saqlanmoqda: kamera o'rnida aylanuvchi belgi, bosilmaydi.
  final bool cameraBusy;

  /// Sarlavha qatoridagi fonsiz oq belgilar; null — "Xabarlar", bildirishnomalar va «?».
  final List<Widget>? actions;

  /// ID va ko'rsatkichlar orasidagi qo'shimcha qator (masalan, yuklash xatosi).
  final Widget? footer;

  /// Ko'rsatkichlar qatori (2026-11-23, egasi namunasi `image copy 23.png`) — [ProfileStatsRow].
  final Widget? stats;

  /// Tasmadagi dumaloq tugmalar (chapdan o'ngga; bo'sh — tasma ham yo'q).
  final List<ProfilePanelButton> buttons;

  /// Avatar (oq halqa bilan) o'lchami.
  static const avatarSize = 104.0;

  /// Panel va tasmaning pastki burchagi.
  static const radius = 30.0;

  Future<void> _copyId(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: userId.trim()));
    if (context.mounted) showSnack(context, AppLocalizations.of(context).commonCopied);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final on = cs.onPrimary;
    final dark = theme.brightness == Brightness.dark;
    final soft = theme.textTheme.bodyMedium?.copyWith(color: on.withValues(alpha: 0.86));
    final top = MediaQuery.paddingOf(context).top;
    final shown = name.trim().isEmpty ? l.profileNotSet : name.trim();
    final tel = phone.trim();
    final id = userId.trim();
    const corner = BorderRadius.vertical(bottom: Radius.circular(radius));

    final panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corner,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.menuGradient(cs),
        ),
        // Tasmaga tushadigan yumshoq soya — namunadagidek ikki qavat bitta blok bo'lib ko'rinadi.
        boxShadow: buttons.isEmpty
            ? null
            : [
                BoxShadow(
                  color: Color.lerp(
                    AppColors.menuGradient(cs).last,
                    Colors.black,
                    0.45,
                  )!.withValues(alpha: dark ? 0.5 : 0.32),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: corner,
        child: Stack(
          children: [
            // Bezak: yon menyudagidek logo qalqoni — oq, juda xira, chapdan chiqib turadi.
            PositionedDirectional(
              top: top - 24,
              start: -110,
              child: ExcludeSemantics(
                child: Image.asset(
                  'assets/images/logo/mark_dark.png',
                  width: 330,
                  color: on.withValues(alpha: 0.07),
                  colorBlendMode: BlendMode.srcIn,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, top + 4, 16, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        const SizedBox(width: 4),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: FitText(
                              title ?? l.profileTitle,
                              style: theme.textTheme.titleLarge!.copyWith(color: on, fontWeight: FontWeight.w700),
                              minScale: 0.7,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Fonsiz oq belgilar (2026-12-03, egasi: shisha kapsula "dizaynga tushmagan, backgroundi ham
                        // bo'lmasin, oddiy eski holatidagidek").
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children:
                              actions ?? [ChatsButton(color: on), NotificationBell(color: on), HelpAction(color: on)],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: _CameraAvatar(url: avatarUrl, name: name.trim(), onCamera: onCamera, busy: cameraBusy),
                  ),
                  const SizedBox(height: 14),
                  _Name(name: shown, verified: verified),
                  if (subtitle.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(subtitle.trim(), textAlign: TextAlign.center, style: soft),
                  ],
                  if (tel.isNotEmpty) ...[
                    SizedBox(height: subtitle.trim().isNotEmpty ? 2 : 4),
                    Text(isValidUzPhone(tel) ? formatUzPhone(tel) : tel, textAlign: TextAlign.center, style: soft),
                  ],
                  // Kapsula ko'rinishi 26 pt, bosish maydoni 48 pt.
                  if (id.isNotEmpty) _IdPill(label: l.commonUserId(id), onTap: () => _copyId(context)),
                  ?footer,
                  if (stats != null) ...[SizedBox(height: id.isEmpty ? 16 : 6), stats!],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: buttons.isEmpty
          ? panel
          : DecoratedBox(
              decoration: BoxDecoration(color: AppColors.balanceBand(cs), borderRadius: corner),
              child: ClipRRect(
                borderRadius: corner,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    panel,
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
                      child: _RoundButtons(buttons: buttons),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Tasmadagi dumaloq tugmalar: teng ustunlar, har birida oq doira (ko'k belgi) va ostida oq nom. Hamma nom bitta
/// o'lchamda: eng uzun so'zi ustunga sig'magan nom bo'lsa — hammasi birga kichrayadi (≥ 0,5; juda katta matnda
/// ham so'z bo'linmaydi); nom ikki qatorgacha.
class _RoundButtons extends StatelessWidget {
  const _RoundButtons({required this.buttons});

  final List<ProfilePanelButton> buttons;

  static const circle = 56.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge!.copyWith(
      color: theme.colorScheme.onPrimary,
      fontWeight: FontWeight.w600,
      height: 1.2,
    );
    return LayoutBuilder(
      builder: (context, c) {
        final column = c.maxWidth / math.max(buttons.length, 3);
        var scale = 1.0;
        for (final b in buttons) {
          final fit = FitText.fit(
            b.label,
            style,
            scaler: MediaQuery.textScalerOf(context),
            direction: Directionality.of(context),
            maxWidth: column - 6,
            minScale: 0.5,
          );
          scale = math.min(scale, fit.scale);
        }
        final label = FitText.scaled(style, scale);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final b in buttons)
              SizedBox(
                width: column,
                child: _RoundButton(key: b.key, button: b, style: label),
              ),
          ],
        );
      },
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({super.key, required this.button, required this.style});

  final ProfilePanelButton button;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final on = cs.onPrimary;
    return Semantics(
      button: true,
      label: button.label,
      onTap: button.onTap,
      excludeSemantics: true,
      child: PressScale(
        enabled: !reduceMotionOf(context),
        child: InkWell(
          onTap: button.onTap,
          borderRadius: BorderRadius.circular(18),
          splashColor: on.withValues(alpha: 0.14),
          highlightColor: on.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: _RoundButtons.circle,
                  height: _RoundButtons.circle,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(button.icon, size: 24, color: cs.primary),
                ),
                const SizedBox(height: 8),
                Text(button.label, textAlign: TextAlign.center, maxLines: 2, style: style),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ism (o'raladi, kesilmaydi) va tasdiqlangan bo'lsa oq muhr.
class _Name extends StatelessWidget {
  const _Name({required this.name, required this.verified});

  final String name;
  final bool verified;

  /// Muhr (20 pt) va undan oldingi oraliq (6 pt).
  static const _sealRoom = 26.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final on = theme.colorScheme.onPrimary;
    final style = theme.textTheme.titleLarge!.copyWith(color: on, fontWeight: FontWeight.w700, height: 1.2);
    return LayoutBuilder(
      builder: (context, c) {
        // Eng uzun so'z sig'masa — shrift biroz kichrayadi (muhr oxirgi so'zga
        // yopishadi, uning joyi ham qoldiriladi).
        final fit = FitText.fit(
          name,
          style,
          scaler: MediaQuery.textScalerOf(context),
          direction: Directionality.of(context),
          maxWidth: verified ? c.maxWidth - _sealRoom : c.maxWidth,
          minScale: 0.7,
        );
        final scaled = FitText.scaled(style, fit.scale);
        return Text.rich(
          TextSpan(
            text: name,
            children: [
              if (verified)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6),
                    child: Icon(
                      AppIcons.verifiedFill,
                      size: 20 * fit.scale,
                      color: on,
                      semanticLabel: AppLocalizations.of(context).commonVerified,
                    ),
                  ),
                ),
            ],
          ),
          textAlign: TextAlign.center,
          style: scaled,
        );
      },
    );
  }
}

/// Avatar (oq halqa, soya) va pastki o'ng burchakda kamera tugmasi (ko'k
/// doira, oq chegara, oq belgi; bosish maydoni 48 pt).
class _CameraAvatar extends StatelessWidget {
  const _CameraAvatar({required this.url, required this.name, required this.onCamera, required this.busy});

  final String url;
  final String name;
  final VoidCallback? onCamera;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final on = cs.onPrimary;
    const size = ProfilePanel.avatarSize;
    final tap = busy ? null : onCamera;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on,
              boxShadow: [
                BoxShadow(color: cs.shadow.withValues(alpha: 0.2), blurRadius: 18, offset: const Offset(0, 6)),
              ],
            ),
            child: PhotoAvatar(url: url, name: name, size: size - 6),
          ),
          if (onCamera != null)
            // Bosish maydoni avatar ichida (48 pt), ko'k doira (38 pt) — burchakda.
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Semantics(
                button: true,
                enabled: tap != null,
                label: l.profilePhotoChange,
                onTap: tap,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: tap,
                  child: SizedBox.square(
                    dimension: 48,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        PositionedDirectional(
                          end: -2,
                          bottom: -2,
                          child: PressScale(
                            enabled: tap != null,
                            child: Material(
                              color: cs.primary,
                              shape: CircleBorder(side: BorderSide(color: on, width: 3)),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: tap,
                                child: SizedBox.square(
                                  dimension: 38,
                                  child: Center(
                                    child: busy
                                        ? SizedBox.square(
                                            dimension: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2, color: on),
                                          )
                                        : Icon(AppIcons.cameraFill, size: 18, color: on),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "ID …" — shaffof oq kapsula (nusxalash belgisi bilan), bosilsa ID
/// nusxalanadi. Ko'rinishi ixcham, bosish maydoni 48 pt balandlikda.
class _IdPill extends StatelessWidget {
  const _IdPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final on = theme.colorScheme.onPrimary;
    final radius = BorderRadius.circular(999);
    return Semantics(
      button: true,
      label: label,
      hint: AppLocalizations.of(context).commonCopy,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: const Alignment(0, -0.25),
            child: Material(
              color: on.withValues(alpha: 0.14),
              borderRadius: radius,
              child: InkWell(
                borderRadius: radius,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 5, 10, 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(label, style: theme.textTheme.labelMedium?.copyWith(color: on)),
                      ),
                      const SizedBox(width: 6),
                      Icon(AppIcons.copy, size: 14, color: on),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
