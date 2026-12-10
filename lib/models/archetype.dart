import '../config/api_config.dart';
import 'deck.dart';
import 'guide.dart';
import 'parsing.dart';

class Archetype {
  final int id;
  final String name;
  final String slug;
  final String? thumbnail;
  final String? description;
  final int decksCount;
  final List<DeckModel> decks;
  final List<GuideModel> guides;

  const Archetype({
    required this.id,
    required this.name,
    required this.slug,
    this.thumbnail,
    this.description,
    this.decksCount = 0,
    this.decks = const [],
    this.guides = const [],
  });

  factory Archetype.fromJson(Map<String, dynamic> json) {
    return Archetype(
      id: asInt(json['id']) ?? 0,
      name: asString(json['name']) ?? 'Unknown Archetype',
      slug: asString(json['slug']) ?? '',
      thumbnail: asString(json['thumbnail']),
      description: asString(json['description']),
      decksCount: asInt(json['decksCount']) ?? 0,
      decks: asMapList(json['decks']).map(DeckModel.fromJson).toList(),
      guides: asMapList(json['guides']).map(GuideModel.fromJson).toList(),
    );
  }

  String? get imageLink => ApiConfig.resolveImage(thumbnail);

  bool get hasDecks => decks.isNotEmpty;
}
