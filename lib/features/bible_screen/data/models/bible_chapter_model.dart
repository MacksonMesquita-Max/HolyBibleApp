class BibleChapterModel {
  const BibleChapterModel({required this.number});

  factory BibleChapterModel.fromJson(Map<String, dynamic> json) {
    return BibleChapterModel(number: (json['chapter'] as num?)?.toInt() ?? 0);
  }

  final int number;
}
