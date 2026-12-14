import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../models/user_model.dart';

/// Data layer access for authentication. Created once per provider scope.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repository = AuthRepository();
  ref.onDispose(repository.dispose);
  return repository;
});

enum LoginOutcome { success, otpRequired, failed }

enum RegisterOutcome { success, otpRequired, failed }

/// ViewModel for every authentication screen.
///
/// The View never calls [AuthRepository] directly. It reads this state and
/// calls the methods below.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository) {
    _repository.addListener(_sync);
  }

  final AuthRepository _repository;

  UserModel? _user;
  bool _isLoggedIn = false;
  bool _isBusy = false;
  bool _rememberMe = false;
  String? _error;
  String? _otpEmail;
  String? _challengeQuestion;
  bool _challengeLoading = false;
  String? _challengeError;
  bool _initialized = false;
  bool _isSavingProfile = false;
  bool _isLoggingOut = false;

  UserModel? get user => _user;
  bool get isLoggedIn => _isLoggedIn;
  bool get isBusy => _isBusy;
  bool get rememberMe => _rememberMe;
  String? get error => _error;
  String? get otpEmail => _otpEmail;
  String? get challengeQuestion => _challengeQuestion;
  bool get challengeLoading => _challengeLoading;
  String? get challengeError => _challengeError;
  bool get isSavingProfile => _isSavingProfile;
  bool get isLoggingOut => _isLoggingOut;

  void _sync() {
    _user = _repository.currentUser;
    _isLoggedIn = _repository.isLoggedIn;
    _isBusy = _repository.isBusy;
    _rememberMe = _repository.rememberMe;
    notifyListeners();
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await _repository.initialize();
    _sync();
  }

  void setRememberMe(bool value) {
    _repository.setRememberMe(value);
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<LoginOutcome> login(String email, String password) async {
    _error = null;
    _otpEmail = null;
    notifyListeners();
    try {
      await _repository.login(
        email,
        password,
        remember: _repository.rememberMe,
      );
      _sync();
      return LoginOutcome.success;
    } on OtpRequiredException catch (exception) {
      _otpEmail = exception.email;
      _sync();
      return LoginOutcome.otpRequired;
    } on AuthException catch (exception) {
      _error = exception.message;
      notifyListeners();
      return LoginOutcome.failed;
    }
  }

  Future<bool> verifyOtp(String code) async {
    _error = null;
    notifyListeners();
    try {
      await _repository.verifyOtp(code);
      _otpEmail = null;
      _sync();
      return true;
    } on AuthException catch (exception) {
      _error = exception.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadRegisterChallenge() async {
    _challengeLoading = true;
    _challengeError = null;
    notifyListeners();
    try {
      final challenge = await _repository.fetchRegisterChallenge();
      _challengeQuestion = challenge.question;
    } on AuthException catch (exception) {
      _challengeQuestion = null;
      _challengeError = exception.message;
    } finally {
      _challengeLoading = false;
      notifyListeners();
    }
  }

  Future<RegisterOutcome> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String captcha,
  }) async {
    _error = null;
    _otpEmail = null;
    notifyListeners();
    try {
      await _repository.register(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        captcha: captcha,
      );
      _sync();
      return RegisterOutcome.success;
    } on OtpRequiredException catch (exception) {
      _otpEmail = exception.email;
      _sync();
      return RegisterOutcome.otpRequired;
    } on AuthException catch (exception) {
      _error = exception.message;
      notifyListeners();
      return RegisterOutcome.failed;
    }
  }

  /// Returns an error message, or null when the profile was saved.
  Future<String?> updateProfile({
    required String name,
    String? password,
    String? confirmPassword,
  }) async {
    if (name.trim().isEmpty) return 'Name cannot be empty.';
    final newPassword = password ?? '';
    if (newPassword.isNotEmpty && newPassword.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (newPassword != (confirmPassword ?? '')) {
      return 'Passwords do not match.';
    }

    _isSavingProfile = true;
    notifyListeners();
    try {
      await _repository.updateProfile(
        name: name,
        password: newPassword.isEmpty ? null : newPassword,
        confirmPassword: newPassword.isEmpty ? null : confirmPassword,
      );
      _sync();
      return null;
    } on AuthException catch (exception) {
      return exception.message;
    } finally {
      _isSavingProfile = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    await _repository.refreshProfile();
    _sync();
  }

  Future<void> logout() async {
    _isLoggingOut = true;
    notifyListeners();
    try {
      await _repository.logout();
      _sync();
    } finally {
      _isLoggingOut = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _repository.removeListener(_sync);
    super.dispose();
  }
}

final authViewModelProvider = ChangeNotifierProvider<AuthViewModel>((ref) {
  return AuthViewModel(ref.watch(authRepositoryProvider));
});
