import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/entities/news_user.dart';

abstract class NewsRepository {
  Future<List<NewsArticle>> getNews();
  Future<List<NewsArticle>> refreshNews();
  Future<List<NewsUser>> getUsers();
}