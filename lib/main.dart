import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/layout/design_scale.dart';
import 'core/perf/frame_log.dart';
import 'core/providers.dart';
import 'core/storage/prefs.dart';
import 'core/storage/secure_storage.dart';

Future<void> main() async {
  // Har telefonda bir xil ko'rinish: ilova 393 pt enda chiziladi va telefonga mutanosib (core/layout/design_scale.dart).
  DesignScaleBinding.ensureInitialized();
  FrameLog.start();
  // Shriftlar (OFL) va ikonkalar (MIT) litsenziyalari ro'yxatga qo'shiladi.
  LicenseRegistry.addLicense(() async* {
    for (final font in const ['Onest', 'Inter']) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/OFL-$font.txt'));
    }
    // Hujjat ko'ruvchisining shrifti (ParaType Free Font License).
    yield LicenseEntryWithLineBreaks(['PT Serif'], await rootBundle.loadString('assets/fonts/PT-Serif-License.txt'));
    yield LicenseEntryWithLineBreaks(['Phosphor Icons'], await rootBundle.loadString('assets/fonts/MIT-Phosphor.txt'));
  });
  await initializeDateFormatting();
  final prefs = await Prefs.load();
  await guardReinstall(prefs, SecureStore());
  runApp(
    ProviderScope(
      // Riverpod 3 xato bergan providerlarni avtomatik qayta urinadi. Biz
      // buni o'chiramiz: qayta urinish faqat foydalanuvchi "Qayta urinish"ni
      // bosganda (403/422 kabi xatolar takrorlanmasin).
      retry: (retryCount, error) => null,
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const TezkorHimoyaApp(),
    ),
  );
}
