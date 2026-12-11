import 'dart:convert';

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// `data` / `meta` obyekt yoki JSON matn ko'rinishida kelishi mumkin.
Map<String, dynamic> parseJsonDict(Object? v) {
  if (v is! String) return dict(v);
  try {
    return dict(jsonDecode(v));
  } catch (_) {
    return {};
  }
}

/// Birinchi bo'sh bo'lmagan MATN (obyekt, son, bayroqlar o'tkazib yuboriladi), trim qilingan.
String firstText(List<Object?> values) {
  for (final v in values) {
    if (v is String && v.trim().isNotEmpty) return v.trim();
  }
  return '';
}
