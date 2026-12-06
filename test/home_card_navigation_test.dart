import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/features/home_screen/application/ports/random_hymn_repository.dart';
import 'package:verbum/features/home_screen/application/use_cases/get_random_hymn_use_case.dart';
import 'package:verbum/features/home_screen/domain/entities/random_hymn.dart';
import 'package:verbum/features/home_screen/presentation/widgets/hymn_suggestion_card.dart';
import 'package:verbum/features/home_screen/presentation/widgets/reading_progress_card.dart';

void main() {
  testWidgets('tocar o card de progresso abre o catálogo da Bíblia', (
    tester,
  ) async {
    var openedBible = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReadingProgressCard(
            testamentName: 'Novo Testamento',
            bookName: 'João',
            readingReference: 'João 1',
            excerpt: 'No princípio era o Verbo.',
            completedVerses: 12,
            totalVerses: 51,
            onTap: () => openedBible = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('João 1'));

    expect(openedBible, isTrue);
  });

  testWidgets('card e ação Ver todos abrem o catálogo de hinos', (
    tester,
  ) async {
    var openRequests = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HymnSuggestionCard(
            getRandomHymnUseCase: GetRandomHymnUseCase(
              _FakeRandomHymnRepository(),
            ),
            onOpenHymns: () => openRequests++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver todos'));
    await tester.pump();
    await tester.tap(find.text('Avançai, Fiéis'));

    expect(openRequests, 2);
  });
}

class _FakeRandomHymnRepository implements RandomHymnRepository {
  @override
  Future<RandomHymn> getRandomHymn() async {
    return const RandomHymn(title: 'Avançai, Fiéis');
  }
}
