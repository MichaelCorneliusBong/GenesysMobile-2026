import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/auth_repository.dart';
import 'pages/login_page.dart';
import 'pages/profile_page.dart';
import 'pages/register_page.dart';
import 'pages/shell_page.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  unawaited(AuthRepository().initialize());
  unawaited(themeController.load());
  runApp(const ProviderScope(child: GenesysMetaApp()));
}

class GenesysMetaApp extends StatelessWidget {
  const GenesysMetaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'GenesysMeta',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeController.mode,
          builder: (context, child) {
            final brightness = Theme.of(context).brightness;

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: brightness == Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: child ?? const SizedBox.shrink(),
            );
          },
          initialRoute: '/',
          onGenerateRoute: (settings) {
            Widget page = const ShellPage();
            if (settings.name == '/login') {
              page = const LoginPage();
            } else if (settings.name == '/register') {
              page = const RegisterPage();
            } else if (settings.name == '/bookmarks') {
              ShellPage.activeTabNotifier.value = 5;
              page = const ShellPage();
            } else if (settings.name == '/quiz') {
              ShellPage.activeTabNotifier.value = 6;
              page = const ShellPage();
            } else if (settings.name == '/articles') {
              ShellPage.activeTabNotifier.value = 7;
              page = const ShellPage();
            } else if (settings.name == '/profile') {
              page = const ProfilePage();
            }

            return PageRouteBuilder(
              settings: settings,
              pageBuilder: (context, animation, secondaryAnimation) => page,
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
              transitionDuration: const Duration(milliseconds: 250),
            );
          },
        );
      },
    );
  }
}
