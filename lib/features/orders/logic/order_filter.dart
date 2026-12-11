import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_status.dart';

/// «Arizalarim» filtri: hammasi / faol (to'lov va ish) / yakunlangan (bekor qilinganlar bilan). Sahifa doim
/// «Hammasi» bilan ochiladi.
enum OrderFilter {
  all,
  active,
  done;

  bool matches(MarketOrder o) {
    final stage = marketStageOf(o);
    return switch (this) {
      OrderFilter.all => true,
      OrderFilter.active => stage == MarketStage.pending || stage == MarketStage.active,
      OrderFilter.done => stage == MarketStage.completed || stage == MarketStage.cancelled,
    };
  }
}

/// Qidiruv (2026-12-02, "Ariza raqami yoki xizmat nomi"): ariza raqami, xizmat nomi yoki mutaxassis ismi bo'yicha —
/// katta-kichik harf, "№"/"#" va bo'sh joylar farqsiz. [display] — ekrandagi nom (katalog matni ilova yozuvida:
/// kirillda kirill); asl nom ham tekshiriladi. Yuklangan ro'yxat ustida (web kabi).
bool orderMatchesQuery(MarketOrder o, String query, {String Function(String)? display}) {
  final q = _norm(query);
  if (q.isEmpty) return true;
  final shown = display?.call(o.title) ?? o.title;
  return [o.workId, o.title, shown, o.lawyerName].any((s) => _norm(s).contains(q));
}

String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s№#]+'), '');
