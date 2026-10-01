import 'package:news_pulse/data/datasource/news_local_data_source.dart';
import 'package:news_pulse/data/datasource/news_remote_data_source.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource remoteDataSource;
  final NewsLocalDataSource localDataSource;

  NewsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource
});

  @override
  Future<List<NewsArticle>> getNews() async {
    try {
      final remoteNews = await remoteDataSource.fetchNews();

      await localDataSource.saveNews(
        remoteNews
      );

      return remoteNews;
    } catch(error) {
      final localNews = await localDataSource.getNews();

      if(localNews.isNotEmpty){
        return localNews;
      }

      rethrow;
    }
  }

}