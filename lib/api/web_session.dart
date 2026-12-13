import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class WebSessionException implements Exception {
  final String message;
  final bool isNetwork;

  const WebSessionException(this.message, {this.isNetwork = false});

  @override
  String toString() => message;
}

class WebSessionResponse {
  final int statusCode;
  final Uri url;
  final String body;

  const WebSessionResponse({
    required this.statusCode,
    required this.url,
    required this.body,
  });
}

class WebSession {
  WebSession({
    http.Client? client,
    FlutterSecureStorage? storage,
    Uri? baseUri,
    this.timeout = const Duration(seconds: 25),
  })  : _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage(),
        _base = baseUri ?? ApiConfig.webUri;

  static const String _cookiesKey = 'genesys_web_cookies_v1';
  static const String _userAgent =
      'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36 '
      'GenesysMetaMobile/1.0';

  final http.Client _client;
  final FlutterSecureStorage _storage;
  final Uri _base;
  final Duration timeout;
  final Map<String, String> _cookies = {};

  bool persistEnabled = false;

  bool get hasCookies => _cookies.isNotEmpty;

  Future<bool> restore() async {
    try {
      final raw = await _storage.read(key: _cookiesKey);
      if (raw == null || raw.trim().isEmpty) return false;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return false;
      _cookies
        ..clear()
        ..addAll(
          decoded.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          ),
        );
      persistEnabled = _cookies.isNotEmpty;
      return persistEnabled;
    } catch (_) {
      return false;
    }
  }

  Future<void> persist() async {
    if (!persistEnabled) return;
    try {
      await _storage.write(key: _cookiesKey, value: jsonEncode(_cookies));
    } catch (_) {

    }
  }

  Future<void> clearStoredCookies() async {
    try {
      await _storage.delete(key: _cookiesKey);
    } catch (_) {}
  }

  Future<void> clearAll() async {
    _cookies.clear();
    persistEnabled = false;
    await clearStoredCookies();
  }

  Future<WebSessionResponse> get(String path) => request('GET', path);

  Future<WebSessionResponse> postForm(
    String path,
    Map<String, String> fields,
  ) =>
      request('POST', path, form: fields);

  Future<WebSessionResponse> request(
    String method,
    String path, {
    Map<String, String>? form,
  }) async {
    var uri = _base.resolve(path);
    var currentMethod = method;
    var currentForm = form;
    var cookiesChanged = false;

    for (var hop = 0; hop < 6; hop++) {
      final request = http.Request(currentMethod, uri)
        ..followRedirects = false;
      request.headers['User-Agent'] = _userAgent;
      request.headers['Accept'] =
          'text/html,application/xhtml+xml,application/json;q=0.8,*/*;q=0.5';
      if (_cookies.isNotEmpty) {
        request.headers['Cookie'] = _cookies.entries
            .map((entry) => '${entry.key}=${entry.value}')
            .join('; ');
      }
      if (currentForm != null) {
        request.bodyFields = currentForm;
      }

      http.StreamedResponse response;
      try {
        response = await _client.send(request).timeout(timeout);
      } on TimeoutException {
        throw const WebSessionException(
          'Server connection timed out. Check your network connection.',
          isNetwork: true,
        );
      } catch (_) {
        throw WebSessionException(
          'Unable to reach ${_base.host}. Check your network connection.',
          isNetwork: true,
        );
      }

      String body;
      try {
        body = await response.stream.bytesToString();
      } catch (_) {
        body = '';
      }

      final setCookies = response.headersSplitValues['set-cookie'] ??
          (response.headers['set-cookie'] == null
              ? const <String>[]
              : <String>[response.headers['set-cookie']!]);
      if (_absorbCookies(setCookies)) {
        cookiesChanged = true;
      }

      final location = response.headers['location'];
      final isRedirect = response.statusCode >= 300 &&
          response.statusCode < 400 &&
          location != null &&
          location.isNotEmpty;

      if (isRedirect) {
        uri = uri.resolve(location);
        currentMethod = 'GET';
        currentForm = null;
        continue;
      }

      if (cookiesChanged) {
        await persist();
      }
      return WebSessionResponse(
        statusCode: response.statusCode,
        url: uri,
        body: body,
      );
    }

    throw const WebSessionException(
      'The server redirected too many times. Please try again.',
    );
  }

  bool _absorbCookies(List<String> rawCookies) {
    var changed = false;
    for (final raw in rawCookies) {
      final parts = raw.split(';');
      if (parts.isEmpty) continue;
      final pair = parts.first;
      final separator = pair.indexOf('=');
      if (separator <= 0) continue;

      final name = pair.substring(0, separator).trim();
      final value = pair.substring(separator + 1).trim();

      var expired = value.isEmpty;
      for (final attribute in parts.skip(1)) {
        final normalized = attribute.trim().toLowerCase();
        if (normalized.startsWith('max-age=') &&
            normalized.substring('max-age='.length) == '0') {
          expired = true;
        }
      }

      if (expired) {
        changed = _cookies.remove(name) != null || changed;
      } else {
        if (_cookies[name] != value) {
          _cookies[name] = value;
          changed = true;
        }
      }
    }
    return changed;
  }
}
