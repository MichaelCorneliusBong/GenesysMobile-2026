import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/archetype.dart';
import '../providers/catalog_providers.dart';
import '../widgets/archetype_card.dart';
import '../widgets/async_states.dart';
import '../widgets/header_section.dart';
import '../widgets/section_badge.dart';
import 'archetype_detail_page.dart';

class DecksPage extends ConsumerStatefulWidget {
  const DecksPage({super.key});

  @override
  ConsumerState<DecksPage> createState() => _DecksPageState();
}

class _DecksPageState extends ConsumerState<DecksPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Archetype> _filter(List<Archetype> archetypes) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return archetypes;
    return archetypes
        .where((archetype) => archetype.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final archetypesAsync = ref.watch(archetypesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFFE52E3D),
          backgroundColor: const Color(0xFF14141A),
          onRefresh: () async {
            ref.invalidate(archetypesProvider);
            await ref.read(archetypesProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              const HeaderSection(),
              const SizedBox(height: 20),
              const SectionBadge(label: 'DECK DATABASE'),
              const SizedBox(height: 12),
              const Text(
                'Browse Archetypes',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore every supported archetype in the Genesys Format. Each archetype contains tournament-ready deck variants, player submissions, and optimized deck builds.',
                style: TextStyle(
                  color: Color(0xFF9E9EA8),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Filter archetypes...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF5A5A66),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF6E6E7A),
                    size: 18,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF14141A),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFF22222B)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFFE52E3D)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              archetypesAsync.when(
                loading: () => const LoadingBlock(
                  height: 240,
                  label: 'MEMUAT ARCHETYPE...',
                ),
                error: (error, _) => ErrorStateCard(
                  error: error,
                  onRetry: () => ref.invalidate(archetypesProvider),
                ),
                data: (archetypes) {
                  final filtered = _filter(archetypes);
                  if (filtered.isEmpty) {
                    return const EmptyListState(
                      icon: Icons.style_outlined,
                      title: 'NO ARCHETYPE FOUND',
                      description:
                          'Tidak ada archetype yang cocok dengan pencarian.',
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${filtered.length} archetypes',
                        style: const TextStyle(
                          color: Color(0xFF757582),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...filtered.map(
                        (archetype) => ArchetypeCard(
                          archetype: archetype,
                          onViewDecks: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ArchetypeDetailPage(
                                archetype: archetype,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
