import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const String _databaseName = 'newspulse.db';
  static const int _databaseVersion = 1;

  static const String newsTable = 'news';
  Database? _database;

  Future<Database> get database async {
    if(_database != null) {
      return _database!;
    }

    _database = await _openDatabase();
    return _database!;
  }

  Future<Database?> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(
      databasePath,
      _databaseName
    );

    return openDatabase(
        path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database database,
      int version) async {
    await database.execute('''
    CREATE TABLE $newsTable (
    id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NUll,
    category TEXT NOT NULL,
      authorId INTEGER NOT NULL,
        authorName TEXT NOT NULL,
        authorEmail TEXT,
        sourceName TEXT NOT NULL,
        sourceWebsite TEXT,
        imageUrl TEXT,
        publishedAt TEXT
    )
    ''');
  }
}