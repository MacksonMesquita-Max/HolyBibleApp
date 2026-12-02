import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/application/services/saved_items_service.dart';
import '../../../../core/domain/entities/saved_hymn.dart';
import '../../../../shared/widgets/cards/page_header_card.dart';
import '../../../../shared/widgets/inputs/search_input.dart';
import '../../../../shared/widgets/pagination/pagination_controls.dart';
import '../../application/dto/hymn_search_request.dart';
import '../../application/use_cases/get_hymn_by_number_use_case.dart';
import '../../application/use_cases/search_hymns_use_case.dart';
import '../../domain/entities/hymn_summary.dart';
import '../../domain/entities/hymn_page.dart';
import '../../domain/exceptions/harpa_api_exception.dart';
import '../widgets/hymn_card.dart';
import 'hymn_reading_page.dart';

const int _hymnsPerPage = 8;

class HarpaPage extends StatefulWidget {
  const HarpaPage({
    required this.getHymnByNumberUseCase,
    required this.searchHymnsUseCase,
    this.initialHymnNumber,
    this.savedItemsService,
    super.key,
  });

  final GetHymnByNumberUseCase getHymnByNumberUseCase;
  final SearchHymnsUseCase searchHymnsUseCase;
  final int? initialHymnNumber;
  final SavedItemsService? savedItemsService;

  @override
  State<HarpaPage> createState() => _HarpaPageState();
}

class _HarpaPageState extends State<HarpaPage> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;
  int? _selectedHymnNumber;
  int _currentPage = 1;
  String _searchQuery = '';
  Future<HymnPage>? _hymnPageFuture;
  Set<int> _savedHymnNumbers = {};

  bool get _isSearching => _searchQuery.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    widget.savedItemsService?.clearPendingSelection();
    _searchController = TextEditingController();
    if (widget.savedItemsService case final service?) {
      unawaited(_loadSavedHymnNumbers(service));
    }
    final hymnNumber = widget.initialHymnNumber;

    if (hymnNumber != null) {
      _selectedHymnNumber = hymnNumber;
    } else {
      _loadHymns(const HymnSearchRequest(limit: _hymnsPerPage));
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _loadHymns(HymnSearchRequest request) {
    setState(() {
      _currentPage = request.page;
      _selectedHymnNumber = null;
      _hymnPageFuture = widget.searchHymnsUseCase.execute(request);
    });
  }

  void _openHymn(int number) {
    widget.savedItemsService?.clearPendingSelection();
    setState(() {
      _selectedHymnNumber = number;
    });
  }

  void _returnToList() {
    widget.savedItemsService?.clearPendingSelection();
    setState(() {
      _selectedHymnNumber = null;
    });
  }

  Future<void> _loadSavedHymnNumbers(SavedItemsService service) async {
    final hymns = await service.getSavedHymns();
    if (mounted) {
      setState(() {
        _savedHymnNumbers = hymns.map((hymn) => hymn.number).toSet();
      });
    }
  }

  Future<void> _toggleSavedHymn(HymnSummary hymn) async {
    final service = widget.savedItemsService;
    if (service == null) return;

    try {
      final isSaved = await service.toggleHymn(
        SavedHymn(number: hymn.number, title: hymn.title),
      );
      if (mounted) {
        setState(() {
          if (isSaved) {
            _savedHymnNumbers.add(hymn.number);
          } else {
            _savedHymnNumbers.remove(hymn.number);
          }
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o hino.')),
      );
    }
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
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query);
    });
  }

  void _performSearch(String query) {
    final trimmed = query.trim();
    _searchQuery = trimmed;

    if (trimmed.isEmpty) {
      _loadHymns(const HymnSearchRequest(limit: _hymnsPerPage));
      return;
    }

    _loadHymns(
      HymnSearchRequest(query: trimmed, page: 1, limit: _hymnsPerPage),
    );
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    _performSearch('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isViewingHymn = _selectedHymnNumber != null;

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
              child: isViewingHymn
                  ? HymnReadingPage(
                      hymnNumber: _selectedHymnNumber!,
                      getHymnByNumberUseCase: widget.getHymnByNumberUseCase,
                      savedItemsService: widget.savedItemsService,
                      onBack: _returnToList,
                    )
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
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: theme.colorScheme.outlineVariant),
                itemBuilder: (context, index) {
                  final hymn = hymnPage.hymns[index];
                  return HymnCard(
                    number: hymn.number,
                    title: hymn.title,
                    onTap: () => _openHymn(hymn.number),
                    isSaved: _savedHymnNumbers.contains(hymn.number),
                    onSave: widget.savedItemsService == null
                        ? null
                        : () => _toggleSavedHymn(hymn),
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
}
