import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/hymn.dart';

/// Raw access to the remote hymn catalog in Supabase.
///
/// Returns an empty list when the catalog is unreachable; the repository
/// decides how to present that state.
class HymnService {
  HymnService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  StreamSubscription? _realtimeSubscription;

  /// Converts one raw database record into a [Hymn], or null when it has
  /// no usable title.
  Hymn? _hymnFromRecord(Map<String, dynamic> record) {
    final title = (record['title'] ?? '') as String;
    if (title.isEmpty) return null;
    return Hymn(
      title: title,
      lyrics: (record['lyrics'] ?? '') as String,
      number: record['hymn_number'] == null
          ? null
          : int.tryParse('${record['hymn_number']}'),
    );
  }

  Future<List<Hymn>> fetchHymns() async {
    try {
      final response =
          await _client.from('hymns').select('title, lyrics, hymn_number');
      return (response as List)
          .map<Hymn?>(
              (item) => _hymnFromRecord(Map<String, dynamic>.from(item)))
          .whereType<Hymn>()
          .toList();
    } catch (_) {
      // Catalog unreachable (typically offline): empty list, not an error.
      return const [];
    }
  }

  /// Subscribes to inserts on the `hymns` table via Supabase Realtime.
  /// Calls [onInsert] with each newly added hymn.
  ///
  /// The `hymns` table has no `id` column, so `title` is the realtime key.
  /// This matches [Hymn.id], which is also the title.
  void onHymnInsert(void Function(Hymn newHymn) onInsert) {
    _realtimeSubscription = _client
        .from('hymns')
        .stream(primaryKey: ['title']).listen((event) {
      for (final record in event) {
        final hymn = _hymnFromRecord(Map<String, dynamic>.from(record));
        if (hymn != null) onInsert(hymn);
      }
    });
  }

  /// Disposes the Realtime subscription.
  void disposeRealtime() {
    _realtimeSubscription?.cancel();
    _realtimeSubscription = null;
  }
}
