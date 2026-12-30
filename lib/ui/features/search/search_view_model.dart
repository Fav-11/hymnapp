import 'package:flutter/foundation.dart';

import '../../../data/models/hymn.dart';
import '../../../data/repositories/hymn_repository.dart';

/// Holds the current search query and the matching hymns.
class SearchViewModel extends ChangeNotifier {
  SearchViewModel({required HymnRepository repository})
      : _repository = repository {
    // Realtime inserts re-run the current search without a manual refresh.
    _repository.addListener(_onHymnsChanged);
  }

  final HymnRepository _repository;

  String _query = '';
  List<Hymn> _results = const [];
  bool _isRefreshing = false;
  String? _refreshError;

  String get query => _query;
  List<Hymn> get results => _results;
  bool get isRefreshing => _isRefreshing;
  String? get refreshError => _refreshError;

  void updateQuery(String query) {
    _query = query;
    _results = query.trim().isEmpty
        ? const []
        : _repository.all.where((hymn) => hymn.matches(query)).toList();
    notifyListeners();
  }

  /// Pull-to-refresh: re-fetches the remote catalog and re-syncs numbering,
  /// then re-applies the current search query.
  Future<void> refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    _refreshError = null;
    notifyListeners();

    try {
      await _repository.refresh();
      _results = _query.trim().isEmpty
          ? const []
          : _repository.all.where((hymn) => hymn.matches(_query)).toList();
    } catch (e) {
      _refreshError = 'Refresh failed. Please check your connection and try again.';
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  void _onHymnsChanged() {
    _results = _query.trim().isEmpty
        ? const []
        : _repository.all.where((hymn) => hymn.matches(_query)).toList();
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.removeListener(_onHymnsChanged);
    super.dispose();
  }
}
