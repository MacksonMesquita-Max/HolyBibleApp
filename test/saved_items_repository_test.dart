import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:verbum/core/application/services/saved_items_service.dart';
import 'package:verbum/core/domain/entities/saved_bible_verse.dart';
import 'package:verbum/core/domain/entities/saved_hymn.dart';
import 'package:verbum/core/infrastructure/storage/shared_preferences_saved_items_repository.dart';

void main() {
  test('remove as chaves persistidas de hinos e versículos', () async {
    final store = InMemorySharedPreferencesAsync.empty();
    SharedPreferencesAsyncPlatform.instance = store;
    final preferences = SharedPreferencesAsync();
    await preferences.setString('app_theme_mode', 'dark');
    final repository = SharedPreferencesSavedItemsRepository(
      preferences: preferences,
    );
    final service = SavedItemsService(repository);

    await service.saveVerse(
      const SavedBibleVerse(
        bookId: 'JHN',
        bookName: 'John',
        chapter: 3,
        verse: 16,
      ),
    );
    await service.saveHymn(const SavedHymn(number: 13, title: 'Saved hymn'));

    await service.clearSavedItems();

    expect(await repository.getSavedVerses(), isEmpty);
    expect(await repository.getSavedHymns(), isEmpty);
    expect(await preferences.getString('saved_bible_verses_v1'), isNull);
    expect(await preferences.getString('saved_hymns_v1'), isNull);
    expect(await preferences.getString('app_theme_mode'), 'dark');
  });
}
