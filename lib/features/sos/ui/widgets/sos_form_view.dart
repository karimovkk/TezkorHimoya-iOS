import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/app_text_field.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/section_header.dart';
import 'package:tezkor_himoya_app/features/sos/logic/sos_controller.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_category_grid.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_connect_button.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_hotline_card.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_lead.dart';

/// Forma ("Shaxsiy advokat" tarifi bor; 2026-11-19 soddalashtirilgan —
/// foydalanuvchi: "keraksiz narsalarni olib tashla, muhim narsalar qolsin"):
/// qisqa va'da, ishonch telefoni, vaziyat turi (ixtiyoriy), qisqa izoh
/// (ixtiyoriy) va pastga mahkamlangan asosiy tugma. Tarif eslatmasi, ishonch
/// belgilari va "Qanday ishlaydi" olib tashlangan. Shoshilinch holatda hech
/// narsa majburiy emas — tugma doim faol.
class SosFormView extends ConsumerWidget {
  const SosFormView({super.key, required this.description, required this.onSubmit, this.keyboardOpen = false});

  /// Izoh matni (ekranda saqlanadi — xatodan qaytilganda yo'qolmaydi).
  final TextEditingController description;
  final VoidCallback onSubmit;

  /// Klaviatura ochiq: tugma ostidagi izoh ko'rsatilmaydi — yozilayotgan
  /// maydonga joy qolsin. Ekran (Scaffold'dan yuqorida) aniqlaydi: bu yerda
  /// pastki viewInsets doim 0.
  final bool keyboardOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final st = ref.watch(sosProvider);
    final ctrl = ref.read(sosProvider.notifier);
    Widget item(int i, Widget child) => FadeSlideIn(
      delay: Duration(milliseconds: 40 * i),
      child: child,
    );

    return Column(
      children: [
        Expanded(
          // Bo'sh joy bosilsa klaviatura yopiladi.
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                item(0, const SosLead()),
                const SizedBox(height: 16),
                item(1, const SosHotlineCard()),
                const SizedBox(height: 24),
                item(
                  2,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(title: l.sosCatLabel),
                      SosCategoryGrid(selected: st.category, onPick: st.sending ? null : ctrl.pick),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                item(
                  3,
                  AppTextField(
                    controller: description,
                    label: l.sosDescLabel,
                    hint: l.sosDescHint,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: sosDescriptionMax,
                    enabled: !st.sending,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
              ],
            ),
          ),
        ),
        SosBottomBar(
          hint: keyboardOpen ? null : l.sosConnectHint,
          child: SosConnectButton(label: l.sosConnect, onPressed: st.sending ? null : onSubmit),
        ),
      ],
    );
  }
}
