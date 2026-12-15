import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pages/login_page.dart';
import 'pages/profile_page.dart';
import 'pages/register_page.dart';
import 'pages/shell_page.dart';
import 'theme/app_theme.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/shell_view_model.dart';
import 'viewmodels/theme_view_model.dart';
import 'viewmodels/update_view_model.dart';
import 'widgets/update_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  await container.read(themeViewModelProvider.notifier).load();
  unawaited(container.read(authViewModelProvider).initialize());

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const GenesysMetaApp(),
    ),
  );
}

class GenesysMetaApp extends ConsumerStatefulWidget {
  const GenesysMetaApp({super.key});

  @override
  ConsumerState<GenesysMetaApp> createState() => _GenesysMetaAppState();
}

class _GenesysMetaAppState extends ConsumerState<GenesysMetaApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_checkForUpdates());
    });
  }

  Future<void> _checkForUpdates() async {
    if (!mounted) return;
    final outcome = await ref
        .read(updateViewModelProvider.notifier)
        .check(silent: true);
    if (!mounted || outcome != UpdateCheckOutcome.updateAvailable) return;
    final info = ref.read(updateViewModelProvider).availableUpdate;
    final navigatorContext = _navigatorKey.currentContext;
    if (info == null || navigatorContext == null || !navigatorContext.mounted) {
      return;
    }
    await showAppUpdateDialog(
      navigatorContext,
      info,
      onLater: () => ref.read(updateViewModelProvider.notifier).dismissUpdate(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(
      themeViewModelProvider.select((viewModel) => viewModel.mode),
    );

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'GenesysMeta',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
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
        final shell = ref.read(shellViewModelProvider.notifier);
        Widget page = const ShellPage();
        if (settings.name == '/login') {
          page = const LoginPage();
        } else if (settings.name == '/register') {
          page = const RegisterPage();
        } else if (settings.name == '/bookmarks') {
          shell.select(5);
          page = const ShellPage();
        } else if (settings.name == '/quiz') {
          shell.select(6);
          page = const ShellPage();
        } else if (settings.name == '/articles') {
          shell.select(7);
          page = const ShellPage();
        } else if (settings.name == '/profile') {
          page = const ProfilePage();
        }

        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 250),
        );
      },
    );
  }
}
