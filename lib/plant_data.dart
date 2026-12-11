import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class PlantData {
  PlantData._();

  static final PlantData instance = PlantData._();

  Future<Database>? _opening;

  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    try {
      const filename = 'PlantDetect.db';
      final factory = kIsWeb ? databaseFactoryFfiWeb : databaseFactory;
      final databasePath = kIsWeb
          ? filename
          : path.join(await factory.getDatabasesPath(), filename);

      return await factory.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onConfigure: (db) async {
            await db.execute('PRAGMA foreign_keys = ON');
          },
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                nom TEXT NOT NULL,
                gmail TEXT NOT NULL UNIQUE,
                password TEXT NOT NULL,
                date_naissance TEXT NOT NULL
              )
            ''');
          },
        ),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }
}