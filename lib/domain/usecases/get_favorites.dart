import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/repositories/favorite_repository.dart';

class GetFavorites {
  final FavoriteRepository repository;
  GetFavorites({
    required this.repository
});

  Future<List<NewsArticle>> call(){
    return repository.getFavorites();
  }
}