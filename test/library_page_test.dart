import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/core/application/services/saved_items_service.dart';
import 'package:verbum/core/domain/entities/saved_bible_verse.dart';
import 'package:verbum/core/domain/entities/saved_hymn.dart';
import 'package:verbum/core/domain/repositories/saved_items_repository.dart';
import 'package:verbum/features/library_screen/presentation/pages/library_page.dart';
import 'package:verbum/features/library_screen/presentation/widgets/profile_avatar_picker.dart';
import 'package:verbum/features/library_screen/presentation/widgets/saved_category_cards.dart';
import 'package:verbum/shared/widgets/cards/page_header_card.dart';

void main() {
  testWidgets('exibe o cabeçalho da biblioteca com o texto definido', (
    tester,
  ) async {
    final savedItemsService = SavedItemsService(_FakeSavedItemsRepository());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LibraryPage(
            savedItemsService: savedItemsService,
            onOpenSavedHymns: () async {},
            onOpenSavedVerses: () async {},
            onSignOut: () async {},
            profilePhotoPath: ValueNotifier<String?>(null),
            onProfilePhotoSelected: (_) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PageHeaderCard), findsOneWidget);
    expect(find.text('SUA BIBLIOTECA'), findsOneWidget);
    expect(find.text('Guarde o que falou ao seu coração.'), findsOneWidget);
    expect(
      find.text(
        'Seus versículos, anotações e conteúdos favoritos em um só lugar.',
      ),
      findsOneWidget,
    );
    expect(find.byType(ProfileAvatarPicker), findsOneWidget);
    expect(find.byTooltip('Selecionar foto de perfil'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
    expect(find.byType(SavedHymnsCard), findsOneWidget);
    expect(find.byType(SavedVersesCard), findsOneWidget);
    expect(find.text('Sair do app'), findsOneWidget);
  });

  testWidgets('atualiza a contagem ao voltar da lista de versículos', (
    tester,
  ) async {
    final savedItemsService = SavedItemsService(_FakeSavedItemsRepository());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LibraryPage(
            savedItemsService: savedItemsService,
            onOpenSavedHymns: () async {},
            onOpenSavedVerses: () async {
              await savedItemsService.saveVerse(
                const SavedBibleVerse(
                  bookId: 'Genesis',
                  bookName: 'Genesis',
                  chapter: 1,
                  verse: 1,
                  translationId: 'kjv',
                ),
              );
            },
            onSignOut: () async {},
            profilePhotoPath: ValueNotifier<String?>(null),
            onProfilePhotoSelected: (_) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 passagens'), findsOneWidget);
    await tester.tap(find.byType(SavedVersesCard));
    await tester.pumpAndSettle();

    expect(find.text('1 passagem'), findsOneWidget);
  });

  testWidgets('pede confirmação antes de encerrar a sessão', (tester) async {
    var signOutCount = 0;
    final savedItemsService = SavedItemsService(_FakeSavedItemsRepository());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LibraryPage(
            savedItemsService: savedItemsService,
            onOpenSavedHymns: () async {},
            onOpenSavedVerses: () async {},
            onSignOut: () async {
              signOutCount++;
            },
            profilePhotoPath: ValueNotifier<String?>(null),
            onProfilePhotoSelected: (_) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sair do app'));
    await tester.tap(find.text('Sair do app'));
    await tester.pumpAndSettle();
    expect(find.text('Deseja sair do app?'), findsOneWidget);
    expect(
      find.text(
        'Sua sessão e todos os hinos e versículos salvos serão removidos deste dispositivo.',
      ),
      findsOneWidget,
    );
    expect(signOutCount, 0);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(signOutCount, 0);

    await tester.ensureVisible(find.text('Sair do app'));
    await tester.tap(find.text('Sair do app'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(signOutCount, 1);
  });
}

class _FakeSavedItemsRepository implements SavedItemsRepository {
  List<SavedBibleVerse> verses = [];
  List<SavedHymn> hymns = [];

  @override
  Future<List<SavedBibleVerse>> getSavedVerses() async => verses;

  @override
  Future<void> saveVerses(List<SavedBibleVerse> verses) async {
    this.verses = List.of(verses);
  }

  @override
  Future<List<SavedHymn>> getSavedHymns() async => hymns;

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
