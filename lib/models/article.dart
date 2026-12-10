import '../config/api_config.dart';
import 'parsing.dart';

class ArticleModel {
  final int id;
  final String title;
  final String slug;
  final String? thumbnail;
  final String? content;
  final String status;

  const ArticleModel({
    required this.id,
    required this.title,
    required this.slug,
    this.thumbnail,
    this.content,
    this.status = 'draft',
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: asInt(json['id']) ?? 0,
      title: asString(json['title']) ?? 'Untitled Article',
      slug: asString(json['slug']) ?? '',
      thumbnail: asString(json['thumbnail']),
      content: asString(json['content']),
      status: asString(json['status']) ?? 'draft',
    );
  }

  bool get isPublished => status.toLowerCase() == 'published';

  String? get imageLink => ApiConfig.resolveImage(thumbnail);
}
