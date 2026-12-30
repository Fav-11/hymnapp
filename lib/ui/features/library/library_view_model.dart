import 'package:flutter/foundation.dart';

import '../../../data/models/hymn.dart';
import '../../../data/repositories/hymn_repository.dart';

/// Loads the hymn collection and exposes it to the library screen.
class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel({required HymnRepository repository})
      : _repository = repository {
    // Realtime inserts update the list without a manual refresh.
    _repository.addListener(_onHymnsChanged);
  }

  final HymnRepository _repository;

  List<Hymn> _hymns = const [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _refreshError;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  List<Hymn> get hymns => _hymns;
  String? get refreshError => _refreshError;
  bool get isEmpty => !_isLoading && _hymns.isEmpty;

  /// Loads local hymns at once, then merges the remote catalog when ready.
  Future<void> load() async {
    _hymns = _repository.all;
    _isLoading = _hymns.isEmpty;
    _refreshError = null;
    notifyListeners();

    final merged = await _repository.loadAll();
    _hymns = merged;
    _isLoading = false;
    notifyListeners();
  }

  void _onHymnsChanged() {
    _hymns = _repository.all;
    _isLoading = false;
    notifyListeners();
  }

  /// Pull-to-refresh: re-fetches the remote catalog and re-syncs numbering.
  /// Preserves local hymns and previously assigned remote numbers.
  Future<void> refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    _refreshError = null;
    notifyListeners();

    try {
      final merged = await _repository.refresh();
      _hymns = merged;
    } catch (e) {
      _refreshError = 'Refresh failed. Please check your connection and try again.';
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _repository.removeListener(_onHymnsChanged);
    super.dispose();
  }
}
