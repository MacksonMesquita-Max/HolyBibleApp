import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/features/bible_screen/data/mappers/bible_book_mapper.dart';
import 'package:verbum/features/bible_screen/data/models/bible_book_model.dart';
import 'package:verbum/features/bible_screen/domain/entities/bible_book.dart';

void main() {
  test('classifica corretamente os IDs conhecidos dos testamentos', () {
    const oldTestamentBook = BibleBookModel(id: 'GEN', name: 'Genesis');
    const newTestamentBook = BibleBookModel(id: 'MAT', name: 'Matthew');

    expect(oldTestamentBook.toEntity().testament, BibleTestament.oldTestament);
    expect(newTestamentBook.toEntity().testament, BibleTestament.newTestament);
  });

  test('rejeita IDs de livros que não conhece', () {
    const unknownBook = BibleBookModel(id: 'UNKNOWN', name: 'Unknown');

    expect(unknownBook.toEntity, throwsFormatException);
  });
}
