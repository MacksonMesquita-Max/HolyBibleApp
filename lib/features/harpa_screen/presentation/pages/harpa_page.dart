import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/cards/page_header_card.dart';
import '../../../../shared/widgets/inputs/search_input.dart';
import '../../application/use_cases/get_hymn_by_number_use_case.dart';
import '../../domain/entities/hymn.dart';
import '../../domain/exceptions/harpa_api_exception.dart';

class HarpaPage extends StatefulWidget {
  const HarpaPage({
    required this.getHymnByNumberUseCase,
    this.initialHymnNumber,
    super.key,
  });

  final GetHymnByNumberUseCase getHymnByNumberUseCase;
  final int? initialHymnNumber;

  @override
  State<HarpaPage> createState() => _HarpaPageState();
}

class _HarpaPageState extends State<HarpaPage> {
  late final TextEditingController _searchController;
  late final Future<Hymn>? _hymnFuture;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    final hymnNumber = widget.initialHymnNumber;
    _hymnFuture = hymnNumber == null
        ? null
        : widget.getHymnByNumberUseCase.execute(hymnNumber);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    setState(() {});
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hymnFuture = _hymnFuture;
    final isViewingHymn = hymnFuture != null;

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
              child: hymnFuture == null
                  ? _buildEmptyState(theme)
                  : _buildHymnFuture(theme, hymnFuture),
            ),
          ],
        ),
      ),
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
              'Pesquise um hino para abrir sua letra aqui.',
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
