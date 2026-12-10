import 'package:flutter/material.dart';

import '../models/article.dart';
import '../models/deck.dart';
import '../models/guide.dart';
import '../models/tier_list.dart';
import '../utils/text_utils.dart';
import 'network_art.dart';

class DeckListTile extends StatelessWidget {
  final DeckModel deck;
  final VoidCallback? onTap;
  final bool showArchetype;

  const DeckListTile({
    super.key,
    required this.deck,
    this.onTap,
    this.showArchetype = true,
  });

  @override
  Widget build(BuildContext context) {
    final tournament = deck.tournamentLabel;

    return _TileShell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 54,
              height: 54,
              child: NetworkArt(
                url: deck.archetype?.imageLink,
                iconSize: 18,
                showLabel: false,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showArchetype && deck.archetype != null) ...[
                  Text(
                    deck.archetype!.name.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFE52E3D),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  deck.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _Chip(
                      label: '${deck.totalGenesysPoints} GP',
                      color: const Color(0xFFFFC107),
                    ),
                    _Chip(label: deck.difficultyLabel),
                    if (deck.author != null)
                      _Chip(label: 'by ${deck.author}'),
                  ],
                ),
                if (tournament != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    tournament,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF757582),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF42424D), size: 18),
        ],
      ),
    );
  }
}

class GuideListTile extends StatelessWidget {
  final GuideModel guide;
  final VoidCallback? onTap;

  const GuideListTile({super.key, required this.guide, this.onTap});

  @override
  Widget build(BuildContext context) {
    return _TileShell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF22222B),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              color: Color(0xFFB0B0BD),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (guide.archetype != null)
                  Text(
                    guide.archetype!.name.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFE52E3D),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                const SizedBox(height: 3),
                Text(
                  guide.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (guide.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    excerpt(guide.description, maxLength: 100),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF8E8E9A),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF42424D), size: 18),
        ],
      ),
    );
  }
}

class ArticleListTile extends StatelessWidget {
  final ArticleModel article;
  final VoidCallback? onTap;

  const ArticleListTile({super.key, required this.article, this.onTap});

  @override
  Widget build(BuildContext context) {
    return _TileShell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 54,
              height: 54,
              child: NetworkArt(
                url: article.imageLink,
                iconSize: 18,
                showLabel: false,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ARTICLE',
                  style: const TextStyle(
                    color: Color(0xFFE52E3D),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF42424D), size: 18),
        ],
      ),
    );
  }
}

class TierListCard extends StatelessWidget {
  final TierListModel tierList;
  final VoidCallback? onTap;

  const TierListCard({super.key, required this.tierList, this.onTap});

  static const Map<String, Color> tierColors = {
    'S': Color(0xFFE52E3D),
    'A': Color(0xFFF39C12),
    'B': Color(0xFF3B82F6),
    'C': Color(0xFF6B7280),
  };

  @override
  Widget build(BuildContext context) {
    final items = tierList.items.take(4).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF22222B)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tierList.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (tierList.description != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    excerpt(tierList.description, maxLength: 110),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF8E8E9A),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    ...tierList.tiers.map(
                      (tier) => Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tierColors[tier] ?? const Color(0xFF6B7280),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$tier · ${tierList.itemsInTier(tier).length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF42424D),
                      size: 18,
                    ),
                  ],
                ),
                if (items.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 72,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: SizedBox(
                                width: 46,
                                height: 50,
                                child: NetworkArt(
                                  url: item.featuredCard?.imageLink ??
                                      item.archetype?.imageLink,
                                  iconSize: 14,
                                  showLabel: false,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            SizedBox(
                              width: 60,
                              child: Text(
                                item.archetype?.name ?? '—',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF8E8E9A),
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TileShell extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _TileShell({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF22222B)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color? color;

  const _Chip({required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color != null ? const Color(0xFF3B2A08) : const Color(0xFF1F1F28),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color ?? const Color(0xFF8E8E9A),
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
