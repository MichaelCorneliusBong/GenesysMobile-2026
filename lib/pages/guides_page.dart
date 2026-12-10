import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/catalog_providers.dart';
import '../widgets/async_states.dart';
import '../widgets/header_section.dart';
import '../widgets/list_tiles.dart';
import '../widgets/section_badge.dart';
import 'guide_detail_page.dart';

class GuidesPage extends ConsumerWidget {
  const GuidesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guidesAsync = ref.watch(guidesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFFE52E3D),
          backgroundColor: const Color(0xFF14141A),
          onRefresh: () async {
            ref.invalidate(guidesProvider);
            await ref.read(guidesProvider.future);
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
              const Text(
                'Guides',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Learn the fundamentals of the Genesys Format, improve your gameplay, and master every archetype through detailed strategy guides.',
                style: TextStyle(
                  color: Color(0xFF9E9EA8),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              guidesAsync.when(
                loading: () => const LoadingBlock(
                  height: 220,
                  label: 'MEMUAT GUIDE...',
                ),
                error: (error, _) => ErrorStateCard(
                  error: error,
                  onRetry: () => ref.invalidate(guidesProvider),
                ),
                data: (guides) {
                  if (guides.isEmpty) {
                    return const EmptyListState(
                      icon: Icons.menu_book_outlined,
                      title: 'No Guides Available',
                      description:
                          'New strategic guides and articles will appear here soon.',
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
