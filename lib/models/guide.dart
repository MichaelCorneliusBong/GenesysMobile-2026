import 'archetype.dart';
import 'parsing.dart';

class GuideModel {
  final int id;
  final int? archetypeId;
  final String title;
  final String slug;
  final String? description;
  final String? content;
  final Archetype? archetype;

  const GuideModel({
    required this.id,
    required this.title,
    required this.slug,
    this.archetypeId,
    this.description,
    this.content,
    this.archetype,
  });

  factory GuideModel.fromJson(Map<String, dynamic> json) {
    final archetypeJson = asMap(json['archetype']);
    return GuideModel(
      id: asInt(json['id']) ?? 0,
      archetypeId: asInt(json['archetypeId']),
      title: asString(json['title']) ?? 'Untitled Guide',
      slug: asString(json['slug']) ?? '',
      description: asString(json['description']),
      content: asString(json['content']),
      archetype:
          archetypeJson == null ? null : Archetype.fromJson(archetypeJson),
    );
  }
}
