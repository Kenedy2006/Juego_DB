import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/favorite.dart';

class FavoritesService {
  static final FavoritesService instance = FavoritesService._init();
  static Database? _database;

  FavoritesService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('favorites_db_v1.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE favorites ( 
        id INTEGER PRIMARY KEY, 
        name TEXT NOT NULL,
        image TEXT NOT NULL,
        race TEXT NOT NULL,
        originPlanet TEXT NOT NULL,
        comment TEXT NOT NULL
      )
    ''');
  }

  Future<void> addFavorite(Favorite favorite) async {
    final db = await instance.database;
    await db.insert(
      'favorites', 
      favorite.toMap(), 
      conflictAlgorithm: ConflictAlgorithm.replace
    );
  }

  Future<List<Favorite>> getFavorites() async {
    final db = await instance.database;
    final result = await db.query('favorites');
    return result.map((json) => Favorite.fromMap(json)).toList();
  }

  Future<void> updateFavorite(Favorite favorite) async {
    final db = await instance.database;
    await db.update(
      'favorites',
      favorite.toMap(),
      where: 'id = ?',
      whereArgs: [favorite.id],
    );
  }

  Future<void> deleteFavorite(int id) async {
    final db = await instance.database;
    await db.delete(
      'favorites',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> isFavorite(int id) async {
    final db = await instance.database;
    final result = await db.query(
      'favorites',
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty;
  }
}
