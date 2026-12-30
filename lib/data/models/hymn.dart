/// A hymn in the collection.
///
/// [number] may be null when the catalog does not provide one. The app never
/// invents numbers for remote hymns; only the bundled local collection is
/// numbered, by its order in that collection.
class Hymn {
  const Hymn({required this.title, required this.lyrics, this.number});

  /// Stable identity used for saving and lookup.
  String get id => title;

  final int? number;
  final String title;
  final String lyrics;

  /// One-line display, e.g. "12 · Trust and Obey".
  String get listLabel =>
      number == null ? title : '$number · $title';

  /// True when the query matches title, number, or lyric text.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (title.toLowerCase().contains(q)) return true;
    if (number != null && '$number'.contains(q)) return true;
    return lyrics.toLowerCase().contains(q);
  }
}
