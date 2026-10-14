import 'package:news_pulse/domain/repositories/favorite_repository.dart';

class CheckFavorite {
  final FavoriteRepository repository;
  
  CheckFavorite({
    required this.repository
});
  
  Future<bool> call(int articleId){
    return repository.isFavorite(articleId);
  }
}