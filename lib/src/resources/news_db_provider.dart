import 'dart:async';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/items_model.dart';
import 'repository.dart';

class NewsDbProvider implements Source, Cache {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, 'items4.db');

      return await openDatabase(
        path,
        version: 1,
        onCreate: (Database db, int version) async {
          await db.execute("""
            CREATE TABLE Items (
              id INTEGER PRIMARY KEY,
              type TEXT,
              by TEXT,
              time INTEGER,
              text TEXT,
              parent INTEGER,
              kids TEXT,
              dead INTEGER,
              deleted INTEGER,
              url TEXT,
              score INTEGER,
              title TEXT,
              descendants INTEGER
            )
          """);
        },
      );
    } catch (e) {
      print('Error initializing database: $e');
      rethrow;
    }
  }

  // TODO: persist and retrieve topIds
  @override
  Future<List<int>> fetchTopIds() async {
    return [];
  }

  @override
  Future<ItemModel?> fetchItem(int id) async {
    try {
      final db = await database;

      final maps = await db.query(
        'Items',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        return ItemModel.fromDb(maps.first);
      }

      return null;
    } catch (e) {
      print('Error fetching item $id from DB: $e');
      return null;
    }
  }

  @override
  Future<int> addItem(ItemModel item) async {
    try {
      final db = await database;

      return await db.insert(
        'Items',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error adding item ${item.id} to DB: $e');
      return 0;
    }
  }

  @override
  Future<int> clear() async {
    try {
      final db = await database;
      return await db.delete('Items');
    } catch (e) {
      print('Error clearing DB: $e');
      return 0;
    }
  }
}

final newsDbProvider = NewsDbProvider();
