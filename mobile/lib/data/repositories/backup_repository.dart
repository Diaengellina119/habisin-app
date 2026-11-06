import '../local/app_database.dart';
import '../models/pantry_item.dart';
import '../remote/api_client.dart';
import '../repositories/notification_repository.dart';
import '../repositories/pantry_repository.dart';
import '../../core/calc.dart';
import '../../core/constants.dart';
import '../../services/notification_service.dart';

class BackupPayload {
  const BackupPayload({required this.items, required this.backedUpAt});
  final List<PantryItem> items;
  final DateTime? backedUpAt;
}

class BackupRepository {
  BackupRepository(
    this._db,
    this._api,
    this._pantry,
    this._logs,
    this._notifications,
  );

  final AppDatabase _db;
  final ApiClient _api;
  final PantryRepository _pantry;
  final NotificationRepository _logs;
  final NotificationService _notifications;

  Future<DateTime?> lastBackupAt() async {
    final text = await _db.getMeta(AppConstants.metaLastBackupAt);
    return text == null ? null : DateTime.tryParse(text);
  }

  Future<int> backup(int userId) async {
    final items = await _pantry.all(userId);
    if (items.isEmpty) {
      throw ApiException('Belum ada bahan untuk dicadangkan.');
    }
    final json = await _api.putJson('/pantry', data: {
      'items': items.map((item) => item.toBackupJson()).toList(),
    });
    final count = (json['count'] as num?)?.toInt() ?? items.length;
    final at = DateTime.now();
    await _db.setMeta(
      AppConstants.metaLastBackupAt,
      localDateTimeText(at),
    );
    return count;
  }

  Future<BackupPayload> fetch(int userId) async {
    final json = await _api.getJson('/pantry');
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw ApiException('Respons pemulihan tidak valid.');
    }
    final items = rawItems
        .whereType<Map>()
        .map(
          (row) => PantryItem.fromJson(
            Map<String, dynamic>.from(row),
            userId: userId,
          ),
        )
        .toList();
    final rawTime = json['backed_up_at'];
    return BackupPayload(
      items: items,
      backedUpAt: rawTime is String ? DateTime.tryParse(rawTime) : null,
    );
  }

  /// Ganti seluruh data lokal pengguna aktif dalam satu transaksi.
  Future<void> restore(int userId, List<PantryItem> items) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.delete(
        'pantry_items',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      for (final item in items) {
        await txn.insert(
          'pantry_items',
          item.copyWith(userId: userId).toMap(),
        );
      }
    });

    // Riwayat expiry lama memakai id lokal lama, jadi dibuang lalu dibuat ulang.
    await _notifications.cancelAll();
    await _logs.clearExpiryForUser(userId);
    final now = DateTime.now();
    await _pantry.autoMarkWasted(userId, now);
    final active = await _pantry.active(userId);
    await _notifications.rescheduleAll(active);
    await _logs.syncExpiryLog(userId, now);
  }
}
