import 'package:flutter/foundation.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/usecases/add_favorite.dart';
import 'package:news_pulse/domain/usecases/check_favorite.dart';
import 'package:news_pulse/domain/usecases/get_favorites.dart';
import 'package:news_pulse/domain/usecases/remove_favorite.dart';

class FavoritesProvider extends ChangeNotifier {
  final AddFavorite addFavoriteUseCase;
  final RemoveFavorite removeFavoriteUseCase;
  final GetFavorites getFavoritesUseCase;
  final CheckFavorite checkFavoriteUseCase;

  FavoritesProvider({
    required this.addFavoriteUseCase,
    required this.removeFavoriteUseCase,
    required this.checkFavoriteUseCase,
    required this.getFavoritesUseCase
  });

  List<NewsArticle> _favorites = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NewsArticle> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadFavorites() async {
    _isLoading = true;

    try {
      _favorites = await getFavoritesUseCase();
    } catch (error) {
      _errorMessage = error.toString();
  } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> isFavourite(int articleId) {
    return checkFavoriteUseCase(articleId);
  }

  Future<void> toggleFavorite(NewsArticle article) async {
    try {
      final exist = await checkFavoriteUseCase(article.id);

      if(exist) {
        await removeFavoriteUseCase(article.id);
      } else {
        await addFavoriteUseCase(article);
      }

      await loadFavorites();
    } catch(error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }
}