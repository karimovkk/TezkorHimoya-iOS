import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/session/app_user.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/widgets/chats_button.dart';
import 'package:tezkor_himoya_app/core/widgets/notification_bell.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/legacy_services_view.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/managed_services_view.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/services_pending_lock.dart';

/// "Xizmatlarim" — advokat/yurist pastki menyusidagi tab ildizi (2026-11-21,
/// v3): sarlavhada "Xabarlar" va bildirishnomalar (mijozdagidek); ro'yxat
/// pastidan iOS shisha menyusi joyi qoldiriladi.
///
/// - Tasdiqlangan sotuvchi: `/lawyers/me/services/manage` (guruhlar, sabab va
///   tuzatish, qo'shish, narx, izoh, holat, qoidalarni qabul qilish,
///   o'chirish) va katalog. 2026-11-23: ixcham kartalar — bosilgan karta
///   joyida ochiladi (holat, "Tizim narxi" / "Eng past narx (50%)", amallar);
///   tepada butun hisob uchun "Buyurtma qabul qilish" kaliti
///   (`/lawyers/me/accepting-orders`).
/// - Tasdiqlanmagan yurist: eski tanlovchi (`GET/PUT /lawyers/me/services`).
/// - Tasdiqlanmagan advokat: qulf va "Tasdiqdan o'tish" (so'rov yuborilmaydi).
class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final (limited, lawyer) = ref.watch(
      sessionProvider.select((s) => (s.sellerLimited, s.user?.appRole == AppRole.lawyer)),
    );
    final Widget pending = lawyer ? const LegacyServicesView() : const ServicesPendingLock();
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(l.sellerServicesV3Title),
        actions: const [ChatsButton(), NotificationBell(), HelpAction(), SizedBox(width: 4)],
      ),
      body: limited ? pending : ManagedServicesView(lawyer: lawyer, fallback: pending),
    );
  }
}
