import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/core/application/services/saved_items_service.dart';
import 'package:verbum/core/domain/entities/saved_bible_verse.dart';
import 'package:verbum/core/domain/entities/saved_hymn.dart';
import 'package:verbum/core/domain/repositories/saved_items_repository.dart';
import 'package:verbum/features/harpa_screen/application/ports/hymn_repository.dart';
import 'package:verbum/features/harpa_screen/application/use_cases/get_hymn_by_number_use_case.dart';
import 'package:verbum/features/harpa_screen/application/use_cases/search_hymns_use_case.dart';
import 'package:verbum/features/harpa_screen/domain/entities/hymn.dart';
import 'package:verbum/features/harpa_screen/domain/entities/hymn_page.dart';
import 'package:verbum/features/harpa_screen/domain/entities/hymn_summary.dart';
import 'package:verbum/features/harpa_screen/presentation/pages/harpa_page.dart';
import 'package:verbum/features/home_screen/application/ports/daily_verse_repository.dart';
import 'package:verbum/features/home_screen/application/use_cases/get_daily_verse_use_case.dart';
import 'package:verbum/features/home_screen/domain/entities/daily_verse.dart';
import 'package:verbum/features/home_screen/presentation/widgets/daily_verse_card.dart';

void main() {
  testWidgets('salva o Versículo Diário pelo ícone do card', (tester) async {
    final service = SavedItemsService(_MemorySavedItemsRepository());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DailyVerseCard(
            getDailyVerseUseCase: GetDailyVerseUseCase(
              _FakeDailyVerseRepository(),
            ),
            savedItemsService: service,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Salvar versículo'));
    await tester.pumpAndSettle();

    expect(
      await service.isVerseSaved(
        const SavedBibleVerse(
          bookId: 'DEU',
          bookName: 'Deuteronomy',
          chapter: 20,
          verse: 15,
          translationId: 'kjv',
        ),
      ),
      isTrue,
    );
    expect(find.byTooltip('Remover dos salvos'), findsOneWidget);
  });

  testWidgets('salva um hino pelo ícone da lista da Harpa', (tester) async {
    final service = SavedItemsService(_MemorySavedItemsRepository());
    final hymnRepository = _FakeHymnRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HarpaPage(
            getHymnByNumberUseCase: GetHymnByNumberUseCase(hymnRepository),
            searchHymnsUseCase: SearchHymnsUseCase(hymnRepository),
            savedItemsService: service,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Salvar hino'));
    await tester.pumpAndSettle();

    expect(
      await service.isHymnSaved(
        const SavedHymn(number: 13, title: 'Jesus Comprou-me'),
      ),
      isTrue,
    );
    expect(find.byTooltip('Remover hino dos salvos'), findsOneWidget);
    expect(find.text('HINO 013'), findsNothing);
  });

  testWidgets('prepara o hino aberto para salvar pela barra superior', (
    tester,
  ) async {
    final service = SavedItemsService(_MemorySavedItemsRepository());
    final hymnRepository = _FakeHymnRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HarpaPage(
            getHymnByNumberUseCase: GetHymnByNumberUseCase(hymnRepository),
            searchHymnsUseCase: SearchHymnsUseCase(hymnRepository),
            initialHymnNumber: 13,
            savedItemsService: service,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(await service.savePendingSelection(), 1);
    expect(
      await service.isHymnSaved(
        const SavedHymn(number: 13, title: 'Jesus Comprou-me'),
      ),
      isTrue,
    );
  });
}

class _FakeDailyVerseRepository implements DailyVerseRepository {
  @override
  Future<DailyVerse> getDailyVerse() async {
    return const DailyVerse(
      bookId: 'DEU',
      bookName: 'Deuteronomy',
      chapter: 20,
      verse: 15,
      text: 'Versículo diário de teste.',
      translationId: 'kjv',
      translationName: 'King James Version',
    );
  }
}

class _FakeHymnRepository implements HymnRepository {
  @override
  Future<Hymn> getByNumber(int number) async {
    return const Hymn(
      title: 'Jesus Comprou-me',
      number: 13,
      author: '',
      verses: [
        HymnVerse(
          sequence: 1,
          lyrics: 'Uma estrofe de teste.',
          isChorus: false,
        ),
      ],
    );
  }

  @override
  Future<HymnPage> getHymns({required int page, required int limit}) async {
    return const HymnPage(
      hymns: [HymnSummary(number: 13, title: 'Jesus Comprou-me')],
      currentPage: 1,
      totalPages: 1,
      totalHymns: 1,
    );
  }

  @override
  Future<HymnPage> searchByTitle({
    required String query,
    required int page,
    required int limit,
  }) async => getHymns(page: page, limit: limit);

  @override
  Future<HymnPage> searchByVerse({
    required String query,
    required int page,
    required int limit,
  }) async => getHymns(page: page, limit: limit);

  @override
  Future<HymnPage> searchByNumber({
    required int number,
    required int page,
    required int limit,
  }) async => getHymns(page: page, limit: limit);
}

class _MemorySavedItemsRepository implements SavedItemsRepository {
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
