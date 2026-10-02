import 'package:news_pulse/domain/entities/news_article.dart';

abstract class NewsRepository {
  Future<List<NewsArticle>> getNews();
  Future<List<NewsArticle>> refreshNews();
}