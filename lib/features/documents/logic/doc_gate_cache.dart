import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_payment_gate.dart';

/// Advokatga yuborish javobidagi to'lov darvozasi (`payment_gate`). So'rov
/// ekrani ochilganda shu yerdan olinadi: `GET /document-requests/{id}` uni
/// har doim qaytarmaydi. Kalit — hujjat so'rovi id'si.
final docGateCacheProvider = NotifierProvider<DocGateCache, Map<String, DocPaymentGate>>(DocGateCache.new);

class DocGateCache extends Notifier<Map<String, DocPaymentGate>> {
  @override
  Map<String, DocPaymentGate> build() => const {};

  void put(String requestId, DocPaymentGate? gate) {
    if (requestId.isEmpty) return;
    final next = {...state};
    if (gate == null) {
      next.remove(requestId);
    } else {
      next[requestId] = gate;
    }
    state = next;
  }
}
