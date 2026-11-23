import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/calc.dart';
import 'package:habisin/core/constants.dart';
import 'package:habisin/data/local/app_database.dart';
import 'package:habisin/data/models/pantry_item.dart';
import 'package:habisin/data/remote/api_client.dart';
import 'package:habisin/data/repositories/backup_repository.dart';
import 'package:habisin/data/repositories/catalog_repository.dart';
import 'package:habisin/data/repositories/notification_repository.dart';
import 'package:habisin/data/repositories/pantry_repository.dart';
import 'package:habisin/data/repositories/recipe_repository.dart';
import 'package:habisin/services/notification_service.dart';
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

/// Notifikasi palsu: tidak memanggil plugin, hanya merekam aksi.
class _RecordingNotifications extends NotificationService {
  _RecordingNotifications(super.db);

  final cancelled = <int>[];
  final scheduled = <int>[];

  void reset() {
    cancelled.clear();
    scheduled.clear();
  }

  @override
  Future<void> cancelFor(int itemId) async {
    cancelled.add(itemId);
  }

  @override
  Future<void> scheduleFor(PantryItem item, DateTime now) async {
    if (item.id != null) scheduled.add(item.id!);
  }

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> rescheduleAll(List<PantryItem> items) async {
    for (final item in items) {
      if (item.isActive) await scheduleFor(item, DateTime.now());
    }
  }
}

Future<PantryItem> _seedItem(
  Database db, {
  required int ingredientId,
  required double quantity,
  required String unit,
  required double? quantityKg,
  int? priceIdr,
  double? co2eKg,
  DateTime? expiresAt,
}) async {
  final item = PantryItem(
    userId: 1,
    ingredientId: ingredientId,
    name: 'Bahan $ingredientId',
    categoryId: 1,
    storage: 'fridge',
    quantity: quantity,
    unit: unit,
    quantityKg: quantityKg,
    priceIdr: priceIdr,
    co2eKg: co2eKg,
    boughtAt: DateTime(2026, 11, 1),
    expiresAt: expiresAt ?? DateTime(2027, 11, 10),
  );
  final id = await db.insert('pantry_items', item.toMap());
  return item.copyWith(id: id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('upgrade v1 ke v4 dua kali tidak menghilangkan pantry_items', () async {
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
      expect(await _count(db, 'catalog_recipes'), 20, reason: 'pass $pass');
      expect(
        await _count(db, 'catalog_recipe_ingredients'),
        126,
        reason: 'pass $pass',
      );
      expect(
        await _count(db, 'catalog_recipe_ingredients', 'ingredient_id IS NOT NULL'),
        36,
        reason: 'pass $pass',
      );
      expect(
        await _count(db, 'catalog_recipe_ingredients', 'ingredient_id IS NULL'),
        90,
        reason: 'pass $pass',
      );
      expect(
        await AppDatabase.instance.getMetaInt(AppConstants.metaCatalogVersion),
        4,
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

  group('B2 — transaksi Sudah Dimasak', () {
    final now = DateTime(2026, 11, 7);
    late AppDatabase appDb;
    late Database db;
    late _RecordingNotifications notifications;
    late NotificationRepository logs;
    late PantryRepository pantry;

    setUp(() async {
      appDb = AppDatabase.instance;
      final path =
          '${await getDatabasesPath()}${Platform.pathSeparator}habisin.db';
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
      await appDb.initialize();
      db = await appDb.database;
      await db.delete('pantry_items');
      await db.delete('notification_log');
      notifications = _RecordingNotifications(appDb);
      logs = NotificationRepository(appDb);
      pantry = PantryRepository(appDb, notifications, logs);
    });

    tearDown(() async {
      await appDb.close();
    });

    test('stok terpakai habis menjadi cooked utuh', () async {
      final item = await _seedItem(
        db,
        ingredientId: 1,
        quantity: 1,
        unit: 'kg',
        quantityKg: 0.5,
        priceIdr: 20000,
        co2eKg: 1.0,
        expiresAt: DateTime(2026, 11, 10),
      );
      notifications.reset();

      final cooked = await pantry.cookPlan(
        1,
        [(item: item, usedGrams: 500.0)],
        now,
      );

      expect(cooked, hasLength(1));
      expect(cooked.single.status, 'cooked');
      expect(cooked.single.savedIdr, 20000);
      expect(cooked.single.savedCo2eKg, 1.0);
      final rows = await db.query('pantry_items', where: 'user_id = ?', whereArgs: [1]);
      expect(rows, hasLength(1));
      expect(rows.single['status'], 'cooked');
      expect(rows.single['status_changed_at'], '2026-11-07T00:00:00');
      expect(notifications.cancelled, [item.id]);
      expect(notifications.scheduled, isEmpty);
    });

    test('stok terpakai sebagian dipecah dan total tetap sama', () async {
      final item = await _seedItem(
        db,
        ingredientId: 2,
        quantity: 2,
        unit: 'kg',
        quantityKg: 0.8,
        priceIdr: 20000,
        co2eKg: 1.0,
        expiresAt: DateTime(2027, 11, 10),
      );
      notifications.reset();

      final cooked = await pantry.cookPlan(
        1,
        [(item: item, usedGrams: 500.0)],
        now,
      );

      expect(cooked, hasLength(1));
      expect(cooked.single.status, 'cooked');
      expect(cooked.single.savedIdr, 12500);
      expect(cooked.single.savedCo2eKg, closeTo(0.625, 1e-9));
      expect(cooked.single.quantityKg, closeTo(0.5, 1e-9));

      final rows = await db.query(
        'pantry_items',
        where: 'user_id = ?',
        whereArgs: [1],
        orderBy: 'id ASC',
      );
      expect(rows, hasLength(2));
      final remaining = rows.first;
      expect(remaining['status'], 'active');
      expect(remaining['quantity_kg'], closeTo(0.3, 1e-9));
      expect(remaining['quantity'], closeTo(0.75, 1e-9));
      expect(remaining['price_idr'], 7500);
      expect(remaining['co2e_kg'], closeTo(0.375, 1e-9));

      final portion = rows.last;
      expect(portion['status'], 'cooked');
      expect(portion['quantity_kg'], closeTo(0.5, 1e-9));
      expect(portion['quantity'], closeTo(1.25, 1e-9));
      expect(portion['price_idr'], 12500);
      expect(portion['co2e_kg'], closeTo(0.625, 1e-9));
      expect(portion['saved_idr'], 12500);
      expect(portion['expires_at'], '2027-11-10');
      expect(portion['bought_at'], '2026-11-01');
      expect(portion['unit'], 'kg');

      final totalKg = rows.fold<double>(
        0,
        (sum, row) => sum + (row['quantity_kg'] as num).toDouble(),
      );
      expect(totalKg, closeTo(0.8, 1e-9));
      expect(notifications.scheduled, [item.id]);
      expect(notifications.cancelled, isEmpty);
    });

    test('berat tidak diketahui memakai perilaku lama (utuh cooked)', () async {
      final item = await _seedItem(
        db,
        ingredientId: 3,
        quantity: 2,
        unit: 'ikat',
        quantityKg: null,
      );
      notifications.reset();

      final cooked = await pantry.cookPlan(
        1,
        [(item: item, usedGrams: null)],
        now,
      );

      expect(cooked, hasLength(1));
      expect(cooked.single.savedIdr, 0);
      expect(cooked.single.savedCo2eKg, 0.0);
      expect(await _count(db, 'pantry_items'), 1);
      final row = (await db.query('pantry_items')).single;
      expect(row['status'], 'cooked');
      expect(row['quantity_kg'], isNull);
      expect(notifications.cancelled, [item.id]);
      expect(notifications.scheduled, isEmpty);
    });

    test('kegagalan di tengah transaksi di-rollback', () async {
      final a = await _seedItem(
        db,
        ingredientId: 4,
        quantity: 1,
        unit: 'kg',
        quantityKg: 0.5,
        priceIdr: 10000,
        co2eKg: 1.0,
      );
      final b = await _seedItem(
        db,
        ingredientId: 5,
        quantity: 1,
        unit: 'kg',
        quantityKg: 0.2,
        priceIdr: 5000,
        co2eKg: 0.5,
      );
      notifications.reset();

      expect(
        pantry.cookPlan(
          1,
          [
            (item: a, usedGrams: 500.0),
            (item: b, usedGrams: 9999.0),
          ],
          now,
        ),
        throwsArgumentError,
      );

      final rows = await db.query('pantry_items', where: 'user_id = ?', whereArgs: [1]);
      expect(rows, hasLength(2));
      for (final row in rows) {
        expect(row['status'], 'active');
        expect(row['saved_idr'], isNull);
        expect(row['quantity'], 1.0);
      }
      expect(notifications.cancelled, isEmpty);
      expect(notifications.scheduled, isEmpty);
    });

    test('cookRecipe memakai planCooking untuk resep dari katalog', () async {
      await db.insert('catalog_recipes', {
        'id': 9999,
        'category_id': 1,
        'title': 'Resep Uji B2',
        'steps_text': 'Potong.\nMasak.',
        'cook_time_minutes': 10,
      });
      await db.insert('catalog_recipe_ingredients', {
        'id': 99990,
        'recipe_id': 9999,
        'ingredient_id': 2,
        'name': 'Bahan Uji',
        'quantity': 500,
        'unit': 'gr',
        'alt_ingredient_ids': null,
        'sort_order': 0,
      });
      await _seedItem(
        db,
        ingredientId: 2,
        quantity: 1,
        unit: 'kg',
        quantityKg: 0.8,
        priceIdr: 20000,
        co2eKg: 1.0,
      );
      final recipes = RecipeRepository(
        CatalogRepository(appDb),
        pantry,
        logs,
      );

      final cooked = await recipes.cookRecipe(1, 9999, now: now);

      expect(cooked, hasLength(1));
      expect(cooked.single.savedIdr, 12500);
      final rows = await db.query('pantry_items', where: 'user_id = ?', whereArgs: [1]);
      expect(rows, hasLength(2));
      expect(rows.where((row) => row['status'] == 'active'), hasLength(1));
      expect(rows.where((row) => row['status'] == 'cooked'), hasLength(1));
    });

    test('cadangan lalu pulihkan mempertahankan baris hasil pecahan', () async {
      final item = await _seedItem(
        db,
        ingredientId: 6,
        quantity: 2,
        unit: 'kg',
        quantityKg: 0.8,
        priceIdr: 20000,
        co2eKg: 1.0,
        expiresAt: DateTime(2027, 11, 10),
      );
      final cooked = await pantry.cookPlan(
        1,
        [(item: item, usedGrams: 500.0)],
        now,
      );
      final before = await pantry.all(1);
      expect(before, hasLength(2));

      // Simulasikan pergi-pulang cadangan lewat format JSON PRD 4.5.
      final payload = before
          .map((entry) => entry.toBackupJson())
          .map((raw) => Map<String, dynamic>.from(raw))
          .toList();
      final restored = payload
          .map((raw) => PantryItem.fromJson(raw, userId: 1))
          .toList();

      final backup = BackupRepository(
        appDb,
        ApiClient(db: appDb),
        pantry,
        logs,
        notifications,
      );
      await backup.restore(1, restored);

      final after = await pantry.all(1);
      expect(after, hasLength(before.length));
      expect(
        after.map((entry) => entry.status).toList(),
        before.map((entry) => entry.status).toList(),
      );
      final afterCooked = after.where((entry) => entry.status == 'cooked').single;
      expect(afterCooked.savedIdr, cooked.single.savedIdr);
      expect(
        afterCooked.savedCo2eKg,
        closeTo(cooked.single.savedCo2eKg!, 1e-9),
      );
      expect(afterCooked.quantityKg, closeTo(0.5, 1e-9));
      final afterActive = after.where((entry) => entry.status == 'active').single;
      expect(afterActive.quantityKg, closeTo(0.3, 1e-9));
      expect(afterActive.priceIdr, 7500);
    });
  });

  group('B3 — status kartu dan Inspirasi Masak', () {
    late AppDatabase appDb;
    late Database db;
    late RecipeRepository recipes;
    late CatalogRepository catalog;

    setUp(() async {
      appDb = AppDatabase.instance;
      final path =
          '${await getDatabasesPath()}${Platform.pathSeparator}habisin.db';
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
      await appDb.initialize();
      db = await appDb.database;
      await db.delete('pantry_items');
      await db.delete('notification_log');
      final notifications = _RecordingNotifications(appDb);
      final logs = NotificationRepository(appDb);
      final pantry = PantryRepository(appDb, notifications, logs);
      recipes = RecipeRepository(catalog = CatalogRepository(appDb), pantry, logs);
    });

    tearDown(() async {
      await appDb.close();
    });

    Future<void> seedResepB3() async {
      await db.insert('catalog_recipes', {
        'id': 9997,
        'category_id': 1,
        'title': 'Resep Uji B3',
        'steps_text': 'Potong.\nMasak.',
        'cook_time_minutes': 10,
      });
      await db.insert('catalog_recipe_ingredients', {
        'id': 99970,
        'recipe_id': 9997,
        'ingredient_id': 2,
        'name': 'Bahan 2',
        'quantity': 500,
        'unit': 'gr',
        'sort_order': 0,
      });
      await db.insert('catalog_recipe_ingredients', {
        'id': 99971,
        'recipe_id': 9997,
        'ingredient_id': 3,
        'name': 'Bahan 3',
        'quantity': 500,
        'unit': 'gr',
        'sort_order': 1,
      });
      await db.insert('catalog_recipe_ingredients', {
        'id': 99972,
        'recipe_id': 9997,
        'ingredient_id': 4,
        'name': 'Bahan 4',
        'quantity': 500,
        'unit': 'gr',
        'sort_order': 2,
      });
      await db.insert('catalog_recipe_ingredients', {
        'id': 99973,
        'recipe_id': 9997,
        'ingredient_id': 5,
        'name': 'Bahan 5 atau Bahan 6',
        'quantity': 500,
        'unit': 'gr',
        'alt_ingredient_ids': '[6]',
        'sort_order': 3,
      });
      await db.insert('catalog_recipe_ingredients', {
        'id': 99974,
        'recipe_id': 9997,
        'name': 'Bumbu Uji',
        'quantity': 1,
        'unit': 'sdt',
        'sort_order': 4,
      });
      await _seedItem(
        db,
        ingredientId: 2,
        quantity: 800,
        unit: 'gram',
        quantityKg: 0.8,
      );
      await _seedItem(
        db,
        ingredientId: 3,
        quantity: 200,
        unit: 'gram',
        quantityKg: 0.2,
      );
      await _seedItem(
        db,
        ingredientId: 6,
        quantity: 300,
        unit: 'gram',
        quantityKg: 0.3,
      );
    }

    test('status diurutkan cukup, kurang, belum tersedia; bumbu di belakang',
        () async {
      await seedResepB3();
      final detail = await recipes.detail(
        1,
        9997,
        now: DateTime(2026, 11, 7),
      );

      expect(detail, isNotNull);
      final statuses = detail!.statuses.where((s) => s.isMain).toList();
      expect(
        statuses.map((s) => s.status).toList(),
        [
          RowStatus.enough,
          RowStatus.short,
          RowStatus.short,
          RowStatus.missing,
        ],
      );
      expect(statuses.last.row.ingredientId, 4);
      expect(detail.statuses.last.isMain, isFalse);
      expect(detail.match.available, 1);
      expect(detail.hasCookableStock, isTrue);
    });

    test('kandidat pengganti dipakai untuk nama, stok, dan urutan', () async {
      await seedResepB3();
      final detail = await recipes.detail(
        1,
        9997,
        now: DateTime(2026, 11, 7),
      );
      final alt = detail!.statuses.firstWhere((s) => s.row.ingredientId == 5);

      expect(alt.candidates.map((item) => item.ingredientId), [6]);
      expect(alt.displayStock?.name, 'Bahan 6');
      expect(alt.match?.stockGrams, 300);
      expect(alt.status, RowStatus.short);
    });

    test('Inspirasi Masak menemukan resep lewat utama maupun pengganti',
        () async {
      await seedResepB3();

      final utama = await catalog.recipesContainingIngredient(2);
      final pengganti = await catalog.recipesContainingIngredient(6);

      expect(utama.map((recipe) => recipe.id), contains(9997));
      expect(pengganti.map((recipe) => recipe.id), contains(9997));
      expect(await catalog.recipesContainingIngredient(999), isEmpty);
    });

    test('detail tanpa stok tidak mengaktifkan tombol Sudah Dimasak', () async {
      await db.insert('catalog_recipes', {
        'id': 9996,
        'category_id': 1,
        'title': 'Resep Kosong',
        'steps_text': 'Masak.',
      });
      await db.insert('catalog_recipe_ingredients', {
        'id': 99960,
        'recipe_id': 9996,
        'ingredient_id': 7,
        'name': 'Bahan 7',
        'quantity': 100,
        'unit': 'gr',
        'sort_order': 0,
      });

      final detail = await recipes.detail(
        1,
        9996,
        now: DateTime(2026, 11, 7),
      );

      expect(detail!.hasCookableStock, isFalse);
    });
  });
}
