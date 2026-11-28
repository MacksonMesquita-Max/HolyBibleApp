import '../../domain/entities/bible_book.dart';
import '../models/bible_book_model.dart';

const Set<String> _oldTestamentBookIds = {
  'GEN',
  'EXO',
  'LEV',
  'NUM',
  'DEU',
  'JOS',
  'JDG',
  'RUT',
  '1SA',
  '2SA',
  '1KI',
  '2KI',
  '1CH',
  '2CH',
  'EZR',
  'NEH',
  'EST',
  'JOB',
  'PSA',
  'PRO',
  'ECC',
  'SNG',
  'ISA',
  'JER',
  'LAM',
  'EZK',
  'DAN',
  'HOS',
  'JOL',
  'AMO',
  'OBA',
  'JON',
  'MIC',
  'NAM',
  'HAB',
  'ZEP',
  'HAG',
  'ZEC',
  'MAL',
};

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
    final testament = _testamentForId(id);

    return BibleBook(id: id, name: name, testament: testament);
  }
}

BibleTestament _testamentForId(String id) {
  if (_oldTestamentBookIds.contains(id)) {
    return BibleTestament.oldTestament;
  }

  if (_newTestamentBookIds.contains(id)) {
    return BibleTestament.newTestament;
  }

  throw FormatException('ID de livro bíblico não reconhecido: "$id".');
}
