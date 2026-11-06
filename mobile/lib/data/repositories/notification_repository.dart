import 'package:sqflite/sqflite.dart';

import '../../core/calc.dart';
import '../../core/constants.dart';
import '../local/app_database.dart';
import '../models/app_notification.dart';
import '../models/pantry_item.dart';

class NotificationRepository {
  NotificationRepository(this._db);

  final AppDatabase _db;

  Future<List<AppNotification>> forUser(int userId) async {
    final db = await _db.database;
    final rows = await db.query(
      'notification_log',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<int> unreadCount(int userId) async {
    final db = await _db.database;
    final count = await db.rawQuery(
      'SELECT COUNT(*) FROM notification_log WHERE user_id = ? AND read_at IS NULL',
      [userId],
    );
    return (count.first.values.first as num?)?.toInt() ?? 0;
  }

  Future<void> markAllRead(int userId) async {
    final db = await _db.database;
    await db.update(
      'notification_log',
      {'read_at': localDateTimeText(DateTime.now())},
      where: 'user_id = ? AND read_at IS NULL',
      whereArgs: [userId],
    );
  }

  Future<void> ensureWelcome(int userId) async {
    final db = await _db.database;
    final existing = await db.query(
      'notification_log',
      where: "user_id = ? AND kind = 'welcome'",
      whereArgs: [userId],
      limit: 1,
    );
    if (existing.isNotEmpty) return;
    await db.insert('notification_log', {
      'user_id': userId,
      'kind': 'welcome',
      'pantry_item_id': null,
      'slot': null,
      'title': 'Selamat datang di Habisin!',
      'body':
          'Catat bahan belanjamu dan kami ingatkan sebelum kedaluwarsa.',
      'created_at': localDateTimeText(DateTime.now()),
      'read_at': null,
    });
  }

  /// Membuat riwayat pengingat yang jadwalnya sudah lewat (PRD 9.5).
  Future<void> syncExpiryLog(int userId, DateTime now) async {
    final db = await _db.database;
    final rows = await db.query(
      'pantry_items',
      where: "user_id = ? AND status = 'active'",
      whereArgs: [userId],
    );
    for (final row in rows) {
      final item = PantryItem.fromMap(row);
      final id = item.id;
      if (id == null) continue;
      final expiry = dateOnly(item.expiresAt);
      for (final (daysBefore, slot) in [(2, 1), (1, 2)]) {
        final at = DateTime(expiry.year, expiry.month, expiry.day - daysBefore,
            AppConstants.notificationHour);
        if (at.isAfter(now)) continue;
        await db.insert(
          'notification_log',
          {
            'user_id': userId,
            'kind': 'expiry',
            'pantry_item_id': id,
            'slot': slot,
            'title': '${item.name} hampir kedaluwarsa',
            'body': slot == 1
                ? 'Tinggal 2 hari lagi. Yuk dimasak hari ini.'
                : 'Besok kedaluwarsa. Ketuk untuk lihat bahan tersimpan.',
            'created_at': localDateTimeText(at),
            'read_at': null,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }
  }

  Future<void> deleteForItem(int userId, int itemId) async {
    final db = await _db.database;
    await db.delete(
      'notification_log',
      where: 'user_id = ? AND pantry_item_id = ?',
      whereArgs: [userId, itemId],
    );
  }

  Future<void> clearExpiryForUser(int userId) async {
    final db = await _db.database;
    await db.delete(
      'notification_log',
      where: "user_id = ? AND kind = 'expiry'",
      whereArgs: [userId],
    );
  }
}
