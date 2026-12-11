import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_question.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_answers.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_accent.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_field_input.dart';

/// Anketa maydonlari: har bo'lim alohida kartada (bo'limlar bittadan ko'p
/// bo'lsa — raqamli sarlavha bilan). Kiritish boshqaruvchilari shu yerda
/// saqlanadi; har o'zgarish [onChanged] orqali controllerga beriladi.
class DocAnswersForm extends StatefulWidget {
  const DocAnswersForm({
    super.key,
    required this.fields,
    required this.initial,
    required this.onChanged,
    required this.showMissing,
    this.serverErrors = const {},
    this.enabled = true,
  });

  final List<DocQuestion> fields;
  final Map<String, String> initial;
  final void Function(String name, String value) onChanged;

  /// "Hujjatni yaratish" bosilgan: bo'sh majburiy maydonlar belgilanadi.
  final bool showMissing;

  /// 422 maydon xatolari (maydon nomi → matn).
  final Map<String, String> serverErrors;
  final bool enabled;

  @override
  State<DocAnswersForm> createState() => _DocAnswersFormState();
}

class _DocAnswersFormState extends State<DocAnswersForm> {
  final _controllers = <String, TextEditingController>{};

  TextEditingController _controller(String name) =>
      _controllers.putIfAbsent(name, () => TextEditingController(text: widget.initial[name] ?? ''));

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final groups = fieldGroups(widget.fields);
    final titled = groups.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var g = 0; g < groups.length; g++) ...[
          if (g > 0) const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (titled) ...[
                  Text(
                    l.documentsSectionN(g + 1),
                    style: theme.textTheme.labelLarge?.copyWith(color: docAccent(context)),
                  ),
                  const SizedBox(height: 12),
                ],
                for (final f in groups[g]) _field(l, f),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _field(AppLocalizations l, DocQuestion f) {
    final c = _controller(f.name);
    final missing = widget.showMissing && f.required && !isFilled(fieldKind(f), c.text);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DocFieldInput(
        field: f,
        controller: c,
        enabled: widget.enabled,
        errorText: missing ? l.documentsRequiredField : widget.serverErrors[f.name],
        onChanged: (v) {
          widget.onChanged(f.name, v);
          if (widget.showMissing) setState(() {});
        },
      ),
    );
  }
}
