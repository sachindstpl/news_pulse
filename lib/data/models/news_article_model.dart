import 'package:news_pulse/domain/entities/news_article.dart';

class NewsArticleModel extends NewsArticle {
  const NewsArticleModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.author,
    required super.source,
    super.imageUrl,
    super.publishedAt,
  });

  factory NewsArticleModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final userId = json['userId'] as int;

    return NewsArticleModel(
      id: id,
      title: json['title'] as String,
      description: json['body'] as String,
      category: _categoryFromId(id),
      author: Author(id: userId, name: 'User $userId', email: null),
      source: const NewsSource(
        name: 'JSONPlaceholder',
        website: 'https://jsonplaceholder.typicode.com',
      ),
      imageUrl: null,
      publishedAt: null,
    );
  }

  factory NewsArticleModel.fromDatabaseMap(Map<String, dynamic> map) {
    return NewsArticleModel(
      id: map['id'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      category: NewsCategory.values.firstWhere(
        (category) => category.name == map['category'],
      ),
      author: Author(
        id: map['authorId'] as int,
        name: map['authorName'] as String,
        email: map['authorEmail'] as String?,
      ),
      source: NewsSource(
        name: map['sourceName'] as String,
        website: map['sourceWebsite'] as String?,
      ),
      imageUrl: map['imageUrl'] as String?,
      publishedAt: map['publishedAt'] == null
          ? null
          : DateTime.parse(map['publishedAt'] as String),
    );
  }

  Map<String, dynamic> toDatabaseMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'authorId': author.id,
      'authorName': author.name,
      'authorEmail': author.email,
      'sourceName': source.name,
      'sourceWebsite': source.website,
      'imageUrl': imageUrl,
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': description,
      'category': category.name,
      'author': {'id': author.id, 'name': author.name, 'email': author.email},
      'source': {'name': source.name, 'website': source.website},
      'imageUrl': imageUrl,
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }

  static NewsCategory _categoryFromId(int id) {
    switch (id % 4) {
      case 0:
        return NewsCategory.technology;

      case 1:
        return NewsCategory.sports;

      case 2:
        return NewsCategory.business;

      default:
        return NewsCategory.science;
    }
  }
}
