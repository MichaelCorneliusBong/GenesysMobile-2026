import 'dart:async';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class UpdateCheckException implements Exception {
  final String message;

  const UpdateCheckException(this.message);

  @override
  String toString() => message;
}

class AppUpdateInfo {
  final String latestVersion;
  final Uri downloadsPageUrl;
  final Uri? releaseUrl;

  const AppUpdateInfo({
    required this.latestVersion,
    required this.downloadsPageUrl,
    this.releaseUrl,
  });
}

class UpdateRepository {
  UpdateRepository({
    http.Client? client,
    Uri? downloadsUri,
    this.timeout = const Duration(seconds: 15),
  })  : _client = client ?? http.Client(),
        _downloadsUri = downloadsUri ?? ApiConfig.webUri.resolve('downloads');

  final http.Client _client;
  final Uri _downloadsUri;
  final Duration timeout;

  Future<AppUpdateInfo?> fetchLatestRelease() async {
    http.Response response;
    try {
      response = await _client.get(
        _downloadsUri,
        headers: const {
          'User-Agent':
              'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 '
                  '(KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36 '
                  'GenesysMetaMobile/1.0',
          'Accept': 'text/html,application/xhtml+xml,*/*;q=0.8',
        },
      ).timeout(timeout);
    } on TimeoutException {
      throw const UpdateCheckException(
        'Server connection timed out. Check your network connection.',
      );
    } catch (_) {
      throw UpdateCheckException(
        'Unable to reach ${_downloadsUri.host}. Check your network connection.',
      );
    }

    if (response.statusCode != 200) {
      throw UpdateCheckException(
        'Unable to check for updates (${response.statusCode}). Please try again later.',
      );
    }

    return parseLatestRelease(
      response.body,
      downloadsPageUrl: _downloadsUri,
    );
  }

  static AppUpdateInfo? parseLatestRelease(
    String html, {
    required Uri downloadsPageUrl,
  }) {
    final marker = RegExp(r'Latest APK', caseSensitive: false)
        .firstMatch(html);
    final start = marker?.end ?? 0;
    final endMarker = RegExp(
      r'Quick start|Install on Android',
      caseSensitive: false,
    ).firstMatch(html.substring(start));
    final section = html.substring(
      start,
      endMarker == null ? html.length : start + endMarker.start,
    );

    final pending = RegExp(
      r'No APK (?:Uploaded )?Yet|Version pending',
      caseSensitive: false,
    ).hasMatch(section);
    if (pending) return null;

    final versionMatch = RegExp(
      r'Version\s+v?(\d+(?:\.\d+)+)',
      caseSensitive: false,
    ).firstMatch(section);
    final version = versionMatch?.group(1);
    if (version == null) return null;

    final linkMatch = RegExp(
      r'''href=["']([^"']+)["']''',
      caseSensitive: false,
    ).allMatches(section);
    Uri? releaseUrl;
    for (final match in linkMatch) {
      final raw = match.group(1);
      if (raw == null) continue;
      final candidate = Uri.tryParse(raw);
      if (candidate == null) continue;
      final resolved = downloadsPageUrl.resolveUri(candidate);
      if (resolved.host.contains('github.com') ||
          resolved.path.toLowerCase().endsWith('.apk')) {
        releaseUrl = resolved;
        break;
      }
    }

    return AppUpdateInfo(
      latestVersion: version,
      downloadsPageUrl: downloadsPageUrl,
      releaseUrl: releaseUrl,
    );
  }

  void dispose() {
    _client.close();
  }
}

bool isNewerVersion(String latest, String current) {
  final latestParts = _versionParts(latest);
  final currentParts = _versionParts(current);
  final length = latestParts.length > currentParts.length
      ? latestParts.length
      : currentParts.length;

  for (var index = 0; index < length; index++) {
    final latestPart = index < latestParts.length ? latestParts[index] : 0;
    final currentPart = index < currentParts.length ? currentParts[index] : 0;
    if (latestPart > currentPart) return true;
    if (latestPart < currentPart) return false;
  }
  return false;
}

List<int> _versionParts(String version) {
  final cleaned = version.trim().replaceFirst(RegExp(r'^[vV]'), '');
  final base = cleaned.split('+').first.split('-').first;
  return base
      .split('.')
      .map((part) => int.tryParse(RegExp(r'\d+').stringMatch(part) ?? '') ?? 0)
      .toList();
}
