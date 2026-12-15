import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/web_session.dart';
import '../models/user_model.dart';
import '../utils/text_utils.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class OtpRequiredException extends AuthException {
  final String email;

  const OtpRequiredException(this.email)
      : super('Verification code has been sent to your email.');
}

class RegisterChallenge {
  final String question;

  const RegisterChallenge(this.question);
}

class AuthRepository extends ChangeNotifier {
  AuthRepository();

  static const String _userKey = 'genesys_web_user_v1';
  static const String _accountSettings = 'Account Settings';

  final WebSession _session = WebSession();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  UserModel? _currentUser;
  bool _rememberMe = false;
  bool _busy = false;
  bool _initialized = false;
  String? _lastError;
  String? _registerToken;
  String? _pendingOtpEmail;
  bool _pendingRemember = false;

  UserModel? get currentUser => _currentUser;
  WebSession get session => _session;
  bool get isLoggedIn => _currentUser != null;
  bool get rememberMe => _rememberMe;
  bool get isBusy => _busy;
  String? get lastError => _lastError;

  void setRememberMe(bool value) {
    if (_rememberMe == value) return;
    _rememberMe = value;
    notifyListeners();
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    final restored = await _session.restore();
    if (!restored) return;

    _rememberMe = true;
    final cached = await _readCachedUser();
    if (cached != null) {
      _currentUser = cached;
      notifyListeners();
    }

    try {
      final profile = await _session.get('/profile');
      if (_isProfilePage(profile)) {
        _currentUser = _parseProfile(
          profile.body,
          fallbackEmail: cached?.email,
        );
        await _cacheUser();
      } else {
        await _clearLocalSession();
      }
    } on WebSessionException {
      return;
    } finally {
      notifyListeners();
    }
  }

  Future<void> login(
    String email,
    String password, {
    bool remember = false,
  }) {
    return _run(
      () => _authenticate(
        email: email,
        password: password,
        remember: remember,
      ),
    );
  }

  Future<RegisterChallenge> fetchRegisterChallenge() async {
    try {
      final page = await _session.get('/register');
      if (page.url.path != '/register') {
        throw const AuthException('Registration page unavailable.');
      }
      final token = _extractCsrf(page.body);
      final question = _extractCaptchaQuestion(page.body);
      if (token == null || question == null) {
        throw const AuthException(
          'Security verification could not be loaded. Please try again.',
        );
      }
      _registerToken = token;
      return RegisterChallenge(question);
    } on WebSessionException catch (error) {
      throw AuthException(error.message);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String captcha,
  }) {
    return _run(() async {
      var token = _registerToken;
      if (token == null) {
        await fetchRegisterChallenge();
        token = _registerToken;
      }
      if (token == null) {
        throw const AuthException(
          'Security verification could not be loaded. Please try again.',
        );
      }

      _session.persistEnabled = false;
      final response = await _session.postForm('/register', {
        '_token': token,
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': confirmPassword,
        'captcha': captcha,
      });
      _guardResponse(response);
      _registerToken = null;

      if (response.url.path == '/verify-otp') {
        _pendingOtpEmail = email;
        _pendingRemember = false;
        throw OtpRequiredException(email);
      }

      if (response.url.path == '/register' ||
          response.body.contains('Errors Occurred')) {
        throw AuthException(
          _extractErrors(response.body) ??
              'Registration failed. Please check your data.',
        );
      }

      final profile = await _session.get('/profile');
      if (_isProfilePage(profile)) {
        _currentUser = _parseProfile(profile.body, fallbackEmail: email);
        _rememberMe = false;
        await _session.clearStoredCookies();
        await _cacheUser();
      } else {

        await _authenticate(
          email: email,
          password: password,
          remember: false,
        );
      }
    });
  }

  Future<void> verifyOtp(String code) {
    return _run(() async {
      final email = _pendingOtpEmail;
      if (email == null) {
        throw const AuthException(
          'Verification session not found. Please log in again.',
        );
      }

      final page = await _session.get('/verify-otp');
      if (page.url.path != '/verify-otp') {
        throw const AuthException(
          'Verification session expired. Please log in again.',
        );
      }
      final token = _extractCsrf(page.body);
      if (token == null) {
        throw const AuthException(
          'Verification page could not be read. Please try again.',
        );
      }

      final response = await _session.postForm('/verify-otp', {
        '_token': token,
        'otp': code,
      });
      _guardResponse(response);

      if (response.url.path == '/verify-otp' ||
          response.body.contains('Errors Occurred')) {
        throw AuthException(
          _extractErrors(response.body) ??
              'Invalid OTP code. Please check your email.',
        );
      }

      final profile = await _session.get('/profile');
      if (!_isProfilePage(profile)) {
        throw const AuthException(
          'Verification successful, but profile could not be loaded. Please try again.',
        );
      }

      _currentUser = _parseProfile(profile.body, fallbackEmail: email);
      _rememberMe = _pendingRemember;
      if (_rememberMe) {
        _session.persistEnabled = true;
        await _session.persist();
      } else {
        await _session.clearStoredCookies();
      }
      _pendingOtpEmail = null;
      await _cacheUser();
    });
  }

  Future<void> updateProfile({
    required String name,
    String? password,
    String? confirmPassword,
  }) {
    return _run(() async {
      final profile = await _session.get('/profile');
      if (!_isProfilePage(profile)) {
        await _clearLocalSession();
        throw const AuthException('Session expired. Please log in again.');
      }
      final token = _extractCsrf(profile.body);
      if (token == null) {
        throw const AuthException(
          'Profile page could not be read. Please try again.',
        );
      }

      final fields = <String, String>{
        '_token': token,
        'name': name,
      };
      if (password != null && password.isNotEmpty) {
        fields['password'] = password;
        fields['password_confirmation'] = confirmPassword ?? password;
      }

      final response = await _session.postForm('/profile', fields);
      _guardResponse(response);
      if (response.body.contains('Errors Occurred')) {
        throw AuthException(
          _extractErrors(response.body) ??
              'Failed to save account changes. Please try again.',
        );
      }

      final updated = await _session.get('/profile');
      if (_isProfilePage(updated)) {
        _currentUser = _parseProfile(
          updated.body,
          fallbackEmail: _currentUser?.email,
        );
        await _cacheUser();
      }
    });
  }

  Future<void> refreshProfile() async {
    if (!_session.hasCookies) return;
    try {
      final profile = await _session.get('/profile');
      if (!_isProfilePage(profile)) {
        await _clearLocalSession();
        notifyListeners();
        return;
      }
      _currentUser = _parseProfile(
        profile.body,
        fallbackEmail: _currentUser?.email,
      );
      await _cacheUser();
      notifyListeners();
    } on WebSessionException {
      return;
    }
  }

  Future<void> logout() async {
    if (_busy) return;
    _busy = true;
    notifyListeners();
    try {
      final profile = await _session.get('/profile');
      if (_isProfilePage(profile)) {
        final token = _extractCsrf(profile.body);
        if (token != null) {
          await _session.postForm('/logout', {'_token': token});
        }
      }
    } catch (_) {

    } finally {
      await _clearLocalSession();
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _authenticate({
    required String email,
    required String password,
    required bool remember,
  }) async {
    _session.persistEnabled = false;

    final loginPage = await _session.get('/login');
    final token = _extractCsrf(loginPage.body);
    if (token == null) {
      throw const AuthException(
        'Login page could not be read. Please try again.',
      );
    }

    final response = await _session.postForm('/login', {
      '_token': token,
      'email': email,
      'password': password,
      if (remember) 'remember': 'on',
    });
    _guardResponse(response);

    if (response.url.path == '/verify-otp') {
      _pendingOtpEmail = email;
      _pendingRemember = remember;
      throw OtpRequiredException(email);
    }

    if (_isLoginPage(response)) {
      throw AuthException(
        _extractErrors(response.body) ?? 'Incorrect email or password.',
      );
    }

    final profile = await _session.get('/profile');
    if (!_isProfilePage(profile)) {
      throw const AuthException(
        'Login successful, but profile session could not be loaded. Please try again.',
      );
    }

    _currentUser = _parseProfile(profile.body, fallbackEmail: email);
    _rememberMe = remember;
    _pendingOtpEmail = null;

    if (remember) {
      _session.persistEnabled = true;
      await _session.persist();
    } else {
      await _session.clearStoredCookies();
    }
    await _cacheUser();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) {
      const error = AuthException(
        'Another request is still running. Please wait.',
      );
      _lastError = error.message;
      notifyListeners();
      throw error;
    }
    _busy = true;
    _lastError = null;
    notifyListeners();
    try {
      await action();
    } on AuthException catch (error) {
      _lastError = error.message;
      rethrow;
    } on WebSessionException catch (error) {
      _lastError = error.message;
      throw AuthException(error.message);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void _guardResponse(WebSessionResponse response) {
    switch (response.statusCode) {
      case 403:
        throw const AuthException(
          'Server rejected request (403). Please try again shortly.',
        );
      case 419:
        throw const AuthException(
          'Security session expired. Reload and try again.',
        );
      case 429:
        throw const AuthException(
          'Too many attempts. Please wait and try again.',
        );
    }
    if (response.statusCode >= 500) {
      throw AuthException(
        'Server error (${response.statusCode}). Please try again later.',
      );
    }
  }

  bool _isLoginPage(WebSessionResponse response) {
    return response.url.path == '/login' ||
        response.body.contains('Login to continue using GenesysMeta');
  }

  bool _isProfilePage(WebSessionResponse response) {
    return response.url.path == '/profile' &&
        response.body.contains(_accountSettings);
  }

  Future<void> _clearLocalSession() async {
    _currentUser = null;
    _rememberMe = false;
    _registerToken = null;
    _pendingOtpEmail = null;
    _pendingRemember = false;
    await _session.clearAll();
    try {
      await _storage.delete(key: _userKey);
    } catch (_) {}
  }

  Future<UserModel?> _readCachedUser() async {
    try {
      final raw = await _storage.read(key: _userKey);
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserModel.fromJson(decoded);
      }
      if (decoded is Map) {
        return UserModel.fromJson(decoded.cast<String, dynamic>());
      }
    } catch (_) {}
    return null;
  }

  Future<void> _cacheUser() async {
    final user = _currentUser;
    if (user == null) return;
    try {
      await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
    } catch (_) {}
  }

  UserModel _parseProfile(String html, {String? fallbackEmail}) {
    final name = decodeEntities(
      _firstGroup(html, r'name="name"\s+value="([^"]*)"') ?? '',
    ).trim();
    final email = decodeEntities(
      _firstGroup(html, r'type="email"\s+value="([^"]*)"') ?? '',
    ).trim();
    final joined = _firstGroup(html, r'Joined\s+([A-Za-z]{3,9}\s+\d{4})');
    final lastResult = _statValue(html, 'Last Quiz Result');
    final resolvedEmail =
        email.isNotEmpty ? email : (fallbackEmail ?? _currentUser?.email ?? '');

    return UserModel(
      name: name.isNotEmpty
          ? name
          : (resolvedEmail.contains('@')
              ? resolvedEmail.split('@').first
              : 'Member'),
      email: resolvedEmail,
      joinedLabel: joined,
      bookmarksCount:
          int.tryParse(_statValue(html, 'Bookmarks') ?? '') ?? 0,
      quizPlayed: int.tryParse(_statValue(html, 'Quiz Played') ?? '') ?? 0,
      highestScore:
          int.tryParse(_statValue(html, 'Highest Score') ?? '') ?? 0,
      lastQuizResult: (lastResult == null ||
              lastResult.isEmpty ||
              lastResult == '-')
          ? null
          : lastResult,
    );
  }

  String? _statValue(String html, String label) {
    final pattern =
        '${RegExp.escape(label)}</p>\\s*<p[^>]*>\\s*([^<]+?)\\s*</p>';
    return _firstGroup(html, pattern);
  }

  String? _extractCsrf(String html) {
    return _firstGroup(html, r'name="_token"\s+value="([^"]+)"') ??
        _firstGroup(html, r'name="csrf-token"\s+content="([^"]+)"');
  }

  String? _extractCaptchaQuestion(String html) {
    final marker = RegExp(
      'Security Check',
      caseSensitive: false,
    ).firstMatch(html);
    final end = marker == null
        ? html.length
        : (marker.start + 1200 < html.length
            ? marker.start + 1200
            : html.length);
    final chunk = marker == null ? html : html.substring(marker.start, end);
    final match = RegExp(r'(\d+)\s*\+\s*(\d+)\s*=\s*\?').firstMatch(chunk);
    if (match == null) return null;
    return '${match.group(1)} + ${match.group(2)} = ?';
  }

  String? _extractErrors(String html) {
    final marker = RegExp(
      'Errors Occurred',
      caseSensitive: false,
    ).firstMatch(html);
    if (marker == null) return null;

    final rest = html.substring(marker.end);
    final heading = RegExp(
      'Welcome Back|Create Account|Verify OTP|Genesys Meta',
      caseSensitive: false,
    ).firstMatch(rest);
    final end = heading?.start ?? (rest.length > 1200 ? 1200 : rest.length);
    final text = stripHtml(rest.substring(0, end))
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty) return null;
    return text;
  }

  String? _firstGroup(String input, String pattern) {
    final match = RegExp(
      pattern,
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(input);
    final value = match?.group(1)?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }
}
