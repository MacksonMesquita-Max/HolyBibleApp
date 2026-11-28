class BibleBookModel {
  const BibleBookModel({required this.id, required this.name});

  factory BibleBookModel.fromJson(Map<String, dynamic> json) {
    return BibleBookModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  final String id;
  final String name;
}
