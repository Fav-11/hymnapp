import 'package:flutter/foundation.dart';

import '../../../data/repositories/saved_hymns_repository.dart';

/// Tracks which hymns are saved, backed by shared preferences.
class SavedViewModel extends ChangeNotifier {
  SavedViewModel({required SavedHymnsRepository repository})
      : _repository = repository;

  final SavedHymnsRepository _repository;

  Set<String> _savedTitles = {};
  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;
  Set<String> get savedTitles => _savedTitles;

  Future<void> load() async {
    _savedTitles = await _repository.load();
    _isLoaded = true;
    notifyListeners();
  }

  bool isSaved(String hymnId) => _savedTitles.contains(hymnId);

  Future<void> toggle(String hymnId) async {
    final next = Set<String>.from(_savedTitles);
    if (!next.remove(hymnId)) next.add(hymnId);
    _savedTitles = await _repository.save(next);
    notifyListeners();
  }
}
