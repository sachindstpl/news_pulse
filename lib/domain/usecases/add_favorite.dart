import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/repositories/favorite_repository.dart';

class AddFavorite {
  final FavoriteRepository repository;

  AddFavorite({
    required this.repository
});

  Future<void> call(NewsArticle article) {
    return repository.addFavorite(article);
  }
}