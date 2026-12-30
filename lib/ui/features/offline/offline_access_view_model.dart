import 'package:flutter/foundation.dart';

import '../../../data/models/hymn.dart';
import '../../../data/repositories/entitlement_repository.dart';
import '../../../data/repositories/offline_hymns_store.dart';

/// Glues the offline hymn store and the entitlement together for the UI.
class OfflineAccessViewModel extends ChangeNotifier {
  OfflineAccessViewModel({required this.store, required this.entitlements});

  final OfflineHymnsStore store;
  final EntitlementRepository entitlements;

  String? _savingTitle;
  String? _error;

  bool get isLoaded => store.isLoaded;
  bool get isPaid => entitlements.isPaid;
  bool get isChecking => entitlements.isChecking;
  bool get isSaving => _savingTitle != null;
  List<Hymn> get hymns => store.hymns;
  int get totalBytes => store.totalBytes;
  String? get error => _error;

  Future<void> load() async {
    await store.load();
    notifyListeners();
  }

  bool isSavedOffline(String title) => store.contains(title);

  /// Saves [hymn] offline. Only allowed when the entitlement is paid.
  Future<bool> save(Hymn hymn) async {
    if (!entitlements.isPaid) return false;
    _savingTitle = hymn.title;
    _error = null;
    notifyListeners();
    final ok = await store.save(hymn);
    _savingTitle = null;
    if (!ok) {
      _error = 'Could not save this hymn. Check your storage space.';
    }
    notifyListeners();
    return ok;
  }

  Future<void> remove(String title) async {
    await store.remove(title);
    notifyListeners();
  }

  /// Removes every saved offline hymn.
  Future<void> clearAll() async {
    await store.clear();
    notifyListeners();
  }

  /// Re-checks the entitlement with the server (called on app resume and
  /// after returning from the payment page).
  Future<bool> refreshEntitlement() async {
    final active = await entitlements.refreshFromServer();
    notifyListeners();
    return active;
  }
}
