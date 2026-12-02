import '../dto/hymn_search_request.dart';
import '../ports/hymn_repository.dart';
import '../../domain/entities/hymn_page.dart';
import '../../domain/entities/hymn_summary.dart';

/// Caso de uso unificado para listagem e busca de hinos.
///
/// Quando a query está vazia, retorna a listagem normal.
/// Quando a query é um número, busca por número (retorna lista).
/// Quando a query é um texto, busca por título E letra em paralelo
/// e combina os resultados, removendo hinos duplicados.
class SearchHymnsUseCase {
  const SearchHymnsUseCase(this._repository);

  final HymnRepository _repository;

  Future<HymnPage> execute(HymnSearchRequest request) async {
    if (request.page < 1) {
      throw ArgumentError.value(
        request.page,
        'page',
        'Deve ser maior que zero.',
      );
    }
    if (request.limit < 1) {
      throw ArgumentError.value(
        request.limit,
        'limit',
        'Deve ser maior que zero.',
      );
    }

    if (!request.isSearching) {
      return _repository.getHymns(page: request.page, limit: request.limit);
    }

    final query = request.trimmedQuery;
    final number = int.tryParse(query);

    if (number != null) {
      return _repository.searchByNumber(
        number: number,
        page: request.page,
        limit: request.limit,
      );
    }

    final titleFuture = _repository.searchByTitle(
      query: query,
      page: request.page,
      limit: request.limit,
    );
    final verseFuture = _repository.searchByVerse(
      query: query,
      page: request.page,
      limit: request.limit,
    );

    final results = await Future.wait([titleFuture, verseFuture]);
    final titlePage = results[0];
    final versePage = results[1];

    return _mergePages(titlePage, versePage);
  }

  HymnPage _mergePages(HymnPage titlePage, HymnPage versePage) {
    final seenNumbers = <int>{};
    final merged = <HymnSummary>[];

    void addHymn(HymnSummary hymn) {
      if (seenNumbers.add(hymn.number)) {
        merged.add(hymn);
      }
    }

    titlePage.hymns.forEach(addHymn);
    versePage.hymns.forEach(addHymn);

    final totalHymns = titlePage.totalHymns + versePage.totalHymns;
    final totalPages = titlePage.totalPages > versePage.totalPages
        ? titlePage.totalPages
        : versePage.totalPages;

    return HymnPage(
      hymns: merged,
      currentPage: titlePage.currentPage,
      totalPages: totalPages,
      totalHymns: totalHymns,
      nextPage: titlePage.nextPage ?? versePage.nextPage,
      prevPage: titlePage.prevPage ?? versePage.prevPage,
    );
  }
}
