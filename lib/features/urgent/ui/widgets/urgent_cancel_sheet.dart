import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

/// So'rovni bekor qilish — forma sahifasi (2026-12-02 dan pastki oyna emas — to'liq sahifa, [openFormPage]):
/// qizil ogohlantirish kartasi, ixtiyoriy sabab, pastda qizil "Ha, bekor qilinsin". So'rov ketayotganda orqaga
/// qaytilmaydi, xato — sahifada.
///
/// [submit] — sabab (trim qilingan; bo'sh bo'lsa sahifa standart sababni
/// yuboradi); `true` — bekor qilindi (sahifa `true` bilan yopiladi), `false` —
/// amal bajarilmadi (sahifa ochiq qoladi). Orqaga — null.
Future<bool?> showUrgentCancelSheet(BuildContext context, {required Future<bool> Function(String reason) submit}) =>
    openFormPage<bool>(context, builder: (_) => UrgentCancelSheet(submit: submit));

class UrgentCancelSheet extends StatefulWidget {
  const UrgentCancelSheet({super.key, required this.submit});

  final Future<bool> Function(String reason) submit;

  static const maxReason = 500;

  @override
  State<UrgentCancelSheet> createState() => _UrgentCancelSheetState();
}

class _UrgentCancelSheetState extends State<UrgentCancelSheet> {
  final _reason = TextEditingController();
  bool _busy = false;
  bool _done = false;
  bool _typed = false;
  String _error = '';
  String _fieldError = '';

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy || _done) return;
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _error = '';
      _fieldError = '';
    });
    try {
      final done = await widget.submit(_reason.text.trim());
      if (!mounted) return;
      setState(() {
        _busy = false;
        _done = done;
      });
    } catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, lang);
      setState(() {
        _busy = false;
        _fieldError = fields['reason'] ?? '';
        _error = e is ApiError && e.isAborted
            ? ''
            : errorText(
                context,
                e,
                codes: {'urgent_request_not_cancellable': AppLocalizations.of(context).urgentCancelNotAllowed},
              );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FormPage(
      icon: AppIcons.duoWarning,
      danger: true,
      title: l.urgentCancelTitle,
      lead: l.urgentCancelLead,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      dirty: _typed,
      error: _error,
      confirmLabel: l.urgentCancelConfirm,
      onConfirm: _go,
      children: [
        FormInput(
          controller: _reason,
          enabled: !_busy && !_done,
          label: l.urgentCancelReason,
          hint: l.urgentCancelDefaultReason,
          helper: l.ordersOptional,
          minLines: 4,
          maxLines: 8,
          maxLength: UrgentCancelSheet.maxReason,
          textCapitalization: TextCapitalization.sentences,
          error: _fieldError,
          onChanged: (v) {
            final typed = v.trim().isNotEmpty;
            if (_fieldError.isNotEmpty || typed != _typed) {
              setState(() {
                _fieldError = '';
                _typed = typed;
              });
            }
          },
        ),
      ],
    );
  }
}
