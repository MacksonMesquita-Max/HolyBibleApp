import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/cards/page_header_card.dart';
import '../../../../shared/widgets/inputs/search_input.dart';
import '../../../../shared/widgets/reading/reading_verse_highlight.dart';
import '../../../../shared/widgets/reading/verse_selection_hint.dart';
import '../../application/use_cases/get_bible_books_use_case.dart';
import '../../application/use_cases/get_bible_chapters_use_case.dart';
import '../../application/dto/passage_request.dart';
import '../../application/use_cases/get_passage_use_case.dart';
import '../../domain/entities/bible_chapter.dart';
import '../../domain/entities/bible_book.dart';
import '../../domain/entities/bible_passage.dart';
import '../../domain/exceptions/bible_api_exception.dart';
import '../widgets/bible_book_card.dart';
import 'bible_reading_page.dart';

class BiblePage extends StatefulWidget {
  const BiblePage({
    required this.getBibleBooksUseCase,
    required this.getBibleChaptersUseCase,
    required this.getPassageUseCase,
    this.initialReference,
    super.key,
  });

  final GetBibleBooksUseCase getBibleBooksUseCase;
  final GetBibleChaptersUseCase getBibleChaptersUseCase;
  final GetPassageUseCase getPassageUseCase;
  final String? initialReference;

  @override
  State<BiblePage> createState() => _BiblePageState();
}

class _BiblePageState extends State<BiblePage> {
  late final TextEditingController _bookSearchController;
  Future<List<BibleBook>>? _booksFuture;
  String _bookSearchQuery = '';
  BibleBook? _selectedBook;
  Future<List<BibleChapter>>? _chaptersFuture;
  BibleChapter? _selectedChapter;
  Future<BiblePassage>? _initialPassageFuture;
  final Set<int> _selectedInitialPassageVerses = {};

  @override
  void initState() {
    super.initState();
    _bookSearchController = TextEditingController();
    final reference = widget.initialReference;
    if (reference != null) {
      _initialPassageFuture = _loadPassage(reference);
    } else {
      _booksFuture = widget.getBibleBooksUseCase.execute();
    }
  }

  @override
  void dispose() {
    _bookSearchController.dispose();
    super.dispose();
  }

  void _filterBooks(String query) {
    setState(() => _bookSearchQuery = query);
  }

  void _clearBookSearch() {
    _bookSearchController.clear();
    setState(() => _bookSearchQuery = '');
  }

  Future<BiblePassage> _loadPassage(String reference) {
    return widget.getPassageUseCase.execute(
      PassageRequest(reference: reference),
    );
  }

  void _reloadBooks() {
    setState(() {
      _booksFuture = widget.getBibleBooksUseCase.execute();
    });
  }

  void _reloadPassage() {
    final reference = widget.initialReference;
    if (reference == null) return;

    setState(() {
      _initialPassageFuture = _loadPassage(reference);
    });
  }

  void _selectBook(BibleBook book) {
    setState(() {
      _selectedBook = book;
      _selectedChapter = null;
      _chaptersFuture = widget.getBibleChaptersUseCase.execute(bookId: book.id);
    });
  }

  void _showBookCatalog() {
    setState(() {
      _selectedBook = null;
      _chaptersFuture = null;
      _selectedChapter = null;
    });
  }

  void _selectChapter(BibleChapter chapter) {
    setState(() => _selectedChapter = chapter);
  }

  void _returnToChapters() {
    setState(() => _selectedChapter = null);
  }

  void _toggleInitialPassageVerse(int verseIndex) {
    setState(() {
      if (!_selectedInitialPassageVerses.add(verseIndex)) {
        _selectedInitialPassageVerses.remove(verseIndex);
      }
    });
  }

  void _reloadChapters() {
    final book = _selectedBook;
    if (book == null) return;

    setState(() {
      _chaptersFuture = widget.getBibleChaptersUseCase.execute(bookId: book.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isReadingChapter = _selectedBook != null && _selectedChapter != null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isReadingChapter)
              const PageHeaderCard(
                eyebrow: 'Bíblia Sagrada',
                title: 'O que você quer ler hoje?',
                subtitle:
                    'Escolha um livro ou use a pesquisa para encontrar uma passagem.',
              ),
            if (!isReadingChapter &&
                widget.initialReference == null &&
                _selectedBook == null) ...[
              const SizedBox(height: 24),
              SearchInput(
                controller: _bookSearchController,
                hintText: 'Pesquisar livro da Bíblia...',
                onChanged: _filterBooks,
                onClear: _clearBookSearch,
              ),
              const SizedBox(height: 24),
            ] else if (!isReadingChapter)
              const SizedBox(height: 24),
            Expanded(
              child: widget.initialReference != null
                  ? _buildPassage(
                      theme,
                      future: _initialPassageFuture,
                      onRetry: _reloadPassage,
                    )
                  : _selectedChapter != null && _selectedBook != null
                  ? BibleReadingPage(
                      book: _selectedBook!,
                      chapter: _selectedChapter!,
                      getPassageUseCase: widget.getPassageUseCase,
                      onBack: _returnToChapters,
                    )
                  : _selectedBook != null
                  ? _buildChapterPicker(theme)
                  : _buildBookCatalog(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCatalog(ThemeData theme) {
    return FutureBuilder<List<BibleBook>>(
      future: _booksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildErrorState(
            theme,
            _messageForError(snapshot.error),
            onRetry: _reloadBooks,
          );
        }

        final books = snapshot.data ?? const <BibleBook>[];
        if (books.isEmpty) {
          return Center(
            child: Text(
              'Nenhum livro foi encontrado.',
              style: theme.textTheme.bodyLarge,
            ),
          );
        }

        final query = _bookSearchQuery.trim().toLowerCase();
        final oldTestamentBooks = books
            .where((book) => book.testament == BibleTestament.oldTestament)
            .toList(growable: false);
        final newTestamentBooks = books
            .where((book) => book.testament == BibleTestament.newTestament)
            .toList(growable: false);
        final filteredOldTestamentBooks = oldTestamentBooks
            .where((book) => book.name.toLowerCase().contains(query))
            .toList(growable: false);
        final filteredNewTestamentBooks = newTestamentBooks
            .where((book) => book.name.toLowerCase().contains(query))
            .toList(growable: false);

        if (filteredOldTestamentBooks.isEmpty &&
            filteredNewTestamentBooks.isEmpty) {
          return Center(
            child: Text(
              'Nenhum livro encontrado para "$_bookSearchQuery".',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            if (filteredOldTestamentBooks.isNotEmpty)
              _buildTestamentSection(
                theme,
                title: 'Antigo Testamento',
                books: filteredOldTestamentBooks,
                orderedBooks: oldTestamentBooks,
              ),
            if (filteredOldTestamentBooks.isNotEmpty &&
                filteredNewTestamentBooks.isNotEmpty)
              const SizedBox(height: 28),
            if (filteredNewTestamentBooks.isNotEmpty)
              _buildTestamentSection(
                theme,
                title: 'Novo Testamento',
                books: filteredNewTestamentBooks,
                orderedBooks: newTestamentBooks,
              ),
          ],
        );
      },
    );
  }

  Widget _buildTestamentSection(
    ThemeData theme, {
    required String title,
    required List<BibleBook> books,
    required List<BibleBook> orderedBooks,
  }) {
    final appTextStyles = AppTextStyles.fromTheme(theme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${books.length} ${books.length == 1 ? 'LIVRO' : 'LIVROS'}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: appTextStyles
              .readingStyle(theme.textTheme.titleLarge)
              .copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w500,
                height: 1.15,
              ),
        ),
        const SizedBox(height: 20),
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        const SizedBox(height: 16),
        GridView.builder(
          itemCount: books.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 54,
          ),
          itemBuilder: (context, index) {
            return BibleBookCard(
              number: orderedBooks.indexOf(books[index]) + 1,
              bookName: books[index].name,
              onTap: () => _selectBook(books[index]),
            );
          },
        ),
      ],
    );
  }

  Widget _buildChapterPicker(ThemeData theme) {
    final book = _selectedBook;
    if (book == null) return const SizedBox.shrink();
    final appTextStyles = AppTextStyles.fromTheme(theme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _showBookCatalog,
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.zero,
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Livros'),
          ),
        ),
        Text(
          book.name,
          style: appTextStyles
              .readingStyle(theme.textTheme.titleLarge)
              .copyWith(fontSize: 26, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          'Selecione um capítulo',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: FutureBuilder<List<BibleChapter>>(
            future: _chaptersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return _buildErrorState(
                  theme,
                  _messageForError(snapshot.error),
                  onRetry: _reloadChapters,
                );
              }

              final chapters = snapshot.data ?? const <BibleChapter>[];
              if (chapters.isEmpty) {
                return Center(
                  child: Text(
                    'Nenhum capítulo foi encontrado.',
                    style: theme.textTheme.bodyLarge,
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: chapters.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  mainAxisExtent: 48,
                ),
                itemBuilder: (context, index) {
                  final chapter = chapters[index];
                  return Card(
                    margin: EdgeInsets.zero,
                    color: theme.colorScheme.surface,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _selectChapter(chapter),
                      child: Center(
                        child: Text(
                          chapter.number.toString(),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPassage(
    ThemeData theme, {
    required Future<BiblePassage>? future,
    required VoidCallback onRetry,
  }) {
    return FutureBuilder<BiblePassage>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildErrorState(
            theme,
            _messageForError(snapshot.error),
            onRetry: onRetry,
          );
        }

        final passage = snapshot.data;
        if (passage == null) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              passage.reference,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              passage.translationName,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: passage.verses.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final verse = passage.verses[index];
                  return ReadingVerseHighlight(
                    key: ValueKey('bible-reference-verse-$index'),
                    isSelected: _selectedInitialPassageVerses.contains(index),
                    onTap: () => _toggleInitialPassageVerse(index),
                    child: RichText(
                      text: TextSpan(
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: _selectedInitialPassageVerses.contains(index)
                              ? AppColors.verseHighlightForeground
                              : theme.colorScheme.onSurface,
                        ),
                        children: [
                          TextSpan(
                            text: '${verse.verse}  ',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color:
                                  _selectedInitialPassageVerses.contains(index)
                                  ? AppColors.verseHighlightForeground
                                  : theme.colorScheme.primary,
                            ),
                          ),
                          TextSpan(text: verse.text),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 16, bottom: 8),
              child: VerseSelectionHint(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorState(
    ThemeData theme,
    String message, {
    required VoidCallback onRetry,
  }) {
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
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  String _messageForError(Object? error) {
    if (error is BibleApiException) {
      return error.message;
    }

    if (error is ArgumentError) {
      return error.message?.toString() ?? 'Referência inválida.';
    }

    return 'Não foi possível carregar o conteúdo. Verifique sua conexão.';
  }
}
