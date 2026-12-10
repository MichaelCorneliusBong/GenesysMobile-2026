import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/guide.dart';
import '../providers/catalog_providers.dart';
import '../utils/text_utils.dart';
import '../widgets/async_states.dart';
import '../widgets/html_content.dart';

class GuideDetailPage extends ConsumerWidget {
  final String slug;
  final GuideModel? initialGuide;

  const GuideDetailPage({
    super.key,
    required this.slug,
    this.initialGuide,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guideAsync = ref.watch(guideDetailProvider(slug));

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D11),
        elevation: 0,
        foregroundColor: Colors.white,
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
            : const LoadingBlock(height: 320, label: 'MEMUAT GUIDE...'),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: ErrorStateCard(
            error: error,
            onRetry: () => ref.invalidate(guideDetailProvider(slug)),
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
                description: 'Guide tidak ditemukan atau sudah dihapus.',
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
              color: const Color(0xFF421016),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFF8B1D28)),
            ),
            child: Text(
              guide.archetype!.name.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFE52E3D),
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
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            height: 1.25,
          ),
        ),
        if (guide.description != null) ...[
          const SizedBox(height: 10),
          Text(
            stripHtml(guide.description),
            style: const TextStyle(
              color: Color(0xFF9E9EA8),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
        if (content != null) ...[
          const SizedBox(height: 10),
          Text(
            readingTime(content),
            style: const TextStyle(
              color: Color(0xFF6E6E7A),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
        const SizedBox(height: 18),
        const Divider(color: Color(0xFF22222B), height: 1),
        const SizedBox(height: 18),
        if (content == null)
          const LoadingBlock(height: 120, label: 'MEMUAT KONTEN...')
        else
          HtmlContent(html: content),
      ],
    );
  }
}
