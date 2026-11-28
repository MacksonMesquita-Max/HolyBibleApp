import '../../domain/entities/bible_chapter.dart';
import '../../domain/entities/bible_book.dart';
import '../../domain/entities/bible_passage.dart';

// Contrato de acesso ao texto bíblico, implementado pela camada de dados.
abstract interface class BibleRepository {
  Future<List<BibleBook>> getBooks({required String translation});

  Future<List<BibleChapter>> getChapters({
    required String bookId,
    required String translation,
  });

  Future<BiblePassage> getPassage({
    required String reference,
    required String translation,
  });
}
