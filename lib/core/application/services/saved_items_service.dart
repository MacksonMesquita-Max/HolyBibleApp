import '../../domain/entities/saved_bible_verse.dart';
import '../../domain/entities/saved_hymn.dart';
import '../../domain/repositories/saved_items_repository.dart';

class SavedItemsService {
  SavedItemsService(this._repository);

  final SavedItemsRepository _repository;
  late final Future<void> _ready = _load();
  List<SavedBibleVerse> _verses = [];
  List<SavedHymn> _hymns = [];
  List<SavedBibleVerse> _pendingVerses = [];
  SavedHymn? _pendingHymn;

  Future<void> _load() async {
    final savedVerses = await _repository.getSavedVerses();
    final savedHymns = await _repository.getSavedHymns();
    _verses = List.of(savedVerses);
    _hymns = List.of(savedHymns);
  }

  Future<List<SavedBibleVerse>> getSavedVerses() async {
    await _ready;
    return List.unmodifiable(_verses);
  }

  Future<List<SavedHymn>> getSavedHymns() async {
    await _ready;
    return List.unmodifiable(_hymns);
  }

  Future<void> clearSavedItems() async {
    await _ready;
    await _repository.clearSavedItems();
    _verses = [];
    _hymns = [];
    clearPendingSelection();
  }

  Future<bool> isVerseSaved(SavedBibleVerse verse) async {
    await _ready;
    return _verses.any((saved) => saved.key == verse.key);
  }

  Future<bool> isHymnSaved(SavedHymn hymn) async {
    await _ready;
    return _hymns.any((saved) => saved.key == hymn.key);
  }

  Future<void> saveVerse(SavedBibleVerse verse) async {
    await _ready;
    if (_verses.any((saved) => saved.key == verse.key)) return;

    final previous = _verses;
    _verses = [..._verses, verse];
    try {
      await _repository.saveVerses(List.unmodifiable(_verses));
    } catch (_) {
      _verses = previous;
      rethrow;
    }
  }

  Future<bool> toggleVerse(SavedBibleVerse verse) async {
    await _ready;
    final index = _verses.indexWhere((saved) => saved.key == verse.key);
    final previous = _verses;
    final isSaved = index == -1;
    _verses = List.of(_verses);
    if (isSaved) {
      _verses.add(verse);
    } else {
      _verses.removeAt(index);
    }
    try {
      await _repository.saveVerses(List.unmodifiable(_verses));
    } catch (_) {
      _verses = previous;
      rethrow;
    }
    return isSaved;
  }

  Future<void> saveHymn(SavedHymn hymn) async {
    await _ready;
    if (_hymns.any((saved) => saved.key == hymn.key)) return;

    final previous = _hymns;
    _hymns = [..._hymns, hymn];
    try {
      await _repository.saveHymns(List.unmodifiable(_hymns));
    } catch (_) {
      _hymns = previous;
      rethrow;
    }
  }

  Future<bool> toggleHymn(SavedHymn hymn) async {
    await _ready;
    final index = _hymns.indexWhere((saved) => saved.key == hymn.key);
    final previous = _hymns;
    final isSaved = index == -1;
    _hymns = List.of(_hymns);
    if (isSaved) {
      _hymns.add(hymn);
    } else {
      _hymns.removeAt(index);
    }
    try {
      await _repository.saveHymns(List.unmodifiable(_hymns));
    } catch (_) {
      _hymns = previous;
      rethrow;
    }
    return isSaved;
  }

  void stageVerses(Iterable<SavedBibleVerse> verses) {
    _pendingHymn = null;
    _pendingVerses = List.of(verses);
  }

  void stageHymn(SavedHymn? hymn) {
    _pendingVerses = [];
    _pendingHymn = hymn;
  }

  void clearPendingSelection() {
    _pendingVerses = [];
    _pendingHymn = null;
  }

  Future<int> savePendingSelection() async {
    await _ready;
    final hymn = _pendingHymn;
    if (hymn != null) {
      final alreadySaved = await isHymnSaved(hymn);
      await saveHymn(hymn);
      _pendingHymn = null;
      return alreadySaved ? 0 : 1;
    }

    final verses = List.of(_pendingVerses);
    var savedCount = 0;
    for (final verse in verses) {
      if (!await isVerseSaved(verse)) {
        await saveVerse(verse);
        savedCount++;
      }
    }
    _pendingVerses = [];
    return savedCount;
  }
}
