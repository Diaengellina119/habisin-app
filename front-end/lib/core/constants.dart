/// Nilai tetap yang dipakai lintas fitur.
abstract final class AppConstants {
  static const appName = 'Habisin';
  static const tagline = 'Dapur Hemat, Bumi Selamat';
  static const taglineLong = 'Habisin sebelum basi, masak tanpa sisa.';

  /// Alamat server bawaan. Ubah lewat Pengaturan bila server berjalan di host
  /// atau port lain.
  static const defaultApiBaseUrl = 'http://127.0.0.1:8000/api';
  static const apiTimeout = Duration(seconds: 5);

  /// Unggah/unduh berkas foto butuh waktu lebih lama daripada JSON biasa.
  static const photoTransferTimeout = Duration(seconds: 60);

  /// Batas foto profil: PRD 8.8 dan validasi `PhotoRequest` Laravel.
  static const photoMaxBytes = 2048 * 1024;
  static const photoMaxDimension = 1024;
  static const photoQuality = 80;
  static const tokenStorageKey = 'habisin_session_token';

  static const notificationChannelId = 'expiry_reminders';
  static const notificationChannelName = 'Pengingat kedaluwarsa';
  static const notificationChannelDescription =
      'Pengingat H-2 dan H-1 sebelum bahan kedaluwarsa.';
  static const notificationHour = 8;

  static const storages = <({String value, String label})>[
    (value: 'pantry', label: 'Suhu Ruang'),
    (value: 'fridge', label: 'Chiller'),
    (value: 'freezer', label: 'Freezer'),
  ];

  static const storageLabels = <String, String>{
    'pantry': 'Suhu Ruang',
    'fridge': 'Chiller',
    'freezer': 'Freezer',
  };

  /// Umur simpan awal bahan manual (PRD 9.1, ESTIMASI_AWAL).
  static const kManualShelfLifeDays = <String, int>{
    'pantry': 2,
    'fridge': 5,
    'freezer': 90,
  };

  static const units = <String>['kg', 'gram', 'ons', 'pcs', 'ikat', 'bungkus'];

  static const unitLabels = <String, String>{
    'kg': 'kg',
    'gram': 'gram',
    'ons': 'ons',
    'pcs': 'pcs',
    'ikat': 'ikat',
    'bungkus': 'bungkus',
  };

  static const metaCatalogVersion = 'catalog_version';
  static const metaBundledSeedVersion = 'bundled_seed_version';
  static const metaLastSyncAt = 'last_sync_at';
  static const metaApiBaseUrl = 'api_base_url';
  static const metaCurrentUserId = 'current_user_id';
  static const metaCurrentUserName = 'current_user_name';
  static const metaCurrentUserEmail = 'current_user_email';
  static const metaCurrentUserPhone = 'current_user_phone';
  static const metaLastBackupAt = 'last_backup_at';
  static const metaNotifEnabled = 'notif_enabled';
  static const metaNotifExplained = 'notif_explained';
  static const metaSessionExpired = 'session_expired';

  static String photoPathKey(int userId) => 'photo_path_$userId';
  static String photoUrlKey(int userId) => 'photo_url_$userId';
}
