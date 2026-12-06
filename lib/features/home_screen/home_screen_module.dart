import 'package:shared_preferences/shared_preferences.dart';

import '../../core/application/services/saved_items_service.dart';
import '../../core/infrastructure/network/bible_api_endpoints.dart';
import '../../core/infrastructure/network/dio_client.dart';
import '../../core/infrastructure/network/harpa_api_endpoints.dart';
import 'application/use_cases/get_daily_verse_use_case.dart';
import 'application/use_cases/get_random_hymn_use_case.dart';
import 'data/datasources/home_verse_remote_data_source.dart';
import 'data/datasources/random_hymn_remote_data_source.dart';
import 'data/repositories/cached_daily_verse_repository.dart';
import 'data/repositories/remote_daily_verse_repository.dart';
import 'data/repositories/remote_random_hymn_repository.dart';
import 'presentation/pages/home_page.dart';

class HomeScreenModule {
  HomeScreenModule._({
    required this.getDailyVerseUseCase,
    required this.getRandomHymnUseCase,
    required this.savedItemsService,
  });

  factory HomeScreenModule.create({
    required SavedItemsService savedItemsService,
  }) {
    final remoteDailyVerseRepository = RemoteDailyVerseRepository(
      HomeVerseRemoteDataSource(DioClient(baseUrl: BibleApiEndpoints.baseUrl)),
    );
    final dailyVerseRepository = CachedDailyVerseRepository(
      remoteDailyVerseRepository,
      preferences: SharedPreferencesAsync(),
    );
    final randomHymnRepository = RemoteRandomHymnRepository(
      RandomHymnRemoteDataSource(
        DioClient(
          baseUrl: HarpaApiEndpoints.baseUrl,
          receiveTimeout: HarpaApiEndpoints.receiveTimeout,
          retryCount: HarpaApiEndpoints.retryCount,
        ),
      ),
    );

    return HomeScreenModule._(
      getDailyVerseUseCase: GetDailyVerseUseCase(dailyVerseRepository),
      getRandomHymnUseCase: GetRandomHymnUseCase(randomHymnRepository),
      savedItemsService: savedItemsService,
    );
  }

  final GetDailyVerseUseCase getDailyVerseUseCase;
  final GetRandomHymnUseCase getRandomHymnUseCase;
  final SavedItemsService savedItemsService;

  HomePage buildHomePage({
    required String userName,
    required void Function() onOpenBible,
    required void Function() onOpenHymns,
  }) {
    return HomePage(
      getDailyVerseUseCase: getDailyVerseUseCase,
      getRandomHymnUseCase: getRandomHymnUseCase,
      userName: userName,
      savedItemsService: savedItemsService,
      onOpenBible: onOpenBible,
      onOpenHymns: onOpenHymns,
    );
  }
}
