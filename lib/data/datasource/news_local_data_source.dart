import 'package:news_pulse/data/database/app_database.dart';
import 'package:news_pulse/data/models/cache_metadata_model.dart';
import 'package:news_pulse/data/models/news_article_model.dart';
import 'package:sqflite/sqflite.dart';

class NewsLocalDataSource {
  static const String newsCacheKey = 'news_cache';
  final AppDatabase database;

  NewsLocalDataSource({required this.database});

  Future<void> saveNews(List<NewsArticleModel> articles) async {
    final db = await database.database;

    final batch = db.batch();

    for(final article in articles){
      batch.insert(
          AppDatabase.newsTable,
          article.toDatabaseMap(),
      conflictAlgorithm: ConflictAlgorithm.replace);
    }
    
    batch.insert(
        AppDatabase.cacheTable,
    CacheMetadataModel(key: newsCacheKey,
        timeStamp: DateTime.now()).toDatabaseMap(),
      conflictAlgorithm: ConflictAlgorithm.replace
    );

    await batch.commit(
      noResult: true
    );
  }

  Future<List<NewsArticleModel>> getNews() async {
    final db = await database.database;

    final rows = await db.query(
      AppDatabase.newsTable,
      orderBy: 'id ASC'
    );

    return rows
        .map(
          (row) => NewsArticleModel.fromDatabaseMap(row),
        )
        .toList();
  }

  Future<DateTime?> getCacheTimeStamp() async {
    final db = await database.database;

    final rows = await db.query(
      AppDatabase.cacheTable,
      where: 'key = ?',
      whereArgs: [newsCacheKey],
      limit: 1
    );

    if(rows.isEmpty) {
      return null;
    }

    final metadata = CacheMetadataModel.fromDatabaseMap(
      rows.first
    );

    return metadata.timeStamp;

  }

  Future<bool> isCacheFresh({
    Duration maxAge = const Duration(minutes: 30)
  }) async {
    final timestamp = await getCacheTimeStamp();

    if(timestamp == null) {
      return false;
    }

    final age = DateTime.now().difference(timestamp);

    return age < maxAge;
  }

  Future<void> clearNews() async {
    final db = await database.database;
    await db.delete(
      AppDatabase.newsTable
    );

    await db.delete(
      AppDatabase.cacheTable,
      where : 'key = ?',
      whereArgs: [newsCacheKey]
    );
  }

}
