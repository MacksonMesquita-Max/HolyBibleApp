import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/cards/page_header_card.dart';
import '../../../../shared/widgets/inputs/search_input.dart';
import '../../../../shared/widgets/pagination/pagination_controls.dart';
import '../../application/dto/hymn_search_request.dart';
import '../../application/use_cases/get_hymn_by_number_use_case.dart';
import '../../application/use_cases/search_hymns_use_case.dart';
import '../../domain/entities/hymn.dart';
import '../../domain/entities/hymn_page.dart';
import '../../domain/exceptions/harpa_api_exception.dart';
import '../widgets/hymn_card.dart';

const int _hymnsPerPage = 7;

class HarpaPage extends StatefulWidget {
  const HarpaPage({
    required this.getHymnByNumberUseCase,
    required this.searchHymnsUseCase,
    this.initialHymnNumber,
    super.key,
  });

  final GetHymnByNumberUseCase getHymnByNumberUseCase;
  final SearchHymnsUseCase searchHymnsUseCase;
  final int? initialHymnNumber;

  @override
  State<HarpaPage> createState() => _HarpaPageState();
}

class _HarpaPageState extends State<HarpaPage> {
  late final TextEditingController _searchController;

  // Estado do hino selecionado (por initialHymnNumber ou por busca numérica)
  Future<Hymn>? _selectedHymnFuture;

  // Estado da lista (paginação normal ou resultados de busca)
  int _currentPage = 1;
  String _searchQuery = '';
  Future<HymnPage>? _hymnPageFuture;

  bool get _isSearching => _searchQuery.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    final hymnNumber = widget.initialHymnNumber;

    if (hymnNumber != null) {
      _selectedHymnFuture = widget.getHymnByNumberUseCase.execute(hymnNumber);
    } else {
      _loadHymns(const HymnSearchRequest());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadHymns(HymnSearchRequest request) {
    setState(() {
      _currentPage = request.page;
      _selectedHymnFuture = null;
      _hymnPageFuture = widget.searchHymnsUseCase.execute(request);
    });
  }

  void _loadHymnByNumber(int number) {
    setState(() {
      _hymnPageFuture = null;
      _selectedHymnFuture = widget.getHymnByNumberUseCase.execute(number);
    });
  }

  void _goToPreviousPage() {
    if (_currentPage <= 1) return;
    _loadHymns(_currentRequest(page: _currentPage - 1));
  }

  void _goToNextPage() {
    _loadHymns(_currentRequest(page: _currentPage + 1));
  }

  HymnSearchRequest _currentRequest({int? page}) {
    return HymnSearchRequest(
      query: _searchQuery,
      page: page ?? _currentPage,
      limit: _hymnsPerPage,
    );
  }

  void _onSearchChanged(String query) {
    final trimmed = query.trim();
    _searchQuery = trimmed;

    if (trimmed.isEmpty) {
      _loadHymns(const HymnSearchRequest());
      return;
    }

    final number = int.tryParse(trimmed);
    if (number != null) {
      _loadHymnByNumber(number);
      return;
    }

    _loadHymns(HymnSearchRequest(query: trimmed, page: 1, limit: _hymnsPerPage));
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isViewingHymn = _selectedHymnFuture != null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isViewingHymn) ...[
              const PageHeaderCard(
                eyebrow: 'Harpa Cristã',
                title: 'Hinos que atravessam gerações.',
                subtitle: 'Encontre seu hino pelo número ou pelo título.',
              ),
              const SizedBox(height: 24),
              SearchInput(
                controller: _searchController,
                hintText: 'Buscar número ou nome do hino...',
                onChanged: _onSearchChanged,
                onClear: _clearSearch,
              ),
              const SizedBox(height: 24),
            ],
            Expanded(
              child: _selectedHymnFuture != null
                  ? _buildHymnFuture(theme, _selectedHymnFuture!)
                  : _buildHymnList(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHymnList(ThemeData theme) {
    return FutureBuilder<HymnPage>(
      future: _hymnPageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is HarpaApiException
              ? error.message
              : 'Não foi possível carregar os hinos.';
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          );
        }

        final hymnPage = snapshot.data;
        if (hymnPage == null || hymnPage.hymns.isEmpty) {
          return _buildEmptyState(theme);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: hymnPage.hymns.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant,
                ),
                itemBuilder: (context, index) {
                  final hymn = hymnPage.hymns[index];
                  return HymnCard(
                    number: hymn.number,
                    title: hymn.title,
                    onTap: () => _loadHymnByNumber(hymn.number),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            PaginationControls(
              currentPage: hymnPage.currentPage,
              totalPages: hymnPage.totalPages,
              onPrevious: _goToPreviousPage,
              onNext: _goToNextPage,
            ),
          ],
        );
      },
    );
  }

  Widget _buildHymnFuture(ThemeData theme, Future<Hymn> future) {
    return FutureBuilder<Hymn>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is HarpaApiException
              ? error.message
              : 'Não foi possível carregar este hino.';
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          );
        }

        final hymn = snapshot.data;
        if (hymn == null) {
          return _buildEmptyState(theme);
        }

        return _buildHymn(theme, hymn);
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final message = _isSearching
        ? 'Nenhum hino encontrado para "$_searchQuery".'
        : 'Nenhum hino encontrado.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.library_music_outlined,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Harpa Cristã',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHymn(ThemeData theme, Hymn hymn) {
    final appTextStyles = AppTextStyles.fromTheme(theme);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'HINO ${hymn.number}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hymn.title,
            style: appTextStyles
                .readingStyle(theme.textTheme.headlineSmall)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          if (hymn.author.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              hymn.author,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 24),
          for (final verse in hymn.verses) ...[
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (verse.isChorus)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'CORO',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    Text(
                      verse.lyrics,
                      style: appTextStyles
                          .readingStyle(theme.textTheme.bodyLarge)
                          .copyWith(height: 1.6),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
