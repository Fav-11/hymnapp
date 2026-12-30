import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/paystack_service.dart';

/// Tracks the user's offline-access entitlement.
///
/// The server is the only source of truth. This repository keeps a local
/// record so a paid user can keep saving while briefly offline, but that
/// record expires after [kLocalValidity] and is never proof of payment.
/// The product is `fsf_hymn_offline_access`: one-time ₦500.
class EntitlementRepository extends ChangeNotifier {
  /// How long the local record stays trusted without a server check.
  static const Duration kLocalValidity = Duration(days: 30);
  static const String _cacheKey = 'fsfhymn.entitlement';
  static const String _lastSignInKey = 'fsfhymn.last_sign_in_at_ms';

  /// How recent a magic-link sign-in must be for a sensitive action (such
  /// as account deletion) to proceed without a fresh verification link.
  static const Duration kRecentAuthWindow = Duration(minutes: 15);

  final PaystackService _paystack;

  bool _activeLocally = false;
  DateTime? _lastVerifiedAt;
  DateTime? _lastSignInAt;
  bool _isChecking = false;

  EntitlementRepository({PaystackService? paystackService})
      : _paystack = paystackService ?? PaystackService() {
    // Record when the user last proved control of their email (a consumed
    // magic link always creates a new session and emits SIGNED_IN; a
    // restored session on app start emits INITIAL_SESSION instead, so
    // restarts never fake recency). Used for the account-deletion check.
    Supabase.instance.client.auth.onAuthStateChange.listen(_onAuthState);
  }

  void _onAuthState(AuthState state) {
    if (state.event == AuthChangeEvent.signedIn) {
      _lastSignInAt = DateTime.now();
      _persistLastSignIn();
      notifyListeners();
    } else if (state.event == AuthChangeEvent.signedOut) {
      _lastSignInAt = null;
      _persistLastSignIn();
      notifyListeners();
    }
  }

  bool get isChecking => _isChecking;

  /// True when the local record says active and is still within its
  /// re-verification window.
  bool get isPaid {
    if (!_activeLocally) return false;
    final verified = _lastVerifiedAt;
    if (verified == null) return false;
    return DateTime.now().difference(verified) <= kLocalValidity;
  }

  /// True when the user has a Supabase session (signed in by magic link).
  bool get isSignedIn => Supabase.instance.client.auth.currentSession != null;

  /// Starts the ₦500 checkout with the current session. Returns the Paystack
  /// hosted payment page URL, or null when not signed in or the request
  /// failed.
  Future<String?> startCheckout() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) return null;
    return _paystack.startCheckout(session.accessToken);
  }

  /// Reads the cached entitlement record and last sign-in time from
  /// shared preferences.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw != null) {
        final data = jsonDecode(raw);
        _activeLocally = data['active'] == true;
        final ms = data['last_verified_at_ms'];
        _lastVerifiedAt = ms == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(ms as int);
      }
      final signInMs = prefs.getInt(_lastSignInKey);
      _lastSignInAt = signInMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(signInMs);
    } catch (_) {
      // Bad cache: treat as unpaid; a server check will correct it.
      _activeLocally = false;
    }
    notifyListeners();
  }

  /// True when the user completed a magic-link sign-in recently enough
  /// that no fresh verification is needed for a sensitive action.
  /// [isRecentAuth] is the check; this supplies the recorded time.
  bool get hasRecentSignIn => isRecentAuth(_lastSignInAt);

  /// Asks the server whether the signed-in user has an active entitlement.
  /// Returns true when active. When the network fails, the cached value
  /// within its window keeps working.
  Future<bool> refreshFromServer() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      // Signed out: no identity, so no entitlement.
      _activeLocally = false;
      _lastVerifiedAt = null;
      _lastSignInAt = null;
      await _persist();
      await _persistLastSignIn();
      notifyListeners();
      return false;
    }

    _isChecking = true;
    notifyListeners();
    try {
      final active = await _paystack.checkEntitlement(session.accessToken);
      _activeLocally = active;
      _lastVerifiedAt = DateTime.now();
      await _persist();
      return active;
    } catch (_) {
      return isPaid;
    } finally {
      _isChecking = false;
      notifyListeners();
    }
  }

  /// Clears the cached entitlement record, for example on sign-out or
  /// account deletion. The server stays the source of truth; this only
  /// wipes the local copy.
  Future<void> clearLocal() async {
    _activeLocally = false;
    _lastVerifiedAt = null;
    _lastSignInAt = null;
    await _persist();
    await _persistLastSignIn();
    notifyListeners();
  }

  Future<void> _persistLastSignIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ms = _lastSignInAt?.millisecondsSinceEpoch;
      if (ms == null) {
        await prefs.remove(_lastSignInKey);
      } else {
        await prefs.setInt(_lastSignInKey, ms);
      }
    } catch (_) {
      // Cache write failures are not fatal.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_activeLocally) {
        await prefs.setString(_cacheKey, jsonEncode({
          'active': true,
          'last_verified_at_ms': _lastVerifiedAt?.millisecondsSinceEpoch,
        }));
      } else {
        await prefs.remove(_cacheKey);
      }
    } catch (_) {
      // Cache write failures are not fatal; the server stays authoritative.
    }
  }
}

/// True when [lastSignInAt] — the moment the user last consumed a
/// magic-link sign-in — is within [maxAge] of [now].
///
/// Used to require recent authentication before a sensitive action such as
/// account deletion. A consumed magic link always creates a new session,
/// so this reflects real identity proof, not an automatic token refresh.
bool isRecentAuth(
  DateTime? lastSignInAt, {
  DateTime? now,
  Duration maxAge = EntitlementRepository.kRecentAuthWindow,
}) {
  if (lastSignInAt == null) return false;
  final reference = now ?? DateTime.now();
  if (lastSignInAt.isAfter(reference)) return false;
  return reference.difference(lastSignInAt) <= maxAge;
}
