import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/bookmark_repository.dart';
import '../models/bookmark.dart';
import '../models/deck.dart';
import '../providers/catalog_providers.dart';
import 'auth_view_model.dart';

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return BookmarkRepository(ref.watch(authRepositoryProvider).session);
});

/// ViewModel for the bookmarked deck list.
class BookmarksViewModel extends AsyncNotifier<List<BookmarkDeck>> {
  @override
  Future<List<BookmarkDeck>> build() async {
    final auth = ref.watch(authViewModelProvider);
    if (!auth.isLoggedIn) return const [];
    return ref.read(bookmarkRepositoryProvider).fetchBookmarks();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The error state is rendered by the View.
    }
  }

  Future<DeckModel?> openDeck(String slug) {
    return ref.read(catalogRepositoryProvider).fetchDeckBySlug(slug);
  }
}

final bookmarksViewModelProvider =
    AsyncNotifierProvider<BookmarksViewModel, List<BookmarkDeck>>(
  BookmarksViewModel.new,
);

class BookmarkToggleResult {
  final bool needsLogin;
  final bool? saved;
  final String? error;

  const BookmarkToggleResult({this.needsLogin = false, this.saved, this.error});
}

typedef DeckBookmarkArgs = ({int deckId, String? slug});

class DeckBookmarkState {
  final bool bookmarked;
  final bool busy;

  const DeckBookmarkState({this.bookmarked = false, this.busy = false});

  DeckBookmarkState copyWith({bool? bookmarked, bool? busy}) {
    return DeckBookmarkState(
      bookmarked: bookmarked ?? this.bookmarked,
      busy: busy ?? this.busy,
    );
  }
}

/// ViewModel for the bookmark button on one deck detail page.
class DeckBookmarkViewModel
    extends AutoDisposeFamilyAsyncNotifier<DeckBookmarkState, DeckBookmarkArgs> {
  @override
  Future<DeckBookmarkState> build(DeckBookmarkArgs args) async {
    final auth = ref.watch(authViewModelProvider);
    if (!auth.isLoggedIn) return const DeckBookmarkState();

    final slug = await _resolveSlug(args);
    if (slug == null) return const DeckBookmarkState();
    try {
      final slugs = await ref
          .read(bookmarkRepositoryProvider)
          .fetchBookmarkSlugs();
      return DeckBookmarkState(bookmarked: slugs.contains(slug));
    } on BookmarkException {
      return const DeckBookmarkState();
    }
  }

  Future<String?> _resolveSlug(DeckBookmarkArgs args) async {
    if (args.slug != null && args.slug!.isNotEmpty) return args.slug;
    try {
      final deck = await ref.read(deckDetailProvider(args.deckId).future);
      final slug = deck?.slug;
      return (slug != null && slug.isNotEmpty) ? slug : null;
    } catch (_) {
      return null;
    }
  }

  Future<BookmarkToggleResult> toggle() async {
    final current = state.valueOrNull ?? const DeckBookmarkState();
    if (current.busy) return const BookmarkToggleResult();

    if (!ref.read(authViewModelProvider).isLoggedIn) {
      return const BookmarkToggleResult(needsLogin: true);
    }

    final slug = await _resolveSlug(arg);
    if (slug == null) {
      return const BookmarkToggleResult(
        error: 'This deck can not be bookmarked right now.',
      );
    }

    state = AsyncData(current.copyWith(busy: true));
    try {
      final saved = await ref
          .read(bookmarkRepositoryProvider)
          .toggleBookmark(slug);
      state = AsyncData(DeckBookmarkState(bookmarked: saved));
      return BookmarkToggleResult(saved: saved);
    } on BookmarkException catch (exception) {
      state = AsyncData(current);
      return BookmarkToggleResult(error: exception.message);
    }
  }
}

final deckBookmarkViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<DeckBookmarkViewModel, DeckBookmarkState, DeckBookmarkArgs>(
  DeckBookmarkViewModel.new,
);
