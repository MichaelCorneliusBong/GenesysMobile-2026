import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bookmark.dart';
import '../widgets/header_section.dart';
import '../widgets/skeleton.dart';
import 'deck_detail_page.dart';
import '../theme/app_theme.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/bookmarks_view_model.dart';
import '../viewmodels/shell_view_model.dart';

class BookmarksPage extends ConsumerStatefulWidget {
  const BookmarksPage({super.key});

  @override
  ConsumerState<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends ConsumerState<BookmarksPage> {
  void _openDecks() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    ref.read(shellViewModelProvider.notifier).select(1);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authViewModelProvider);
    final bookmarks = ref.watch(bookmarksViewModelProvider);
    final decks = bookmarks.valueOrNull ?? const <BookmarkDeck>[];

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
          onRefresh: () =>
              ref.read(bookmarksViewModelProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              const HeaderSection(),
              const SizedBox(height: 20),
              _buildBadge(),
              const SizedBox(height: 12),
              Text(
                'Bookmarked Decks',
                style: TextStyle(
                  color: context.colors.text,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your saved deck lists for quick access.',
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              if (bookmarks.isLoading)
                const SkeletonTileList(itemCount: 3)
              else if (!auth.isLoggedIn)
                _buildLoginRequired()
              else if (bookmarks.hasError)
                _buildError(
                  '${bookmarks.error}',
                )
              else if (decks.isEmpty)
                _buildEmpty()
              else
                ...decks.map(_buildDeckTile),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: context.colors.accentSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.accentBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: context.colors.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'MY COLLECTION',
              style: TextStyle(
                color: context.colors.accent,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDeck(BookmarkDeck deck) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final model = await ref
          .read(bookmarksViewModelProvider.notifier)
          .openDeck(deck.slug);
      if (!mounted) return;
      if (model == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('This deck is not available.')),
        );
        return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DeckDetailPage(
            deckId: model.id,
            initialDeck: model,
          ),
        ),
      );
      if (mounted) {
        ref.read(bookmarksViewModelProvider.notifier).refresh();
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Unable to open this deck.')),
      );
    }
  }

  Widget _buildDeckTile(BookmarkDeck deck) {
    return GestureDetector(
      onTap: () => _openDeck(deck),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.colors.border,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.style_outlined,
                color: context.colors.accent,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deck.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.colors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    deck.archetype.isEmpty ? 'SAVED DECK' : deck.archetype.toUpperCase(),
                    style: TextStyle(
                      color: context.colors.textMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: context.colors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginRequired() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.lock_outline,
            color: context.colors.textSoft,
            size: 30,
          ),
          const SizedBox(height: 16),
          Text(
            'Login to View Bookmarks',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.text,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bookmarks are saved to your GenesysMeta account.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 42,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await Navigator.pushNamed(context, '/login');
                if (mounted) {
                  ref.read(bookmarksViewModelProvider.notifier).refresh();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'LOGIN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: context.colors.border,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.bookmark_outline,
                  color: context.colors.textSoft,
                  size: 24,
                ),
              ),
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: context.colors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'No Bookmarks Yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.text,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Save your favorite decks to access them quickly later.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 42,
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _openDecks,
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.text,
                side: BorderSide(color: context.colors.borderStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'BROWSE DECKS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colors.dangerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FAILED TO LOAD BOOKMARKS',
            style: TextStyle(
              color: context.colors.accent,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () =>
                ref.read(bookmarksViewModelProvider.notifier).refresh(),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.colors.text,
              side: BorderSide(color: context.colors.borderStrong),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
