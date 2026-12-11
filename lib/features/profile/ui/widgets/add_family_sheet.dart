import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/phone_field.dart';

import 'package:tezkor_himoya_app/features/profile/logic/family_controller.dart';
import 'package:tezkor_himoya_app/features/profile/logic/profile_validators.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/action_error.dart';

/// Oila a'zosini qo'shish sahifasini ochadi (2026-12-02 dan pastki oyna emas — to'liq sahifa, [openFormPage]).
/// Natija: true — qo'shildi.
Future<bool?> showAddFamilyPage(BuildContext context) =>
    openFormPage<bool>(context, builder: (_) => const AddFamilySheet());

/// Oila a'zosini qo'shish: tepada belgi, sarlavha va izoh kartasi, ism, telefon va aloqadorlik.
/// Natija: true — qo'shildi.
class AddFamilySheet extends ConsumerStatefulWidget {
  const AddFamilySheet({super.key});

  @override
  ConsumerState<AddFamilySheet> createState() => _AddFamilySheetState();
}

class _AddFamilySheetState extends ConsumerState<AddFamilySheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _relation = TextEditingController();
  bool _busy = false;
  bool _done = false;
  String? _nameError;
  Map<String, String> _serverErrors = const {};

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _relation.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _serverErrors = const {};
      _nameError = switch (nameProblem(_name.text)) {
        NameProblem.required => l.commonRequired,
        NameProblem.tooShort => l.profileNameShort,
        null => null,
      };
    });
    final phoneOk = _form.currentState?.validate() ?? false;
    if (_nameError != null || !phoneOk) return;
    final phone = familyPhone(_phone.text);
    if (phone == null) return;
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    try {
      await ref
          .read(familyProvider.notifier)
          .add(name: _name.text.trim(), phone: phone, relation: _relation.text.trim());
      if (mounted) setState(() => _done = true);
    } on ApiError catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, lang);
      setState(() => _serverErrors = fields);
      if (fields.isEmpty) showActionError(context, l.profileSaveFailed, e);
    } catch (e) {
      if (mounted) showActionError(context, l.profileSaveFailed, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locked = _busy || _done;
    // Telefon maydoni o'z tekshiruvi bilan (`Form`); qolganlari — saqlashda.
    return Form(
      key: _form,
      child: FormPage(
        title: l.profileFamilyAdd,
        icon: AppIcons.duoFamily,
        lead: l.profileFamilyEmptyText,
        busy: _busy,
        done: _done,
        onDone: () => Navigator.of(context).pop(true),
        dirty: _name.text.trim().isNotEmpty || _phone.text.trim().isNotEmpty || _relation.text.trim().isNotEmpty,
        confirmLabel: l.commonSave,
        onConfirm: _save,
        children: [
          FormInput(
            controller: _name,
            label: l.profileFamilyMemberName,
            required: true,
            hint: l.profileNamePh,
            enabled: !locked,
            error: _nameError ?? _serverErrors['name'],
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            prefix: const Icon(AppIcons.person, size: 20),
            inputFormatters: [LengthLimitingTextInputFormatter(nameMaxLength)],
            onChanged: (_) => setState(() => _nameError = null),
          ),
          FormLabeled(
            label: l.profileFamilyMemberPhone,
            required: true,
            child: PhoneField(
              controller: _phone,
              label: l.profileFamilyMemberPhone,
              bare: true,
              enabled: !locked,
              errorText: _serverErrors['phone'],
              textInputAction: TextInputAction.next,
              // Oila a'zosining raqami — o'z SIM raqamini taklif qilmaymiz.
              simHint: false,
            ),
          ),
          FormInput(
            controller: _relation,
            label: l.profileFamilyRelation,
            hint: l.profileFamilyRelationPh,
            enabled: !locked,
            error: _serverErrors['relation'],
            textInputAction: TextInputAction.done,
            prefix: const Icon(AppIcons.heart, size: 20),
            inputFormatters: [LengthLimitingTextInputFormatter(relationMaxLength)],
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
    );
  }
}
