import 'package:news_pulse/data/datasource/news_local_data_source.dart';
import 'package:news_pulse/data/datasource/news_remote_data_source.dart';
import 'package:news_pulse/data/datasource/news_users_remote_data_source.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/domain/entities/news_user.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource remoteDataSource;
  final NewsLocalDataSource localDataSource;
  final NewsUsersRemoteDataSource newsUsersRemoteDataSource;

  NewsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.newsUsersRemoteDataSource
  });

  @override
  Future<List<NewsArticle>> getNews() async {
    // 1. Check whether cache is fresh.
    final isFresh = await localDataSource.isCacheFresh();

    if (isFresh) {
      final cachedNews = await localDataSource.getNews();

      if (cachedNews.isNotEmpty) {
        return cachedNews;
      }
    }

    // 2. Cache is missing or stale.
    try {
      final remoteNews = await remoteDataSource.fetchNews();

      await localDataSource.saveNews(remoteNews);

      return remoteNews;
    } catch (error) {
      // 3. API failed.
      final cachedNews = await localDataSource.getNews();

      if (cachedNews.isNotEmpty) {
        return cachedNews;
      }
      rethrow;
    }
  }

  @override
  Future<List<NewsArticle>> refreshNews() async {
    // Always request fresh data.
    final remoteNews = await remoteDataSource.fetchNews();

    // Replace/update local cache.
    await localDataSource.saveNews(remoteNews);
    return remoteNews;
  }

  @override
  Future<List<NewsUser>> getUsers() async {
    return await newsUsersRemoteDataSource.fetchUsers();
  }
}
