/// Sahifalangan ro'yxat holati (katalog va "Yuridik hujjatlarim").
class DocPagedState<T> {
  const DocPagedState({
    required this.items,
    required this.total,
    required this.hasMore,
    this.loadingMore = false,
    this.moreError,
  });

  final List<T> items;

  /// Server bergan umumiy son (ko'rsatish uchun).
  final int total;
  final bool hasMore;
  final bool loadingMore;

  /// Keyingi sahifani yuklashdagi xato (ro'yxat ko'rinib turadi).
  final Object? moreError;

  DocPagedState<T> copyWith({
    List<T>? items,
    int? total,
    bool? hasMore,
    bool? loadingMore,
    Object? moreError,
    bool clearMoreError = false,
  }) =>
      DocPagedState(
        items: items ?? this.items,
        total: total ?? this.total,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
        moreError: clearMoreError ? null : (moreError ?? this.moreError),
      );
}
