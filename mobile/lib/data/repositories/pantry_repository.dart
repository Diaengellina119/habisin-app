import 'package:sqflite/sqflite.dart';

import '../../core/calc.dart';
import '../local/app_database.dart';
import '../models/pantry_item.dart';
import '../repositories/notification_repository.dart';
import '../../services/notification_service.dart';

class PantryRepository {
  PantryRepository(this._db, this._notifications, this._logs);

  final AppDatabase _db;
  final NotificationService _notifications;
  final NotificationRepository _logs;

  Future<List<PantryItem>> active(int userId) async {
    final db = await _db.database;
    final rows = await db.query(
      'pantry_items',
      where: "user_id = ? AND status = 'active'",
      whereArgs: [userId],
      orderBy: 'expires_at ASC, id ASC',
    );
    return rows.map(PantryItem.fromMap).toList();
  }

  Future<List<PantryItem>> all(int userId) async {
    final db = await _db.database;
    final rows = await db.query(
      'pantry_items',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'expires_at ASC, id ASC',
    );
    return rows.map(PantryItem.fromMap).toList();
  }

  Future<PantryItem?> byId(int userId, int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'pantry_items',
      where: 'user_id = ? AND id = ?',
      whereArgs: [userId, id],
      limit: 1,
    );
    return rows.isEmpty ? null : PantryItem.fromMap(rows.first);
  }

  Future<int> countAll(int userId) async {
    final db = await _db.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM pantry_items WHERE user_id = ?',
      [userId],
    );
    return (rows.first.values.first as num?)?.toInt() ?? 0;
  }

  Future<PantryItem> add(PantryItem item, {DateTime? now}) async {
    final db = await _db.database;
    final id = await db.insert('pantry_items', item.toMap());
    final saved = PantryItem.fromMap({...item.toMap(), 'id': id});
    await _notifications.scheduleFor(saved, now ?? DateTime.now());
    return saved;
  }

  Future<void> update(PantryItem item, {DateTime? now}) async {
    final id = item.id;
    if (id == null) return;
    final db = await _db.database;
    await db.update(
      'pantry_items',
      item.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, item.userId],
    );
    if (item.isActive) {
      await _notifications.scheduleFor(item, now ?? DateTime.now());
    } else {
      await _notifications.cancelFor(id);
    }
  }

  Future<void> delete(PantryItem item) async {
    final id = item.id;
    if (id == null) return;
    final db = await _db.database;
    await db.delete(
      'pantry_items',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, item.userId],
    );
    await _notifications.cancelFor(id);
    await _logs.deleteForItem(item.userId, id);
  }

  Future<PantryItem> markCooked(PantryItem item, DateTime now) async {
    final id = item.id;
    if (id == null || !item.isActive) return item;
    final changed = item.copyWith(
      status: 'cooked',
      statusChangedAt: localDateTimeText(now),
      savedIdr: savedIdr(item.priceIdr),
      savedCo2eKg: savedCo2eKg(item.co2eKg),
    );
    final db = await _db.database;
    await db.update(
      'pantry_items',
      {
        'status': 'cooked',
        'status_changed_at': changed.statusChangedAt,
        'saved_idr': changed.savedIdr,
        'saved_co2e_kg': changed.savedCo2eKg,
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, item.userId],
    );
    await _notifications.cancelFor(id);
    return changed;
  }

  Future<PantryItem> markWasted(PantryItem item, DateTime now) async {
    final id = item.id;
    if (id == null || !item.isActive) return item;
    final changed = item.copyWith(
      status: 'wasted',
      statusChangedAt: localDateTimeText(now),
    );
    final db = await _db.database;
    await db.update(
      'pantry_items',
      {
        'status': 'wasted',
        'status_changed_at': changed.statusChangedAt,
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, item.userId],
    );
    await _notifications.cancelFor(id);
    return changed;
  }

  /// Menandai beberapa bahan sebagai cooked dalam satu transaksi.
  Future<List<PantryItem>> markCookedMany(
    int userId,
    List<int> ids,
    DateTime now,
  ) async {
    if (ids.isEmpty) return const [];
    final db = await _db.database;
    final changed = <PantryItem>[];
    await db.transaction((txn) async {
      for (final id in ids) {
        final rows = await txn.query(
          'pantry_items',
          where: "id = ? AND user_id = ? AND status = 'active'",
          whereArgs: [id, userId],
          limit: 1,
        );
        if (rows.isEmpty) continue;
        final item = PantryItem.fromMap(rows.first);
        final updated = item.copyWith(
          status: 'cooked',
          statusChangedAt: localDateTimeText(now),
          savedIdr: savedIdr(item.priceIdr),
          savedCo2eKg: savedCo2eKg(item.co2eKg),
        );
        await txn.update(
          'pantry_items',
          {
            'status': 'cooked',
            'status_changed_at': updated.statusChangedAt,
            'saved_idr': updated.savedIdr,
            'saved_co2e_kg': updated.savedCo2eKg,
          },
          where: 'id = ? AND user_id = ?',
          whereArgs: [id, userId],
        );
        changed.add(updated);
      }
    });
    for (final item in changed) {
      if (item.id != null) await _notifications.cancelFor(item.id!);
    }
    return changed;
  }

  /// Otomatis wasted bila hari ini lebih dari expires_at + 1 hari.
  Future<List<PantryItem>> autoMarkWasted(int userId, DateTime now) async {
    final db = await _db.database;
    final threshold = dateText(
      dateOnly(now).subtract(const Duration(days: 1)),
    );
    final rows = await db.query(
      'pantry_items',
      where: "user_id = ? AND status = 'active' AND expires_at < ?",
      whereArgs: [userId, threshold],
      orderBy: 'expires_at ASC',
    );
    final changed = <PantryItem>[];
    for (final row in rows) {
      final item = PantryItem.fromMap(row);
      changed.add(await markWasted(item, now));
    }
    return changed;
  }

  Future<Map<String, num>> monthlyTotals(int userId, DateTime now) async {
    final db = await _db.database;
    final start = DateTime(now.year, now.month);
    final end = DateTime(now.year, now.month + 1);
    final rows = await db.rawQuery('''
      SELECT COALESCE(SUM(saved_idr), 0) AS total_idr,
             COALESCE(SUM(saved_co2e_kg), 0) AS total_co2e
      FROM pantry_items
      WHERE user_id = ? AND status = 'cooked'
        AND status_changed_at >= ? AND status_changed_at < ?
    ''', [
      userId,
      localDateTimeText(start),
      localDateTimeText(end),
    ]);
    final row = rows.first;
    return {
      'idr': (row['total_idr'] as num?) ?? 0,
      'co2e': (row['total_co2e'] as num?) ?? 0,
    };
  }
}
