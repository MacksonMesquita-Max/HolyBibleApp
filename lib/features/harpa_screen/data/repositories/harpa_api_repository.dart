import '../../application/ports/hymn_repository.dart';
import '../../domain/entities/hymn.dart';
import '../../domain/entities/hymn_page.dart';
import '../datasources/harpa_remote_data_source.dart';

class HarpaApiRepository implements HymnRepository {
  HarpaApiRepository(this._remoteDataSource);

  final HarpaRemoteDataSource _remoteDataSource;

  @override
  Future<Hymn> getByNumber(int number) async {
    final model = await _remoteDataSource.getByNumber(number);
    return model.toEntity();
  }

  @override
  Future<HymnPage> getHymns({
    required int page,
    required int limit,
  }) async {
    final model = await _remoteDataSource.getHymns(page: page, limit: limit);
    return model.toEntity();
  }

  @override
  Future<HymnPage> searchByTitle({
    required String query,
    required int page,
    required int limit,
  }) async {
    final model = await _remoteDataSource.searchByTitle(
      query: query,
      page: page,
      limit: limit,
    );
    return model.toEntity();
  }

  @override
  Future<HymnPage> searchByVerse({
    required String query,
    required int page,
    required int limit,
  }) async {
    final model = await _remoteDataSource.searchByVerse(
      query: query,
      page: page,
      limit: limit,
    );
    return model.toEntity();
  }

  @override
  Future<HymnPage> searchByNumber({
    required int number,
    required int page,
    required int limit,
  }) async {
    final model = await _remoteDataSource.searchByNumber(
      number: number,
      page: page,
      limit: limit,
    );
    return model.toEntity();
  }
}
