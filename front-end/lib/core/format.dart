import 'package:intl/intl.dart';

/// Format angka dan tanggal berlokal id_ID (PRD 10.9).
abstract final class AppFormat {
  static final _rupiah =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
  static final _number = NumberFormat.decimalPattern('id_ID');
  static final _decimal = NumberFormat('#,##0.##', 'id_ID');
  static final _date = DateFormat('d MMM yyyy', 'id_ID');
  static final _dateShort = DateFormat('d MMM', 'id_ID');
  static final _dateTime = DateFormat('d MMM yyyy HH:mm', 'id_ID');
  static final _month = DateFormat('MMM yyyy', 'id_ID');
  static final _time = DateFormat('HH:mm', 'id_ID');

  static String rupiah(num? value) => _rupiah.format(value ?? 0);
  static String rupiahSigned(num? value) =>
      value == null ? '-' : _rupiah.format(value);
  static String number(num value) => _number.format(value);
  static String decimal(num value) => _decimal.format(value);

  /// Jumlah takaran resep (PRD 10.7): bulat tanpa desimal, 0,5 → "½",
  /// 0,25 → "¼", selain itu maksimal dua desimal berkoma.
  static String recipeAmount(num? quantity) {
    if (quantity == null) return '';
    final value = quantity.toDouble();
    for (final (target, glyph) in [
      (0.5, '½'),
      (0.25, '¼'),
    ]) {
      if ((value - target).abs() < 1e-9) return glyph;
    }
    if ((value - value.round()).abs() < 1e-9) return '${value.round()}';
    return _decimal.format((value * 100).round() / 100);
  }

  /// Satu baris "Bahan dan takaran": "nama" bila jumlah belum ada.
  static String recipeIngredientLine(String name, num? quantity, String? unit) {
    if (quantity == null) return name;
    final amount = recipeAmount(quantity);
    final satuan = unit?.trim() ?? '';
    return satuan.isEmpty ? '$name, $amount' : '$name, $amount $satuan';
  }

  /// Karbon 1–2 desimal dengan koma desimal.
  static String carbon(num? value) =>
      value == null ? '-' : '${_decimal.format(value)} kg CO₂e';

  static String carbonValue(num? value) =>
      value == null ? '-' : _decimal.format(value);

  static String date(DateTime value) => _date.format(value);
  static String dateShort(DateTime value) => _dateShort.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value);
  static String monthYear(DateTime value) => _month.format(value);
  static String time(DateTime value) => _time.format(value);

  static String dateText(DateTime value) =>
      DateFormat('yyyy-MM-dd').format(value);

  /// Menerima "1.234,5" atau "1234.5" dari kolom jumlah.
  static double? parseDecimal(String raw) {
    final cleaned = raw.trim().replaceAll(' ', '');
    if (cleaned.isEmpty) return null;
    var text = cleaned;
    if (text.contains(',') && text.contains('.')) {
      text = text.replaceAll('.', '').replaceAll(',', '.');
    } else if (text.contains(',')) {
      text = text.replaceAll(',', '.');
    }
    return double.tryParse(text);
  }

  static int? parseInteger(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }
}
