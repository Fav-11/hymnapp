import 'dart:convert';
import 'dart:io';

/// Talks to the payment Cloudflare Worker: starts a Paystack checkout and
/// checks the entitlement.
///
/// The Worker owns the Paystack secret key and verifies every payment
/// server-side; this class never sees payment credentials.
class PaystackService {
  PaystackService({HttpClient? client, String? baseUrl})
      : _client = client ?? HttpClient(),
        _baseUrl = baseUrl ?? kWorkerBaseUrl;

  /// Cloudflare Worker base URL. Deployed with `wrangler deploy`
  /// (see cloudflare-worker/DEPLOYMENT.md).
  static const String kWorkerBaseUrl =
      'https://fsf-hymn-payments.jtechcloud.workers.dev';

  final HttpClient _client;
  final String _baseUrl;

  /// Starts a ₦500 checkout for the signed-in user. Returns the Paystack
  /// hosted payment page URL, or null when the request failed or the user
  /// already has the entitlement.
  Future<String?> startCheckout(String accessToken) async {
    final result = await _request('POST', '/init', accessToken);
    if (result == null || result['already_entitled'] == true) return null;
    return result['authorization_url'] as String?;
  }

  /// Returns true when the signed-in user has an active entitlement on the
  /// server. This is the only trusted paid check.
  Future<bool> checkEntitlement(String accessToken) async {
    final result = await _request('GET', '/entitlement', accessToken);
    return result?['active'] == true;
  }

  Future<Map<String, dynamic>?> _request(
    String method,
    String path,
    String accessToken,
  ) async {
    try {
      final request = await _client.openUrl(method, Uri.parse('$_baseUrl$path'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $accessToken');
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      final response = await request.close();
      if (response.statusCode != 200) return null;
      final text = await response.transform(utf8.decoder).join();
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
