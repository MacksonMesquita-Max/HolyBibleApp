import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/core/application/services/saved_items_service.dart';
import 'package:verbum/core/domain/entities/saved_bible_verse.dart';
import 'package:verbum/core/domain/entities/saved_hymn.dart';
import 'package:verbum/core/domain/repositories/saved_items_repository.dart';
import 'package:verbum/features/library_screen/presentation/pages/saved_hymns_page.dart';
import 'package:verbum/features/library_screen/presentation/pages/saved_verses_page.dart';

void main() {
  testWidgets('lista versículos como referência e abre o item selecionado', (
    tester,
  ) async {
    const savedVerse = SavedBibleVerse(
      bookId: 'GEN',
      bookName: 'Genesis',
      chapter: 1,
      verse: 1,
    );
    final service = SavedItemsService(
      _MemorySavedItemsRepository(verses: [savedVerse]),
    );
    SavedBibleVerse? openedVerse;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SavedVersesPage(
            savedItemsService: service,
            onOpenVerse: (verse) => openedVerse = verse,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byIcon(Icons.arrow_back_rounded)).dx,
      closeTo(tester.getTopLeft(find.text('SUA BIBLIOTECA')).dx, 1),
    );
    expect(find.text('Genesis'), findsOneWidget);
    expect(find.text('Capítulo 1, Versículo 1'), findsOneWidget);
    expect(find.text(savedVerse.reference), findsNothing);

    await tester.tap(find.text('Genesis'));
    expect(openedVerse?.key, savedVerse.key);
  });

  testWidgets('lista hinos salvos e abre o hino selecionado', (tester) async {
    const savedHymn = SavedHymn(number: 13, title: 'Jesus Comprou-me');
    final service = SavedItemsService(
      _MemorySavedItemsRepository(hymns: [savedHymn]),
    );
    SavedHymn? openedHymn;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SavedHymnsPage(
            savedItemsService: service,
            onOpenHymn: (hymn) => openedHymn = hymn,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byIcon(Icons.arrow_back_rounded)).dx,
      closeTo(tester.getTopLeft(find.text('SUA BIBLIOTECA')).dx, 1),
    );
    expect(find.text('Jesus Comprou-me'), findsOneWidget);
    expect(find.text('013'), findsOneWidget);

    await tester.tap(find.text('Jesus Comprou-me'));
    expect(openedHymn?.number, savedHymn.number);
  });
}

class _MemorySavedItemsRepository implements SavedItemsRepository {
  _MemorySavedItemsRepository({
    List<SavedBibleVerse> verses = const [],
    List<SavedHymn> hymns = const [],
  }) : verses = List.of(verses),
       hymns = List.of(hymns);

  List<SavedBibleVerse> verses;
  List<SavedHymn> hymns;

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
