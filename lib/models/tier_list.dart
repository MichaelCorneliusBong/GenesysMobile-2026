import 'archetype.dart';
import 'card.dart';
import 'parsing.dart';

class TierListItem {
  final int id;
  final int tierListId;
  final int? archetypeId;
  final String tier;
  final int? featuredCardId;
  final int position;
  final Archetype? archetype;
  final CardModel? featuredCard;

  const TierListItem({
    required this.id,
    required this.tierListId,
    required this.tier,
    this.archetypeId,
    this.featuredCardId,
    this.position = 1,
    this.archetype,
    this.featuredCard,
  });

  factory TierListItem.fromJson(Map<String, dynamic> json) {
    final archetypeJson = asMap(json['archetype']);
    final cardJson = asMap(json['featuredCard']);
    return TierListItem(
      id: asInt(json['id']) ?? 0,
      tierListId: asInt(json['tierListId']) ?? 0,
      archetypeId: asInt(json['archetypeId']),
      tier: (asString(json['tier']) ?? 'C').toUpperCase(),
      featuredCardId: asInt(json['featuredCardId']),
      position: asInt(json['position']) ?? 1,
      archetype:
          archetypeJson == null ? null : Archetype.fromJson(archetypeJson),
      featuredCard: cardJson == null ? null : CardModel.fromJson(cardJson),
    );
  }
}

class TierListModel {
  final int id;
  final String name;
  final String? description;
  final bool isActive;
  final List<TierListItem> items;

  const TierListModel({
    required this.id,
    required this.name,
    this.description,
    this.isActive = false,
    this.items = const [],
  });

  factory TierListModel.fromJson(Map<String, dynamic> json) {
    final items = asMapList(json['items']).map(TierListItem.fromJson).toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    return TierListModel(
      id: asInt(json['id']) ?? 0,
      name: asString(json['name']) ?? 'Untitled Tier List',
      description: asString(json['description']),
      isActive: asBool(json['isActive']),
      items: items,
    );
  }

  List<String> get tiers {
    const ordered = ['S', 'A', 'B', 'C'];
    final present = items.map((item) => item.tier).toSet();
    return ordered.where(present.contains).toList();
  }

  List<TierListItem> itemsInTier(String tier) =>
      items.where((item) => item.tier == tier).toList();

  TierListItem? get topItem => items.isEmpty ? null : items.first;
}
