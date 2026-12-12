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
      throw const BookmarkException('Silakan login untuk melihat bookmark.');
    }
    if (page.statusCode >= 500) {
      throw BookmarkException(
        'Server sedang bermasalah (${page.statusCode}). Coba lagi nanti.',
      );
    }
    return _parseDecks(page.body);
  }

  Future<Set<int>> fetchBookmarkIds() async {
    final decks = await fetchBookmarks();
    return decks.map((deck) => deck.id).toSet();
  }

  Future<bool> toggleBookmark(int deckId) async {
    final deckPage = await _session.get('/decks/$deckId');
    if (deckPage.url.path == '/login') {
      throw const BookmarkException('Silakan login untuk menyimpan deck.');
    }
    if (deckPage.statusCode == 404) {
      throw const BookmarkException('Deck tidak ditemukan.');
    }

    final token = _extractToken(deckPage.body);
    if (token == null) {
      throw const BookmarkException(
        'Halaman deck tidak dapat dibaca. Coba lagi.',
      );
    }

    final response = await _session.postForm('/bookmark/$deckId', {
      '_token': token,
    });
    if (response.statusCode == 419) {
      throw const BookmarkException(
        'Sesi keamanan kedaluwarsa. Coba lagi.',
      );
    }
    if (response.statusCode == 404) {
      throw const BookmarkException('Deck tidak ditemukan.');
    }
    if (response.statusCode >= 500) {
      throw BookmarkException(
        'Server sedang bermasalah (${response.statusCode}). Coba lagi nanti.',
      );
    }

    final ids = await fetchBookmarkIds();
    return ids.contains(deckId);
  }

  List<BookmarkDeck> _parseDecks(String html) {
    final pattern = RegExp(
      r'<a[^>]+href="[^"]*/decks/(\d+)"[^>]*>(.*?)</a>',
      caseSensitive: false,
      dotAll: true,
    );
    final decks = <int, BookmarkDeck>{};

    for (final match in pattern.allMatches(html)) {
      final id = int.tryParse(match.group(1) ?? '');
      if (id == null) continue;

      final inner = match.group(2) ?? '';
      final heading = RegExp(
        r'<h[1-4][^>]*>(.*?)</h[1-4]>',
        caseSensitive: false,
        dotAll: true,
      ).firstMatch(inner);
      final title = RegExp(
        r'title="([^"]+)"',
        caseSensitive: false,
      ).firstMatch(inner);

      var name = heading != null
          ? stripHtml(heading.group(1))
          : title != null
              ? decodeEntities(title.group(1) ?? '')
              : stripHtml(inner).split('\n').first;
      name = name.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (name.isEmpty || name.toLowerCase() == 'decks') continue;

      decks.putIfAbsent(id, () => BookmarkDeck(id: id, name: name));
    }

    return decks.values.toList();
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
