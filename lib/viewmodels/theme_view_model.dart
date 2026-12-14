import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ViewModel that owns the light/dark theme choice.
class ThemeViewModel extends ChangeNotifier {
  static const _storageKey = 'app_theme_mode';
  static const _storage = FlutterSecureStorage();

  ThemeMode _mode = ThemeMode.dark;

  ThemeMode get mode => _mode;
  bool get isDark => _mode != ThemeMode.light;

  Future<void> load() async {
    try {
      final stored = await _storage.read(key: _storageKey);
      if (stored == 'light') {
        _mode = ThemeMode.light;
      } else if (stored == 'dark') {
        _mode = ThemeMode.dark;
      }
    } catch (_) {
      _mode = ThemeMode.dark;
    }
    notifyListeners();
  }

  Future<void> toggle() async {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();

    try {
      await _storage.write(
        key: _storageKey,
        value: _mode == ThemeMode.light ? 'light' : 'dark',
      );
    } catch (_) {}
  }
}

final themeViewModelProvider = ChangeNotifierProvider<ThemeViewModel>((ref) {
  return ThemeViewModel()..load();
});
