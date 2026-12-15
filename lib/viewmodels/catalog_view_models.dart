import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_repository.dart';
import '../models/archetype.dart';
import '../models/article.dart';
import '../models/card.dart';
import '../models/deck.dart';
import '../models/guide.dart';
import '../models/tier_list.dart';
import '../providers/catalog_providers.dart';

class HomeViewModel extends AutoDisposeAsyncNotifier<HomeFeed> {
  @override
  Future<HomeFeed> build() {
    return ref.watch(catalogRepositoryProvider).fetchHomeFeed();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  void retry() => ref.invalidateSelf();
}

final homeViewModelProvider =
    AsyncNotifierProvider.autoDispose<HomeViewModel, HomeFeed>(
      HomeViewModel.new,
    );

class ArchetypesViewModel extends AutoDisposeAsyncNotifier<List<Archetype>> {
  @override
  Future<List<Archetype>> build() {
    return ref.watch(catalogRepositoryProvider).fetchArchetypes();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  void retry() => ref.invalidateSelf();
}

final archetypesViewModelProvider =
    AsyncNotifierProvider.autoDispose<ArchetypesViewModel, List<Archetype>>(
      ArchetypesViewModel.new,
    );

class DeckListViewModel
    extends AutoDisposeFamilyAsyncNotifier<List<DeckModel>, String?> {
  @override
  Future<List<DeckModel>> build(String? archetypeSlug) {
    return ref
        .watch(catalogRepositoryProvider)
        .fetchDecks(archetypeSlug: archetypeSlug);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  void retry() => ref.invalidateSelf();
}

final deckListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<DeckListViewModel, List<DeckModel>, String?>(DeckListViewModel.new);

class DeckDetailViewModel
    extends AutoDisposeFamilyAsyncNotifier<DeckModel?, int> {
  @override
  Future<DeckModel?> build(int id) {
    return ref.watch(catalogRepositoryProvider).fetchDeck(id);
  }

  void retry() => ref.invalidateSelf();
}

final deckDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<DeckDetailViewModel, DeckModel?, int>(DeckDetailViewModel.new);

class TierListsViewModel extends AutoDisposeAsyncNotifier<List<TierListModel>> {
  @override
  Future<List<TierListModel>> build() {
    return ref.watch(catalogRepositoryProvider).fetchTierLists();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  void retry() => ref.invalidateSelf();
}

final tierListsViewModelProvider =
    AsyncNotifierProvider.autoDispose<TierListsViewModel, List<TierListModel>>(
      TierListsViewModel.new,
    );

class TierListDetailViewModel
    extends AutoDisposeFamilyAsyncNotifier<TierListModel?, int> {
  @override
  Future<TierListModel?> build(int id) {
    return ref.watch(catalogRepositoryProvider).fetchTierList(id);
  }

  void retry() => ref.invalidateSelf();
}

final tierListDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<TierListDetailViewModel, TierListModel?, int>(
      TierListDetailViewModel.new,
    );

class GuidesViewModel extends AutoDisposeAsyncNotifier<List<GuideModel>> {
  @override
  Future<List<GuideModel>> build() {
    return ref.watch(catalogRepositoryProvider).fetchGuides();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  void retry() => ref.invalidateSelf();
}

final guidesViewModelProvider =
    AsyncNotifierProvider.autoDispose<GuidesViewModel, List<GuideModel>>(
      GuidesViewModel.new,
    );

class GuideDetailViewModel
    extends AutoDisposeFamilyAsyncNotifier<GuideModel?, String> {
  @override
  Future<GuideModel?> build(String slug) {
    return ref.watch(catalogRepositoryProvider).fetchGuide(slug);
  }

  void retry() => ref.invalidateSelf();
}

final guideDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<GuideDetailViewModel, GuideModel?, String>(
      GuideDetailViewModel.new,
    );

class ArticlesViewModel extends AutoDisposeAsyncNotifier<List<ArticleModel>> {
  @override
  Future<List<ArticleModel>> build() {
    return ref.watch(catalogRepositoryProvider).fetchArticles();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  void retry() => ref.invalidateSelf();
}

final articlesViewModelProvider =
    AsyncNotifierProvider.autoDispose<ArticlesViewModel, List<ArticleModel>>(
      ArticlesViewModel.new,
    );

class ArticleDetailViewModel
    extends AutoDisposeFamilyAsyncNotifier<ArticleModel?, String> {
  @override
  Future<ArticleModel?> build(String slug) {
    return ref.watch(catalogRepositoryProvider).fetchArticle(slug);
  }

  void retry() => ref.invalidateSelf();
}

final articleDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ArticleDetailViewModel, ArticleModel?, String>(
      ArticleDetailViewModel.new,
    );

class CardDetailViewModel
    extends AutoDisposeFamilyAsyncNotifier<CardModel?, int> {
  @override
  Future<CardModel?> build(int id) {
    return ref.watch(catalogRepositoryProvider).fetchCard(id);
  }

  void retry() => ref.invalidateSelf();
}

final cardDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CardDetailViewModel, CardModel?, int>(CardDetailViewModel.new);

class CardSynergyViewModel
    extends AutoDisposeFamilyAsyncNotifier<List<CardSynergy>, int> {
  @override
  Future<List<CardSynergy>> build(int cardId) {
    return ref.watch(catalogRepositoryProvider).fetchCardSynergy(cardId);
  }

  void retry() => ref.invalidateSelf();
}

final cardSynergyViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CardSynergyViewModel, List<CardSynergy>, int>(
      CardSynergyViewModel.new,
    );
