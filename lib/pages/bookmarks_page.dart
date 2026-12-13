import 'package:flutter/material.dart';

import '../api/graphql_client.dart';
import '../data/auth_repository.dart';
import '../data/bookmark_repository.dart';
import '../data/catalog_repository.dart';
import '../models/bookmark.dart';
import '../widgets/header_section.dart';
import 'deck_detail_page.dart';
import 'shell_page.dart';
import '../theme/app_theme.dart';

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  final AuthRepository _authRepo = AuthRepository();
  late final BookmarkRepository _bookmarkRepo =
      BookmarkRepository(_authRepo.session);
  final CatalogRepository _catalogRepo = CatalogRepository(GraphqlClient());

  List<BookmarkDeck> _decks = const [];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _authRepo.addListener(_onAuthChanged);
    _load();
  }

  @override
  void dispose() {
    _authRepo.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    if (!_authRepo.isLoggedIn) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = null;
        _decks = const [];
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final decks = await _bookmarkRepo.fetchBookmarks();
      if (!mounted) return;
      setState(() {
        _decks = decks;
        _loading = false;
      });
    } on BookmarkException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  void _openDecks() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    ShellPage.activeTabNotifier.value = 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
          onRefresh: _load,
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
              if (_loading)
                SizedBox(
                  height: 220,
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.colors.accent,
                    ),
                  ),
                )
              else if (!_authRepo.isLoggedIn)
                _buildLoginRequired()
              else if (_error != null)
                _buildError()
              else if (_decks.isEmpty)
                _buildEmpty()
              else
                ..._decks.map(_buildDeckTile),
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
      final model = await _catalogRepo.fetchDeckBySlug(deck.slug);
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
      if (mounted) _load();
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
                if (mounted) _load();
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

  Widget _buildError() {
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
            _error ?? 'An error occurred.',
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: _load,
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
