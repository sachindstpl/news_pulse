import 'package:news_pulse/data/database/app_database.dart';
import 'package:news_pulse/data/models/news_article_model.dart';
import 'package:sqflite/sqflite.dart';

class NewsLocalDataSource {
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

  Future<void> clearNews() async {
    final db = await database.database;
    await db.delete(
      AppDatabase.newsTable
    );
  }


}
