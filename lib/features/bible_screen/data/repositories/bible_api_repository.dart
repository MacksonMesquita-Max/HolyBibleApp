import '../../application/ports/bible_repository.dart';
import '../../domain/entities/bible_chapter.dart';
import '../../domain/entities/bible_book.dart';
import '../../domain/entities/bible_passage.dart';
import '../datasources/bible_remote_datasource.dart';
import '../mappers/bible_book_mapper.dart';
import '../mappers/bible_chapter_mapper.dart';
import '../mappers/bible_passage_mapper.dart';

class BibleApiRepository implements BibleRepository {
  BibleApiRepository(this._remoteDataSource);

  final BibleRemoteDataSource _remoteDataSource;

  @override
  Future<List<BibleBook>> getBooks({required String translation}) async {
    final models = await _remoteDataSource.getBooks(translation: translation);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<BibleChapter>> getChapters({
    required String bookId,
    required String translation,
  }) async {
    final models = await _remoteDataSource.getChapters(
      bookId: bookId,
      translation: translation,
    );
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<BiblePassage> getPassage({
    required String reference,
    required String translation,
  }) async {
    final model = await _remoteDataSource.getPassage(
      reference: reference,
      translation: translation,
    );

    return model.toEntity();
  }
}
