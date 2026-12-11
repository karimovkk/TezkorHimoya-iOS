import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/robot/robot_sheet.dart';

/// Tarifsiz kirilganda ogohlantirish oynasi chiqadimi. Widget testlarida
/// o'chiq (belgi cheksiz harakatlanadi — `pumpAndSettle` tugamaydi); o'z
/// testlari uni yoqadi.
final sosPlanSheetEnabledProvider = Provider<bool>((ref) => !Platform.environment.containsKey('FLUTTER_TEST'));

/// SOS sahifasiga "Shaxsiy advokat" tarifisiz kirilganda pastdan chiqadigan
/// oyna (2026-11-19, foydalanuvchi: "pastdan chiqib keladigan ogohlantirish:
/// bu xizmat shu tarifni sotib olganlar uchun ishlaydi, pastda «Tarifni sotib
/// olish» tugmasi; faqat SOS sahifasiga kirganda"; keyin — "robot emas,
/// shunchaki qulf"): bosh sahifa tanishtiruvidagi oyna ([RobotSheet]), robot
/// o'rnida jonli qulf.
class SosPlanSheet extends StatelessWidget {
  const SosPlanSheet({super.key});

  /// true — "Tarifni sotib olish"; false — yopildi; null — javobsiz olib tashlandi.
  static Future<bool?> show(BuildContext context) => showRobotSheet(context, sheet: const SosPlanSheet());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return RobotSheet(
      title: l.sosPlanSheetTitle,
      text: l.sosPlanSheetText,
      action: l.sosPlanBuy,
      icon: AppIcons.duoLock,
    );
  }
}
