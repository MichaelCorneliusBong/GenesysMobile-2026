import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../data/auth_repository.dart';
import '../pages/shell_page.dart';
import '../theme/app_theme.dart';

class HeaderSection extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const HeaderSection({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final authRepo = AuthRepository();
    final colors = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/images/genesysmeta_logo.svg',
              width: 32,
              height: 32,
              semanticsLabel: 'GenesysMeta',
            ),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
                children: [
                  TextSpan(
                    text: 'GENESYS',
                    style: TextStyle(color: colors.text),
                  ),
                  TextSpan(
                    text: 'META',
                    style: TextStyle(color: colors.accent),
                  ),
                ],
              ),
            ),
          ],
        ),
        ListenableBuilder(
          listenable: authRepo,
          builder: (context, _) {
            final isLoggedIn = authRepo.isLoggedIn;

            return Row(
              children: [
                IconButton(
                  tooltip: themeController.isDark
                      ? 'Light mode'
                      : 'Dark mode',
                  icon: Icon(
                    themeController.isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    color: colors.textSoft,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  onPressed: themeController.toggle,
                ),
                if (isLoggedIn) ...[
                  IconButton(
                    icon: Icon(
                      Icons.bookmark_outline,
                      color: colors.textSoft,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      ShellPage.activeTabNotifier.value = 5;
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.quiz_outlined,
                      color: colors.textSoft,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      ShellPage.activeTabNotifier.value = 6;
                    },
                  ),
                  const SizedBox(width: 4),
                ],
                InkWell(
                  onTap: onProfileTap ??
                      () {
                        if (isLoggedIn) {
                          Navigator.pushNamed(context, '/profile');
                        } else {
                          Navigator.pushNamed(context, '/login');
                        }
                      },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Color(0xFF1E1E24),
                      size: 20,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
