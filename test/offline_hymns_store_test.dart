import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fsf_hymn/data/models/hymn.dart';
import 'package:fsf_hymn/data/repositories/offline_hymns_store.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('fsfhymn_test');
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  OfflineHymnsStore buildStore() =>
      OfflineHymnsStore(documentsDir: () async => tempDir);

  test('save, remove and clear persist to disk', () async {
    final store = buildStore();
    await store.load();
    expect(store.hymns, isEmpty);

    expect(
      await store.save(const Hymn(title: 'Amazing Grace', lyrics: '…')),
      isTrue,
    );
    expect(
      await store.save(const Hymn(title: 'Trust and Obey', lyrics: '…')),
      isTrue,
    );
    expect(store.contains('Amazing Grace'), isTrue);
    expect(store.totalBytes, greaterThan(0));

    // A fresh store reads the same data back.
    final reloaded = buildStore();
    await reloaded.load();
    expect(reloaded.hymns.map((h) => h.title),
        containsAll(['Amazing Grace', 'Trust and Obey']));

    // Removing one hymn keeps the other.
    expect(await reloaded.remove('Amazing Grace'), isTrue);
    expect(reloaded.contains('Amazing Grace'), isFalse);
    expect(reloaded.contains('Trust and Obey'), isTrue);

    // Clear removes everything and the file reflects it.
    expect(await reloaded.clear(), isTrue);
    expect(reloaded.hymns, isEmpty);
    expect(reloaded.contains('Trust and Obey'), isFalse);

    final reloadedAgain = buildStore();
    await reloadedAgain.load();
    expect(reloadedAgain.hymns, isEmpty);
  });

  test('clear on an empty store succeeds and writes an empty library',
      () async {
    final store = buildStore();
    await store.load();
    expect(await store.clear(), isTrue);
    expect(store.hymns, isEmpty);
  });
}
