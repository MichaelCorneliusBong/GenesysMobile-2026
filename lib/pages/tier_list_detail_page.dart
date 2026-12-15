import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tier_list.dart';
import '../viewmodels/catalog_view_models.dart';
import '../utils/text_utils.dart';
import '../widgets/async_states.dart';
import '../widgets/list_tiles.dart';
import '../widgets/network_art.dart';
import 'archetype_detail_page.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';

class TierListDetailPage extends ConsumerWidget {
  final int tierListId;
  final TierListModel? initialTierList;

  const TierListDetailPage({
    super.key,
    required this.tierListId,
    this.initialTierList,
  });

  static const Map<String, Color> tierColors = TierListCard.tierColors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tierListAsync = ref.watch(
      tierListDetailViewModelProvider(tierListId),
    );

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        foregroundColor: context.colors.text,
        title: const Text(
          'TIER LIST',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
      body: tierListAsync.when(
        loading: () => initialTierList != null
            ? _TierListBody(tierList: initialTierList!)
            : const LoadingBlock(height: 320, label: 'LOADING TIER LIST...'),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: ErrorStateCard(
            message: errorMessage(error),
            onRetry: () => ref
                .read(tierListDetailViewModelProvider(tierListId).notifier)
                .retry(),
          ),
        ),
        data: (tierList) {
          final data = tierList ?? initialTierList;
          if (data == null) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyListState(
                icon: Icons.military_tech_outlined,
                title: 'TIER LIST UNAVAILABLE',
                description: 'Tier list not found or not yet published.',
              ),
            );
          }
          return _TierListBody(tierList: data);
        },
      ),
    );
  }
}

class _TierListBody extends StatelessWidget {
  final TierListModel tierList;

  const _TierListBody({required this.tierList});

  @override
  Widget build(BuildContext context) {
    final topItem = tierList.topItem;
    final heroImage =
        topItem?.featuredCard?.imageLink ?? topItem?.archetype?.imageLink;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      physics: const BouncingScrollPhysics(),
      children: [
        if (heroImage != null) ...[
          Container(
            height: 160,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.colors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: NetworkArt(
                url: heroImage,
                fit: BoxFit.cover,
                iconSize: 30,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          tierList.name,
          style: TextStyle(
            color: context.colors.text,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (tierList.description != null) ...[
          const SizedBox(height: 8),
          Text(
            stripHtml(tierList.description),
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (tierList.items.isEmpty)
          const EmptyListState(
            icon: Icons.military_tech_outlined,
            title: 'EMPTY TIER LIST',
            description: 'No archetypes added to this tier list yet.',
          )
        else
          ...tierList.tiers.map((tier) {
            final items = tierList.itemsInTier(tier);
            final color =
                TierListDetailPage.tierColors[tier] ?? const Color(0xFF6B7280);
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: context.colors.border),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      border: Border(
                        bottom: BorderSide(
                          color: color.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            tier,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'TIER $tier',
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${items.length} archetypes',
                          style: TextStyle(
                            color: context.colors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...items.map((item) {
                    final archetype = item.archetype;
                    return InkWell(
                      onTap: archetype == null
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ArchetypeDetailPage(archetype: archetype),
                              ),
                            ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 48,
                              decoration: BoxDecoration(
                                color: context.colors.background,
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: NetworkArt(
                                  url:
                                      item.featuredCard?.imageLink ??
                                      archetype?.imageLink,
                                  fit: BoxFit.contain,
                                  iconSize: 12,
                                  showLabel: false,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    archetype?.name ?? 'Unknown Archetype',
                                    style: TextStyle(
                                      color: context.colors.text,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${archetype?.decksCount ?? 0} deck lists',
                                    style: TextStyle(
                                      color: context.colors.textMuted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (archetype != null)
                              Icon(
                                Icons.chevron_right,
                                color: context.colors.textFaint,
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
      ],
    );
  }
}
