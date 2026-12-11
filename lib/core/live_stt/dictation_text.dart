import 'package:material_ui/material_ui.dart';

/// Gapirib yozilgan matnni maydonga qo'shish: kursor joyiga (belgilangan bo'lak o'rniga), oldidagi va keyingi matndan
/// bo'shliq bilan ajratib; gap boshida — bosh harf. Bekor qilinsa — maydon aynan [base] ga qaytadi.
class DictationSplice {
  DictationSplice._(this.base, this.prefix, this.gap, this.suffix, this.capitalize);

  factory DictationSplice.of(TextEditingValue base) {
    final text = base.text;
    final sel = base.selection;
    final start = sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final end = sel.isValid ? sel.end.clamp(start, text.length) : text.length;
    final prefix = text.substring(0, start);
    final suffix = text.substring(end);
    final gap = prefix.isEmpty || _joinsEnd.hasMatch(prefix) ? '' : ' ';
    final capitalize = prefix.trim().isEmpty || _sentenceEnd.hasMatch(prefix);
    return DictationSplice._(base, prefix, gap, suffix, capitalize);
  }

  /// Oldingi matn bo'shliq yoki ochiluvchi qavs/qo'shtirnoq bilan tugasa — aytilgani unga yopishadi.
  static final _joinsEnd = RegExp(r'[\s(\[{«„“]$');

  /// Keyingi matn bo'shliq, tinish belgisi yoki yopiluvchi qavs bilan boshlansa — orada bo'shliq qo'yilmaydi.
  static final _joinsStart = RegExp(r'^[\s.,!?;:…)\]}»”]');
  static final _sentenceEnd = RegExp(r'[.!?…]\s*$');

  /// Seans boshlangandagi maydon.
  final TextEditingValue base;
  final String prefix;
  final String gap;
  final String suffix;
  final bool capitalize;

  /// Maydon qiymati (kursor aytilgan matn oxirida) va hali o'zgarishi mumkin bo'lgan (kulrang) bo'lak: [stable] —
  /// o'zgarmaydigan boshi (`stable_text`). Matn bo'sh — [base] ning o'zi.
  (TextEditingValue, TextRange?) apply(String text, {String stable = ''}) {
    final raw = text.trim();
    if (raw.isEmpty) return (base, null);
    final spoken = _shape(raw);
    final head = '$prefix$gap';
    final tail = suffix.isEmpty || _joinsStart.hasMatch(suffix) ? '' : ' ';
    final caret = head.length + spoken.length;
    final fixed = _common(stable.trim(), raw);
    final pending = fixed < spoken.length ? TextRange(start: head.length + fixed, end: caret) : null;
    return (
      TextEditingValue(
        text: '$head$spoken$tail$suffix',
        selection: TextSelection.collapsed(offset: caret),
      ),
      pending,
    );
  }

  /// Gap boshida birinchi harf katta (uzunlik o'zgarmasa — kulrang bo'lak chegarasi siljimaydi).
  String _shape(String s) {
    if (!capitalize) return s;
    final first = s[0];
    final upper = first.toUpperCase();
    return upper.length == 1 && upper != first ? '$upper${s.substring(1)}' : s;
  }

  static int _common(String a, String b) {
    final n = a.length < b.length ? a.length : b.length;
    var i = 0;
    while (i < n && a.codeUnitAt(i) == b.codeUnitAt(i)) {
      i++;
    }
    return i;
  }
}

/// Matn maydoni boshqaruvchisi: gapirib yozilayotgan matnning hali o'zgarishi mumkin bo'lgan bo'lagi ([pending])
/// kulrang chiziladi, o'zgarmaydigan qismi — oddiy rangda.
class DraftTextController extends TextEditingController {
  DraftTextController({super.text});

  TextRange? _pending;

  TextRange? get pending => _pending;

  /// Qiymat va kulrang bo'lak birga (bitta yangilanish).
  void setDraft(TextEditingValue v, TextRange? pending) {
    _pending = pending;
    if (value == v) {
      notifyListeners();
    } else {
      value = v;
    }
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final r = _pending;
    final t = text;
    if (r == null || !r.isValid || r.isCollapsed || r.end > t.length) {
      return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
    }
    final gray = Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.8);
    return TextSpan(
      style: style,
      children: [
        TextSpan(text: r.textBefore(t)),
        TextSpan(
          text: r.textInside(t),
          style: TextStyle(color: gray),
        ),
        TextSpan(text: r.textAfter(t)),
      ],
    );
  }
}
