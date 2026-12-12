import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color chip;
  final Color border;
  final Color borderStrong;
  final Color text;
  final Color textSoft;
  final Color textMuted;
  final Color textFaint;
  final Color accent;
  final Color accentSoft;
  final Color accentSurface;
  final Color accentOnSurface;
  final Color accentBorder;
  final Color accentDeep;
  final Color dangerBorder;
  final Color gold;
  final Color goldSurface;
  final Color goldBorder;
  final Color overlay;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.chip,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textSoft,
    required this.textMuted,
    required this.textFaint,
    required this.accent,
    required this.accentSoft,
    required this.accentSurface,
    required this.accentOnSurface,
    required this.accentBorder,
    required this.accentDeep,
    required this.dangerBorder,
    required this.gold,
    required this.goldSurface,
    required this.goldBorder,
    required this.overlay,
  });

  static const dark = AppColors(
    background: Color(0xFF0D0D11),
    surface: Color(0xFF14141A),
    surfaceAlt: Color(0xFF1B1B24),
    chip: Color(0xFF1F1F28),
    border: Color(0xFF22222B),
    borderStrong: Color(0xFF2B2B38),
    text: Colors.white,
    textSoft: Color(0xFFB0B0BD),
    textMuted: Color(0xFF8E8E9A),
    textFaint: Color(0xFF6E6E7A),
    accent: Color(0xFFE52E3D),
    accentSoft: Color(0xFFF3A0A8),
    accentSurface: Color(0xFF421016),
    accentOnSurface: Colors.white,
    accentBorder: Color(0xFF8B1D28),
    accentDeep: Color(0xFF5C1B23),
    dangerBorder: Color(0xFF3A1A1E),
    gold: Color(0xFFFFC107),
    goldSurface: Color(0xFF3B2A08),
    goldBorder: Color(0xFFB88A14),
    overlay: Color(0xE61D1D26),
  );

  static const light = AppColors(
    background: Color(0xFFF4F4F7),
    surface: Colors.white,
    surfaceAlt: Color(0xFFF1F1F5),
    chip: Color(0xFFEDEDF2),
    border: Color(0xFFE4E4EB),
    borderStrong: Color(0xFFD2D2DB),
    text: Color(0xFF14141A),
    textSoft: Color(0xFF4A4A57),
    textMuted: Color(0xFF666674),
    textFaint: Color(0xFF90909C),
    accent: Color(0xFFE52E3D),
    accentSoft: Color(0xFFF3A0A8),
    accentSurface: Color(0xFFFDECEE),
    accentOnSurface: Color(0xFFE52E3D),
    accentBorder: Color(0xFFF2BFC4),
    accentDeep: Color(0xFFE8A3AA),
    dangerBorder: Color(0xFFF0C4C9),
    gold: Color(0xFFA87300),
    goldSurface: Color(0xFFFFF6DC),
    goldBorder: Color(0xFFE0B84E),
    overlay: Color(0xE61D1D26),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? chip,
    Color? border,
    Color? borderStrong,
    Color? text,
    Color? textSoft,
    Color? textMuted,
    Color? textFaint,
    Color? accent,
    Color? accentSoft,
    Color? accentSurface,
    Color? accentOnSurface,
    Color? accentBorder,
    Color? accentDeep,
    Color? dangerBorder,
    Color? gold,
    Color? goldSurface,
    Color? goldBorder,
    Color? overlay,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      chip: chip ?? this.chip,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      text: text ?? this.text,
      textSoft: textSoft ?? this.textSoft,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentSurface: accentSurface ?? this.accentSurface,
      accentOnSurface: accentOnSurface ?? this.accentOnSurface,
      accentBorder: accentBorder ?? this.accentBorder,
      accentDeep: accentDeep ?? this.accentDeep,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      gold: gold ?? this.gold,
      goldSurface: goldSurface ?? this.goldSurface,
      goldBorder: goldBorder ?? this.goldBorder,
      overlay: overlay ?? this.overlay,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) {
      return this;
    }

    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSoft: Color.lerp(textSoft, other.textSoft, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentSurface: Color.lerp(accentSurface, other.accentSurface, t)!,
      accentOnSurface: Color.lerp(accentOnSurface, other.accentOnSurface, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      accentDeep: Color.lerp(accentDeep, other.accentDeep, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldSurface: Color.lerp(goldSurface, other.goldSurface, t)!,
      goldBorder: Color.lerp(goldBorder, other.goldBorder, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

class AppTheme {
  static ThemeData dark() {
    const colors = AppColors.dark;

    return _build(Brightness.dark, colors);
  }

  static ThemeData light() {
    const colors = AppColors.light;

    return _build(Brightness.light, colors);
  }

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: Colors.white,
      secondary: colors.accent,
      onSecondary: Colors.white,
      error: colors.accent,
      onError: Colors.white,
      surface: colors.surface,
      onSurface: colors.text,
      surfaceContainerHighest: colors.surfaceAlt,
      outline: colors.border,
      outlineVariant: colors.borderStrong,
      onSurfaceVariant: colors.textMuted,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: colors.text,
      onInverseSurface: colors.surface,
      inversePrimary: colors.accentSoft,
    );

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      extensions: [colors],
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.surface,
      dividerColor: colors.border,
      iconTheme: IconThemeData(color: colors.textMuted),
      textTheme: ThemeData(brightness: brightness).textTheme
          .apply(bodyColor: colors.text, displayColor: colors.text),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.surfaceAlt,
        contentTextStyle: TextStyle(color: colors.text, fontSize: 13),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.accent),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceAlt,
        hintStyle: TextStyle(color: colors.textFaint, fontSize: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: colors.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: colors.accent),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: colors.accent),
      splashColor: colors.accent.withValues(alpha: 0.08),
      highlightColor: colors.accent.withValues(alpha: 0.05),
    );
  }
}

class ThemeController extends ChangeNotifier {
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

final themeController = ThemeController();
