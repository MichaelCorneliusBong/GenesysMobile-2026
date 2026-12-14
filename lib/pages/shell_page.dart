import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nav_item.dart';
import '../viewmodels/shell_view_model.dart';
import 'articles_page.dart';
import 'bookmarks_page.dart';
import 'cards_page.dart';
import 'decks_page.dart';
import 'guides_page.dart';
import 'home_page.dart';
import 'quiz_page.dart';
import 'tier_list_page.dart';
import '../theme/app_theme.dart';

class ShellPage extends ConsumerWidget {
  const ShellPage({super.key});

  static const List<NavItem> _navItems = [
    NavItem(
      index: 0,
      label: 'HOME',
      activeIcon: Icons.grid_view,
      inactiveIcon: Icons.grid_view_outlined,
    ),
    NavItem(
      index: 1,
      label: 'DECKS',
      activeIcon: Icons.style,
      inactiveIcon: Icons.style_outlined,
    ),
    NavItem(
      index: 2,
      label: 'TIER LIST',
      activeIcon: Icons.bar_chart,
      inactiveIcon: Icons.bar_chart_outlined,
    ),
    NavItem(
      index: 3,
      label: 'CARDS',
      activeIcon: Icons.auto_awesome,
      inactiveIcon: Icons.auto_awesome_outlined,
    ),
    NavItem(
      index: 4,
      label: 'GUIDES',
      activeIcon: Icons.menu_book,
      inactiveIcon: Icons.menu_book_outlined,
    ),
    NavItem(
      index: 7,
      label: 'ARTICLES',
      activeIcon: Icons.article,
      inactiveIcon: Icons.article_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(shellViewModelProvider);

    final List<Widget> pages = const [
      HomePage(),
      DecksPage(),
      TierListPage(),
      CardsPage(),
      GuidesPage(),
      BookmarksPage(),
      QuizPage(),
      ArticlesPage(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(currentIndex),
          child: pages[currentIndex],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.colors.background,
          border: Border(
            top: BorderSide(
              color: context.colors.border,
              width: 1,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SafeArea(
          child: Row(
            children: _navItems.map((item) {
              final isSelected = currentIndex == item.index;
              final color =
                  isSelected ? context.colors.accent : context.colors.textMuted;

              return Expanded(
                child: InkWell(
                  onTap: () =>
                      ref.read(shellViewModelProvider.notifier).select(
                            item.index,
                          ),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.inactiveIcon,
                          color: color,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.label,
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
