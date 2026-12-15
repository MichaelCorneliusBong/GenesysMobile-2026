import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/catalog_view_models.dart';
import '../widgets/async_states.dart';
import '../widgets/skeleton.dart';
import '../widgets/header_section.dart';
import '../widgets/list_tiles.dart';
import '../widgets/section_badge.dart';
import 'article_detail_page.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';

class ArticlesPage extends ConsumerWidget {
  const ArticlesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articlesAsync = ref.watch(articlesViewModelProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
          onRefresh: () async {
            await ref.read(articlesViewModelProvider.notifier).refresh();
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              const HeaderSection(),
              const SizedBox(height: 20),
              const SectionBadge(label: 'COMMUNITY ARTICLES'),
              const SizedBox(height: 12),
              Text(
                'Articles',
                style: TextStyle(
                  color: context.colors.text,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'News, analysis, and community write-ups about the Genesys Format.',
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              articlesAsync.when(
                loading: () => const SkeletonTileList(itemCount: 3),
                error: (error, _) => ErrorStateCard(
                  message: errorMessage(error),
                  onRetry: () =>
                      ref.read(articlesViewModelProvider.notifier).retry(),
                ),
                data: (articles) {
                  if (articles.isEmpty) {
                    return const EmptyListState(
                      icon: Icons.article_outlined,
                      title: 'NO ARTICLES YET',
                      description: 'Published articles will appear here.',
                    );
                  }
                  return Column(
                    children: articles
                        .map(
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
