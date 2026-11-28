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
  });

  factory BibleScreenModule.create() {
    final repository = BibleApiRepository(
      BibleRemoteDataSource(DioClient(baseUrl: BibleApiEndpoints.baseUrl)),
    );

    return BibleScreenModule._(
      getBibleBooksUseCase: GetBibleBooksUseCase(repository),
      getBibleChaptersUseCase: GetBibleChaptersUseCase(repository),
      getPassageUseCase: GetPassageUseCase(repository),
    );
  }

  final GetBibleBooksUseCase getBibleBooksUseCase;
  final GetBibleChaptersUseCase getBibleChaptersUseCase;
  final GetPassageUseCase getPassageUseCase;

  BiblePage buildBiblePage({String? initialReference}) {
    return BiblePage(
      getBibleBooksUseCase: getBibleBooksUseCase,
      getBibleChaptersUseCase: getBibleChaptersUseCase,
      getPassageUseCase: getPassageUseCase,
      initialReference: initialReference,
    );
  }
}
