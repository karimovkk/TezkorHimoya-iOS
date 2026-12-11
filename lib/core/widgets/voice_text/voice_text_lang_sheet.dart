import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/voice_text/voice_lang.dart';
import 'package:tezkor_himoya_app/core/voice_text/voice_text_engine.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';

/// "Ovozli xabar qaysi tilda?" — pastdan chiqadigan tanlash oynasi (ilova
/// uslubidagi til tanlagichi kabi): O'zbekcha, Ruscha, Inglizcha. Holat
/// telefonning o'z ro'yxatidan ([caps]): bir marta yuklanadigan til — izoh
/// bilan; o'gira olmaydigan til ro'yxatda umuman yo'q (2026-12-03, egasi:
/// "Tez orada", "telefonda yo'q" kabi izohlar qolmasin). [serverLangs] dagi
/// tilni Tezkor Himoya o'giradi — u doim tayyor; o'zbekcha ikki qator: lotin
/// va kirill yozuvida (backend STT 2026-11-23). Tanlangani — och ko'k fon va "✓".
/// Yopilsa — null.
/// Qobig'i — [showActionSheet] (ildiz navigatori, tutqich, xavfsiz hudud).
Future<VoiceLang?> showVoiceTextLangSheet(
  BuildContext context, {
  required VoiceTextCaps caps,
  VoiceLang? selected,
  Set<VoiceLang> serverLangs = const {},
}) => showActionSheet<VoiceLang>(
  context,
  padBottom: false,
  builder: (_) => VoiceTextLangSheet(caps: caps, selected: selected, serverLangs: serverLangs),
);

class VoiceTextLangSheet extends StatelessWidget {
  const VoiceTextLangSheet({super.key, required this.caps, this.selected, this.serverLangs = const {}});

  final VoiceTextCaps caps;
  final VoiceLang? selected;

  /// Tezkor Himoya o'giradigan tillar (doim tayyor).
  final Set<VoiceLang> serverLangs;

  VoiceLangStatus _statusOf(VoiceLang lang) => serverLangs.contains(lang) ? VoiceLangStatus.ready : caps.of(lang);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: SheetTitle(l.voiceTextLangTitle)),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              // 6 + qator ichidagi 14 = 20 pt: til nomi sarlavha bilan bir chiziqda.
              padding: EdgeInsets.fromLTRB(6, 0, 6, 12 + media.padding.bottom),
              children: [
                for (final lang in VoiceLang.values)
                  // Kirill matnni faqat Tezkor Himoya beradi; o'gira olmaydigan til ro'yxatda yo'q
                  // ("Tez orada", "Bu telefonda yo'q" kabi izohlar yo'q — egasi, 2026-12-03).
                  if ((lang != VoiceLang.uzCyrl || serverLangs.contains(lang)) &&
                      _statusOf(lang) != VoiceLangStatus.unsupported)
                    _LangRow(
                      lang: lang,
                      label: lang == VoiceLang.uz && serverLangs.contains(VoiceLang.uzCyrl)
                          ? l.voiceTextLangUzLatin
                          : lang.label(l),
                      status: _statusOf(lang),
                      selected: lang == selected && _statusOf(lang).selectable,
                      onTap: () => Navigator.of(context).pop(lang),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LangRow extends StatelessWidget {
  const _LangRow({
    required this.lang,
    required this.label,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final VoiceLang lang;
  final String label;
  final VoiceLangStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final enabled = status.selectable;
    final subtitle = switch (status) {
      VoiceLangStatus.download => l.voiceTextLangDownload,
      VoiceLangStatus.setup => l.voiceTextLangSetup,
      _ => null,
    };
    final color = !enabled
        ? cs.onSurfaceVariant
        : selected
        ? cs.primary
        : cs.onSurface;
    const radius = BorderRadius.all(Radius.circular(14));
    return Semantics(
      selected: selected,
      button: true,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Material(
          color: selected ? cs.primary.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: color,
                              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                          if (subtitle != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedOpacity(
                      opacity: selected ? 1 : 0,
                      duration: motionDurationOf(context, const Duration(milliseconds: 160)),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: Icon(AppIcons.check, size: 14, color: cs.onPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
