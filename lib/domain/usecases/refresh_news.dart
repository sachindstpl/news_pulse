import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';

class RefreshNews {
  final NewsRepository repository;

  const RefreshNews({
    required this.repository
});

  Future<List<NewsArticle>> call() {
    return repository.refreshNews();
  }
}