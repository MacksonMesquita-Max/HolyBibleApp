import '../../domain/entities/bible_book.dart';
import '../models/bible_book_model.dart';

const Set<String> _newTestamentBookIds = {
  'MAT',
  'MRK',
  'LUK',
  'JHN',
  'ACT',
  'ROM',
  '1CO',
  '2CO',
  'GAL',
  'EPH',
  'PHP',
  'COL',
  '1TH',
  '2TH',
  '1TI',
  '2TI',
  'TIT',
  'PHM',
  'HEB',
  'JAS',
  '1PE',
  '2PE',
  '1JN',
  '2JN',
  '3JN',
  'JUD',
  'REV',
};

extension BibleBookModelMapper on BibleBookModel {
  BibleBook toEntity() {
    final testament = switch (_newTestamentBookIds.contains(id)) {
      true => BibleTestament.newTestament,
      false => BibleTestament.oldTestament,
    };

    return BibleBook(id: id, name: name, apiName: name, testament: testament);
  }
}
