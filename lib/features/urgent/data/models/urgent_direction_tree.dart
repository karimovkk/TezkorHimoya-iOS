import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Tezkor so'rov yo'nalishlari daraxti (`GET /urgent-advokat/directions`, backend `ea4f3b9`, MD 2026-12-06 §17.2).
/// Ochiq (tokensiz), admin o'zgartira oladi — ilova uni har sessiyada o'qiydi (`version`). So'rov `direction_path`
/// — ildizdan BARGgacha kalitlar (`["ytx", "ytx_tovon_puli"]`); "Bilmayman" (`unknown_key`) — ham barg: operator
/// keyin aniqlaydi (`urgent_advokat.direction_classified`).
@immutable
class UrgentDirectionTree {
  const UrgentDirectionTree({
    required this.version,
    required this.nodes,
    this.unknownKey = defaultUnknownKey,
    this.unknownTitle = '',
    this.maxDepth = 5,
    this.required = true,
  });

  static const defaultUnknownKey = 'bilmayman';

  /// YTH bo'limining kaliti (backend YTH turlarida yo'lni shu bilan boshlaydi).
  static const ytxKey = 'ytx';

  final int version;
  final List<UrgentDirectionNode> nodes;
  final String unknownKey;
  final String unknownTitle;
  final int maxDepth;
  final bool required;

  bool get isEmpty => nodes.isEmpty;

  UrgentDirectionNode? node(String key) => UrgentDirectionNode._find(nodes, key);

  /// [path] dagi har tugun ([path] daraxtga mos kelmasa — mos kelgan boshi).
  List<UrgentDirectionNode> nodesOf(List<String> path) {
    final out = <UrgentDirectionNode>[];
    var level = nodes;
    for (final key in path) {
      final n = UrgentDirectionNode._find(level, key);
      if (n == null) break;
      out.add(n);
      level = n.children;
    }
    return out;
  }

  /// [path] ning [depth]-darajasidagi tanlov ro'yxati (0 — ildiz); yo'l u yergacha mos kelmasa — bo'sh.
  List<UrgentDirectionNode> optionsAt(List<String> path, int depth) {
    if (depth == 0) return nodes;
    final found = nodesOf(path.take(depth).toList());
    return found.length == depth ? found.last.children : const [];
  }

  /// Yo'l to'liqmi: hamma kalit daraxtda va oxirgisi barg.
  bool isComplete(List<String> path) {
    if (path.isEmpty) return false;
    final found = nodesOf(path);
    return found.length == path.length && found.last.isLeaf;
  }

  /// [path] ning daraxtga mos keladigan boshi (eski yoki o'zgargan daraxtdan qolgan kalitlar tashlanadi).
  List<String> trim(List<String> path) => [for (final n in nodesOf(path)) n.key];

  factory UrgentDirectionTree.fromJson(Object? body) {
    final j = dict(body);
    final unknown = str(j['unknown_key']).trim();
    return UrgentDirectionTree(
      version: intOf(j['version']),
      nodes: UrgentDirectionNode._list(j['nodes']),
      unknownKey: unknown.isEmpty ? defaultUnknownKey : unknown,
      unknownTitle: str(j['unknown_title']).trim(),
      maxDepth: intOf(j['max_depth'], 5),
      required: boolOf(j['required'], true),
    );
  }
}

@immutable
class UrgentDirectionNode {
  const UrgentDirectionNode({required this.key, required this.title, this.children = const []});

  final String key;

  /// Backend nomi (faqat o'zbekcha; ekranda — `serverText`).
  final String title;
  final List<UrgentDirectionNode> children;

  bool get isLeaf => children.isEmpty;

  static UrgentDirectionNode? _find(List<UrgentDirectionNode> list, String key) {
    for (final n in list) {
      if (n.key == key) return n;
    }
    return null;
  }

  /// Kalitsiz va takror kalitli tugunlar tashlanadi (bir darajada).
  static List<UrgentDirectionNode> _list(Object? raw) {
    final seen = <String>{};
    return [
      for (final item in listOf(raw))
        if (item is Map)
          if (UrgentDirectionNode._of(dict(item)) case final n when n.key.isNotEmpty && seen.add(n.key)) n,
    ];
  }

  static UrgentDirectionNode _of(Map<String, dynamic> j) {
    final key = str(j['key']).trim();
    final title = str(j['title']).trim();
    return UrgentDirectionNode(key: key, title: title.isEmpty ? key : title, children: _list(j['children']));
  }
}

/// So'rov yozuvidagi yo'l bo'lagi (`direction_path: [{key, title}]`).
@immutable
class UrgentDirectionStep {
  const UrgentDirectionStep({required this.key, required this.title});

  final String key;
  final String title;

  /// `[{key, title}]`, kalitlar ro'yxati yoki vergulli matn.
  static List<UrgentDirectionStep> listOfJson(Object? raw) {
    final items = raw is String ? raw.split(',') : listOf(raw);
    final out = <UrgentDirectionStep>[];
    for (final item in items) {
      final key = (item is Map ? str(item['key']) : str(item)).trim();
      final title = item is Map ? str(item['title']).trim() : '';
      if (key.isNotEmpty || title.isNotEmpty) out.add(UrgentDirectionStep(key: key, title: title));
    }
    return out;
  }

  @override
  bool operator ==(Object other) => other is UrgentDirectionStep && other.key == key && other.title == title;

  @override
  int get hashCode => Object.hash(key, title);
}
