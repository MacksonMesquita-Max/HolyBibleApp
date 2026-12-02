import 'package:flutter/material.dart';

import '../../../../app/constants/app_responsive.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/application/services/saved_items_service.dart';
import '../../../../core/constants/bible_constants.dart';
import '../../../../core/domain/entities/saved_bible_verse.dart';
import '../../../../shared/widgets/reading/reading_verse_highlight.dart';
import '../../../../shared/widgets/reading/verse_selection_hint.dart';
import '../../application/dto/passage_request.dart';
import '../../application/use_cases/get_passage_use_case.dart';
import '../../domain/entities/bible_book.dart';
import '../../domain/entities/bible_chapter.dart';
import '../../domain/entities/bible_passage.dart';
import '../../domain/exceptions/bible_api_exception.dart';

class BibleReadingPage extends StatefulWidget {
  const BibleReadingPage({
    required this.book,
    required this.chapter,
    required this.getPassageUseCase,
    required this.onBack,
    this.savedItemsService,
    super.key,
  });

  final BibleBook book;
  final BibleChapter chapter;
  final GetPassageUseCase getPassageUseCase;
  final VoidCallback onBack;
  final SavedItemsService? savedItemsService;

  @override
  State<BibleReadingPage> createState() => _BibleReadingPageState();
}

class _BibleReadingPageState extends State<BibleReadingPage> {
  late Future<BiblePassage> _passageFuture;
  final Set<int> _selectedVerses = {};

  @override
  void initState() {
    super.initState();
    _loadPassage();
  }

  void _loadPassage() {
    _passageFuture = widget.getPassageUseCase.execute(
      PassageRequest(reference: '${widget.book.name} ${widget.chapter.number}'),
    );
  }

  void _retry() {
    setState(_loadPassage);
  }

  void _toggleVerseSelection(BiblePassage passage, int verseNumber) {
    setState(() {
      if (!_selectedVerses.add(verseNumber)) {
        _selectedVerses.remove(verseNumber);
      }
    });

    widget.savedItemsService?.stageVerses(
      passage.verses
          .where((verse) => _selectedVerses.contains(verse.verse))
          .map(
            (verse) => SavedBibleVerse(
              bookId: verse.bookId,
              bookName: verse.bookName,
              chapter: verse.chapter,
              verse: verse.verse,
              translationId: BibleConstants.defaultTranslation,
            ),
          ),
    );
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
            tooltip: 'Voltar para capítulos',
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
                child: FutureBuilder<BiblePassage>(
                  future: _passageFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return _buildErrorState(theme, snapshot.error);
                    }

                    final passage = snapshot.data;
                    if (passage == null || passage.verses.isEmpty) {
                      return Center(
                        child: Text(
                          'Nenhum versículo foi encontrado.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                      );
                    }

                    return _buildReadingContent(
                      theme,
                      passage,
                      horizontalPadding,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadingContent(
    ThemeData theme,
    BiblePassage passage,
    double horizontalPadding,
  ) {
    final appTextStyles = AppTextStyles.fromTheme(theme);
    final bookNameStyle = theme.textTheme.labelSmall?.copyWith(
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

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          Text(
            widget.book.name.toUpperCase(),
            textAlign: TextAlign.center,
            style: bookNameStyle,
          ),
          const SizedBox(height: 16),
          Text(
            '${widget.book.name}, capítulo ${widget.chapter.number}',
            textAlign: TextAlign.center,
            style: titleStyle,
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 52, child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 17,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 52, child: Divider()),
            ],
          ),
          const SizedBox(height: 30),
          for (var index = 0; index < passage.verses.length; index++) ...[
            ReadingVerseHighlight(
              key: ValueKey('bible-verse-${passage.verses[index].verse}'),
              isSelected: _selectedVerses.contains(passage.verses[index].verse),
              onTap: () =>
                  _toggleVerseSelection(passage, passage.verses[index].verse),
              child: Text.rich(
                TextSpan(
                  style: verseStyle.copyWith(
                    color: _selectedVerses.contains(passage.verses[index].verse)
                        ? AppColors.verseHighlightForeground
                        : theme.colorScheme.onSurface,
                  ),
                  children: [
                    TextSpan(
                      text: '${passage.verses[index].verse}  ',
                      style: verseStyle.copyWith(
                        color:
                            _selectedVerses.contains(
                              passage.verses[index].verse,
                            )
                            ? AppColors.verseHighlightForeground
                            : theme.colorScheme.secondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextSpan(text: passage.verses[index].text.trim()),
                  ],
                ),
              ),
            ),
            if (index < passage.verses.length - 1) const SizedBox(height: 12),
          ],
          const SizedBox(height: 24),
          const VerseSelectionHint(),
          SizedBox(height: horizontalPadding),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, Object? error) {
    final message = error is BibleApiException
        ? error.message
        : 'Não foi possível carregar este capítulo. Verifique sua conexão.';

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
