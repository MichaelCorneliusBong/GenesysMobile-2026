import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/article.dart';
import '../viewmodels/catalog_view_models.dart';
import '../utils/text_utils.dart';
import '../widgets/async_states.dart';
import '../widgets/html_content.dart';
import '../widgets/network_art.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';

class ArticleDetailPage extends ConsumerWidget {
  final String slug;
  final ArticleModel? initialArticle;

  const ArticleDetailPage({super.key, required this.slug, this.initialArticle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articleAsync = ref.watch(articleDetailViewModelProvider(slug));

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        foregroundColor: context.colors.text,
        title: const Text(
          'ARTICLE',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
      body: articleAsync.when(
        loading: () => initialArticle != null
            ? _ArticleBody(article: initialArticle!)
            : const LoadingBlock(height: 320, label: 'LOADING ARTICLE...'),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: ErrorStateCard(
            message: errorMessage(error),
            onRetry: () =>
                ref.read(articleDetailViewModelProvider(slug).notifier).retry(),
          ),
        ),
        data: (article) {
          final data = article ?? initialArticle;
          if (data == null) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyListState(
                icon: Icons.article_outlined,
                title: 'ARTICLE UNAVAILABLE',
                description: 'Article not found or not yet published.',
              ),
            );
          }
          return _ArticleBody(article: data);
        },
      ),
    );
  }
}

class _ArticleBody extends StatelessWidget {
  final ArticleModel article;

  const _ArticleBody({required this.article});

  @override
  Widget build(BuildContext context) {
    final image = article.imageLink;
    final content = article.content;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      physics: const BouncingScrollPhysics(),
      children: [
        if (image != null) ...[
          Container(
            height: 170,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.colors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: NetworkArt(url: image, iconSize: 30),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          article.title,
          style: TextStyle(
            color: context.colors.text,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            height: 1.25,
          ),
        ),
        if (content != null) ...[
          const SizedBox(height: 10),
          Text(
            readingTime(content),
            style: TextStyle(
              color: context.colors.textFaint,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
        const SizedBox(height: 18),
        Divider(color: context.colors.border, height: 1),
        const SizedBox(height: 18),
        if (content == null)
          const LoadingBlock(height: 120, label: 'LOADING CONTENT...')
        else
          HtmlContent(html: content),
      ],
    );
  }
}
