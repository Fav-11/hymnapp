import 'package:shared_preferences/shared_preferences.dart';

/// Persists the list of saved hymn titles in shared preferences.
class SavedHymnsRepository {
  SavedHymnsRepository({SharedPreferences? prefs}) : _prefs = prefs;

  static const String _key = 'fsfhymn.saved_hymns';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _store() async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Loads the saved hymn titles.
  Future<Set<String>> load() async {
    final prefs = await _store();
    return (prefs.getStringList(_key) ?? const []).toSet();
  }

  /// Saves the full set and returns it.
  Future<Set<String>> save(Set<String> titles) async {
    final prefs = await _store();
    await prefs.setStringList(_key, titles.toList());
    return titles;
  }
}
