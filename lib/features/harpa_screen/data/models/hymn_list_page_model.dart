import '../../domain/entities/hymn_page.dart';
import '../../domain/entities/hymn_summary.dart';

class HymnListPageModel {
  const HymnListPageModel({
    required this.hymns,
    required this.currentPage,
    required this.totalPages,
    required this.totalHymns,
    this.nextPage,
    this.prevPage,
  });

  factory HymnListPageModel.fromResponse(Map<String, dynamic> response) {
    final currentPage = response['currentPage'];
    final totalPages = response['totalPages'];
    final totalHymns = response['totalHymns'];

    if (currentPage is! num || totalPages is! num || totalHymns is! num) {
      throw const FormatException(
        'Resposta inválida ao carregar a página de hinos.',
      );
    }

    final rawHymns = response['hymns'];
    final hymns = rawHymns is List
        ? rawHymns
              .whereType<Map<String, dynamic>>()
              .map(HymnSummaryModel.fromJson)
              .toList(growable: false)
        : const <HymnSummaryModel>[];

    return HymnListPageModel(
      hymns: hymns,
      currentPage: currentPage.toInt(),
      totalPages: totalPages.toInt(),
      totalHymns: totalHymns.toInt(),
      nextPage: (response['nextPage'] as num?)?.toInt(),
      prevPage: (response['prevPage'] as num?)?.toInt(),
    );
  }

  final List<HymnSummaryModel> hymns;
  final int currentPage;
  final int totalPages;
  final int totalHymns;
  final int? nextPage;
  final int? prevPage;

  HymnPage toEntity() {
    return HymnPage(
      hymns: hymns.map((hymn) => hymn.toEntity()).toList(growable: false),
      currentPage: currentPage,
      totalPages: totalPages,
      totalHymns: totalHymns,
      nextPage: nextPage,
      prevPage: prevPage,
    );
  }
}

class HymnSummaryModel {
  const HymnSummaryModel({
    required this.number,
    required this.title,
  });

  factory HymnSummaryModel.fromJson(Map<String, dynamic> json) {
    final number = json['number'];
    final title = json['title'];
    if (number is! num || title is! String || title.trim().isEmpty) {
      throw const FormatException('Hino da lista está incompleto.');
    }

    return HymnSummaryModel(
      number: number.toInt(),
      title: title.trim(),
    );
  }

  final int number;
  final String title;

  HymnSummary toEntity() {
    return HymnSummary(number: number, title: title);
  }
}
