

import 'package:flutter/foundation.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/usecases/get_news.dart';

class NewsProvider extends ChangeNotifier {
  final GetNews getNews;
  NewsProvider({
    required this.getNews
});

  List<NewsArticle> _newsArticles = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'Technology';
  String _searchText = "";

  List<NewsArticle> get newsArticles => _newsArticles;
  bool get isLoading => _isLoading;

  String? get errorMessage =>
      _errorMessage;

  String get selectedCategory =>
      _selectedCategory;

  String get searchText => _searchText;

  List<NewsArticle> get filteredNews {
    var result = _newsArticles;

    if(_selectedCategory.isNotEmpty) {
      result = result
          .where(
          (article) => _categoryDisplayName(article.category) == _selectedCategory,
      ).toList();
    }
    if (_searchText.trim().isNotEmpty) {
      result = result
          .where(
            (article) => article.title
            .toLowerCase()
            .contains(
          _searchText.toLowerCase(),
        ),
      )
          .toList();
    }
    return result;
  }

  Future<void> loadNews() async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      _newsArticles = await getNews();

      _isLoading = false;

      notifyListeners();
    } catch (error) {
      _isLoading = false;
      _errorMessage = error.toString();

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