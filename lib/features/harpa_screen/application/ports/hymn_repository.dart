import '../../domain/entities/hymn.dart';
import '../../domain/entities/hymn_page.dart';

abstract interface class HymnRepository {
  Future<Hymn> getByNumber(int number);

  Future<HymnPage> getHymns({
    required int page,
    required int limit,
  });

  Future<HymnPage> searchByTitle({
    required String query,
    required int page,
    required int limit,
  });

  Future<HymnPage> searchByVerse({
    required String query,
    required int page,
    required int limit,
  });

  Future<HymnPage> searchByNumber({
    required int number,
    required int page,
    required int limit,
  });
}
