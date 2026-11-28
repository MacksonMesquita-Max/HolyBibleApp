import '../../domain/entities/bible_chapter.dart';
import '../dto/passage_request.dart';
import '../ports/bible_repository.dart';

class GetBibleChaptersUseCase {
  const GetBibleChaptersUseCase(this._repository);

  final BibleRepository _repository;

  Future<List<BibleChapter>> execute({
    required String bookId,
    String translation = PassageRequest.defaultTranslation,
  }) {
    return _repository.getChapters(bookId: bookId, translation: translation);
  }
}
