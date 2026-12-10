import 'archetype.dart';
import 'card.dart';
import 'parsing.dart';

enum DeckCardRole {
  main,
  extra,
  side;

  static DeckCardRole parse(dynamic value) {
    switch (asString(value)?.toLowerCase()) {
      case 'extra':
        return DeckCardRole.extra;
      case 'side':
        return DeckCardRole.side;
      default:
        return DeckCardRole.main;
    }
  }

  String get label {
    switch (this) {
      case DeckCardRole.main:
        return 'Main Deck';
      case DeckCardRole.extra:
        return 'Extra Deck';
      case DeckCardRole.side:
        return 'Side Deck';
    }
  }
}

/// Satu baris deck list (kartu + quantity + role).
class DeckCardEntry {
  final int id;
  final int quantity;
  final DeckCardRole role;
  final CardModel? card;

  const DeckCardEntry({
    required this.id,
    required this.quantity,
    required this.role,
    this.card,
  });

  factory DeckCardEntry.fromJson(Map<String, dynamic> json) {
    final cardJson = asMap(json['card']);
    return DeckCardEntry(
      id: asInt(json['id']) ?? 0,
      quantity: asInt(json['quantity']) ?? 1,
      role: DeckCardRole.parse(json['cardRole']),
      card: cardJson == null ? null : CardModel.fromJson(cardJson),
    );
  }
}

class DeckModel {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final int? archetypeId;
  final String difficulty;
  final bool isActive;
  final String? author;
  final String? source;
  final String? tournamentName;
  final String? placement;
  final DateTime? eventDate;
  final int totalGenesysPoints;
  final Archetype? archetype;
  final List<DeckCardEntry> deckCards;

  const DeckModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.archetypeId,
    this.difficulty = 'beginner',
    this.isActive = true,
    this.author,
    this.source,
    this.tournamentName,
    this.placement,
    this.eventDate,
    this.totalGenesysPoints = 0,
    this.archetype,
    this.deckCards = const [],
  });

  factory DeckModel.fromJson(Map<String, dynamic> json) {
    final archetypeJson = asMap(json['archetype']);
    return DeckModel(
      id: asInt(json['id']) ?? 0,
      name: asString(json['name']) ?? 'Untitled Deck',
      slug: asString(json['slug']) ?? '',
      description: asString(json['description']),
      archetypeId: asInt(json['archetypeId']),
      difficulty: asString(json['difficulty']) ?? 'beginner',
      isActive: asBool(json['isActive'], fallback: true),
      author: asString(json['author']),
      source: asString(json['source']),
      tournamentName: asString(json['tournamentName']),
      placement: asString(json['placement']),
      eventDate: asDate(json['eventDate']),
      totalGenesysPoints: asInt(json['totalGenesysPoints']) ?? 0,
      archetype:
          archetypeJson == null ? null : Archetype.fromJson(archetypeJson),
      deckCards: asMapList(json['cards']).map(DeckCardEntry.fromJson).toList(),
    );
  }

  String get difficultyLabel {
    switch (difficulty.toLowerCase()) {
      case 'advanced':
        return 'Advanced';
      case 'intermediate':
        return 'Intermediate';
      default:
        return 'Beginner';
    }
  }

  /// Total GP dihitung ulang dari kartu main + extra bila detail tersedia.
  /// Memakai nilai dari server jika belum ada kartu yang dimuat.
  int get computedGenesysPoints {
    final mainAndExtra = deckCards.where(
      (entry) => entry.role != DeckCardRole.side && entry.card != null,
    );
    if (mainAndExtra.isEmpty) return totalGenesysPoints;
    return mainAndExtra.fold<int>(
      0,
      (sum, entry) => sum + entry.card!.genesysPoints * entry.quantity,
    );
  }

  int get cardCount => deckCards.fold<int>(0, (sum, entry) => sum + entry.quantity);

  List<DeckCardEntry> entriesFor(DeckCardRole role) =>
      deckCards.where((entry) => entry.role == role).toList()
        ..sort((a, b) => (a.card?.name ?? '')
            .toLowerCase()
            .compareTo((b.card?.name ?? '').toLowerCase()));

  String? get tournamentLabel {
    if (tournamentName == null) return null;
    if (placement == null) return tournamentName;
    return '$tournamentName • $placement';
  }
}
