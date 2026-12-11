import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/blocking_item.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Yakunlashdan oldingi pul holati (`amounts`): ilova hech narsani hisoblamaydi.
class CompletionAmounts {
  const CompletionAmounts({
    required this.released,
    required this.onCompletion,
    required this.afterWindow,
    required this.held,
  });

  static const none = CompletionAmounts(released: 0, onCompletion: 0, afterWindow: 0, held: 0);

  /// Allaqachon o'tkazishga yuborilgan (qabul va bajarilgan bosqichlar).
  final num released;

  /// Yakunlanishi bilan o'tkaziladigan.
  final num onCompletion;

  /// 15 daqiqalik tekshiruv muddatidan keyin.
  final num afterWindow;

  /// Shikoyat sababli ushlab turilgan.
  final num held;

  bool get isEmpty => released <= 0 && onCompletion <= 0 && afterWindow <= 0 && held <= 0;

  factory CompletionAmounts.fromJson(Object? v) {
    final d = dict(v);
    return CompletionAmounts(
      released: uzs(d, const ['released', 'released_amount']),
      onCompletion: uzs(d, const ['on_completion', 'on_completion_amount']),
      afterWindow: uzs(d, const ['after_window', 'after_window_amount']),
      held: uzs(d, const ['held', 'held_amount']),
    );
  }
}

/// Xizmatni yakunlashdan oldingi ogohlantirish (2026-12-03 MD §1.3, majburiy):
/// `GET /marketplace/me/orders/{id}/completion-preview`.
///
/// [notice] — backend matni (tasdiq oynasida aynan shu), [blocked] — yakunlashni to'sayotgan nazorat bandlari.
class CompletionPreview {
  const CompletionPreview({
    required this.canComplete,
    required this.blocked,
    required this.notice,
    required this.amounts,
  });

  final bool canComplete;
  final List<BlockingItem> blocked;
  final String notice;
  final CompletionAmounts amounts;

  factory CompletionPreview.fromJson(Object? v) {
    final d = dict(v);
    final blocked = [
      for (final x in listOf(d['blocked_items'] ?? d['blocking_items']))
        if (BlockingItem.fromJson(x) case final b when b.id.isNotEmpty || b.title.isNotEmpty) b,
    ];
    final can = d['can_complete'];
    return CompletionPreview(
      canComplete: can is bool ? can : blocked.isEmpty,
      blocked: blocked,
      notice: trimmed(d['completion_notice'] ?? d['notice']),
      amounts: CompletionAmounts.fromJson(d['amounts']),
    );
  }
}
