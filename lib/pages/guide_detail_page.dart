import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/guide.dart';
import '../viewmodels/catalog_view_models.dart';
import '../utils/text_utils.dart';
import '../widgets/async_states.dart';
import '../widgets/html_content.dart';
import '../theme/app_theme.dart';
import '../viewmodels/error_message.dart';

class GuideDetailPage extends ConsumerWidget {
  final String slug;
  final GuideModel? initialGuide;

  const GuideDetailPage({super.key, required this.slug, this.initialGuide});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guideAsync = ref.watch(guideDetailViewModelProvider(slug));

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        foregroundColor: context.colors.text,
        title: const Text(
          'GUIDE',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
      body: guideAsync.when(
        loading: () => initialGuide != null
            ? _GuideBody(guide: initialGuide!)
            : const LoadingBlock(height: 320, label: 'LOADING GUIDE...'),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: ErrorStateCard(
            message: errorMessage(error),
            onRetry: () =>
                ref.read(guideDetailViewModelProvider(slug).notifier).retry(),
          ),
        ),
        data: (guide) {
          final data = guide ?? initialGuide;
          if (data == null) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyListState(
                icon: Icons.menu_book_outlined,
                title: 'GUIDE UNAVAILABLE',
                description: 'Guide not found or has been removed.',
              ),
            );
          }
          return _GuideBody(guide: data);
        },
      ),
    );
  }
}

class _GuideBody extends StatelessWidget {
  final GuideModel guide;

  const _GuideBody({required this.guide});

  @override
  Widget build(BuildContext context) {
    final content = guide.content;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      physics: const BouncingScrollPhysics(),
      children: [
        if (guide.archetype != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: context.colors.accentSurface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: context.colors.accentBorder),
            ),
            child: Text(
              guide.archetype!.name.toUpperCase(),
              style: TextStyle(
                color: context.colors.accent,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          guide.title,
          style: TextStyle(
            color: context.colors.text,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            height: 1.25,
          ),
        ),
        if (guide.description != null) ...[
          const SizedBox(height: 10),
          Text(
            stripHtml(guide.description),
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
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
