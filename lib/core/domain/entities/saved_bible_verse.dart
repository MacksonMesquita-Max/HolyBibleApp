class SavedBibleVerse {
  const SavedBibleVerse({
    required this.bookId,
    required this.bookName,
    required this.chapter,
    required this.verse,
    this.translationId,
  });

  final String bookId;
  final String bookName;
  final int chapter;
  final int verse;
  final String? translationId;

  String get reference => '$bookName $chapter:$verse';

  String get chapterReference => '$bookName $chapter';

  String get key =>
      '${bookName.toLowerCase()}|$chapter|$verse|${translationId ?? ''}';
}
