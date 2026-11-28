import '../../../../core/constants/bible_constants.dart';
import '../ports/bible_repository.dart';
import '../../domain/entities/bible_book.dart';

class GetBibleBooksUseCase {
  const GetBibleBooksUseCase(this._repository);

  final BibleRepository _repository;

  Future<List<BibleBook>> execute({
    String translation = BibleConstants.defaultTranslation,
  }) {
    return _repository.getBooks(translation: translation);
  }
}
