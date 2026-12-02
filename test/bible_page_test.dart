import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/core/application/services/saved_items_service.dart';
import 'package:verbum/core/constants/bible_constants.dart';
import 'package:verbum/core/domain/entities/saved_bible_verse.dart';
import 'package:verbum/core/domain/entities/saved_hymn.dart';
import 'package:verbum/core/domain/repositories/saved_items_repository.dart';
import 'package:verbum/features/bible_screen/application/ports/bible_repository.dart';
import 'package:verbum/features/bible_screen/application/use_cases/get_bible_books_use_case.dart';
import 'package:verbum/features/bible_screen/application/use_cases/get_bible_chapters_use_case.dart';
import 'package:verbum/features/bible_screen/application/use_cases/get_passage_use_case.dart';
import 'package:verbum/features/bible_screen/domain/entities/bible_chapter.dart';
import 'package:verbum/features/bible_screen/domain/entities/bible_book.dart';
import 'package:verbum/features/bible_screen/domain/entities/bible_passage.dart';
import 'package:verbum/features/bible_screen/domain/entities/bible_verse.dart';
import 'package:verbum/features/bible_screen/presentation/pages/bible_page.dart';
import 'package:verbum/features/bible_screen/presentation/widgets/bible_book_card.dart';
import 'package:verbum/shared/widgets/reading/reading_verse_highlight.dart';
import 'package:verbum/shared/widgets/reading/verse_selection_hint.dart';

void main() {
  testWidgets('consulta automaticamente a referência recebida', (tester) async {
    final repository = _FakeBibleRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BiblePage(
            getBibleBooksUseCase: GetBibleBooksUseCase(repository),
            getBibleChaptersUseCase: GetBibleChaptersUseCase(repository),
            getPassageUseCase: GetPassageUseCase(repository),
            initialReference: 'John 3',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.reference, 'John 3');
    expect(repository.translation, BibleConstants.defaultTranslation);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains(
              'Passagem carregada pelo destino.',
            ),
      ),
      findsOneWidget,
    );
    expect(find.text(VerseSelectionHint.message), findsOneWidget);

    final verseFinder = find.byKey(const ValueKey('bible-reference-verse-0'));
    await tester.tap(verseFinder);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ReadingVerseHighlight>(verseFinder).isSelected,
      isTrue,
    );
    await tester.tap(verseFinder);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ReadingVerseHighlight>(verseFinder).isSelected,
      isFalse,
    );
  });

  testWidgets('destaca versículo e capítulo recebidos para navegação', (
    tester,
  ) async {
    final repository = _FakeBibleRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BiblePage(
            getBibleBooksUseCase: GetBibleBooksUseCase(repository),
            getBibleChaptersUseCase: GetBibleChaptersUseCase(repository),
            getPassageUseCase: GetPassageUseCase(repository),
            initialReference: 'John 3',
            initialVerseNumber: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final verseFinder = find.byKey(const ValueKey('bible-reference-verse-0'));
    expect(repository.reference, 'John 3');
    expect(
      tester.widget<ReadingVerseHighlight>(verseFinder).isSelected,
      isTrue,
    );
  });

  testWidgets('prepara os versículos destacados para salvar na barra', (
    tester,
  ) async {
    final bibleRepository = _FakeBibleRepository();
    final savedRepository = _FakeSavedItemsRepository();
    final savedItemsService = SavedItemsService(savedRepository);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BiblePage(
            getBibleBooksUseCase: GetBibleBooksUseCase(bibleRepository),
            getBibleChaptersUseCase: GetBibleChaptersUseCase(bibleRepository),
            getPassageUseCase: GetPassageUseCase(bibleRepository),
            savedItemsService: savedItemsService,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Genesis'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bible-verse-1')));

    expect(await savedItemsService.savePendingSelection(), 1);
    final savedVerses = await savedItemsService.getSavedVerses();
    expect(savedVerses.single.reference, 'Genesis 1:1');
  });

  testWidgets('exibe os livros agrupados por testamento', (tester) async {
    final repository = _FakeBibleRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BiblePage(
            getBibleBooksUseCase: GetBibleBooksUseCase(repository),
            getBibleChaptersUseCase: GetBibleChaptersUseCase(repository),
            getPassageUseCase: GetPassageUseCase(repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Antigo Testamento'), findsOneWidget);
    expect(find.byType(BibleBookCard), findsNWidgets(2));
    expect(find.text('1 LIVRO'), findsNWidgets(2));

    await tester.scrollUntilVisible(
      find.text('Novo Testamento'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Novo Testamento'), findsOneWidget);
    expect(find.text('Matthew'), findsOneWidget);
  });

  testWidgets('filtra os livros enquanto a pesquisa é digitada', (
    tester,
  ) async {
    final repository = _FakeBibleRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BiblePage(
            getBibleBooksUseCase: GetBibleBooksUseCase(repository),
            getBibleChaptersUseCase: GetBibleChaptersUseCase(repository),
            getPassageUseCase: GetPassageUseCase(repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Genesis');
    await tester.pumpAndSettle();

    expect(find.byType(BibleBookCard), findsOneWidget);
    expect(find.text('Matthew'), findsNothing);
    expect(find.text('Novo Testamento'), findsNothing);

    await tester.tap(find.byTooltip('Limpar pesquisa'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(find.byType(BibleBookCard), findsNWidgets(2));
    expect(find.text('Novo Testamento'), findsOneWidget);
  });

  testWidgets('seleciona livro e capítulo para abrir a leitura', (
    tester,
  ) async {
    final repository = _FakeBibleRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BiblePage(
            getBibleBooksUseCase: GetBibleBooksUseCase(repository),
            getBibleChaptersUseCase: GetBibleChaptersUseCase(repository),
            getPassageUseCase: GetPassageUseCase(repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Genesis'));
    await tester.pumpAndSettle();
    expect(find.text('Selecione um capítulo'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byIcon(Icons.arrow_back_rounded)).dx,
      tester.getTopLeft(find.text('Genesis')).dx,
    );

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();

    expect(repository.reference, 'Genesis 1');
    expect(find.text('GENESIS'), findsOneWidget);
    expect(find.text('Genesis, capítulo 1'), findsOneWidget);
    expect(find.text('O que você quer ler hoje?'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('King James Version'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains(
              'Passagem carregada pelo destino.',
            ),
      ),
      findsOneWidget,
    );
    expect(find.text(VerseSelectionHint.message), findsOneWidget);

    final verseFinder = find.byKey(const ValueKey('bible-verse-1'));
    await tester.tap(verseFinder);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ReadingVerseHighlight>(verseFinder).isSelected,
      isTrue,
    );

    await tester.tap(find.byTooltip('Voltar para capítulos'));
    await tester.pumpAndSettle();

    expect(find.text('Selecione um capítulo'), findsOneWidget);
  });
}

class _FakeBibleRepository implements BibleRepository {
  String? reference;
  String? translation;

  @override
  Future<List<BibleBook>> getBooks({required String translation}) async {
    return const [
      BibleBook(
        id: 'GEN',
        name: 'Genesis',
        testament: BibleTestament.oldTestament,
      ),
      BibleBook(
        id: 'MAT',
        name: 'Matthew',
        testament: BibleTestament.newTestament,
      ),
    ];
  }

  @override
  Future<List<BibleChapter>> getChapters({
    required String bookId,
    required String translation,
  }) async {
    return const [BibleChapter(number: 1), BibleChapter(number: 2)];
  }

  @override
  Future<BiblePassage> getPassage({
    required String reference,
    required String translation,
  }) async {
    this.reference = reference;
    this.translation = translation;
    final lastSpace = reference.lastIndexOf(' ');
    final bookName = reference.substring(0, lastSpace);
    final chapter = int.parse(reference.substring(lastSpace + 1));
    return BiblePassage(
      reference: reference,
      translationId: 'kjv',
      translationName: 'King James Version',
      verses: [
        BibleVerse(
          bookId: bookName,
          bookName: bookName,
          chapter: chapter,
          verse: 1,
          text: 'Passagem carregada pelo destino.',
        ),
      ],
    );
  }
}

class _FakeSavedItemsRepository implements SavedItemsRepository {
  List<SavedBibleVerse> verses = [];
  List<SavedHymn> hymns = [];

  @override
  Future<List<SavedBibleVerse>> getSavedVerses() async => List.of(verses);

  @override
  Future<void> saveVerses(List<SavedBibleVerse> verses) async {
    this.verses = List.of(verses);
  }

  @override
  Future<List<SavedHymn>> getSavedHymns() async => List.of(hymns);

  @override
  Future<void> saveHymns(List<SavedHymn> hymns) async {
    this.hymns = List.of(hymns);
  }

  @override
  Future<void> clearSavedItems() async {
    verses = [];
    hymns = [];
  }
}
