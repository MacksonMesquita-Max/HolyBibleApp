import 'package:flutter/material.dart';

import '../../../../app/constants/app_responsive.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/application/services/saved_items_service.dart';
import '../../../../core/domain/entities/saved_hymn.dart';
import '../../../../shared/widgets/reading/reading_verse_highlight.dart';
import '../../../../shared/widgets/reading/verse_selection_hint.dart';
import '../../application/use_cases/get_hymn_by_number_use_case.dart';
import '../../domain/entities/hymn.dart';
import '../../domain/exceptions/harpa_api_exception.dart';

class HymnReadingPage extends StatefulWidget {
  const HymnReadingPage({
    required this.hymnNumber,
    required this.getHymnByNumberUseCase,
    required this.onBack,
    this.savedItemsService,
    super.key,
  });

  final int hymnNumber;
  final GetHymnByNumberUseCase getHymnByNumberUseCase;
  final VoidCallback onBack;
  final SavedItemsService? savedItemsService;

  @override
  State<HymnReadingPage> createState() => _HymnReadingPageState();
}

class _HymnReadingPageState extends State<HymnReadingPage> {
  late Future<Hymn> _hymnFuture;
  final Set<int> _selectedVerses = {};

  @override
  void initState() {
    super.initState();
    _loadHymn();
  }

  void _loadHymn() {
    _hymnFuture = widget.getHymnByNumberUseCase.execute(widget.hymnNumber);
  }

  void _retry() {
    setState(_loadHymn);
  }

  @override
  void dispose() {
    widget.savedItemsService?.clearPendingSelection();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final horizontalPadding = context.responsive<double>(
      mobile: 24,
      tablet: 44,
      desktop: 56,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            tooltip: 'Voltar para hinos',
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  20,
                  horizontalPadding,
                  48,
                ),
                child: FutureBuilder<Hymn>(
                  future: _hymnFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return _buildErrorState(theme, snapshot.error);
                    }

                    final hymn = snapshot.data;
                    if (hymn == null || hymn.verses.isEmpty) {
                      return Center(
                        child: Text(
                          'Nenhuma letra foi encontrada.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                      );
                    }

                    return _buildHymnContent(theme, hymn, horizontalPadding);
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHymnContent(
    ThemeData theme,
    Hymn hymn,
    double horizontalPadding,
  ) {
    widget.savedItemsService?.stageHymn(
      SavedHymn(number: hymn.number, title: hymn.title),
    );
    final appTextStyles = AppTextStyles.fromTheme(theme);
    final eyebrowStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.secondary,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
    );
    final titleStyle = appTextStyles
        .readingStyle(theme.textTheme.headlineMedium)
        .copyWith(
          color: theme.colorScheme.onSurface,
          fontSize: 32,
          fontWeight: FontWeight.w500,
          height: 1.2,
        );
    final verseStyle = appTextStyles
        .readingStyle(theme.textTheme.bodyLarge)
        .copyWith(
          color: theme.colorScheme.onSurface,
          fontSize: 20,
          height: 1.75,
        );
    final verseNumberStyle = verseStyle.copyWith(
      color: theme.colorScheme.secondary,
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );
    // Cor diferenciada para destacar o coro em relação às estrofes.
    final chorusStyle = verseStyle.copyWith(color: theme.colorScheme.primary);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          Text(
            'HINO ${hymn.number.toString().padLeft(3, '0')}',
            textAlign: TextAlign.center,
            style: eyebrowStyle,
          ),
          const SizedBox(height: 16),
          Text(hymn.title, textAlign: TextAlign.center, style: titleStyle),
          if (hymn.author.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              hymn.author,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 52, child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.music_note_rounded,
                  size: 17,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 52, child: Divider()),
            ],
          ),
          const SizedBox(height: 30),
          for (var index = 0; index < hymn.verses.length; index++) ...[
            ReadingVerseHighlight(
              key: ValueKey('hymn-verse-$index'),
              isSelected: _selectedVerses.contains(index),
              onTap: () {
                setState(() {
                  if (!_selectedVerses.add(index)) {
                    _selectedVerses.remove(index);
                  }
                });
              },
              child: Text.rich(
                TextSpan(
                  style: verseStyle.copyWith(
                    color: _selectedVerses.contains(index)
                        ? AppColors.verseHighlightForeground
                        : theme.colorScheme.onSurface,
                  ),
                  children: [
                    if (!hymn.verses[index].isChorus)
                      TextSpan(
                        text: '${hymn.verses[index].sequence}  ',
                        style: verseNumberStyle.copyWith(
                          color: _selectedVerses.contains(index)
                              ? AppColors.verseHighlightForeground
                              : theme.colorScheme.secondary,
                        ),
                      ),
                    TextSpan(
                      text: hymn.verses[index].lyrics.trim(),
                      style: hymn.verses[index].isChorus
                          ? chorusStyle.copyWith(
                              color: _selectedVerses.contains(index)
                                  ? AppColors.verseHighlightForeground
                                  : theme.colorScheme.primary,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            if (index < hymn.verses.length - 1) const SizedBox(height: 20),
          ],
          const SizedBox(height: 24),
          const VerseSelectionHint(),
          SizedBox(height: horizontalPadding),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, Object? error) {
    final message = error is HarpaApiException
        ? error.message
        : 'Não foi possível carregar este hino. Verifique sua conexão.';

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _retry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
