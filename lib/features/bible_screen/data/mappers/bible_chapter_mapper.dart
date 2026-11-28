import '../../domain/entities/bible_chapter.dart';
import '../models/bible_chapter_model.dart';

extension BibleChapterModelMapper on BibleChapterModel {
  BibleChapter toEntity() => BibleChapter(number: number);
}
