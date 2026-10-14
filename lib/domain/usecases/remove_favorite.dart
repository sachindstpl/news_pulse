import 'package:news_pulse/domain/repositories/favorite_repository.dart';

class RemoveFavorite {
  final FavoriteRepository repository;

  RemoveFavorite({
    required this.repository
});

  Future<void> call(int articleId){
    return repository.removeFavorite(articleId);
  }
}