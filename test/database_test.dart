import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;
import 'package:bloom_shop/database.dart';
import 'package:bloom_shop/flower.dart';

void main() {
  test('SQLite stores, reloads, updates and deletes cart items', () async {
    ffi.sqfliteFfiInit();
    sqflite.databaseFactory = ffi.databaseFactoryFfi;
    final folder = await Directory.systemTemp.createTemp('bloom_test_');
    await sqflite.databaseFactory.setDatabasesPath(folder.path);

    final db = ShopDatabase();
    await db.add(flowers[0]);
    await db.add(flowers[0]);
    expect((await db.getCart()).single['quantity'], 2);

    // A newly constructed instance reads the same stored database.
    final reopened = ShopDatabase();
    expect((await reopened.getCart()).single['quantity'], 2);
    await reopened.setQuantity(flowers[0].name, 3);
    await reopened.add(flowers[1]);
    await reopened.setQuantity(flowers[1].name, 0);
    expect((await reopened.getCart()).single['quantity'], 3);
    await reopened.setQuantity(flowers[0].name, 0);
    expect(await reopened.getCart(), isEmpty);
    // Close the shared handle before deleting the temporary directory.
    final handle = await sqflite.openDatabase(
      '${folder.path}${Platform.pathSeparator}hala_flowers_v2.db',
    );
    await handle.close();
    await folder.delete(recursive: true);
  });
}
