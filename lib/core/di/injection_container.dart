import 'package:get_it/get_it.dart';
import 'package:news_pulse/data/database/app_database.dart';
import 'package:news_pulse/data/datasource/favorite_local_data_source.dart';
import 'package:news_pulse/data/datasource/news_local_data_source.dart';
import 'package:news_pulse/data/datasource/news_remote_data_source.dart';
import 'package:news_pulse/data/datasource/news_users_remote_data_source.dart';
import 'package:news_pulse/data/repositories/favorites_repository_impl.dart';
import 'package:news_pulse/data/repositories/news_repository_impl.dart';
import 'package:news_pulse/domain/repositories/favorite_repository.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';
import 'package:news_pulse/domain/usecases/add_favorite.dart';
import 'package:news_pulse/domain/usecases/check_favorite.dart';
import 'package:news_pulse/domain/usecases/get_favorites.dart';
import 'package:news_pulse/domain/usecases/get_news.dart';
import 'package:news_pulse/domain/usecases/get_users.dart';
import 'package:news_pulse/domain/usecases/refresh_news.dart';
import 'package:news_pulse/domain/usecases/remove_favorite.dart';
import 'package:news_pulse/presentation/providers/favorites_provider.dart';
import 'package:news_pulse/presentation/providers/news_provider.dart';
import 'package:news_pulse/presentation/providers/theme_provider.dart';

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

  getIt.registerLazySingleton<FavoriteLocalDataSource>(
    () => FavoriteLocalDataSource(database: getIt<AppDatabase>()),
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

  getIt.registerLazySingleton<FavoriteRepository>(
    () => FavoritesRepositoryImpl(
        favoriteLocalDataSource: getIt<FavoriteLocalDataSource>()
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

  getIt.registerLazySingleton<AddFavorite>(
      () => AddFavorite(repository: getIt<FavoriteRepository>()),
  );

  getIt.registerLazySingleton<RemoveFavorite>(
        () => RemoveFavorite(repository: getIt<FavoriteRepository>()),
  );

  getIt.registerLazySingleton<CheckFavorite>(
        () => CheckFavorite(repository: getIt<FavoriteRepository>()),
  );

  getIt.registerLazySingleton<GetFavorites>(
        () => GetFavorites(repository: getIt<FavoriteRepository>()),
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

  getIt.registerLazySingleton<ThemeProvider>(
      () => ThemeProvider(),
  );

  getIt.registerFactory<FavoritesProvider>(
        () => FavoritesProvider(
      addFavoriteUseCase: getIt<AddFavorite>(),
      removeFavoriteUseCase: getIt<RemoveFavorite>(),
      getFavoritesUseCase: getIt<GetFavorites>(),
      checkFavoriteUseCase: getIt<CheckFavorite>(),
    ),
  );



}
