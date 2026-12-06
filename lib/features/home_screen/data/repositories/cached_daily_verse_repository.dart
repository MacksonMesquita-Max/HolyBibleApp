import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../application/ports/daily_verse_repository.dart';
import '../../domain/entities/daily_verse.dart';

class CachedDailyVerseRepository implements DailyVerseRepository {
  CachedDailyVerseRepository(
    this._remoteRepository, {
    SharedPreferencesAsync? preferences,
    DateTime Function()? clock,
  }) : _preferences = preferences ?? SharedPreferencesAsync(),
       _clock = clock ?? DateTime.now;

  static const Duration cacheDuration = Duration(hours: 24);
  static const String _verseKey = 'home.daily_verse.cache.v1';
  static const String _cachedAtKey = 'home.daily_verse.cached_at.v1';

  final DailyVerseRepository _remoteRepository;
  final SharedPreferencesAsync _preferences;
  final DateTime Function() _clock;
  Future<DailyVerse>? _inFlight;

  @override
  Future<DailyVerse> getDailyVerse() {
    return _inFlight ??= _loadOrFetch().whenComplete(() {
      _inFlight = null;
    });
  }

  Future<DailyVerse> _loadOrFetch() async {
    final cachedVerse = await _readCachedVerse();
    if (cachedVerse != null) return cachedVerse;

    final verse = await _remoteRepository.getDailyVerse();
    try {
      await _preferences.setString(_verseKey, jsonEncode(_toJson(verse)));
      await _preferences.setInt(_cachedAtKey, _clock().millisecondsSinceEpoch);
    } catch (_) {
      // A storage issue should not prevent displaying the fetched verse.
    }
    return verse;
  }

  Future<DailyVerse?> _readCachedVerse() async {
    try {
      final cachedAtMillis = await _preferences.getInt(_cachedAtKey);
      final cachedJson = await _preferences.getString(_verseKey);
      if (cachedAtMillis == null || cachedJson == null) return null;

      final cachedAt = DateTime.fromMillisecondsSinceEpoch(cachedAtMillis);
      final now = _clock();
      if (now.isBefore(cachedAt) || now.difference(cachedAt) >= cacheDuration) {
        return null;
      }

      final decoded = jsonDecode(cachedJson) as Map<String, dynamic>;
      return _fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Map<String, Object?> _toJson(DailyVerse verse) => {
    'bookId': verse.bookId,
    'bookName': verse.bookName,
    'chapter': verse.chapter,
    'verse': verse.verse,
    'text': verse.text,
    'translationId': verse.translationId,
    'translationName': verse.translationName,
  };

  DailyVerse _fromJson(Map<String, dynamic> json) {
    return DailyVerse(
      bookId: json['bookId'] as String,
      bookName: json['bookName'] as String,
      chapter: (json['chapter'] as num).toInt(),
      verse: (json['verse'] as num).toInt(),
      text: json['text'] as String,
      translationId: json['translationId'] as String,
      translationName: json['translationName'] as String,
    );
  }
}
