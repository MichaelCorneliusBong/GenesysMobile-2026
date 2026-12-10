import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/catalog_providers.dart';
import '../widgets/async_states.dart';
import '../widgets/list_tiles.dart';
import '../widgets/section_badge.dart';
import 'article_detail_page.dart';

class ArticlesPage extends ConsumerWidget {
  const ArticlesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articlesAsync = ref.watch(articlesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D11),
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text(
          'ARTICLES',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: const Color(0xFFE52E3D),
        backgroundColor: const Color(0xFF14141A),
        onRefresh: () async {
          ref.invalidate(articlesProvider);
          await ref.read(articlesProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: [
            const SectionBadge(label: 'COMMUNITY ARTICLES'),
            const SizedBox(height: 12),
            const Text(
              'Latest Articles',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'News, analysis, and community write-ups about the Genesys Format.',
              style: TextStyle(
                color: Color(0xFF9E9EA8),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            articlesAsync.when(
              loading: () => const LoadingBlock(
                height: 220,
                label: 'MEMUAT ARTIKEL...',
              ),
              error: (error, _) => ErrorStateCard(
                error: error,
                onRetry: () => ref.invalidate(articlesProvider),
              ),
              data: (articles) {
                if (articles.isEmpty) {
                  return const EmptyListState(
                    icon: Icons.article_outlined,
                    title: 'NO ARTICLES YET',
                    description:
                        'Artikel yang sudah dipublikasikan akan muncul di sini.',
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
          ],
        ),
      ),
    );
  }
}
