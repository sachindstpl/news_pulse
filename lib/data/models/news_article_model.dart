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
    super.publishedAt
});

  factory NewsArticleModel.fromJson(
      Map<String, dynamic> json
      ) {
    final id = json['id'] as int;
    final userId = json['userId'] as int;

    return NewsArticleModel(
      id: id,
      title: json['title'] as String,
      description: json['body'] as String,
      category: _categoryFromId(id),
      author: Author(
        id: userId,
        name: 'User $userId',
        email: null,
      ),
      source: const NewsSource(
        name: 'JSONPlaceholder',
        website:
        'https://jsonplaceholder.typicode.com',
      ),
      imageUrl: null,
      publishedAt: null,
    );
  }



  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': description,
      'category': category.name,
      'author': {
        'id': author.id,
        'name': author.name,
        'email': author.email,
      },
      'source': {
        'name': source.name,
        'website': source.website,
      },
      'imageUrl': imageUrl,
      'publishedAt':
      publishedAt?.toIso8601String(),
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