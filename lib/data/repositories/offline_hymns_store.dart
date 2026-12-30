import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/hymn.dart';

/// Stores explicitly saved offline hymns in one versioned JSON file in the
/// app's private documents directory.
///
/// This file is storage only — it is never treated as proof of payment. The
/// server decides entitlement (see [EntitlementRepository]). The storage is
/// kept modular so it can later move to SQLite without changing callers.
class OfflineHymnsStore {
  OfflineHymnsStore({Future<Directory> Function()? documentsDir})
      : _documentsDir = documentsDir ?? getApplicationDocumentsDirectory;

  static const int kSchemaVersion = 1;
  static const String _fileName = 'fsfhymn_offline_hymns.json';

  final Future<Directory> Function() _documentsDir;

  List<Hymn> _hymns = [];
  bool _isLoaded = false;
  int _totalBytes = 0;

  bool get isLoaded => _isLoaded;

  /// The saved hymns, bundled copy first-saved first.
  List<Hymn> get hymns => List.unmodifiable(_hymns);

  /// Approximate size of the offline library file in bytes.
  int get totalBytes => _totalBytes;

  Future<File> _file() async {
    final dir = await _documentsDir();
    return File('${dir.path}/$_fileName');
  }

  /// Reads the library from disk. A missing or unreadable file starts empty.
  Future<void> load() async {
    try {
      final file = await _file();
      if (await file.exists()) {
        _totalBytes = await file.length();
        final data = jsonDecode(await file.readAsString());
        if (data is Map && data['schema_version'] == kSchemaVersion) {
          _hymns = [
            for (final item in (data['hymns'] as List? ?? const []))
              Hymn(
                title: (item['title'] ?? '') as String,
                lyrics: (item['lyrics'] ?? '') as String,
                number: item['number'] as int?,
              ),
          ]..removeWhere((hymn) => hymn.title.isEmpty);
        } else {
          // Unknown schema version: do not guess, start empty.
          _hymns = [];
        }
      }
    } catch (_) {
      // Corrupt or unreadable file: start empty rather than crash.
      _hymns = [];
    }
    _isLoaded = true;
  }

  /// True when a hymn with this title is already saved offline.
  bool contains(String title) => _hymns.any((hymn) => hymn.title == title);

  /// Saves [hymn] offline. Duplicate titles overwrite the stored copy, so a
  /// hymn can never appear twice. Returns true when the write succeeded.
  Future<bool> save(Hymn hymn) async {
    _hymns.removeWhere((existing) => existing.title == hymn.title);
    _hymns.add(hymn);
    return _write();
  }

  /// Removes a hymn from the offline library.
  Future<bool> remove(String title) async {
    _hymns.removeWhere((existing) => existing.title == title);
    return _write();
  }

  /// Removes every saved offline hymn.
  Future<bool> clear() async {
    _hymns.clear();
    return _write();
  }

  /// Atomic write: to a temp file first, then rename over the real file, so
  /// an interrupted write never corrupts the library.
  Future<bool> _write() async {
    try {
      final file = await _file();
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(jsonEncode({
        'schema_version': kSchemaVersion,
        'hymns': [
          for (final hymn in _hymns)
            {
              'title': hymn.title,
              'lyrics': hymn.lyrics,
              'number': hymn.number,
            },
        ],
      }));
      await temp.rename(file.path);
      _totalBytes = await file.length();
      return true;
    } catch (_) {
      return false;
    }
  }
}
