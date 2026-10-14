import '../entities/news_article.dart';

abstract class FavoriteRepository {
  Future<void> addFavorite(NewsArticle article);

  Future<void> removeFavorite(int articleId);

  Future<List<NewsArticle>> getFavorites();

  Future<bool> isFavorite(int articleId);
}