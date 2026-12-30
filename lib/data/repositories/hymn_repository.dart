import 'dart:ui' show VoidCallback;

import '../local_hymns.dart';
import '../models/hymn.dart';
import '../services/hymn_service.dart';
import 'remote_hymn_number_store.dart';

/// Single source of truth for the hymn collection.
///
/// The bundled local collection is always available offline. When a remote
/// catalog is reachable, its hymns are appended after the local ones.
/// Duplicate titles are dropped, keeping the first occurrence.
///
/// Remote hymns without a backend hymn_number receive a sequential number
/// starting after the last local hymn number. Assignments are persisted so
/// numbering stays stable across restarts and refreshes.
///
/// The repository listens to Supabase Realtime inserts on the `hymns` table
/// so that newly added hymns appear in the app without a manual pull-to-refresh.
/// The subscription starts after the first catalog load. View models subscribe
/// with plain [VoidCallback] listeners via [addListener].
class HymnRepository {
  HymnRepository({
    HymnService? service,
    RemoteHymnNumberStore? numberStore,
  })  : _service = service ?? HymnService(),
        _numberStore = numberStore ?? RemoteHymnNumberStore();

  final HymnService _service;
  final RemoteHymnNumberStore _numberStore;

  final List<VoidCallback> _listeners = [];
  bool _isSubscribed = false;

  void addListener(VoidCallback listener) => _listeners.add(listener);

  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  void _notify() {
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }

  /// Local hymns, numbered by their order in the bundled collection.
  final List<Hymn> _local = [
    for (var i = 0; i < kLocalHymns.length; i++)
      Hymn(
        number: i + 1,
        title: kLocalHymns[i]['title'] ?? '',
        lyrics: kLocalHymns[i]['lyrics'] ?? '',
      ),
  ];

  List<Hymn> _remote = [];
  bool _isRemoteLoaded = false;

  /// All hymns: local first, then remote once loaded.
  List<Hymn> get all => _isRemoteLoaded
      ? [
          ..._local,
          ..._remote.where(
              (remote) => !_local.any((local) => local.title == remote.title)),
        ]
      : List.of(_local);

  /// Loads the remote catalog once and merges it, then starts the realtime
  /// subscription. Safe to call again.
  Future<List<Hymn>> loadAll() async {
    await _numberStore.init();
    _remote = await _service.fetchHymns();
    _isRemoteLoaded = true;
    _assignRemoteNumbers();
    _subscribeToNewHymns();
    _notify();
    return all;
  }

  /// Refreshes the remote catalog and re-syncs numbering.
  /// Preserves previously assigned numbers for known remote hymns.
  Future<List<Hymn>> refresh() async {
    await _numberStore.init();
    _remote = await _service.fetchHymns();
    _isRemoteLoaded = true;
    _assignRemoteNumbers();
    _notify();
    return all;
  }

  /// Assigns sequential numbers to remote hymns missing one.
  /// Uses persisted assignments where they exist.
  void _assignRemoteNumbers() {
    final assignedNumbers = _numberStore.getAllNumbersSync();
    final usedNumbers = _collectUsedNumbers(assignedNumbers);
    _remote = [
      for (final remote in _remote)
        _assignNumber(remote, usedNumbers, assignedNumbers),
    ];
  }

  /// Numbers taken by local hymns, backend numbers, and persisted
  /// assignments.
  Set<int> _collectUsedNumbers(Map<String, int> assignedNumbers) {
    return {
      for (var i = 1; i <= _local.length; i++) i,
      for (final remote in _remote)
        if (remote.number != null) remote.number!,
      ...assignedNumbers.values,
    };
  }

  /// Returns [hymn] with a number: its own, a persisted assignment, or the
  /// next free number. Persists any new assignment.
  Hymn _assignNumber(
    Hymn hymn,
    Set<int> usedNumbers,
    Map<String, int> assignedNumbers,
  ) {
    if (hymn.number != null) return hymn;

    final existing = assignedNumbers[hymn.title];
    if (existing != null) {
      usedNumbers.add(existing);
      return Hymn(
        number: existing,
        title: hymn.title,
        lyrics: hymn.lyrics,
      );
    }

    var nextNumber = _local.length + 1;
    while (usedNumbers.contains(nextNumber)) {
      nextNumber++;
    }
    usedNumbers.add(nextNumber);
    _numberStore.setNumberSync(hymn.title, nextNumber);
    return Hymn(
      number: nextNumber,
      title: hymn.title,
      lyrics: hymn.lyrics,
    );
  }

  /// Subscribes to Supabase Realtime inserts on the `hymns` table, once,
  /// after the first catalog load. When a new hymn is added to the backend,
  /// it is inserted into the remote list and the UI is updated automatically.
  void _subscribeToNewHymns() {
    if (_isSubscribed) return;
    _isSubscribed = true;
    _service.onHymnInsert(_handleNewHymn);
  }

  void _handleNewHymn(Hymn newHymn) {
    // Skip if this hymn already exists (by title, the realtime key).
    final alreadyExists = _remote.any((hymn) => hymn.title == newHymn.title) ||
        _local.any((hymn) => hymn.title == newHymn.title);
    if (alreadyExists) return;

    final assignedNumbers = _numberStore.getAllNumbersSync();
    final usedNumbers = _collectUsedNumbers(assignedNumbers);
    _remote.add(_assignNumber(newHymn, usedNumbers, assignedNumbers));
    _notify();
  }

  Hymn? byId(String id) {
    for (final hymn in all) {
      if (hymn.id == id) return hymn;
    }
    return null;
  }

  void dispose() {
    _service.disposeRealtime();
  }
}
