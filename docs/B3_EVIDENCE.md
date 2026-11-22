# Bukti B3 — tampilan Detail Resep

Dicatat: 2026-11-22. Cabang `feat/align-v4.1`. Komit B3: `c0b8c9e`,
`84ef527`, `4e7808f`, `04ec506`.

## Pengujian otomatis (log)

```
flutter analyze                         -> No issues found!
flutter test                            -> 119 tests passed
php artisan test (PHP 8.3.33)           -> 8 tests, 23 assertions, passed
tool\check_tokens.ps1                   -> Tidak ada pelanggaran token.
git ls-files | Select-String secret     -> kosong
git status --short                      -> kosong setelah komit 04ec506
```

## Perangkat dan server (log)

```
adb devices -l
  IZ85F6MZAUBU99YL  device product:rosemary_id model:M2101K7BNY

adb reverse --list
  UsbFfs tcp:8000 tcp:8000

adb shell pm list packages | Select-String habisin
  package:com.habisin.habisin

Invoke-WebRequest http://127.0.0.1:8000/api/catalog/version
  STATUS=200
  {"version":3}

flutter run -d IZ85F6MZAUBU99YL --no-pub
  Built build\app\outputs\flutter-apk\app-debug.apk
  Installing ... app-debug.apk... 6.0s
  Syncing files to device M2101K7BNY... 1,735ms
  A Dart VM Service on M2101K7BNY is available at: http://127.0.0.1:49311/...
```

## Isi database HP (query biner, bukan redirection PowerShell)

Berkas disalin dengan `adb exec-out run-as com.habisin.habisin cat
databases/habisin.db`, lalu dibaca dengan `sqflite_common_ffi` melalui
`flutter test` (inspector sementara sudah dihapus dari repo).

```
pantry_items                      = 4   (id 1 wasted, 2 cooked, 3 active, 4 active)
catalog_recipes                   = 15  (sebelum migrasi: 12)
catalog_recipe_ingredients        = 88  (sebelum migrasi: 66)
catalog_recipe_ingredients dengan ingredient_id NULL = 62
baris dengan alt_ingredient_ids   = 5   (id 13, 17, 29, 43, 65)
app_meta.catalog_version          = "3"
app_meta.bundled_seed_version     = "3"
notification_log                  = 7
```

Rincian `pantry_items` sebelum dan sesudah pemasangan APK debug sama: 4 baris,
id 1–4, status `wasted`, `cooked`, `active`, `active`; tidak ada baris yang
ditambah, dihapus, atau diubah oleh B3.

## Bukti visual yang belum diverifikasi

Tangkapan layar diambil ke:

- `C:\Users\ASUS\AppData\Local\Temp\opencode\b3\screenshots\b3_layar_saat_ini.png`
- `C:\Users\ASUS\AppData\Local\Temp\opencode\b3\screenshots\b3_layar_terbuka.png`

Keduanya berukuran 15.580 byte dan `uiautomator dump` menunjukkan keyguard
MIUI, jadi kemungkinan besar masih menampilkan layar kunci. Saya tidak dapat
membaca isi PNG di sesi ini, jadi **tidak** menyatakan butir (a)–(e) sudah
terlihat/tercocok. Daftar yang perlu diperiksa pengguna:

- (a) S6b tab Bahan: tiga kondisi kartu (centang, pil "Stok kurang", silang).
- (b) "Selengkapnya" menampilkan "Bahan dan takaran" dengan pemformat takaran.
- (c) "N Bahan Tersedia" pada S6/S6b/kartu S3 memakai `matchRecipe`.
- (d) "Inspirasi Masak" memuat resep lewat bahan utama atau pengganti.
- (e) Dialog "Kurangi stok untuk {n} bahan?" menampilkan nama dan gram.
- (f) Query database HP: terverifikasi di bagian "Isi database HP" di atas.
