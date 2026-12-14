import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/card.dart';
import '../providers/catalog_providers.dart';
import '../widgets/async_states.dart';
import '../widgets/html_content.dart';
import '../widgets/list_tiles.dart';
import '../widgets/network_art.dart';
import 'deck_detail_page.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';

class CardDetailPage extends ConsumerWidget {
  final int cardId;
  final CardModel? initialCard;

  const CardDetailPage({
    super.key,
    required this.cardId,
    this.initialCard,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardAsync = ref.watch(cardDetailProvider(cardId));

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        foregroundColor: context.colors.text,
        title: const Text(
          'CARD DETAIL',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
      body: cardAsync.when(
        loading: () => const LoadingBlock(height: 320, label: 'LOADING CARD...'),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: ErrorStateCard(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(cardDetailProvider(cardId)),
          ),
        ),
        data: (card) {
          final data = card ?? initialCard;
          if (data == null) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyListState(
                icon: Icons.search_off,
                title: 'CARD NOT FOUND',
                description: 'Card not found or has been removed.',
              ),
            );
          }
          return _CardDetailBody(card: data);
        },
      ),
    );
  }
}

class _CardDetailBody extends ConsumerWidget {
  final CardModel card;

  const _CardDetailBody({required this.card});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final synergy = ref.watch(cardSynergyProvider(card.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      physics: const BouncingScrollPhysics(),
      children: [
        Center(
          child: Container(
            width: 240,
            height: 350,
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.colors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: NetworkArt(url: card.imageLink, fit: BoxFit.contain),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          card.name,
          style: TextStyle(
            color: context.colors.text,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.colors.goldSurface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: context.colors.goldBorder.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                '${card.genesysPoints} GP',
                style: TextStyle(
                  color: context.colors.gold,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                card.type,
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _StatsPanel(card: card),
        if (card.description != null && card.description!.isNotEmpty) ...[
          const SizedBox(height: 22),
          const _SectionLabel('CARD TEXT'),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.colors.border),
            ),
            child: HtmlContent(html: card.description),
          ),
        ],
        const SizedBox(height: 24),
        const _SectionLabel('SYNERGY'),
        const SizedBox(height: 10),
        synergy.when(
          loading: () => const LoadingBlock(height: 120),
          error: (error, _) => ErrorStateCard(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(cardSynergyProvider(card.id)),
          ),
          data: (items) {
            if (items.isEmpty) {
              return Text(
                'No synergy data for this card yet.',
                style: TextStyle(color: context.colors.textMuted, fontSize: 12),
              );
            }
            return SizedBox(
              height: 168,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CardDetailPage(
                          cardId: item.card.id,
                          initialCard: item.card,
                        ),
                      ),
                    ),
                    child: SizedBox(
                      width: 96,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 128,
                            decoration: BoxDecoration(
                              color: context.colors.surface,
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: context.colors.border),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: NetworkArt(
                                url: item.card.imageLink,
                                fit: BoxFit.contain,
                                iconSize: 18,
                                showLabel: false,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.card.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.colors.text,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                          Text(
                            '${item.synergyCount} deck',
                            style: TextStyle(
                              color: context.colors.textMuted,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        if (card.decks.isNotEmpty) ...[
          const SizedBox(height: 24),
          _SectionLabel('USED IN ${card.decks.length} DECKS'),
          const SizedBox(height: 10),
          ...card.decks.map(
            (deck) => DeckListTile(
              deck: deck,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DeckDetailPage(
                    deckId: deck.id,
                    initialDeck: deck,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatsPanel extends StatelessWidget {
  final CardModel card;

  const _StatsPanel({required this.card});

  @override
  Widget build(BuildContext context) {
    final stats = <MapEntry<String, String>>[
      if (card.level != null) MapEntry('LEVEL', '${card.level}'),
      if (card.attributeName != null || card.attribute != null)
        MapEntry('ATTRIBUTE', card.attributeName ?? card.attribute!),
      if (card.race != null) MapEntry('RACE', card.race!),
      if (card.atk != null) MapEntry('ATK', '${card.atk}'),
      if (card.defense != null) MapEntry('DEF', '${card.defense}'),
      MapEntry('TYPE', card.type),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final stat in stats)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: context.colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.key,
                  style: TextStyle(
                    color: context.colors.textFaint,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  stat.value,
                  style: TextStyle(
                    color: context.colors.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: context.colors.accent,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }
}
