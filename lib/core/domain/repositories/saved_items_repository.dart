import '../entities/saved_bible_verse.dart';
import '../entities/saved_hymn.dart';

abstract interface class SavedItemsRepository {
  Future<List<SavedBibleVerse>> getSavedVerses();

  Future<void> saveVerses(List<SavedBibleVerse> verses);

  Future<List<SavedHymn>> getSavedHymns();

  Future<void> saveHymns(List<SavedHymn> hymns);

  Future<void> clearSavedItems();
}
