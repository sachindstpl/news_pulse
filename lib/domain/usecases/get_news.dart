import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';

class GetNews {
  final NewsRepository repository;

  GetNews({
    required this.repository
});

  Future<List<NewsArticle>> call() {
    return repository.getNews();
  }
}