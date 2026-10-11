import 'package:get_it/get_it.dart';
import 'package:news_pulse/data/database/app_database.dart';
import 'package:news_pulse/data/datasource/news_local_data_source.dart';
import 'package:news_pulse/data/datasource/news_remote_data_source.dart';
import 'package:news_pulse/data/datasource/news_users_remote_data_source.dart';
import 'package:news_pulse/data/repositories/news_repository_impl.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';
import 'package:news_pulse/domain/usecases/get_news.dart';
import 'package:news_pulse/domain/usecases/get_users.dart';
import 'package:news_pulse/domain/usecases/refresh_news.dart';
import 'package:news_pulse/presentation/providers/news_provider.dart';

final GetIt getIt = GetIt.instance;

void setupDependencies() {
  // -----------------------------
  // Database
  // -----------------------------
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // -----------------------------
  // Data Sources
  // -----------------------------
  getIt.registerLazySingleton<NewsRemoteDataSource>(
    () => NewsRemoteDataSource(),
  );

  getIt.registerLazySingleton<NewsLocalDataSource>(
    () => NewsLocalDataSource(database: getIt<AppDatabase>()),
  );

  getIt.registerLazySingleton<NewsUsersRemoteDataSource>(
      () => NewsUsersRemoteDataSource(),
  );

  // -----------------------------
  // Repository
  // -----------------------------

  getIt.registerLazySingleton<NewsRepository>(
    () => NewsRepositoryImpl(
      remoteDataSource: getIt<NewsRemoteDataSource>(),
      localDataSource: getIt<NewsLocalDataSource>(),
      newsUsersRemoteDataSource: getIt<NewsUsersRemoteDataSource>(),
    ),
  );

  // -----------------------------
  // Use Case
  // -----------------------------

  getIt.registerLazySingleton<GetNews>(
    () => GetNews(repository: getIt<NewsRepository>()),
  );

  getIt.registerLazySingleton<RefreshNews>(
    () => RefreshNews(repository: getIt<NewsRepository>()),
  );

  getIt.registerLazySingleton<GetUsers>(
      () => GetUsers(repository: getIt<NewsRepository>()),
  );

  // -----------------------------
  // Presentation Layer
  // -----------------------------
  getIt.registerFactory<NewsProvider>(
    () => NewsProvider(
      getNewsUseCase: getIt<GetNews>(),
      refreshNewsUseCase: getIt<RefreshNews>(),
      getUserUseCase: getIt<GetUsers>(),
    ),
  );
}
