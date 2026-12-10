import '../config/api_config.dart';
import 'deck.dart';
import 'parsing.dart';

/// Satu kartu Genesys beserta nilai GP dan statistik hasil parsing `raw_data`.
class CardModel {
  final int id;
  final int? ygoprodeckId;
  final String name;
  final String? slug;
  final String? imageUrl;
  final String? localImage;
  final String type;
  final String? attribute;
  final int genesysPoints;
  final String? description;
  final int? atk;
  final int? defense;
  final int? level;
  final String? race;
  final String? attributeName;
  final List<DeckModel> decks;

  const CardModel({
    required this.id,
    required this.name,
    this.ygoprodeckId,
    this.slug,
    this.imageUrl,
    this.localImage,
    this.type = 'Unknown',
    this.attribute,
    this.genesysPoints = 0,
    this.description,
    this.atk,
    this.defense,
    this.level,
    this.race,
    this.attributeName,
    this.decks = const [],
  });

  factory CardModel.fromJson(Map<String, dynamic> json) {
    return CardModel(
      id: asInt(json['id']) ?? 0,
      ygoprodeckId: asInt(json['ygoprodeckId']),
      name: asString(json['name']) ?? 'Unknown Card',
      slug: asString(json['slug']),
      imageUrl: asString(json['imageUrl']),
      localImage: asString(json['localImage']),
      type: asString(json['type']) ?? 'Unknown',
      attribute: asString(json['attribute']),
      genesysPoints: asInt(json['genesysPoints']) ?? 0,
      description: asString(json['description']),
      atk: asInt(json['atk']),
      defense: asInt(json['defense']),
      level: asInt(json['level']),
      race: asString(json['race']),
      attributeName: asString(json['attributeName']),
      decks: asMapList(json['decks']).map(DeckModel.fromJson).toList(),
    );
  }

  /// URL gambar absolut. Utamakan `imageUrl` (YGOPRODeck) karena file
  /// `/storage` di server bisa belum tersedia; fallback ke gambar lokal.
  String? get imageLink {
    final remote = ApiConfig.resolveImage(imageUrl);
    if (remote != null) return remote;

    final local = localImage;
    if (local == null || local.isEmpty) return null;
    final isAbsolute =
        local.startsWith('http://') || local.startsWith('https://');
    return ApiConfig.resolveImage(isAbsolute ? local : '/storage/$local');
  }

  bool get hasAtkDef => atk != null || defense != null;

  String get typeLabel => type;

  String get statsLabel {
    final parts = <String>[];
    if (level != null) parts.add('Level $level');
    if (attributeName != null) {
      parts.add(attributeName!);
    } else if (attribute != null) {
      parts.add(attribute!);
    }
    if (race != null) parts.add(race!);
    return parts.join(' • ');
  }

  String get atkDefLabel {
    final atkText = atk?.toString() ?? '—';
    final defText = defense?.toString() ?? '—';
    return 'ATK $atkText / DEF $defText';
  }
}

/// Kartu yang sering muncul bersama kartu lain di deck yang sama.
class CardSynergy {
  final CardModel card;
  final int synergyCount;

  const CardSynergy({required this.card, required this.synergyCount});

  factory CardSynergy.fromJson(Map<String, dynamic> json) {
    return CardSynergy(
      card: CardModel.fromJson(asMap(json['card']) ?? const {}),
      synergyCount: asInt(json['synergyCount']) ?? 0,
    );
  }
}
