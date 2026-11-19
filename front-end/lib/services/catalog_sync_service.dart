import '../core/constants.dart';
import '../data/local/app_database.dart';
import '../data/remote/api_client.dart';

class CatalogSyncResult {
  const CatalogSyncResult({required this.version, required this.updated});

  final int version;
  final bool updated;
}

/// Sinkronisasi katalog sesuai PRD 4.2.
class CatalogSyncService {
  CatalogSyncService(this._db, this._api);

  final AppDatabase _db;
  final ApiClient _api;

  /// Melempar [ApiException] bila gagal, dipakai tombol manual di Pengaturan.
  Future<CatalogSyncResult> sync() async {
    final localVersion =
        await _db.getMetaInt(AppConstants.metaCatalogVersion) ?? 0;
    final versionJson = await _api.getJson('/catalog/version');
    final serverVersion = (versionJson['version'] as num?)?.toInt() ?? 0;
    if (serverVersion <= localVersion) {
      return CatalogSyncResult(version: localVersion, updated: false);
    }
    final catalog = await _api.getJson('/catalog');
    await _db.replaceCatalog(catalog);
    await _db.setMeta(
      AppConstants.metaCatalogVersion,
      serverVersion.toString(),
    );
    return CatalogSyncResult(version: serverVersion, updated: true);
  }

  /// Sinkron diam-diam saat aplikasi dibuka. Kegagalan diabaikan.
  Future<CatalogSyncResult?> trySync() async {
    try {
      return await sync();
    } on ApiException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
