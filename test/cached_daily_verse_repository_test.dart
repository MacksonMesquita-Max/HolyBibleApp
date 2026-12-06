import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:verbum/features/home_screen/application/ports/daily_verse_repository.dart';
import 'package:verbum/features/home_screen/data/repositories/cached_daily_verse_repository.dart';
import 'package:verbum/features/home_screen/domain/entities/daily_verse.dart';

void main() {
  late SharedPreferencesAsync preferences;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = SharedPreferencesAsync();
  });

  test(
    'reutiliza a mesma resposta por 24 horas e em chamadas simultâneas',
    () async {
      var now = DateTime.utc(2026, 12, 5, 10);
      final remote = _FakeDailyVerseRepository([_firstVerse, _secondVerse]);
      final repository = CachedDailyVerseRepository(
        remote,
        preferences: preferences,
        clock: () => now,
      );

      final simultaneousResults = await Future.wait([
        repository.getDailyVerse(),
        repository.getDailyVerse(),
      ]);
      now = now.add(const Duration(hours: 23, minutes: 59));
      final cachedVerse = await repository.getDailyVerse();

      expect(simultaneousResults.map((verse) => verse.text), [
        _firstVerse.text,
        _firstVerse.text,
      ]);
      expect(cachedVerse.text, _firstVerse.text);
      expect(remote.requestCount, 1);
    },
  );

  test('mantém o versículo após recriar o repositório', () async {
    final now = DateTime.utc(2026, 12, 5, 10);
    final firstRemote = _FakeDailyVerseRepository([_firstVerse]);
    final firstRepository = CachedDailyVerseRepository(
      firstRemote,
      preferences: preferences,
      clock: () => now,
    );
    await firstRepository.getDailyVerse();

    final nextRemote = _FakeDailyVerseRepository([_secondVerse]);
    final nextRepository = CachedDailyVerseRepository(
      nextRemote,
      preferences: preferences,
      clock: () => now,
    );

    expect((await nextRepository.getDailyVerse()).text, _firstVerse.text);
    expect(nextRemote.requestCount, 0);
  });

  test('busca outro versículo quando o cache completa 24 horas', () async {
    var now = DateTime.utc(2026, 12, 5, 10);
    final remote = _FakeDailyVerseRepository([_firstVerse, _secondVerse]);
    final repository = CachedDailyVerseRepository(
      remote,
      preferences: preferences,
      clock: () => now,
    );

    expect(await repository.getDailyVerse(), _firstVerse);
    now = now.add(const Duration(hours: 24));

    expect(await repository.getDailyVerse(), _secondVerse);
    expect(remote.requestCount, 2);
  });
}

const _firstVerse = DailyVerse(
  bookId: 'JHN',
  bookName: 'John',
  chapter: 3,
  verse: 16,
  text: 'First daily verse.',
  translationId: 'kjv',
  translationName: 'King James Version',
);

const _secondVerse = DailyVerse(
  bookId: 'PSA',
  bookName: 'Psalms',
  chapter: 23,
  verse: 1,
  text: 'Second daily verse.',
  translationId: 'kjv',
  translationName: 'King James Version',
);

class _FakeDailyVerseRepository implements DailyVerseRepository {
  _FakeDailyVerseRepository(this._verses);

  final List<DailyVerse> _verses;
  int requestCount = 0;

  @override
  Future<DailyVerse> getDailyVerse() async {
    final verse = _verses[requestCount];
    requestCount++;
    return verse;
  }
}
