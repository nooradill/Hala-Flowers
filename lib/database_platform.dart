
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

Future<void> initializeDatabase() async {
  if (Platform.isWindows || Platform.isLinux) {
    ffi.sqfliteFfiInit();
    sqflite.databaseFactory = ffi.databaseFactoryFfi;

    if (Platform.isWindows) {
      final folder = Directory(
        join(
          Platform.environment['LOCALAPPDATA'] ?? Directory.current.path,
          'BloomFlowerShop',
        ),
      );
      await folder.create(recursive: true);
      await sqflite.databaseFactory.setDatabasesPath(folder.path);
    }
  }
}
