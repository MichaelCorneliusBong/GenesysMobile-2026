import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/platform_feature.dart';
import '../providers/catalog_providers.dart';
import '../widgets/async_states.dart';
import '../widgets/feature_card.dart';
import '../widgets/header_section.dart';
import '../widgets/hero_banner.dart';
import '../widgets/list_tiles.dart';
import '../widgets/section_title.dart';
import 'article_detail_page.dart';
import 'deck_detail_page.dart';
import 'guide_detail_page.dart';
import 'tier_list_detail_page.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';
import '../viewmodels/catalog_view_models.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/shell_view_model.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<PlatformFeature> features = ref.watch(platformFeaturesProvider);
    final feed = ref.watch(homeViewModelProvider);
    void goToTab(int index) =>
        ref.read(shellViewModelProvider.notifier).select(index);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
          onRefresh: () async {
            await ref.read(homeViewModelProvider.notifier).refresh();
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
                onBrowseDecksTap: () => goToTab(1),
                onSearchCardsTap: () => goToTab(3),
              ),
              const SizedBox(height: 32),
              feed.when(
                loading: () => const LoadingBlock(
                  height: 220,
                  label: 'LOADING GENESYS DATA...',
                ),
                error: (error, _) => ErrorStateCard(
                  message: errorMessage(error),
                  onRetry: () =>
                      ref.read(homeViewModelProvider.notifier).retry(),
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
                        description: 'No tier lists published at this time.',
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
                      onViewAll: () => goToTab(1),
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
                      onViewAll: () => goToTab(4),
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
                      onViewAll: () => goToTab(7),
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
                  onTap: () => _handleFeatureTap(context, ref, feature),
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

  void _handleFeatureTap(
    BuildContext context,
    WidgetRef ref,
    PlatformFeature feature,
  ) {
    final shell = ref.read(shellViewModelProvider.notifier);
    if (feature.id == 'deck_db') {
      shell.select(1);
    } else if (feature.id == 'card_search') {
      shell.select(3);
    } else if (feature.id == 'format_guides') {
      shell.select(4);
    } else if (feature.id == 'knowledge_quiz') {
      final isLoggedIn = ref.read(
        authViewModelProvider.select((viewModel) => viewModel.isLoggedIn),
      );
      if (isLoggedIn) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        shell.select(6);
      } else {
        Navigator.pushNamed(context, '/login');
      }
    }
  }
}
