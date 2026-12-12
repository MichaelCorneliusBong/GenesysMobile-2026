import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/archetype.dart';
import '../providers/catalog_providers.dart';
import '../widgets/archetype_card.dart';
import '../widgets/async_states.dart';
import '../widgets/header_section.dart';
import '../widgets/section_badge.dart';
import 'archetype_detail_page.dart';
import '../theme/app_theme.dart';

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
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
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
              Text(
                'Browse Archetypes',
                style: TextStyle(
                  color: context.colors.text,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Explore every supported archetype in the Genesys Format. Each archetype contains tournament-ready deck variants, player submissions, and optimized deck builds.',
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                style: TextStyle(color: context.colors.text, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Filter archetypes...',
                  hintStyle: TextStyle(
                    color: context.colors.textFaint,
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: context.colors.textFaint,
                    size: 18,
                  ),
                  filled: true,
                  fillColor: context.colors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: context.colors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: context.colors.accent),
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
                        style: TextStyle(
                          color: context.colors.textMuted,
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
