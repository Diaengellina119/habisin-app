/// Keputusan memuat seed bawaan, dipisahkan dari I/O agar dapat diuji.
///
/// `bundled_seed_version` hanya mengatakan versi seed bawaan mana yang sudah
/// pernah dimuat. `catalog_version` adalah versi katalog dari server dan tidak
/// boleh ditimpa oleh seed bawaan.
({bool loadBundled, bool writeCatalogVersion}) seedLoadDecision({
  required int? bundledSeedVersion,
  required int currentBundledVersion,
  required int? catalogVersion,
}) {
  final loadBundled = bundledSeedVersion != currentBundledVersion;
  return (
    loadBundled: loadBundled,
    writeCatalogVersion: catalogVersion == null,
  );
}
