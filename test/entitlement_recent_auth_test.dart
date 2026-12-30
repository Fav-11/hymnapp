import 'package:flutter_test/flutter_test.dart';
import 'package:fsf_hymn/data/repositories/entitlement_repository.dart';

void main() {
  final now = DateTime(2026, 12, 29, 12);

  group('isRecentAuth', () {
    test('false when there is no recorded sign-in', () {
      expect(isRecentAuth(null, now: now), isFalse);
    });

    test('true within the window', () {
      final tenMinutesAgo = now.subtract(const Duration(minutes: 10));
      expect(isRecentAuth(tenMinutesAgo, now: now), isTrue);
    });

    test('false outside the window', () {
      final twentyMinutesAgo = now.subtract(const Duration(minutes: 20));
      expect(isRecentAuth(twentyMinutesAgo, now: now), isFalse);
    });

    test('false for a sign-in recorded in the future (clock skew)', () {
      expect(isRecentAuth(now.add(const Duration(minutes: 1)), now: now),
          isFalse);
    });

    test('boundary: exactly the window length passes', () {
      final exactlyWindow =
          now.subtract(EntitlementRepository.kRecentAuthWindow);
      expect(isRecentAuth(exactlyWindow, now: now), isTrue);
    });

    test('respects a custom window', () {
      final twoHoursAgo = now.subtract(const Duration(hours: 2));
      expect(
        isRecentAuth(twoHoursAgo, now: now, maxAge: const Duration(hours: 3)),
        isTrue,
      );
    });
  });
}
