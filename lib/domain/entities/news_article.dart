class NewsArticle {
  final int id;
  final String title;
  final String description;
  final NewsCategory category;
  final Author author;
  final NewsSource source;
  final String? imageUrl;
  final DateTime? publishedAt;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.author,
    required this.source,
    this.imageUrl,
    this.publishedAt
});
}

enum NewsCategory {
  technology,
  sports,
  business,
  science;
}

class Author {
  final int id;
  final String name;
  final String? email;

  const Author({
    required this.id,
    required this.name,
    this.email,
  });
}

class NewsSource {
  final String name;
  final String? website;

  const NewsSource({
    required this.name,
    this.website,
  });
}


