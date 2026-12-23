import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'flower.dart';

// SQLite stores the shopping cart on the user's device.
class ShopDatabase {
  Database? _database;

  Future<Database> _open() async {
    if (_database != null) return _database!;
    final databasePath = kIsWeb
        ? 'hala_flowers_v2.db'
        : join(await getDatabasesPath(), 'hala_flowers_v2.db');
    _database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE cart (name TEXT PRIMARY KEY, price INTEGER, quantity INTEGER)',
        );
      },
    );
    return _database!;
  }

  Future<void> add(Flower flower) async {
    if (!flower.available) throw StateError('Flower not available');
    final db = await _open();
    await db.transaction((txn) async {
      final rows = await txn.query(
        'cart',
        where: 'name = ?',
        whereArgs: [flower.name],
      );
      if (rows.isEmpty) {
        await txn.insert('cart', {
          'name': flower.name,
          'price': flower.price,
          'quantity': 1,
        });
      } else {
        int quantity = rows.first['quantity'] as int;
        await txn.update(
          'cart',
          {'quantity': quantity + 1},
          where: 'name = ?',
          whereArgs: [flower.name],
        );
      }
    });
  }

  Future<List<Map<String, Object?>>> getCart() async {
    final db = await _open();
    return db.query('cart', orderBy: 'name');
  }

  Future<void> setQuantity(String name, int quantity) async {
    final db = await _open();
    if (quantity <= 0) {
      await db.delete('cart', where: 'name = ?', whereArgs: [name]);
    } else {
      await db.update(
        'cart',
        {'quantity': quantity},
        where: 'name = ?',
        whereArgs: [name],
      );
    }
  }
}
