class GqlQueries {
  const GqlQueries._();

  static const String _archetypeCore = '''
  fragment ArchetypeCore on ArchetypeType {
    id
    name
    slug
    thumbnail
    description
    decksCount
  }
  ''';

  static const String _cardCore = '''
  fragment CardCore on CardType {
    id
    ygoprodeckId
    name
    slug
    imageUrl
    localImage
    type
    attribute
    genesysPoints
    description
    atk
    defense
    level
    race
    attributeName
  }
  ''';

  static const String _deckCore = '''
  fragment DeckCore on DeckType {
    id
    name
    slug
    description
    archetypeId
    difficulty
    isActive
    author
    source
    tournamentName
    placement
    eventDate
    totalGenesysPoints
    archetype {
      ...ArchetypeCore
    }
  }
  ''';

  static const String _guideCore = '''
  fragment GuideCore on GuideType {
    id
    archetypeId
    title
    slug
    description
    archetype {
      ...ArchetypeCore
    }
  }
  ''';

  static const String _tierItemCore = '''
  fragment TierItemCore on TierListItemType {
    id
    tierListId
    archetypeId
    tier
    featuredCardId
    position
    archetype {
      ...ArchetypeCore
    }
    featuredCard {
      ...CardCore
    }
  }
  ''';

  static const String cards = '''
  query Cards(\$search: String) {
    cards(search: \$search) {
      ...CardCore
    }
  }
  $_cardCore
  ''';

  static const String card = '''
  query Card(\$id: Int) {
    card(id: \$id) {
      ...CardCore
      decks {
        ...DeckCore
      }
    }
  }
  $_cardCore
  $_deckCore
  $_archetypeCore
  ''';

  static const String cardSynergy = '''
  query CardSynergy(\$cardId: Int!, \$limit: Int) {
    cardSynergy(cardId: \$cardId, limit: \$limit) {
      synergyCount
      card {
        ...CardCore
      }
    }
  }
  $_cardCore
  ''';

  static const String archetypes = '''
  query Archetypes {
    archetypes {
      ...ArchetypeCore
    }
  }
  $_archetypeCore
  ''';

  static const String decks = '''
  query Decks(\$archetype: String) {
    decks(archetype: \$archetype) {
      ...DeckCore
    }
  }
  $_deckCore
  $_archetypeCore
  ''';

  static const String deck = '''
  query Deck(\$id: Int) {
    deck(id: \$id) {
      ...DeckCore
      cards {
        id
        quantity
        cardRole
        card {
          ...CardCore
        }
      }
    }
  }
  $_deckCore
  $_archetypeCore
  $_cardCore
  ''';

  static const String deckBySlug = '''
  query DeckBySlug(\$slug: String) {
    deck(slug: \$slug) {
      ...DeckCore
      cards {
        id
        quantity
        cardRole
        card {
          ...CardCore
        }
      }
    }
  }
  $_deckCore
  $_archetypeCore
  $_cardCore
  ''';

  static const String guides = '''
  query Guides {
    guides {
      ...GuideCore
    }
  }
  $_guideCore
  $_archetypeCore
  ''';

  static const String guide = '''
  query Guide(\$slug: String!) {
    guide(slug: \$slug) {
      ...GuideCore
      content
    }
  }
  $_guideCore
  $_archetypeCore
  ''';

  static const String articles = '''
  query Articles {
    articles {
      id
      title
      slug
      thumbnail
      status
    }
  }
  ''';

  static const String article = '''
  query Article(\$slug: String!) {
    article(slug: \$slug) {
      id
      title
      slug
      thumbnail
      content
      status
    }
  }
  ''';

  static const String tierLists = '''
  query TierLists {
    tierLists {
      id
      name
      description
      isActive
      items {
        ...TierItemCore
      }
    }
  }
  $_tierItemCore
  $_archetypeCore
  $_cardCore
  ''';

  static const String tierList = '''
  query TierList(\$id: Int!) {
    tierList(id: \$id) {
      id
      name
      description
      isActive
      items {
        ...TierItemCore
      }
    }
  }
  $_tierItemCore
  $_archetypeCore
  $_cardCore
  ''';
}
