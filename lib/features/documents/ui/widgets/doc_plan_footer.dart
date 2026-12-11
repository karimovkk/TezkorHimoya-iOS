import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/documents/logic/doc_request_controller.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_stage.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_labels.dart';

/// Tarif cheklovi — ish kartasining o'zida (2026-11-20, tekshiruv): fondagi
/// tekshiruvda hujjatni yaratish tarif talab qilsa, oyna o'zi ochilmaydi va
/// kartada bir-biriga zid ikki narsa ("tayyorlanmoqda — sahifani yopishingiz
/// mumkin" va alohida tarif kartasi) turmaydi: kartaning holat qatori — qulf
/// ("Hujjatni yaratish uchun tarif kerak", serverning izohi yoki o'z matnimiz)
/// va yagona asosiy amal "Tarifni tanlash" («Shaxsiy advokat» tariflari);
/// qaytilganda so'rov holati qayta tekshiriladi. Kuzatuvda — 2-qadam (navbat
/// mijozda), "Holatni tekshirish" yo'q.
class DocPlanFooter extends ConsumerWidget {
  const DocPlanFooter({super.key, required this.requestId, this.error});

  final String requestId;

  /// Cheklov xatosi (serverning matni uchun).
  final Object? error;

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(docRequestProvider(requestId).notifier);
    await context.push(Routes.plansPersonal);
    try {
      await notifier.refresh();
    } catch (_) {
      // Holat keyingi tekshiruvda yangilanadi.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final e = error;
    final server = e is ApiError ? localizeServerText(e.serverText, lang).trim() : '';
    final line = docStateLine(l, DocCaseKind.planNeeded);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StateBar(icon: line.icon, title: line.title, text: server.isNotEmpty ? server : line.text, tone: line.tone),
        const SizedBox(height: 14),
        WideButton(label: l.documentsRequestPlanAction, icon: AppIcons.premium, onPressed: () => _choose(context, ref)),
      ],
    );
  }
}
