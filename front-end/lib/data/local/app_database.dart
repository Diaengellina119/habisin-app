import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/calc.dart';
import '../../core/constants.dart';
import '../../core/seed_policy.dart';

/// SQLite lokal. Skema mengikuti PRD bagian 6.3.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  /// Versi 3: kolom alt_ingredient_ids ditambahkan dan katalog v3 dimuat ulang.
  /// Versi 2 memastikan kolom pantry_items milik PRD 6.3 ada untuk instalasi lama.
  static const int _schemaVersion = 3;

  Future<Database>? _database;
  Future<void>? _initializing;

  Future<Database> get database => _database ??= _openSafely();

  Future<Database> _openSafely() async {
    try {
      return await _open();
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<void> initialize() async {
    final existing = _initializing;
    if (existing != null) return existing;
    final future = _initialize();
    _initializing = future;
    try {
      await future;
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  Future<void> _initialize() async {
    await database;
    await seedCatalogIfNeeded();
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'habisin.db');
    return openDatabase(
      path,
      version: _schemaVersion,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _upgradeToV2(db);
        }
        if (oldVersion < 3) {
          await _upgradeToV3(db);
        }
      },
      onCreate: (db, version) async {
        final batch = db.batch();
        batch.execute('''
          CREATE TABLE catalog_categories (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            icon TEXT,
            sort_order INTEGER NOT NULL DEFAULT 0
          )
        ''');
        batch.execute('''
          CREATE TABLE catalog_ingredients (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            icon TEXT,
            default_storage TEXT NOT NULL CHECK (default_storage IN ('fridge','freezer','pantry')),
            shelf_life_fridge_days INTEGER,
            shelf_life_freezer_days INTEGER,
            shelf_life_pantry_days INTEGER,
            standard_weight_kg REAL,
            avg_price_per_kg_idr INTEGER,
            emission_factor_kgco2e_per_kg REAL,
            source_note TEXT,
            is_popular INTEGER NOT NULL DEFAULT 0
          )
        ''');
        batch.execute('''
          CREATE TABLE catalog_ingredient_units (
            id INTEGER PRIMARY KEY,
            ingredient_id INTEGER NOT NULL,
            unit TEXT NOT NULL CHECK (unit IN ('pcs','ikat','bungkus')),
            kg_per_unit REAL,
            source_note TEXT
          )
        ''');
        batch.execute('''
          CREATE TABLE catalog_recipes (
            id INTEGER PRIMARY KEY,
            category_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            summary TEXT,
            image TEXT,
            steps_text TEXT NOT NULL,
            cook_time_minutes INTEGER,
            source_note TEXT
          )
        ''');
        batch.execute('''
          CREATE TABLE catalog_recipe_ingredients (
            id INTEGER PRIMARY KEY,
            recipe_id INTEGER NOT NULL,
            ingredient_id INTEGER,
            name TEXT NOT NULL,
            quantity REAL,
            unit TEXT,
            alt_ingredient_ids TEXT,
            sort_order INTEGER NOT NULL DEFAULT 0
          )
        ''');
        batch.execute('''
          CREATE TABLE catalog_articles (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            summary TEXT NOT NULL,
            body TEXT NOT NULL,
            image TEXT,
            source_name TEXT NOT NULL,
            source_url TEXT,
            published_at TEXT NOT NULL,
            sort_order INTEGER NOT NULL DEFAULT 0
          )
        ''');
        batch.execute('''
          CREATE TABLE pantry_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            ingredient_id INTEGER,
            name TEXT NOT NULL,
            category_id INTEGER NOT NULL,
            storage TEXT NOT NULL CHECK (storage IN ('fridge','freezer','pantry')),
            quantity REAL NOT NULL,
            unit TEXT NOT NULL CHECK (unit IN ('kg','gram','ons','pcs','ikat','bungkus')),
            quantity_kg REAL,
            price_idr INTEGER,
            co2e_kg REAL,
            bought_at TEXT NOT NULL,
            expires_at TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','cooked','wasted')),
            status_changed_at TEXT,
            saved_idr INTEGER,
            saved_co2e_kg REAL
          )
        ''');
        batch.execute(
          'CREATE INDEX idx_pantry_user_status_expires '
          'ON pantry_items (user_id, status, expires_at)',
        );
        batch.execute('''
          CREATE TABLE notification_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            kind TEXT NOT NULL CHECK (kind IN ('welcome','expiry')),
            pantry_item_id INTEGER,
            slot INTEGER,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            created_at TEXT NOT NULL,
            read_at TEXT,
            UNIQUE (user_id, pantry_item_id, slot)
          )
        ''');
        batch.execute(
          'CREATE INDEX idx_notif_user_created '
          'ON notification_log (user_id, created_at DESC)',
        );
        batch.execute(
          'CREATE TABLE shopping_templates (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL)',
        );
        batch.execute('''
          CREATE TABLE template_items (
            template_id INTEGER NOT NULL,
            ingredient_id INTEGER NOT NULL,
            PRIMARY KEY (template_id, ingredient_id)
          )
        ''');
        batch.execute('CREATE TABLE app_meta (key TEXT PRIMARY KEY, value TEXT)');
        await batch.commit(noResult: true);
      },
    );
  }

  /// Pastikan instalasi lama tetap punya kolom PRD 6.3. Data pengguna tidak
  /// dihapus; baris lama yang belum punya jumlah/satuan diisi nilai aman.
  Future<void> _upgradeToV2(Database db) async {
    final info = await db.rawQuery('PRAGMA table_info(pantry_items)');
    final columns = info.map((row) => row['name']).whereType<String>().toSet();

    Future<void> addColumn(String name, String definition) async {
      if (columns.contains(name)) return;
      await db.execute('ALTER TABLE pantry_items ADD COLUMN $name $definition');
    }

    await addColumn('ingredient_id', 'INTEGER');
    await addColumn('quantity', 'REAL');
    await addColumn('unit', 'TEXT');
    await addColumn('quantity_kg', 'REAL');
    await addColumn('co2e_kg', 'REAL');
    await addColumn('saved_idr', 'INTEGER');
    await addColumn('saved_co2e_kg', 'REAL');
    await addColumn('status_changed_at', 'TEXT');

    await db.execute(
      "UPDATE pantry_items SET quantity = quantity_kg, unit = 'kg' "
      'WHERE quantity IS NULL AND quantity_kg IS NOT NULL AND quantity_kg > 0',
    );
    await db.execute(
      "UPDATE pantry_items SET quantity = 1, unit = 'pcs' "
      'WHERE quantity IS NULL',
    );
    await db.execute(
      "UPDATE pantry_items SET unit = 'pcs' "
      "WHERE unit IS NULL OR unit NOT IN ('kg','gram','ons','pcs','ikat','bungkus')",
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_pantry_user_status_expires '
      'ON pantry_items (user_id, status, expires_at)',
    );
  }

  Future<Map<String, dynamic>> _loadBundledCatalog() async {
    final raw = await rootBundle.loadString('assets/seed/catalog.json');
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<int?> _getMetaIntOn(Database db, String key) async {
    final rows = await db.query('app_meta', where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    return int.tryParse(rows.first['value'] as String? ?? '');
  }

  Future<void> _setMetaOn(Database db, String key, String value) async {
    await db.insert(
      'app_meta',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Menambah kolom baru dan memuat ulang katalog bila versinya lebih rendah.
  /// Kegagalan tidak menghapus katalog lama dan tidak menaikkan catalog_version.
  Future<void> _upgradeToV3(Database db) async {
    final info = await db.rawQuery(
      'PRAGMA table_info(catalog_recipe_ingredients)',
    );
    final columns = info.map((row) => row['name']).whereType<String>().toSet();
    if (!columns.contains('alt_ingredient_ids')) {
      await db.execute(
        'ALTER TABLE catalog_recipe_ingredients '
        'ADD COLUMN alt_ingredient_ids TEXT',
      );
    }

    try {
      final catalog = await _loadBundledCatalog();
      final seedVersion = catalog['version'];
      if (seedVersion is! int) return;
      final current = await _getMetaIntOn(db, AppConstants.metaCatalogVersion);
      if (current != null && current >= seedVersion) return;

      await replaceCatalog(catalog, target: db);
      await _setMetaOn(
        db,
        AppConstants.metaBundledSeedVersion,
        seedVersion.toString(),
      );
      await _setMetaOn(
        db,
        AppConstants.metaCatalogVersion,
        seedVersion.toString(),
      );
    } catch (error) {
      debugPrint('Gagal memuat ulang katalog saat upgrade: $error');
    }
  }

  /// UPSERT berdasarkan id (PRD pengaman: bukan INSERT OR REPLACE).
  Future<void> _upsertRows(
    Transaction txn,
    String table,
    List<Map<String, dynamic>> rows,
  ) async {
    if (rows.isEmpty) return;
    final columns = rows.first.keys.toList(growable: false);
    final values = List.filled(columns.length, '?').join(', ');
    final updates = columns
        .where((column) => column != 'id')
        .map((column) => '$column = excluded.$column')
        .join(', ');
    final sql =
        'INSERT INTO $table (${columns.join(', ')}) VALUES ($values) '
        'ON CONFLICT(id) DO UPDATE SET $updates';
    for (final row in rows) {
      await txn.rawInsert(sql, columns.map((column) => row[column]).toList());
    }
  }

  Future<String?> getMeta(String key) async {
    final db = await database;
    final rows = await db.query('app_meta', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<int?> getMetaInt(String key) async {
    final value = await getMeta(key);
    return value == null ? null : int.tryParse(value);
  }

  Future<void> setMeta(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_meta',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeMeta(String key) async {
    final db = await database;
    await db.delete('app_meta', where: 'key = ?', whereArgs: [key]);
  }

  Future<void> seedCatalogIfNeeded() async {
    final data = await _loadBundledCatalog();
    final seedVersion = data['version'];
    if (seedVersion is! int) {
      throw const FormatException('Versi seed tidak valid');
    }

    final decision = seedLoadDecision(
      bundledSeedVersion:
          await getMetaInt(AppConstants.metaBundledSeedVersion),
      currentBundledVersion: seedVersion,
      catalogVersion: await getMetaInt(AppConstants.metaCatalogVersion),
    );
    if (!decision.loadBundled) return;

    await replaceCatalog(data);
    await setMeta(
      AppConstants.metaBundledSeedVersion,
      seedVersion.toString(),
    );
    if (decision.writeCatalogVersion) {
      await setMeta(
        AppConstants.metaCatalogVersion,
        seedVersion.toString(),
      );
    }
  }

  /// Ganti seluruh katalog dalam satu transaksi (PRD 4.2).
  Future<void> replaceCatalog(
    Map<String, dynamic> data, {
    Database? target,
  }) async {
    final version = data['version'];
    final categories = _list(data['categories']);
    final ingredients = _list(data['ingredients']);
    final units = _list(data['ingredient_units']);
    final recipes = _list(data['recipes']);
    final recipeIngredients = _list(data['recipe_ingredients']);
    final articles = _list(data['articles']);

    if (version is! int ||
        categories == null ||
        ingredients == null ||
        units == null ||
        recipes == null ||
        recipeIngredients == null ||
        articles == null) {
      throw const FormatException('Bentuk katalog tidak valid');
    }

    final db = target ?? await database;
    await db.transaction((txn) async {
      // Hanya tabel ini yang dikosongkan; tidak ada tabel lain yang merujuknya.
      await txn.delete('catalog_recipe_ingredients');

      await _upsertRows(txn, 'catalog_categories', [
        for (final row in categories)
          {
            'id': row['id'],
            'name': row['name'],
            'icon': row['icon'],
            'sort_order': row['sort_order'] ?? 0,
          },
      ]);
      await _upsertRows(txn, 'catalog_ingredients', [
        for (final row in ingredients)
          {
            'id': row['id'],
            'category_id': row['category_id'],
            'name': row['name'],
            'icon': row['icon'],
            'default_storage': row['default_storage'] ?? 'fridge',
            'shelf_life_fridge_days': row['shelf_life_fridge_days'],
            'shelf_life_freezer_days': row['shelf_life_freezer_days'],
            'shelf_life_pantry_days': row['shelf_life_pantry_days'],
            'standard_weight_kg': row['standard_weight_kg'],
            'avg_price_per_kg_idr': row['avg_price_per_kg_idr'],
            'emission_factor_kgco2e_per_kg':
                row['emission_factor_kgco2e_per_kg'],
            'source_note': row['source_note'],
            'is_popular': (row['is_popular'] == true) ? 1 : 0,
          },
      ]);
      await _upsertRows(txn, 'catalog_ingredient_units', [
        for (final row in units)
          {
            'id': row['id'],
            'ingredient_id': row['ingredient_id'],
            'unit': row['unit'],
            'kg_per_unit': row['kg_per_unit'],
            'source_note': row['source_note'],
          },
      ]);
      await _upsertRows(txn, 'catalog_recipes', [
        for (final row in recipes)
          {
            'id': row['id'],
            'category_id': row['category_id'],
            'title': row['title'],
            'summary': row['summary'],
            'image': row['image'],
            'steps_text': row['steps_text'],
            'cook_time_minutes': row['cook_time_minutes'],
            'source_note': row['source_note'],
          },
      ]);
      await _upsertRows(txn, 'catalog_recipe_ingredients', [
        for (final row in recipeIngredients)
          {
            'id': row['id'],
            'recipe_id': row['recipe_id'],
            'ingredient_id': row['ingredient_id'],
            'name': row['name'],
            'quantity': row['quantity'],
            'unit': row['unit'],
            'alt_ingredient_ids': row['alt_ingredient_ids'] == null
                ? null
                : jsonEncode(row['alt_ingredient_ids']),
            'sort_order': row['sort_order'] ?? 0,
          },
      ]);
      await _upsertRows(txn, 'catalog_articles', [
        for (final row in articles)
          {
            'id': row['id'],
            'title': row['title'],
            'summary': row['summary'],
            'body': row['body'],
            'image': row['image'],
            'source_name': row['source_name'],
            'source_url': row['source_url'],
            'published_at': row['published_at'],
            'sort_order': row['sort_order'] ?? 0,
          },
      ]);

      await txn.insert(
        'app_meta',
        {
          'key': AppConstants.metaLastSyncAt,
          'value': localDateTimeText(DateTime.now()),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  List<Map<String, dynamic>>? _list(Object? value) {
    if (value is! List) return null;
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> close() async {
    final pending = _database;
    _database = null;
    _initializing = null;
    if (pending == null) return;
    try {
      final db = await pending;
      await db.close();
    } catch (_) {
      // Database tidak pernah berhasil dibuka.
    }
  }
}
