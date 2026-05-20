import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class FavoritesDB {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await init();
    return _db!;
  }

  static Future<Database> init() async {
    final path = join(await getDatabasesPath(), 'fav.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE favs(
            id TEXT PRIMARY KEY
          )
        ''');
      },
    );
  }

  static Future<void> toggle(String id) async {
    final dbClient = await db;

    final res = await dbClient.query(
      'favs',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (res.isEmpty) {
      await dbClient.insert('favs', {'id': id});
    } else {
      await dbClient.delete('favs', where: 'id = ?', whereArgs: [id]);
    }
  }

  static Future<List<String>> getAll() async {
    final dbClient = await db;
    final res = await dbClient.query('favs');
    return res.map((e) => e['id'] as String).toList();
  }
}
