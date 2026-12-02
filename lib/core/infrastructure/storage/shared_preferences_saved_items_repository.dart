import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/saved_bible_verse.dart';
import '../../domain/entities/saved_hymn.dart';
import '../../domain/repositories/saved_items_repository.dart';

class SharedPreferencesSavedItemsRepository implements SavedItemsRepository {
  SharedPreferencesSavedItemsRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _versesKey = 'saved_bible_verses_v1';
  static const String _hymnsKey = 'saved_hymns_v1';

  final SharedPreferencesAsync _preferences;

  @override
  Future<List<SavedBibleVerse>> getSavedVerses() async {
    final json = await _preferences.getString(_versesKey);
    if (json == null || json.isEmpty) return [];

    final records = jsonDecode(json) as List<dynamic>;
    return records
        .map((record) => _savedVerseFromMap(record as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<void> saveVerses(List<SavedBibleVerse> verses) {
    final json = jsonEncode(verses.map(_savedVerseToMap).toList());
    return _preferences.setString(_versesKey, json);
  }

  @override
  Future<List<SavedHymn>> getSavedHymns() async {
    final json = await _preferences.getString(_hymnsKey);
    if (json == null || json.isEmpty) return [];

    final records = jsonDecode(json) as List<dynamic>;
    return records
        .map((record) => _savedHymnFromMap(record as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<void> saveHymns(List<SavedHymn> hymns) {
    final json = jsonEncode(hymns.map(_savedHymnToMap).toList());
    return _preferences.setString(_hymnsKey, json);
  }

  @override
  Future<void> clearSavedItems() async {
    await Future.wait([
      _preferences.remove(_versesKey),
      _preferences.remove(_hymnsKey),
    ]);
  }

  Map<String, Object?> _savedVerseToMap(SavedBibleVerse verse) => {
    'bookId': verse.bookId,
    'bookName': verse.bookName,
    'chapter': verse.chapter,
    'verse': verse.verse,
    'translationId': verse.translationId,
  };

  SavedBibleVerse _savedVerseFromMap(Map<String, dynamic> map) {
    return SavedBibleVerse(
      bookId: map['bookId'] as String? ?? '',
      bookName: map['bookName'] as String? ?? '',
      chapter: (map['chapter'] as num?)?.toInt() ?? 0,
      verse: (map['verse'] as num?)?.toInt() ?? 0,
      translationId: map['translationId'] as String?,
    );
  }

  Map<String, Object?> _savedHymnToMap(SavedHymn hymn) => {
    'number': hymn.number,
    'title': hymn.title,
  };

  SavedHymn _savedHymnFromMap(Map<String, dynamic> map) {
    return SavedHymn(
      number: (map['number'] as num?)?.toInt() ?? 0,
      title: map['title'] as String? ?? '',
    );
  }
}
