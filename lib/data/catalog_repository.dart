import '../api/graphql_client.dart';
import '../api/queries.dart';
import '../models/archetype.dart';
import '../models/article.dart';
import '../models/card.dart';
import '../models/deck.dart';
import '../models/guide.dart';
import '../models/parsing.dart';
import '../models/tier_list.dart';

/// Akses data katalog GenesysMeta melalui GraphQL.
///
/// Backend tidak memfilter status konten (deck `is_active`, artikel `draft`,
/// tier list `is_active`), jadi filter dilakukan di sini secara konsisten.
class CatalogRepository {
  CatalogRepository(this._client);

  final GraphqlClient _client;

  Future<List<CardModel>> fetchCards({String? search}) async {
    final data = await _client.query(
      GqlQueries.cards,
      variables: {
        if (search != null && search.trim().isNotEmpty)
          'search': search.trim(),
      },
    );
    final cards = asMapList(data['cards']).map(CardModel.fromJson).toList();
    cards.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return cards;
  }

  Future<CardModel?> fetchCard(int id) async {
    final data = await _client.query(
      GqlQueries.card,
      variables: {'id': id},
    );
    final json = asMap(data['card']);
    return json == null ? null : CardModel.fromJson(json);
  }

  Future<List<CardSynergy>> fetchCardSynergy(
    int cardId, {
    int limit = 8,
  }) async {
    final data = await _client.query(
      GqlQueries.cardSynergy,
      variables: {'cardId': cardId, 'limit': limit},
    );
    return asMapList(data['cardSynergy'])
        .map(CardSynergy.fromJson)
        .toList();
  }

  Future<List<Archetype>> fetchArchetypes() async {
    final data = await _client.query(GqlQueries.archetypes);
    final archetypes =
        asMapList(data['archetypes']).map(Archetype.fromJson).toList();
    archetypes.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return archetypes;
  }

  Future<List<DeckModel>> fetchDecks({String? archetypeSlug}) async {
    final data = await _client.query(
      GqlQueries.decks,
      variables: {
        if (archetypeSlug != null && archetypeSlug.isNotEmpty)
          'archetype': archetypeSlug,
      },
    );
    final decks = asMapList(data['decks'])
        .map(DeckModel.fromJson)
        .where((deck) => deck.isActive)
        .toList();
    decks.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return decks;
  }

  Future<DeckModel?> fetchDeck(int id) async {
    final data = await _client.query(
      GqlQueries.deck,
      variables: {'id': id},
    );
    final json = asMap(data['deck']);
    if (json == null) return null;
    final deck = DeckModel.fromJson(json);
    if (!deck.isActive) return null;
    return deck;
  }

  Future<List<GuideModel>> fetchGuides() async {
    final data = await _client.query(GqlQueries.guides);
    final guides = asMapList(data['guides']).map(GuideModel.fromJson).toList();
    guides.sort((a, b) => b.id.compareTo(a.id));
    return guides;
  }

  Future<GuideModel?> fetchGuide(String slug) async {
    final data = await _client.query(
      GqlQueries.guide,
      variables: {'slug': slug},
    );
    final json = asMap(data['guide']);
    return json == null ? null : GuideModel.fromJson(json);
  }

  Future<List<ArticleModel>> fetchArticles() async {
    final data = await _client.query(GqlQueries.articles);
    final articles = asMapList(data['articles'])
        .map(ArticleModel.fromJson)
        .where((article) => article.isPublished)
        .toList();
    articles.sort((a, b) => b.id.compareTo(a.id));
    return articles;
  }

  Future<ArticleModel?> fetchArticle(String slug) async {
    final data = await _client.query(
      GqlQueries.article,
      variables: {'slug': slug},
    );
    final json = asMap(data['article']);
    if (json == null) return null;
    final article = ArticleModel.fromJson(json);
    return article.isPublished ? article : null;
  }

  Future<List<TierListModel>> fetchTierLists() async {
    final data = await _client.query(GqlQueries.tierLists);
    final tierLists = asMapList(data['tierLists'])
        .map(TierListModel.fromJson)
        .where((tierList) => tierList.isActive)
        .toList();
    tierLists.sort((a, b) => b.id.compareTo(a.id));
    return tierLists;
  }

  Future<TierListModel?> fetchTierList(int id) async {
    final data = await _client.query(
      GqlQueries.tierList,
      variables: {'id': id},
    );
    final json = asMap(data['tierList']);
    if (json == null) return null;
    final tierList = TierListModel.fromJson(json);
    return tierList.isActive ? tierList : null;
  }

  /// Daftar kartu unik untuk kuis GP (10 soal acak).
  Future<List<CardModel>> fetchQuizCards({int count = 10}) async {
    final cards = await fetchCards();
    final pool = List<CardModel>.from(cards)..shuffle();
    return pool.take(count).toList();
  }

  /// Dipakai halaman home: gabungan konten terbaru.
  Future<HomeFeed> fetchHomeFeed() async {
    final results = await Future.wait([
      fetchTierLists(),
      fetchDecks(),
      fetchGuides(),
      fetchArticles(),
    ]);

    final tierLists = results[0] as List<TierListModel>;
    final decks = results[1] as List<DeckModel>;
    final guides = results[2] as List<GuideModel>;
    final articles = results[3] as List<ArticleModel>;

    decks.sort((a, b) => b.id.compareTo(a.id));

    return HomeFeed(
      tierList: tierLists.isEmpty ? null : tierLists.first,
      latestDecks: decks.take(3).toList(),
      latestGuides: guides.take(3).toList(),
      latestArticles: articles.take(3).toList(),
    );
  }
}

/// Data ringkas untuk halaman Home.
class HomeFeed {
  final TierListModel? tierList;
  final List<DeckModel> latestDecks;
  final List<GuideModel> latestGuides;
  final List<ArticleModel> latestArticles;

  const HomeFeed({
    this.tierList,
    this.latestDecks = const [],
    this.latestGuides = const [],
    this.latestArticles = const [],
  });
}
