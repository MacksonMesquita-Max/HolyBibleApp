import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/features/harpa_screen/application/ports/hymn_repository.dart';
import 'package:verbum/features/harpa_screen/application/use_cases/get_hymn_by_number_use_case.dart';
import 'package:verbum/features/harpa_screen/application/use_cases/search_hymns_use_case.dart';
import 'package:verbum/features/harpa_screen/domain/entities/hymn.dart';
import 'package:verbum/features/harpa_screen/domain/entities/hymn_page.dart';
import 'package:verbum/features/harpa_screen/domain/entities/hymn_summary.dart';
import 'package:verbum/features/harpa_screen/presentation/pages/harpa_page.dart';
import 'package:verbum/shared/widgets/reading/reading_verse_highlight.dart';
import 'package:verbum/shared/widgets/reading/verse_selection_hint.dart';

void main() {
  testWidgets('carrega e apresenta o hino selecionado', (tester) async {
    final repository = _FakeHymnRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HarpaPage(
            getHymnByNumberUseCase: GetHymnByNumberUseCase(repository),
            searchHymnsUseCase: SearchHymnsUseCase(repository),
            initialHymnNumber: 13,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.requestedNumber, 13);
    expect(find.text('HINO 013'), findsOneWidget);
    expect(find.text('Jesus Comprou-me'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Letra do hino selecionado.'),
      ),
      findsOneWidget,
    );
    expect(find.text(VerseSelectionHint.message), findsOneWidget);

    final verseFinder = find.byKey(const ValueKey('hymn-verse-0'));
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
}

class _FakeHymnRepository implements HymnRepository {
  int? requestedNumber;

  @override
  Future<Hymn> getByNumber(int number) async {
    requestedNumber = number;
    return const Hymn(
      title: 'Jesus Comprou-me',
      number: 13,
      author: 'CPAD',
      verses: [
        HymnVerse(
          sequence: 1,
          lyrics: 'Letra do hino selecionado.',
          isChorus: false,
        ),
      ],
    );
  }

  @override
  Future<HymnPage> getHymns({required int page, required int limit}) async {
    return const HymnPage(
      hymns: [HymnSummary(number: 1, title: 'Chuvas De Graça')],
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
  }) async {
    return const HymnPage(
      hymns: [],
      currentPage: 1,
      totalPages: 1,
      totalHymns: 0,
    );
  }

  @override
  Future<HymnPage> searchByVerse({
    required String query,
    required int page,
    required int limit,
  }) async {
    return const HymnPage(
      hymns: [],
      currentPage: 1,
      totalPages: 1,
      totalHymns: 0,
    );
  }

  @override
  Future<HymnPage> searchByNumber({
    required int number,
    required int page,
    required int limit,
  }) async {
    return const HymnPage(
      hymns: [],
      currentPage: 1,
      totalPages: 1,
      totalHymns: 0,
    );
  }
}
