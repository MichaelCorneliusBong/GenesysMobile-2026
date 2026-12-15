import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/catalog_view_models.dart';
import '../widgets/async_states.dart';
import '../widgets/header_section.dart';
import '../widgets/list_tiles.dart';
import '../widgets/section_badge.dart';
import 'tier_list_detail_page.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';

class TierListPage extends ConsumerWidget {
  const TierListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tierListsAsync = ref.watch(tierListsViewModelProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
          onRefresh: () async {
            await ref.read(tierListsViewModelProvider.notifier).refresh();
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              const HeaderSection(),
              const SizedBox(height: 20),
              const SectionBadge(label: 'META ANALYSIS'),
              const SizedBox(height: 12),
              Text(
                'TIER LISTS',
                style: TextStyle(
                  color: context.colors.text,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Explore the current Genesys Format metagame. Each tier list ranks archetypes based on tournament performance, consistency, and overall competitiveness.',
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              tierListsAsync.when(
                loading: () => const LoadingBlock(
                  height: 220,
                  label: 'LOADING TIER LISTS...',
                ),
                error: (error, _) => ErrorStateCard(
                  message: errorMessage(error),
                  onRetry: () =>
                      ref.read(tierListsViewModelProvider.notifier).retry(),
                ),
                data: (tierLists) {
                  if (tierLists.isEmpty) {
                    return const EmptyListState(
                      icon: Icons.military_tech_outlined,
                      title: 'NO TIER LIST AVAILABLE',
                      description: 'There are currently no published tier lists. Check back after the next tournament.',
                    );
                  }
                  return Column(
                    children: tierLists
                        .map(
                          (tierList) => TierListCard(
                            tierList: tierList,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TierListDetailPage(
                                  tierListId: tierList.id,
                                  initialTierList: tierList,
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
