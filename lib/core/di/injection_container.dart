
import 'package:get_it/get_it.dart';
import 'package:news_pulse/data/datasource/news_remote_data_source.dart';
import 'package:news_pulse/data/repositories/news_repository_impl.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';
import 'package:news_pulse/domain/usecases/get_news.dart';
import 'package:news_pulse/presentation/providers/news_provider.dart';

final GetIt getIt = GetIt.instance;

void setupDependencies() {
  // -----------------------------
  // Data Layer
  // -----------------------------

  getIt.registerLazySingleton<NewsRemoteDataSource>(
      () => NewsRemoteDataSource(),
  );

  getIt.registerLazySingleton<NewsRepository>(
      () => NewsRepositoryImpl(remoteDataSource: getIt<NewsRemoteDataSource>())
  );

  // -----------------------------
  // Domain Layer
  // -----------------------------

  getIt.registerLazySingleton<GetNews>(
      () => GetNews(repository: getIt<NewsRepository>()),
  );

  // -----------------------------
  // Presentation Layer
  // -----------------------------
  getIt.registerLazySingleton<NewsProvider>(
      () => NewsProvider(getNews: getIt<GetNews>()
      ),
  );
}