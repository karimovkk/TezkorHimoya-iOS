import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_job.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/chats_button.dart';
import 'package:tezkor_himoya_app/core/widgets/notification_bell.dart';
import 'package:tezkor_himoya_app/core/widgets/side_menu.dart';

/// Bosh sahifa sarlavhasi — hamma rol uchun bir xil (foydalanuvchi namunasi,
/// 2026-11-14; 2026-11-15 — ism va rol olib tashlandi).
///
/// - Chapda burger: och ko'k doira ichida ko'k chiziqlar, bosilsa yon menyu
///   ([showSideMenu]). Ism, ID va rol yon menyuning tepasida.
/// - O'ngda: kamera — "Hujjatni skanerlash" (2026-11-21, egasi: "header qismiga
///   kamera icon"; ikkala rolda; skaner yo'q telefonda — simulyator, Play
///   xizmatlarisiz — chizilmaydi), yordam (naushnik), "Xabarlar" (o'qilmaganlar
///   soni bilan; mijozda 2026-11-18 dan, advokat/yuristda 2026-11-21 dan —
///   pastki menyudan sarlavhaga ko'chdi) va bildirishnomalar — qora (qorong'i
///   temada oq), hammasi bir o'lchamda (26). 320 pt ekranga ham sig'adi.
///
/// [verified] — advokat yoki yurist tasdiqlangan: yon menyuda ism yonida ko'k
/// muhr.
///
/// [onBlue] — ko'k panel ustida (advokat bosh sahifasining balans boshi, 2026-12-03, egasi: "card ko'rinishida
/// bo'lib qolmasin, to'liq egallasin header va balance turgan joyni"): burger va o'ngdagi belgilar oq, fonsiz
/// (shisha kapsula rad etilgan — egasi: "backgroundi ham bo'lmasin, oddiy eski holatidagidek").
class HomeTopBar extends ConsumerWidget {
  const HomeTopBar({super.key, this.verified = false, this.onBlue = false});

  final bool verified;
  final bool onBlue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final ink = onBlue ? cs.onPrimary : cs.onSurface;
    const size = 26.0;
    final chats = ref.watch(sessionProvider.select((s) => s.isClient || s.isSeller));
    final icons = <Widget>[
      _ScanButton(color: ink, size: size),
      IconButton(
        tooltip: l.commonSupport,
        onPressed: () => context.push(Routes.support),
        icon: Icon(AppIcons.supportFill, color: ink, size: size),
      ),
      if (chats) ChatsButton(filled: true, color: ink, size: size),
      NotificationBell(filled: true, color: ink, size: size),
    ];
    return Row(
      children: [
        _MenuButton(
          onTap: () => showSideMenu(context, verified: verified),
          color: onBlue ? ink : null,
        ),
        const Spacer(),
        ...icons,
      ],
    );
  }
}

/// "Hujjatni skanerlash" — skaner bo'lsagina ([scannerAvailableProvider]):
/// VisionKit / ML Kit skaneri, keyin ko'rib chiqish va "PDF saqlash" ([ScanLauncher]).
class _ScanButton extends ConsumerWidget {
  const _ScanButton({required this.color, this.size = 26});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(scannerAvailableProvider).value ?? false;
    if (!available) return const SizedBox.shrink();
    return IconButton(
      tooltip: AppLocalizations.of(context).scannerTooltip,
      // 2026-11-24 (egasi: "CamScanner funksiyasi qani?"): avval skaner bosh sahifasi — turlar, qidiruv,
      // «Oxirgilar» va katta kamera tugmasi (CamScanner'dagidek).
      onPressed: () => context.push(Routes.scans),
      icon: Icon(AppIcons.cameraFill, color: color, size: size),
    );
  }
}

/// Burger: fonsiz uchta yumaloq ko'k chiziq (pastkisi qisqa); bosiladigan joy 50 pt doira.
/// 2×2 kvadratchali belgi sinab ko'rildi — foydalanuvchi qaytarishni so'radi
/// (2026-11-15).
class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.onTap, this.color});

  final VoidCallback onTap;

  /// Chiziqlar rangi; null — brend ko'ki.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Widget bar(double width) => Container(
      width: width,
      height: 2.6,
      decoration: BoxDecoration(color: color ?? cs.primary, borderRadius: BorderRadius.circular(2)),
    );
    // Matn shu yerda; bosish amali ichidagi InkWell'dan qo'shiladi (ekran o'quvchi bosa oladi).
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).commonMenu,
      child: Material(
        // Fonsiz — faqat chiziqlar (2026-11-24, egasi: "orqasidagi rangni olib tashla, iconi o'zi qolsin").
        type: MaterialType.transparency,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 50,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [bar(20), const SizedBox(height: 4.5), bar(20), const SizedBox(height: 4.5), bar(13)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
