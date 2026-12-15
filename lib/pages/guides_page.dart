import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/catalog_view_models.dart';
import '../widgets/async_states.dart';
import '../widgets/skeleton.dart';
import '../widgets/header_section.dart';
import '../widgets/list_tiles.dart';
import '../widgets/section_badge.dart';
import 'guide_detail_page.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';

class GuidesPage extends ConsumerWidget {
  const GuidesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guidesAsync = ref.watch(guidesViewModelProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
          onRefresh: () async {
            await ref.read(guidesViewModelProvider.notifier).refresh();
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              const HeaderSection(),
              const SizedBox(height: 20),
              const SectionBadge(label: 'KNOWLEDGE BASE'),
              const SizedBox(height: 12),
              Text(
                'Guides',
                style: TextStyle(
                  color: context.colors.text,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Learn the fundamentals of the Genesys Format, improve your gameplay, and master every archetype through detailed strategy guides.',
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              guidesAsync.when(
                loading: () => const SkeletonTileList(itemCount: 3),
                error: (error, _) => ErrorStateCard(
                  message: errorMessage(error),
                  onRetry: () =>
                      ref.read(guidesViewModelProvider.notifier).retry(),
                ),
                data: (guides) {
                  if (guides.isEmpty) {
                    return const EmptyListState(
                      icon: Icons.menu_book_outlined,
                      title: 'No Guides Available',
                      description: 'New strategic guides and articles will appear here soon.',
                    );
                  }
                  return Column(
                    children: guides
                        .map(
                          (guide) => GuideListTile(
                            guide: guide,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GuideDetailPage(
                                  slug: guide.slug,
                                  initialGuide: guide,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
