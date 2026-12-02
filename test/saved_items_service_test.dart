import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/core/application/services/saved_items_service.dart';
import 'package:verbum/core/domain/entities/saved_bible_verse.dart';
import 'package:verbum/core/domain/entities/saved_hymn.dart';
import 'package:verbum/core/domain/repositories/saved_items_repository.dart';

void main() {
  late _MemorySavedItemsRepository repository;
  late SavedItemsService service;

  setUp(() {
    repository = _MemorySavedItemsRepository();
    service = SavedItemsService(repository);
  });

  test('persiste referências bíblicas e hinos sem duplicatas', () async {
    const verse = SavedBibleVerse(
      bookId: 'JHN',
      bookName: 'John',
      chapter: 3,
      verse: 16,
      translationId: 'kjv',
    );
    const hymn = SavedHymn(number: 13, title: 'Jesus Comprou-me');

    await service.saveVerse(verse);
    await service.saveVerse(verse);
    await service.saveHymn(hymn);
    await service.saveHymn(hymn);

    expect((await service.getSavedVerses()).map((item) => item.key), [
      verse.key,
    ]);
    expect((await service.getSavedHymns()).map((item) => item.key), [hymn.key]);

    final reloadedService = SavedItemsService(repository);
    expect(await reloadedService.isVerseSaved(verse), isTrue);
    expect(await reloadedService.isHymnSaved(hymn), isTrue);
  });

  test('alterna o salvamento de um versículo', () async {
    const verse = SavedBibleVerse(
      bookId: 'GEN',
      bookName: 'Genesis',
      chapter: 1,
      verse: 1,
    );

    expect(await service.toggleVerse(verse), isTrue);
    expect(await service.toggleVerse(verse), isFalse);
    expect(await service.getSavedVerses(), isEmpty);
  });

  test('salva a seleção de versículos destacada', () async {
    const firstVerse = SavedBibleVerse(
      bookId: 'JHN',
      bookName: 'John',
      chapter: 3,
      verse: 16,
    );
    const secondVerse = SavedBibleVerse(
      bookId: 'JHN',
      bookName: 'John',
      chapter: 3,
      verse: 17,
    );
    service.stageVerses([firstVerse, secondVerse]);

    expect(await service.savePendingSelection(), 2);
    expect(await service.savePendingSelection(), 0);
    expect((await service.getSavedVerses()).length, 2);
  });

  test('limpa versículos, hinos e seleção pendente', () async {
    const verse = SavedBibleVerse(
      bookId: 'JHN',
      bookName: 'John',
      chapter: 3,
      verse: 16,
    );
    const hymn = SavedHymn(number: 13, title: 'Jesus Comprou-me');
    await service.saveVerse(verse);
    await service.saveHymn(hymn);
    service.stageVerses([verse]);

    await service.clearSavedItems();

    expect(await service.getSavedVerses(), isEmpty);
    expect(await service.getSavedHymns(), isEmpty);
    expect(repository.verses, isEmpty);
    expect(repository.hymns, isEmpty);
    expect(await service.savePendingSelection(), 0);
  });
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
