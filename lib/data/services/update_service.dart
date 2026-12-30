import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

/// Result of a version check.
class UpdateInfo {
  const UpdateInfo({
    required this.available,
    required this.version,
    required this.buildNumber,
    required this.url,
    required this.notes,
  });

  final bool available;
  final String version;
  final int buildNumber;
  final String url;
  final String notes;
}

/// Checks for app updates against a version JSON endpoint and downloads
/// the APK from a GitHub release asset URL.
class UpdateService {
  UpdateService({
    http.Client? client,
    required String versionUrl,
  }) : _client = client ?? http.Client(),
       _versionUrl = versionUrl;

  final http.Client _client;
  final String _versionUrl;

  /// Checks whether a newer build is available on the server.
  Future<UpdateInfo> checkForUpdate() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final installedBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

    final response = await http.get(Uri.parse(_versionUrl));
    if (response.statusCode != 200) {
      return const UpdateInfo(
        available: false,
        version: '',
        buildNumber: 0,
        url: '',
        notes: '',
      );
    }

    final data = _parseJson(response.body);
    final remoteBuild = int.tryParse(data['buildNumber']?.toString() ?? '0') ?? 0;

    if (remoteBuild > installedBuild) {
      return UpdateInfo(
        available: true,
        version: data['version']?.toString() ?? '',
        buildNumber: remoteBuild,
        url: data['url']?.toString() ?? '',
        notes: data['notes']?.toString() ?? '',
      );
    }

    return const UpdateInfo(
      available: false,
      version: '',
      buildNumber: 0,
      url: '',
      notes: '',
    );
  }

  /// Downloads the APK to the app's temporary directory and returns its path.
  /// [onProgress] receives a value from 0.0 to 1.0 as the download progresses.
  Future<String> downloadApk({
    required String url,
    required ValueNotifier<double> progress,
  }) async {
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/fsfhymn_update.apk';
    final file = File(filePath);

    final request = http.Request('GET', Uri.parse(url));
    final streamedResponse = await _client.send(request);

    final contentLength = streamedResponse.contentLength ?? 0;
    var received = 0;

    await file.create(recursive: true);
    final sink = file.openWrite();

    await for (final chunk in streamedResponse.stream) {
      received += chunk.length;
      sink.add(chunk);
      if (contentLength > 0) {
        progress.value = received / contentLength;
      }
    }

    await sink.flush();
    await sink.close();

    progress.value = 1.0;
    return filePath;
  }

  dynamic _parseJson(String body) {
    // Avoid importing dart:convert twice across packages; use a minimal parse.
    return _simpleJsonDecode(body);
  }

  dynamic _simpleJsonDecode(String body) {
    // Minimal JSON parser sufficient for the version manifest.
    body = body.trim();
    if (body.startsWith('{')) return _parseObject(body);
    if (body.startsWith('[')) return _parseArray(body);
    return body;
  }

  Map<String, dynamic> _parseObject(String body) {
    final result = <String, dynamic>{};
    final inner = body.substring(1, body.length - 1).trim();
    if (inner.isEmpty) return result;
    for (final pair in _splitTopLevel(inner)) {
      final colon = pair.indexOf(':');
      if (colon == -1) continue;
      final key = _trimQuotes(pair.substring(0, colon).trim());
      final value = _parseValue(pair.substring(colon + 1).trim());
      result[key] = value;
    }
    return result;
  }

  List<dynamic> _parseArray(String body) {
    final result = <dynamic>[];
    final inner = body.substring(1, body.length - 1).trim();
    if (inner.isEmpty) return result;
    for (final item in _splitTopLevel(inner)) {
      result.add(_parseValue(item.trim()));
    }
    return result;
  }

  dynamic _parseValue(String s) {
    s = s.trim();
    if (s.startsWith('"')) return _trimQuotes(s);
    if (s == 'true') return true;
    if (s == 'false') return false;
    if (s == 'null') return null;
    if (s.startsWith('{')) return _parseObject(s);
    if (s.startsWith('[')) return _parseArray(s);
    if (int.tryParse(s) != null) return int.tryParse(s);
    if (double.tryParse(s) != null) return double.tryParse(s);
    return s;
  }

  List<String> _splitTopLevel(String s) {
    final parts = <String>[];
    var depth = 0;
    var inString = false;
    var current = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final ch = s[i];
      if (inString) {
        current.write(ch);
        if (ch == '\\' && i + 1 < s.length) {
          current.write(s[++i]);
        } else if (ch == '"') {
          inString = false;
        }
        continue;
      }
      if (ch == '"') {
        inString = true;
        current.write(ch);
      } else if (ch == '{' || ch == '[') {
        depth++;
        current.write(ch);
      } else if (ch == '}' || ch == ']') {
        depth--;
        current.write(ch);
      } else if (ch == ',' && depth == 0) {
        parts.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    if (current.isNotEmpty) parts.add(current.toString());
    return parts;
  }

  String _trimQuotes(String s) {
    s = s.trim();
    if (s.startsWith('"') && s.endsWith('"') && s.length >= 2) {
      return s.substring(1, s.length - 1);
    }
    return s;
  }

  void dispose() {
    _client.close();
  }
}
