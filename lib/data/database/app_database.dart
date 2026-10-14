import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const String _databaseName = 'newspulse.db';
  static const int _databaseVersion = 3;

  static const String newsTable = 'news';
  static const String cacheTable = 'cache_metadata';
  static const String favorites = 'favorites';
  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _openDatabase();
    return _database!;
  }

  Future<Database?> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database database, int version) async {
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

    await database.execute('''
    CREATE TABLE $cacheTable (
    key TEXT PRIMARY KEY,
    timestamp INTEGER NOT NULL
    )
    ''');

    await database.execute('''
    CREATE TABLE $favorites (
    id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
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



  Future<void> _onUpgrade(Database database, int oldVersion,
      int newVersion) async {
    if (oldVersion < 3) {
      await database.execute(
          '''
        CREATE TABLE $cacheTable (
         key TEXT PRIMARY KEY,
         timestamp INTEGER NOT NULL
        )
        ''');

      await database.execute(
          '''
        CREATE TABLE $favorites (
         id INTEGER PRIMARY KEY,
         title TEXT NOT NULL,
         description TEXT NOT NULL,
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
}
