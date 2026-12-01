class HymnSearchRequest {
  const HymnSearchRequest({
    this.query,
    this.page = 1,
    this.limit = 7,
    this.sortOrder = 'asc',
  });

  final String? query;

  final int page;
  final int limit;

  final String sortOrder;

  bool get isSearching => query != null && query!.trim().isNotEmpty;

  String get trimmedQuery => query?.trim() ?? '';

  HymnSearchRequest copyWith({
    String? query,
    int? page,
    int? limit,
    String? sortOrder,
  }) {
    return HymnSearchRequest(
      query: query ?? this.query,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
