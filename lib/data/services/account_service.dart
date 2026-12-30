import 'dart:convert';
import 'dart:io';

import 'paystack_service.dart';

/// Outcome of an account-deletion request.
enum AccountDeletionStatus {
  /// The account was deleted (or had already been deleted by an earlier
  /// attempt). The local session is dead either way.
  deleted,

  /// The access token was rejected. Either the session expired or the
  /// account was already deleted. The client should re-verify or sign out.
  unauthorized,

  /// The request never reached the Worker (offline, timeout).
  networkError,

  /// The Worker rejected the request or a backend step failed. Safe to
  /// retry: the backend steps are idempotent and fail closed.
  failed,
}

/// Talks to the payment Cloudflare Worker's account-deletion endpoint.
///
/// Deletion is a server-side operation: the Worker verifies the caller's
/// identity from the Supabase access token, revokes the entitlement,
/// archives the payment records and deletes the auth user with the
/// service-role key. This class only ever sends the user's own token —
/// never a user id, and never any secret.
class AccountService {
  AccountService({
    HttpClient? client,
    String? baseUrl,
    Duration connectionTimeout = const Duration(seconds: 15),
  })  : _client = client ??
            (HttpClient()..connectionTimeout = connectionTimeout),
        _baseUrl = baseUrl ?? PaystackService.kWorkerBaseUrl;

  final HttpClient _client;
  final String _baseUrl;

  /// Requests deletion of the account that owns [accessToken].
  /// Never throws: network failures map to [AccountDeletionStatus.networkError].
  Future<AccountDeletionStatus> deleteAccount(String accessToken) async {
    try {
      final request = await _client.openUrl(
        'POST',
        Uri.parse('$_baseUrl/account/delete'),
      );
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $accessToken');
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      final response = await request.close();
      await response.transform(utf8.decoder).join();
      switch (response.statusCode) {
        case 200:
          return AccountDeletionStatus.deleted;
        case 401:
          return AccountDeletionStatus.unauthorized;
        default:
          return AccountDeletionStatus.failed;
      }
    } catch (_) {
      return AccountDeletionStatus.networkError;
    }
  }
}
