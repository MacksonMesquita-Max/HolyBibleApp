class SavedHymn {
  const SavedHymn({required this.number, required this.title});

  final int number;
  final String title;

  String get key => number.toString();
}
