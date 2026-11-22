import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/constants.dart';
import 'package:habisin/data/local/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _oldCatalogTables = <String>[
  '''CREATE TABLE catalog_categories (
       id INTEGER PRIMARY KEY, name TEXT NOT NULL, icon TEXT,
       sort_order INTEGER NOT NULL DEFAULT 0)''',
  '''CREATE TABLE catalog_ingredients (
       id INTEGER PRIMARY KEY, category_id INTEGER NOT NULL, name TEXT NOT NULL,
       icon TEXT, default_storage TEXT NOT NULL, shelf_life_fridge_days INTEGER,
       shelf_life_freezer_days INTEGER, shelf_life_pantry_days INTEGER,
       standard_weight_kg REAL, avg_price_per_kg_idr INTEGER,
       emission_factor_kgco2e_per_kg REAL, source_note TEXT,
       is_popular INTEGER NOT NULL DEFAULT 0)''',
  '''CREATE TABLE catalog_ingredient_units (
       id INTEGER PRIMARY KEY, ingredient_id INTEGER NOT NULL, unit TEXT NOT NULL,
       kg_per_unit REAL, source_note TEXT)''',
  '''CREATE TABLE catalog_recipes (
       id INTEGER PRIMARY KEY, category_id INTEGER NOT NULL, title TEXT NOT NULL,
       summary TEXT, image TEXT, steps_text TEXT NOT NULL,
       cook_time_minutes INTEGER, source_note TEXT)''',
  '''CREATE TABLE catalog_recipe_ingredients (
       id INTEGER PRIMARY KEY, recipe_id INTEGER NOT NULL, ingredient_id INTEGER,
       name TEXT NOT NULL, quantity REAL, unit TEXT,
       sort_order INTEGER NOT NULL DEFAULT 0)''',
  '''CREATE TABLE catalog_articles (
       id INTEGER PRIMARY KEY, title TEXT NOT NULL, summary TEXT NOT NULL,
       body TEXT NOT NULL, image TEXT, source_name TEXT NOT NULL,
       source_url TEXT, published_at TEXT NOT NULL,
       sort_order INTEGER NOT NULL DEFAULT 0)''',
];

Future<int> _count(Database db, String table, [String? where]) async {
  final sql = where == null
      ? 'SELECT COUNT(*) AS n FROM $table'
      : 'SELECT COUNT(*) AS n FROM $table WHERE $where';
  final rows = await db.rawQuery(sql);
  return rows.first['n'] as int;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('upgrade v1 ke v3 dua kali tidak menghilangkan pantry_items', () async {
    final path = '${await getDatabasesPath()}${Platform.pathSeparator}habisin.db';
    final file = File(path);
    if (file.existsSync()) file.deleteSync();

    final old = await openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''CREATE TABLE pantry_items (
           id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER NOT NULL,
           name TEXT NOT NULL, category_id INTEGER NOT NULL, storage TEXT NOT NULL,
           quantity_kg REAL, bought_at TEXT NOT NULL, expires_at TEXT NOT NULL,
           status TEXT NOT NULL)''');
      for (final sql in _oldCatalogTables) {
        await db.execute(sql);
      }
      await db.execute('CREATE TABLE app_meta (key TEXT PRIMARY KEY, value TEXT)');
    });
    for (var i = 1; i <= 3; i++) {
      await old.insert('pantry_items', {
        'user_id': 1,
        'name': 'Bahan $i',
        'category_id': 1,
        'storage': 'fridge',
        'quantity_kg': 0.5,
        'bought_at': '2026-11-20',
        'expires_at': '2026-11-25',
        'status': 'active',
      });
    }
    await old.insert('app_meta', {
      'key': AppConstants.metaCatalogVersion,
      'value': '2',
    });
    await old.close();

    for (var pass = 1; pass <= 2; pass++) {
      await AppDatabase.instance.initialize();
      final db = await AppDatabase.instance.database;

      expect(await _count(db, 'pantry_items'), 3, reason: 'pass $pass');
      expect(await _count(db, 'catalog_recipes'), 15, reason: 'pass $pass');
      expect(
        await _count(db, 'catalog_recipe_ingredients'),
        88,
        reason: 'pass $pass',
      );
      expect(
        await _count(db, 'catalog_recipe_ingredients', 'ingredient_id IS NOT NULL'),
        26,
        reason: 'pass $pass',
      );
      expect(
        await _count(db, 'catalog_recipe_ingredients', 'ingredient_id IS NULL'),
        62,
        reason: 'pass $pass',
      );
      expect(
        await AppDatabase.instance.getMetaInt(AppConstants.metaCatalogVersion),
        3,
        reason: 'pass $pass',
      );

      final usedIds = <int>{};
      for (final line in await db.query('catalog_recipe_ingredients')) {
        final ingredientId = line['ingredient_id'];
        if (ingredientId is int) usedIds.add(ingredientId);
        final encoded = line['alt_ingredient_ids'];
        if (encoded is String) {
          final decoded = jsonDecode(encoded) as List<dynamic>;
          for (final id in decoded) {
            if (id is int) usedIds.add(id);
          }
        }
      }
      final unused = (await db.query('catalog_ingredients', columns: ['id']))
          .map((row) => row['id'])
          .whereType<int>()
          .where((id) => !usedIds.contains(id))
          .toList();
      expect(unused, isEmpty, reason: 'pass $pass');
      final info = await db.rawQuery(
        'PRAGMA table_info(catalog_recipe_ingredients)',
      );
      expect(
        info.map((row) => row['name']).contains('alt_ingredient_ids'),
        isTrue,
        reason: 'pass $pass',
      );

      await AppDatabase.instance.close();
    }
  });
}
