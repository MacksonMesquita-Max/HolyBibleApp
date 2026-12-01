import 'hymn_summary.dart';

/// Página paginada de hinos, retornada pela API.
class HymnPage {
  const HymnPage({
    required this.hymns,
    required this.currentPage,
    required this.totalPages,
    required this.totalHymns,
    this.nextPage,
    this.prevPage,
  });

  final List<HymnSummary> hymns;
  final int currentPage;
  final int totalPages;
  final int totalHymns;
  final int? nextPage;
  final int? prevPage;

  bool get hasNextPage => nextPage != null;
  bool get hasPrevPage => prevPage != null;
}
