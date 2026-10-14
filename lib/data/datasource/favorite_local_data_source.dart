import 'package:news_pulse/data/database/app_database.dart';
import 'package:news_pulse/data/models/news_article_model.dart';
import 'package:sqflite/sqflite.dart';

class FavoriteLocalDataSource {
  final AppDatabase database;

  FavoriteLocalDataSource({required this.database});

  Future<void> addFavorite(NewsArticleModel article) async {
    final db = await database.database;

    await db.insert(
      AppDatabase.favorites,
      article.toDatabaseMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(
      int articleId
      ) async {
    final db = await database.database;

    db.delete(
      AppDatabase.favorites,
      where: 'id = ?',
      whereArgs: [articleId]
    );
  }

  Future<List<NewsArticleModel>> getFavorites() async {
    final db = await database.database;

    final rows = await db.query(
      AppDatabase.favorites,
      orderBy:'id DESC'
    );

    return rows
        .map(
        (row) => NewsArticleModel.fromDatabaseMap(row)
    ).toList();
  }

  Future<bool> isFavorite(int articleId) async {
    final db = await database.database;

    final rows = await db.query(
      'favorites',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [articleId],
      limit: 1,
    );

    return rows.isNotEmpty;
  }
}
