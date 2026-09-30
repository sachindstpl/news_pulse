import 'package:news_pulse/data/datasource/news_remote_data_source.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource remoteDataSource;
  NewsRepositoryImpl({
    required this.remoteDataSource
});

  @override
  Future<List<NewsArticle>> getNews() async {
    return remoteDataSource.fetchNews();
  }

}