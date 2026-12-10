import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/archetype.dart';
import '../providers/catalog_providers.dart';
import '../utils/text_utils.dart';
import '../widgets/async_states.dart';
import '../widgets/list_tiles.dart';
import '../widgets/network_art.dart';
import 'deck_detail_page.dart';

class ArchetypeDetailPage extends ConsumerWidget {
  final Archetype archetype;

  const ArchetypeDetailPage({super.key, required this.archetype});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final decksAsync = ref.watch(decksProvider(archetype.slug));

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D11),
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          archetype.name.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        physics: const BouncingScrollPhysics(),
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: const Color(0xFF14141A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF22222B)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: NetworkArt(url: archetype.imageLink, iconSize: 32),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            archetype.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${archetype.decksCount} deck list terdaftar',
            style: const TextStyle(
              color: Color(0xFF757582),
              fontSize: 11,
            ),
          ),
          if (archetype.description != null &&
              archetype.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              stripHtml(archetype.description),
              style: const TextStyle(
                color: Color(0xFF9E9EA8),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 22),
          const Text(
            'DECK LISTS',
            style: TextStyle(
              color: Color(0xFFE52E3D),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          decksAsync.when(
            loading: () => const LoadingBlock(
              height: 200,
              label: 'MEMUAT DECK...',
            ),
            error: (error, _) => ErrorStateCard(
              error: error,
              onRetry: () => ref.invalidate(decksProvider(archetype.slug)),
            ),
            data: (decks) {
              if (decks.isEmpty) {
                return const EmptyListState(
                  icon: Icons.style_outlined,
                  title: 'NO ACTIVE DECKS',
                  description:
                      'Belum ada deck aktif untuk archetype ini.',
                );
              }
              return Column(
                children: decks
                    .map(
                      (deck) => DeckListTile(
                        deck: deck,
                        showArchetype: false,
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
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
