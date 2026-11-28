enum BibleTestament { oldTestament, newTestament }

class BibleBook {
  const BibleBook({
    required this.id,
    required this.name,
    required this.apiName,
    required this.testament,
  });

  final String id;
  final String name;
  final String apiName;
  final BibleTestament testament;
}
