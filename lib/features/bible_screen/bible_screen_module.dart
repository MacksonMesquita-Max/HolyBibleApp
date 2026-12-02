import '../../core/application/services/saved_items_service.dart';
import '../../core/infrastructure/network/bible_api_endpoints.dart';
import '../../core/infrastructure/network/dio_client.dart';
import 'application/use_cases/get_bible_books_use_case.dart';
import 'application/use_cases/get_bible_chapters_use_case.dart';
import 'application/use_cases/get_passage_use_case.dart';
import 'data/datasources/bible_remote_datasource.dart';
import 'data/repositories/bible_api_repository.dart';
import 'presentation/pages/bible_page.dart';

class BibleScreenModule {
  BibleScreenModule._({
    required this.getBibleBooksUseCase,
    required this.getBibleChaptersUseCase,
    required this.getPassageUseCase,
    required this.savedItemsService,
  });

  factory BibleScreenModule.create({
    required SavedItemsService savedItemsService,
  }) {
    final repository = BibleApiRepository(
      BibleRemoteDataSource(DioClient(baseUrl: BibleApiEndpoints.baseUrl)),
    );

    return BibleScreenModule._(
      getBibleBooksUseCase: GetBibleBooksUseCase(repository),
      getBibleChaptersUseCase: GetBibleChaptersUseCase(repository),
      getPassageUseCase: GetPassageUseCase(repository),
      savedItemsService: savedItemsService,
    );
  }

  final GetBibleBooksUseCase getBibleBooksUseCase;
  final GetBibleChaptersUseCase getBibleChaptersUseCase;
  final GetPassageUseCase getPassageUseCase;
  final SavedItemsService savedItemsService;

  BiblePage buildBiblePage({
    String? initialReference,
    int? initialVerseNumber,
  }) {
    return BiblePage(
      getBibleBooksUseCase: getBibleBooksUseCase,
      getBibleChaptersUseCase: getBibleChaptersUseCase,
      getPassageUseCase: getPassageUseCase,
      savedItemsService: savedItemsService,
      initialReference: initialReference,
      initialVerseNumber: initialVerseNumber,
    );
  }
}
