/// Validasi klien yang sama dengan aturan server (PRD 8.8 & 10.11).
abstract final class AppValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _lower = RegExp(r'[a-z]');
  static final _upper = RegExp(r'[A-Z]');
  static final _symbol = RegExp(r'[^A-Za-z0-9]');

  static const emailError = 'Email tidak valid.';
  static const phoneError = 'Nomor telepon tidak valid.';
  static const passwordError =
      'Kata sandi minimal 8 karakter, memuat huruf kecil, kapital, dan simbol.';
  static const confirmationError = 'Konfirmasi kata sandi tidak sama.';

  static bool isValidEmail(String value) => _email.hasMatch(value.trim());

  static bool isValidPhoneDigits(String value) {
    final digits = onlyDigits(value);
    return digits.length >= 8 && digits.length <= 13;
  }

  static bool isValidPassword(String value) {
    if (value.length < 8 || value.length > 64) return false;
    return _lower.hasMatch(value) &&
        _upper.hasMatch(value) &&
        _symbol.hasMatch(value);
  }

  static bool isValidName(String value) {
    final name = value.trim();
    return name.length >= 2 && name.length <= 100;
  }

  static String onlyDigits(String value) =>
      value.replaceAll(RegExp(r'[^0-9]'), '');

  /// Selalu menghasilkan nomor berawalan +62.
  static String normalizePhone(String value) {
    var digits = onlyDigits(value);
    if (digits.startsWith('62')) digits = digits.substring(2);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return '+62$digits';
  }

  /// Digit yang ditampilkan setelah awalan +62.
  static String phoneDigits(String value) {
    var digits = onlyDigits(value);
    if (digits.startsWith('62')) digits = digits.substring(2);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return digits;
  }
}
