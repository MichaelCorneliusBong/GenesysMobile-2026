import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../data/auth_repository.dart';
import '../pages/shell_page.dart';
import '../theme/app_theme.dart';

class HeaderSection extends StatelessWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogoTap;

  const HeaderSection({super.key, this.onProfileTap, this.onLogoTap});

  @override
  Widget build(BuildContext context) {
    final authRepo = AuthRepository();
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onLogoTap ?? () => _goHome(context),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/images/genesysmeta_logo.svg',
                      width: 26,
                      height: 26,
                      semanticsLabel: 'GenesysMeta',
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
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
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        ListenableBuilder(
          listenable: authRepo,
          builder: (context, _) {
            final isLoggedIn = authRepo.isLoggedIn;

            return InkWell(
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
                width: 36,
                height: 36,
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
            );
          },
        ),
      ],
    );
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    ShellPage.activeTabNotifier.value = 0;
  }
}
