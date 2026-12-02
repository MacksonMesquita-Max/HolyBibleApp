import '../../core/application/services/saved_items_service.dart';
import '../../core/domain/entities/saved_bible_verse.dart';
import '../../core/domain/entities/saved_hymn.dart';
import 'presentation/pages/saved_hymns_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/saved_verses_page.dart';

class LibraryScreenModule {
  LibraryScreenModule._(this._savedItemsService);

  factory LibraryScreenModule.create(SavedItemsService savedItemsService) {
    return LibraryScreenModule._(savedItemsService);
  }

  final SavedItemsService _savedItemsService;

  LibraryPage buildLibraryPage({
    required Future<void> Function() onOpenSavedHymns,
    required Future<void> Function() onOpenSavedVerses,
    required Future<void> Function() onSignOut,
  }) {
    return LibraryPage(
      savedItemsService: _savedItemsService,
      onOpenSavedHymns: onOpenSavedHymns,
      onOpenSavedVerses: onOpenSavedVerses,
      onSignOut: onSignOut,
    );
  }

  SavedHymnsPage buildSavedHymnsPage({
    required void Function(SavedHymn hymn) onOpenHymn,
  }) {
    return SavedHymnsPage(
      savedItemsService: _savedItemsService,
      onOpenHymn: onOpenHymn,
    );
  }

  SavedVersesPage buildSavedVersesPage({
    required void Function(SavedBibleVerse verse) onOpenVerse,
  }) {
    return SavedVersesPage(
      savedItemsService: _savedItemsService,
      onOpenVerse: onOpenVerse,
    );
  }

  Future<int> savePendingSelection() {
    return _savedItemsService.savePendingSelection();
  }

  Future<void> clearSavedItems() {
    return _savedItemsService.clearSavedItems();
  }
}
