import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/graphql_client.dart';
import '../data/catalog_repository.dart';
import '../models/archetype.dart';
import '../models/article.dart';
import '../models/card.dart';
import '../models/deck.dart';
import '../models/guide.dart';
import '../models/tier_list.dart';

final graphqlClientProvider = Provider<GraphqlClient>((ref) {
  return GraphqlClient();
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(graphqlClientProvider));
});

// ---------------------------------------------------------------------------
// Cards
// ---------------------------------------------------------------------------

final cardsProvider = FutureProvider.autoDispose<List<CardModel>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchCards();
});

final cardDetailProvider =
    FutureProvider.autoDispose.family<CardModel?, int>((ref, id) {
  return ref.watch(catalogRepositoryProvider).fetchCard(id);
});

final cardSynergyProvider =
    FutureProvider.autoDispose.family<List<CardSynergy>, int>((ref, id) {
  return ref.watch(catalogRepositoryProvider).fetchCardSynergy(id);
});

// ---------------------------------------------------------------------------
// Decks & archetypes
// ---------------------------------------------------------------------------

final archetypesProvider =
    FutureProvider.autoDispose<List<Archetype>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchArchetypes();
});

/// Semua deck aktif; isi [archetypeSlug] untuk membatasi ke satu archetype.
final decksProvider =
    FutureProvider.autoDispose.family<List<DeckModel>, String?>(
        (ref, archetypeSlug) {
  return ref
      .watch(catalogRepositoryProvider)
      .fetchDecks(archetypeSlug: archetypeSlug);
});

final deckDetailProvider =
    FutureProvider.autoDispose.family<DeckModel?, int>((ref, id) {
  return ref.watch(catalogRepositoryProvider).fetchDeck(id);
});

// ---------------------------------------------------------------------------
// Guides & articles
// ---------------------------------------------------------------------------

final guidesProvider = FutureProvider.autoDispose<List<GuideModel>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchGuides();
});

final guideDetailProvider =
    FutureProvider.autoDispose.family<GuideModel?, String>((ref, slug) {
  return ref.watch(catalogRepositoryProvider).fetchGuide(slug);
});

final articlesProvider = FutureProvider.autoDispose<List<ArticleModel>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchArticles();
});

final articleDetailProvider =
    FutureProvider.autoDispose.family<ArticleModel?, String>((ref, slug) {
  return ref.watch(catalogRepositoryProvider).fetchArticle(slug);
});

// ---------------------------------------------------------------------------
// Tier lists & home
// ---------------------------------------------------------------------------

final tierListsProvider =
    FutureProvider.autoDispose<List<TierListModel>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchTierLists();
});

final tierListDetailProvider =
    FutureProvider.autoDispose.family<TierListModel?, int>((ref, id) {
  return ref.watch(catalogRepositoryProvider).fetchTierList(id);
});

final homeFeedProvider = FutureProvider.autoDispose<HomeFeed>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchHomeFeed();
});
