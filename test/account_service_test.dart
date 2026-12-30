import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fsf_hymn/data/services/account_service.dart';

void main() {
  late HttpServer server;
  late AccountService service;
  // Captures the last request so assertions can inspect it.
  late HttpRequest lastRequest;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      lastRequest = request;
      final path = request.uri.path;
      if (path == '/account/delete') {
        final auth = request.headers.value('authorization') ?? '';
        if (auth == 'Bearer good-token') {
          request.response.statusCode = 200;
          request.response.write(jsonEncode({'deleted': true}));
        } else if (auth == 'Bearer dead-token') {
          request.response.statusCode = 401;
          request.response.write(jsonEncode({'error': 'unauthorized'}));
        } else if (auth == 'Bearer broken-token') {
          request.response.statusCode = 502;
          request.response.write(jsonEncode({'error': 'delete_user_failed'}));
        } else {
          request.response.statusCode = 400;
          request.response.write(jsonEncode({'error': 'bad_request'}));
        }
      } else {
        request.response.statusCode = 404;
      }
      await request.response.close();
    });
    service = AccountService(baseUrl: 'http://127.0.0.1:${server.port}');
  });

  tearDown(() async {
    await server.close(force: true);
  });

  test('sends the token as Bearer and reports success', () async {
    final status = await service.deleteAccount('good-token');
    expect(status, AccountDeletionStatus.deleted);
    expect(lastRequest.method, 'POST');
    expect(lastRequest.uri.path, '/account/delete');
    expect(lastRequest.headers.value('authorization'), 'Bearer good-token');
  });

  test('maps 401 to unauthorized', () async {
    expect(
      await service.deleteAccount('dead-token'),
      AccountDeletionStatus.unauthorized,
    );
  });

  test('maps backend failures (5xx) to failed', () async {
    expect(
      await service.deleteAccount('broken-token'),
      AccountDeletionStatus.failed,
    );
  });

  test('maps unreachable servers to networkError', () async {
    // A 1-second connection timeout against an unroutable endpoint fails
    // deterministically instead of hanging.
    final offlineService = AccountService(
      baseUrl: 'http://10.255.255.1:1',
      connectionTimeout: const Duration(seconds: 1),
    );
    expect(
      await offlineService.deleteAccount('good-token'),
      AccountDeletionStatus.networkError,
    );
  });
}
