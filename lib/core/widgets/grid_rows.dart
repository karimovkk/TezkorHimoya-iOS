/// To'r qatorlaridagi kartalar soni (2026-12-02, egasi: "umuman yetim element bo'lib qolib ketishi kerak emas").
///
/// Hamma qator [columns] tadan to'la; oxirgi qatorda bitta karta qolsa (3+1, 4+1) — oxirgi ikki qator teng
/// bo'linadi (2+2, 3+2), yolg'iz karta qolmaydi. 2 ustunda toq son — oxirgi qatorda bitta karta qoladi: chaqiruvchi
/// uni butun qator qilib chizadi (qator to'la, "yetim" emas). To'lmagan qatordagi kartalar qatorni teng bo'lib oladi
/// (bo'sh katak qolmaydi).
///
/// Misollar: (7, 3) → [3, 2, 2]; (5, 3) → [3, 2]; (4, 3) → [2, 2]; (10, 3) → [3, 3, 2, 2]; (9, 2) → [2, 2, 2, 2, 1];
/// (5, 4) → [3, 2]; (6, 4) → [4, 2].
List<int> gridRows(int count, int columns) {
  if (count <= 0) return const [];
  if (columns <= 1) return List.filled(count, 1);
  final rows = <int>[for (var i = 0; i < count ~/ columns; i++) columns];
  final rest = count % columns;
  if (rest == 0) return rows;
  if (rest == 1 && rows.isNotEmpty && columns >= 3) {
    final total = rows.removeLast() + 1;
    rows
      ..add((total + 1) ~/ 2)
      ..add(total ~/ 2);
    return rows;
  }
  return rows..add(rest);
}

/// [gridRows] bo'yicha har qator boshlanadigan indeks va undagi kartalar soni.
Iterable<({int start, int count})> gridRowSpans(int count, int columns) sync* {
  var start = 0;
  for (final n in gridRows(count, columns)) {
    yield (start: start, count: n);
    start += n;
  }
}
