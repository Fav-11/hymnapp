import 'package:shared_preferences/shared_preferences.dart';

/// Persists assigned hymn numbers for remote (database-fetched) hymns
/// that do not have a hymn_number from the backend.
///
/// Key: 'remote_hymn_number.<title>' -> value: number (as string)
///
/// This ensures numbering is stable across app restarts and refreshes,
/// and newly uploaded hymns receive the next available number.
class RemoteHymnNumberStore {
  RemoteHymnNumberStore({SharedPreferences? prefs}) : _prefs = prefs;

  static const String _prefix = 'remote_hymn_number.';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _store() async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Ensures SharedPreferences is initialized before synchronous access.
  Future<void> init() async => _prefs ??= await SharedPreferences.getInstance();

  /// Returns the assigned number for a remote hymn title, or null if none assigned yet.
  Future<int?> getNumber(String title) async {
    final prefs = await _store();
    final key = _prefix + title;
    final value = prefs.getString(key);
    return value == null ? null : int.tryParse(value);
  }

  /// Assigns a number to a remote hymn title and persists it.
  Future<void> setNumber(String title, int number) async {
    final prefs = await _store();
    final key = _prefix + title;
    await prefs.setString(key, number.toString());
  }

  /// Returns all currently assigned remote hymn numbers.
  Future<Map<String, int>> getAllNumbers() async {
    final prefs = await _store();
    final result = <String, int>{};
    for (final key in prefs.getKeys()) {
      if (key.startsWith(_prefix)) {
        final title = key.substring(_prefix.length);
        final value = int.tryParse(prefs.getString(key) ?? '');
        if (value != null) result[title] = value;
      }
    }
    return result;
  }

  /// Synchronous version of getAllNumbers for use during assignment.
  /// Returns an empty map if SharedPreferences is not yet initialized.
  Map<String, int> getAllNumbersSync() {
    if (_prefs == null) return {};
    final result = <String, int>{};
    for (final key in _prefs!.getKeys()) {
      if (key.startsWith(_prefix)) {
        final title = key.substring(_prefix.length);
        final value = int.tryParse(_prefs!.getString(key) ?? '');
        if (value != null) result[title] = value;
      }
    }
    return result;
  }

  /// Synchronous version of setNumber for use during assignment.
  /// No-ops if SharedPreferences is not yet initialized.
  void setNumberSync(String title, int number) {
    if (_prefs == null) return;
    final key = _prefix + title;
    _prefs!.setString(key, number.toString());
  }
}
