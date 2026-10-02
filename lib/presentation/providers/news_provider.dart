

import 'package:flutter/foundation.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/usecases/get_news.dart';
import 'package:news_pulse/domain/usecases/refresh_news.dart';

class NewsProvider extends ChangeNotifier {
  final GetNews getNewsUseCase;
  final RefreshNews refreshNewsUseCase;
  NewsProvider({
    required this.getNewsUseCase,
    required this.refreshNewsUseCase
});

  List<NewsArticle> _newsArticles = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  String _selectedCategory = 'Technology';
  String _searchText = "";

  List<NewsArticle> get newsArticles => _newsArticles;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;

  String? get errorMessage =>
      _errorMessage;

  String get selectedCategory =>
      _selectedCategory;

  String get searchText => _searchText;

  List<NewsArticle> get filteredNews {
   return _newsArticles.where((article) {
     final matchesCategory = _categoryDisplayName(article.category) ==
     _selectedCategory;

     final matchesSearch =
     article.title
         .toLowerCase()
         .contains(
       _searchText.toLowerCase(),
     );

     return matchesCategory &&
         matchesSearch;
   }).toList();
  }

  Future<void> loadNews() async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      _newsArticles = await getNewsUseCase();

      _isLoading = false;

      notifyListeners();
    } catch (error) {
      _isLoading = false;
      _errorMessage = error.toString();

      notifyListeners();
    }
  }

  Future<void> refreshNews() async {
    _isRefreshing = true;
    _errorMessage = null;

    notifyListeners();

    try {
      _newsArticles = await refreshNewsUseCase();
      _isRefreshing = false;
      notifyListeners();
    } catch (error) {

      _isRefreshing = false;

      _errorMessage =
          error.toString();

      notifyListeners();
    }
  }

  void selectCategory(String category) {
    _selectedCategory = category;

    notifyListeners();
  }

  void searchNews(String searchText) {
    _searchText = searchText.trim();

    notifyListeners();
  }

  void clearSearch() {
    _searchText = '';

    notifyListeners();
  }

}

String _categoryDisplayName(
    NewsCategory category,
    ) {
  switch (category) {
    case NewsCategory.technology:
      return 'Technology';

    case NewsCategory.sports:
      return 'Sports';

    case NewsCategory.business:
      return 'Business';

    case NewsCategory.science:
      return 'Science';
  }
}