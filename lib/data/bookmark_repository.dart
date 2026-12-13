import '../api/web_session.dart';
import '../models/bookmark.dart';
import '../utils/text_utils.dart';

class BookmarkException implements Exception {
  final String message;

  const BookmarkException(this.message);

  @override
  String toString() => message;
}

class BookmarkRepository {
  final WebSession _session;

  BookmarkRepository(this._session);

  Future<List<BookmarkDeck>> fetchBookmarks() async {
    final page = await _session.get('/bookmarks');
    if (page.url.path == '/login') {
      throw const BookmarkException('Please log in to view bookmarks.');
    }
    if (page.statusCode >= 500) {
      throw BookmarkException(
        'Server error (${page.statusCode}). Please try again later.',
      );
    }
    return _parseDecks(page.body);
  }

  Future<Set<String>> fetchBookmarkSlugs() async {
    final decks = await fetchBookmarks();
    return decks.map((deck) => deck.slug).toSet();
  }

  Future<bool> toggleBookmark(String slug) async {
    if (slug.isEmpty) {
      throw const BookmarkException('This deck can not be bookmarked.');
    }

    final token = await _csrfToken();
    if (token == null) {
      throw const BookmarkException(
        'Bookmark page could not be read. Please try again.',
      );
    }

    final response = await _session.postForm('/bookmark/$slug', {
      '_token': token,
    });
    if (response.statusCode == 419) {
      throw const BookmarkException(
        'Security session expired. Please try again.',
      );
    }
    if (response.statusCode == 404) {
      throw const BookmarkException('This deck was not found.');
    }
    if (response.statusCode >= 500) {
      throw BookmarkException(
        'Server error (${response.statusCode}). Please try again later.',
      );
    }

    final slugs = await fetchBookmarkSlugs();
    return slugs.contains(slug);
  }

  Future<String?> _csrfToken() async {
    final page = await _session.get('/bookmarks');
    if (page.url.path == '/login') {
      throw const BookmarkException('Please log in to bookmark decks.');
    }
    return _extractMetaToken(page.body) ?? _extractToken(page.body);
  }

  List<BookmarkDeck> _parseDecks(String html) {
    final pattern = RegExp(
      r'<h2[^>]*>(.*?)</h2>(.*?)href="[^"]*/deck/([^"/?]+)"',
      caseSensitive: false,
      dotAll: true,
    );
    final paragraph = RegExp(
      r'<p[^>]*>(.*?)</p>',
      caseSensitive: false,
      dotAll: true,
    );
    final decks = <String, BookmarkDeck>{};

    for (final match in pattern.allMatches(html)) {
      final slug = match.group(3)?.trim() ?? '';
      final name = _clean(match.group(1) ?? '');
      if (slug.isEmpty || name.isEmpty) continue;

      final archetypeMatch = paragraph.firstMatch(match.group(2) ?? '');
      final archetype =
          archetypeMatch == null ? '' : _clean(archetypeMatch.group(1) ?? '');

      decks.putIfAbsent(
        slug,
        () => BookmarkDeck(slug: slug, name: name, archetype: archetype),
      );
    }

    return decks.values.toList();
  }

  String _clean(String value) {
    return stripHtml(value).replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String? _extractMetaToken(String html) {
    final match = RegExp(
      r'<meta[^>]+name="csrf-token"[^>]+content="([^"]+)"',
      caseSensitive: false,
    ).firstMatch(html);
    final token = match?.group(1)?.trim();
    return (token == null || token.isEmpty) ? null : token;
  }

  String? _extractToken(String html) {
    final match = RegExp(
      r'name="_token"\s+value="([^"]+)"',
      caseSensitive: false,
    ).firstMatch(html);
    final token = match?.group(1)?.trim();
    return (token == null || token.isEmpty) ? null : token;
  }
}
