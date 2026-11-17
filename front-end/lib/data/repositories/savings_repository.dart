import 'package:intl/intl.dart';

import '../../core/calc.dart';
import '../local/app_database.dart';
import '../models/pantry_item.dart';
import 'pantry_repository.dart';

enum SavingsPeriod { month, all }

class BarPoint {
  const BarPoint(this.label, this.value);
  final String label;
  final double value;
}

class SavingsSummary {
  const SavingsSummary({
    required this.cookedCount,
    required this.wastedCount,
    required this.co2Bars,
    required this.idrBars,
  });

  final int cookedCount;
  final int wastedCount;
  final List<BarPoint> co2Bars;
  final List<BarPoint> idrBars;

  int get total => cookedCount + wastedCount;

  /// Persen cooked; null bila belum ada data (tampil "-").
  int? get cookedPercent =>
      total == 0 ? null : ((cookedCount * 100) / total).round();
}

class SavingsRepository {
  SavingsRepository(this._db, this._pantry);

  final AppDatabase _db;
  final PantryRepository _pantry;

  Future<Map<String, num>> homeTotals(int userId, DateTime now) =>
      _pantry.monthlyTotals(userId, now);

  Future<List<PantryItem>> breakdown(
    int userId,
    SavingsPeriod period,
    DateTime now,
  ) async {
    final db = await _db.database;
    final range = _range(period, now);
    final rows = await db.rawQuery('''
      SELECT * FROM pantry_items
      WHERE user_id = ? AND status IN ('cooked','wasted')
        AND status_changed_at >= ? AND status_changed_at < ?
      ORDER BY status_changed_at DESC, id DESC
    ''', [userId, range.start, range.end]);
    return rows.map(PantryItem.fromMap).toList();
  }

  Future<SavingsSummary> summary(
    int userId,
    SavingsPeriod period,
    DateTime now,
  ) async {
    final db = await _db.database;
    final range = _range(period, now);

    final counts = await db.rawQuery('''
      SELECT status, COUNT(*) AS c FROM pantry_items
      WHERE user_id = ? AND status IN ('cooked','wasted')
        AND status_changed_at >= ? AND status_changed_at < ?
      GROUP BY status
    ''', [userId, range.start, range.end]);
    var cooked = 0;
    var wasted = 0;
    for (final row in counts) {
      final c = (row['c'] as num?)?.toInt() ?? 0;
      if (row['status'] == 'cooked') cooked = c;
      if (row['status'] == 'wasted') wasted = c;
    }

    if (period == SavingsPeriod.month) {
      final rows = await db.rawQuery('''
        SELECT status_changed_at, saved_idr, saved_co2e_kg FROM pantry_items
        WHERE user_id = ? AND status = 'cooked'
          AND status_changed_at >= ? AND status_changed_at < ?
      ''', [userId, range.start, range.end]);
      final co2 = List<double>.filled(4, 0);
      final idr = List<double>.filled(4, 0);
      for (final row in rows) {
        final text = row['status_changed_at'] as String?;
        if (text == null) continue;
        final parsed = DateTime.tryParse(text);
        if (parsed == null) continue;
        final bucket = weekBucket(parsed);
        co2[bucket] += ((row['saved_co2e_kg'] as num?) ?? 0).toDouble();
        idr[bucket] += ((row['saved_idr'] as num?) ?? 0).toDouble();
      }
      return SavingsSummary(
        cookedCount: cooked,
        wastedCount: wasted,
        co2Bars: List.generate(4, (i) => BarPoint('Mg ${i + 1}', co2[i])),
        idrBars: List.generate(4, (i) => BarPoint('Mg ${i + 1}', idr[i])),
      );
    }

    final rows = await db.rawQuery('''
      SELECT strftime('%Y-%m', status_changed_at) AS ym,
             COALESCE(SUM(saved_idr), 0) AS total_idr,
             COALESCE(SUM(saved_co2e_kg), 0) AS total_co2e
      FROM pantry_items WHERE user_id = ? AND status = 'cooked'
      GROUP BY ym ORDER BY ym DESC LIMIT 6
    ''', [userId]);
    final reordered = rows.reversed.toList();
    final formatter = DateFormat('MMM yy', 'id_ID');
    final co2Bars = <BarPoint>[];
    final idrBars = <BarPoint>[];
    for (final row in reordered) {
      final ym = row['ym'] as String?;
      final parsed = ym == null ? null : DateTime.tryParse('$ym-01');
      final label = parsed == null ? (ym ?? '-') : formatter.format(parsed);
      co2Bars.add(
        BarPoint(label, ((row['total_co2e'] as num?) ?? 0).toDouble()),
      );
      idrBars.add(
        BarPoint(label, ((row['total_idr'] as num?) ?? 0).toDouble()),
      );
    }
    return SavingsSummary(
      cookedCount: cooked,
      wastedCount: wasted,
      co2Bars: co2Bars,
      idrBars: idrBars,
    );
  }

  ({String start, String end}) _range(SavingsPeriod period, DateTime now) {
    if (period == SavingsPeriod.month) {
      return (
        start: localDateTimeText(DateTime(now.year, now.month)),
        end: localDateTimeText(DateTime(now.year, now.month + 1)),
      );
    }
    return (
      start: '0000-01-01T00:00:00',
      end: '9999-12-31T23:59:59',
    );
  }
}
