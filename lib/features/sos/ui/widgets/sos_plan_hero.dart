import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';

/// Tarif yo'q holatining boshi (2026-11-18, foydalanuvchi: "faqat tarifni
/// sotib olgandan keyin foydalana olishini tushuntira oladigan dizayn"):
/// brend ko'ki gradientli karta — jonli oq qulf (fonsiz), "Shoshilinch yordam
/// faqat «Shaxsiy advokat» tarifida" va "…tarifini oling". Orqasida xira logo
/// qalqoni (bezak). Qoida bir qarashda tushunarli bo'lsin.
///
/// Xuddi shu karta daqiqalar tugaganda ham (2026-11-21): [icon] — qum soat,
/// [title]/[text] — "daqiqalar tugadi" va yangilanish sanasi. Berilmasa —
/// tarif qulfi matnlari.
class SosPlanHero extends StatelessWidget {
  const SosPlanHero({super.key, this.icon = AppIcons.duoLock, this.title, this.text});

  /// Jonli oq holat belgisi (fonsiz): qulf yoki qum soat.
  final IconData icon;

  /// null — "Shoshilinch yordam faqat «Shaxsiy advokat» tarifida".
  final String? title;

  /// null — "…tarifini oling".
  final String? text;

  static const _radius = 24.0;
  static const _badge = 56.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final on = cs.onPrimary;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.menuGradient(cs),
          ),
          boxShadow: theme.brightness == Brightness.dark
              ? null
              : [BoxShadow(color: cs.primary.withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 10))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: Stack(
            children: [
              // Bezak: yon menyu va profil boshidagidek logo qalqoni — oq, juda xira,
              // o'ng tomondan chiqib turadi.
              PositionedDirectional(
                end: -46,
                top: -20,
                child: ExcludeSemantics(
                  child: Image.asset(
                    'assets/images/logo/mark_dark.png',
                    width: 190,
                    color: on.withValues(alpha: 0.07),
                    colorBlendMode: BlendMode.srcIn,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fonsiz, jonli oq qulf (2026-11-19: belgilar doira/to'rtburchak fonsiz).
                    IconBadge(icon: icon, color: on, size: _badge),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      child: Text(
                        title ?? l.sosPlanLockedTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: on,
                          fontWeight: FontWeight.w800,
                          height: 1.22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      text ?? l.sosPlanLockedText,
                      style: theme.textTheme.bodyMedium?.copyWith(color: on.withValues(alpha: 0.88), height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
