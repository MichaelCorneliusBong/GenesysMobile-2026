import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/feature_repository.dart';
import '../models/platform_feature.dart';
import '../providers/catalog_providers.dart';
import '../widgets/async_states.dart';
import '../widgets/feature_card.dart';
import '../widgets/header_section.dart';
import '../widgets/hero_banner.dart';
import '../widgets/list_tiles.dart';
import '../widgets/section_title.dart';
import 'article_detail_page.dart';
import 'articles_page.dart';
import 'deck_detail_page.dart';
import 'guide_detail_page.dart';
import 'shell_page.dart';
import 'tier_list_detail_page.dart';
import '../theme/app_theme.dart';

class HomePage extends ConsumerWidget {
  final Function(int)? onNavigateTab;
  final FeatureRepository _featureRepository = FeatureRepository();

  HomePage({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<PlatformFeature> features = _featureRepository.getFeatures();
    final feed = ref.watch(homeFeedProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
          onRefresh: () async {
            ref.invalidate(homeFeedProvider);
            await ref.read(homeFeedProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              const HeaderSection(),
              const SizedBox(height: 24),
              HeroBanner(
                onBrowseDecksTap: () => onNavigateTab?.call(1),
                onSearchCardsTap: () => onNavigateTab?.call(3),
              ),
              const SizedBox(height: 32),
              feed.when(
                loading: () => const LoadingBlock(
                  height: 220,
                  label: 'LOADING GENESYS DATA...',
                ),
                error: (error, _) => ErrorStateCard(
                  error: error,
                  onRetry: () => ref.invalidate(homeFeedProvider),
                ),
                data: (data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      context,
                      'META SNAPSHOT',
                      onViewAll: data.tierList == null
                          ? null
                          : () => _openTierList(context, data.tierList!.id),
                    ),
                    if (data.tierList == null)
                      const EmptyListState(
                        icon: Icons.military_tech_outlined,
                        title: 'NO ACTIVE TIER LIST',
                        description:
                            'No tier lists published at this time.',
                      )
                    else
                      TierListCard(
                        tierList: data.tierList!,
                        onTap: () => _openTierList(context, data.tierList!.id),
                      ),
                    const SizedBox(height: 22),
                    _sectionHeader(
                      context,
                      'LATEST DECKS',
                      onViewAll: () => onNavigateTab?.call(1),
                    ),
                    if (data.latestDecks.isEmpty)
                      const EmptyListState(
                        icon: Icons.style_outlined,
                        title: 'NO DECKS YET',
                        description: 'Deck lists will appear here.',
                      )
                    else
                      ...data.latestDecks.map(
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
                    const SizedBox(height: 22),
                    _sectionHeader(
                      context,
                      'LATEST GUIDES',
                      onViewAll: () => onNavigateTab?.call(4),
                    ),
                    if (data.latestGuides.isEmpty)
                      const EmptyListState(
                        icon: Icons.menu_book_outlined,
                        title: 'NO GUIDES YET',
                        description: 'Strategy guides will appear here.',
                      )
                    else
                      ...data.latestGuides.map(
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
                      ),
                    const SizedBox(height: 22),
                    _sectionHeader(
                      context,
                      'LATEST ARTICLES',
                      onViewAll: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ArticlesPage(),
                        ),
                      ),
                    ),
                    if (data.latestArticles.isEmpty)
                      const EmptyListState(
                        icon: Icons.article_outlined,
                        title: 'NO ARTICLES YET',
                        description: 'Community articles will appear here.',
                      )
                    else
                      ...data.latestArticles.map(
                        (article) => ArticleListTile(
                          article: article,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ArticleDetailPage(
                                slug: article.slug,
                                initialArticle: article,
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 22),
                  ],
                ),
              ),
              const SectionTitle(title: 'Platform Features'),
              const SizedBox(height: 16),
              ...features.map(
                (feature) => FeatureCard(
                  feature: feature,
                  onTap: () => _handleFeatureTap(context, feature),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(
    BuildContext context,
    String title, {
    VoidCallback? onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(child: SectionTitle(title: title)),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Text(
                'VIEW ALL',
                style: TextStyle(
                  color: context.colors.accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openTierList(BuildContext context, int id) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TierListDetailPage(tierListId: id)),
    );
  }

  void _handleFeatureTap(BuildContext context, PlatformFeature feature) {
    if (feature.id == 'deck_db' && onNavigateTab != null) {
      onNavigateTab!(1);
    } else if (feature.id == 'card_search' && onNavigateTab != null) {
      onNavigateTab!(3);
    } else if (feature.id == 'format_guides' && onNavigateTab != null) {
      onNavigateTab!(4);
    } else if (feature.id == 'knowledge_quiz') {
      final authRepo = AuthRepository();
      if (authRepo.isLoggedIn) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        ShellPage.activeTabNotifier.value = 6;
      } else {
        Navigator.pushNamed(context, '/login');
      }
    }
  }
}
