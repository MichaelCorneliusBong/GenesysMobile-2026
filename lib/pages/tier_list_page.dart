import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/catalog_providers.dart';
import '../widgets/async_states.dart';
import '../widgets/header_section.dart';
import '../widgets/list_tiles.dart';
import '../widgets/section_badge.dart';
import 'tier_list_detail_page.dart';

class TierListPage extends ConsumerWidget {
  const TierListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tierListsAsync = ref.watch(tierListsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFFE52E3D),
          backgroundColor: const Color(0xFF14141A),
          onRefresh: () async {
            ref.invalidate(tierListsProvider);
            await ref.read(tierListsProvider.future);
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
              const Text(
                'TIER LISTS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore the current Genesys Format metagame. Each tier list ranks archetypes based on tournament performance, consistency, and overall competitiveness.',
                style: TextStyle(
                  color: Color(0xFF9E9EA8),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              tierListsAsync.when(
                loading: () => const LoadingBlock(
                  height: 220,
                  label: 'MEMUAT TIER LIST...',
                ),
                error: (error, _) => ErrorStateCard(
                  error: error,
                  onRetry: () => ref.invalidate(tierListsProvider),
                ),
                data: (tierLists) {
                  if (tierLists.isEmpty) {
                    return const EmptyListState(
                      icon: Icons.military_tech_outlined,
                      title: 'NO TIER LIST AVAILABLE',
                      description:
                          'There are currently no published tier lists. Check back after the next tournament.',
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
