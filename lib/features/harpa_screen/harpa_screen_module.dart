import '../../core/application/services/saved_items_service.dart';
import '../../core/infrastructure/network/dio_client.dart';
import '../../core/infrastructure/network/harpa_api_endpoints.dart';
import 'application/use_cases/get_hymn_by_number_use_case.dart';
import 'application/use_cases/search_hymns_use_case.dart';
import 'data/datasources/harpa_remote_data_source.dart';
import 'data/repositories/harpa_api_repository.dart';
import 'presentation/pages/harpa_page.dart';

class HarpaScreenModule {
  HarpaScreenModule._({
    required this.getHymnByNumberUseCase,
    required this.searchHymnsUseCase,
    required this.savedItemsService,
  });

  factory HarpaScreenModule.create({
    required SavedItemsService savedItemsService,
  }) {
    final repository = HarpaApiRepository(
      HarpaRemoteDataSource(
        DioClient(
          baseUrl: HarpaApiEndpoints.baseUrl,
          receiveTimeout: HarpaApiEndpoints.receiveTimeout,
          retryCount: HarpaApiEndpoints.retryCount,
        ),
      ),
    );

    return HarpaScreenModule._(
      getHymnByNumberUseCase: GetHymnByNumberUseCase(repository),
      searchHymnsUseCase: SearchHymnsUseCase(repository),
      savedItemsService: savedItemsService,
    );
  }

  final GetHymnByNumberUseCase getHymnByNumberUseCase;
  final SearchHymnsUseCase searchHymnsUseCase;
  final SavedItemsService savedItemsService;

  HarpaPage buildHarpaPage({int? initialHymnNumber}) {
    return HarpaPage(
      getHymnByNumberUseCase: getHymnByNumberUseCase,
      searchHymnsUseCase: searchHymnsUseCase,
      savedItemsService: savedItemsService,
      initialHymnNumber: initialHymnNumber,
    );
  }
}
