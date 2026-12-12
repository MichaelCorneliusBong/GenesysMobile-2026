import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../data/bookmark_repository.dart';
import '../models/bookmark.dart';
import '../widgets/header_section.dart';
import 'deck_detail_page.dart';
import 'shell_page.dart';

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  final AuthRepository _authRepo = AuthRepository();
  late final BookmarkRepository _bookmarkRepo =
      BookmarkRepository(_authRepo.session);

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
      backgroundColor: const Color(0xFF0D0D11),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFFE52E3D),
          backgroundColor: const Color(0xFF14141A),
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
              const Text(
                'Bookmarked Decks',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your saved deck lists for quick access.',
                style: TextStyle(
                  color: Color(0xFF9E9EA8),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              if (_loading)
                const SizedBox(
                  height: 220,
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFE52E3D),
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
          color: const Color(0xFF421016),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF8B1D28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFE52E3D),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'MY COLLECTION',
              style: TextStyle(
                color: Color(0xFFE52E3D),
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

  Widget _buildDeckTile(BookmarkDeck deck) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DeckDetailPage(deckId: deck.id),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF14141A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF22222B)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF22222B),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.style_outlined,
                color: Color(0xFFE52E3D),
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'SAVED DECK',
                    style: TextStyle(
                      color: Color(0xFF757582),
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF757582),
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
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF22222B)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.lock_outline,
            color: Color(0xFFB0B0BD),
            size: 30,
          ),
          const SizedBox(height: 16),
          const Text(
            'Login to View Bookmarks',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bookmark tersimpan di akun GenesysMeta Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF9E9EA8),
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
                backgroundColor: const Color(0xFFE52E3D),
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
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF22222B)),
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
                  color: const Color(0xFF22222B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.bookmark_outline,
                  color: Color(0xFFB0B0BD),
                  size: 24,
                ),
              ),
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE52E3D),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'No Bookmarks Yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Save your favorite decks to access them quickly later.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF9E9EA8),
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
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF2A2A35)),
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
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF3A1A1E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GAGAL MEMUAT BOOKMARK',
            style: TextStyle(
              color: Color(0xFFE52E3D),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error ?? 'Terjadi kesalahan.',
            style: const TextStyle(
              color: Color(0xFF9E9EA8),
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: _load,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF2A2A35)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
