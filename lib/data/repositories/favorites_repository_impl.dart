import 'package:news_pulse/data/datasource/favorite_local_data_source.dart';
import 'package:news_pulse/data/models/news_article_model.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/repositories/favorite_repository.dart';

class FavoritesRepositoryImpl implements FavoriteRepository {
  final FavoriteLocalDataSource favoriteLocalDataSource;

  FavoritesRepositoryImpl({required this.favoriteLocalDataSource});


  NewsArticleModel _toModel(NewsArticle article) {
    return NewsArticleModel(
      id: article.id,
      title: article.title,
      description: article.description,
      category: article.category,
      author: article.author,
      source: article.source,
      imageUrl: article.imageUrl,
      publishedAt: article.publishedAt,
    );
  }

  @override
  Future<void> addFavorite(NewsArticle article) {
    return favoriteLocalDataSource.addFavorite(
      _toModel(article)
    );
  }

  @override
  Future<List<NewsArticle>> getFavorites() {
    return favoriteLocalDataSource.getFavorites();
  }

  @override
  Future<bool> isFavorite(int articleId) {
    return favoriteLocalDataSource.isFavorite(articleId);
  }

  @override
  Future<void> removeFavorite(int articleId) {
    return favoriteLocalDataSource.removeFavorite(articleId);
  }
}
