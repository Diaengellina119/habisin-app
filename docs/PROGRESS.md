# Catatan Perkembangan

Diperbarui: 2026-11-23

## Status ringkas

- Cabang kerja: `feat/align-v4.1`.
- WP-0/WP-1: selesai (catatan lama di bawah dipertahankan apa adanya).
- `PROMPT DATA-1` **Bagian A selesai**: A1–A7, termasuk seeder MySQL yang
  dijalankan setelah konfirmasi pemilik.
- `PROMPT DATA-1` **Bagian B1 selesai**: fungsi murni PRD 9.2 dan seluruh kasus
  tabel PRD 15.2 di `calc_test.dart`.
- `PROMPT DATA-1` **Bagian B2 selesai**: transaksi "Sudah Dimasak" memakai
  `planCooking`, pecah baris, rollback, dan uji cadangan–pulihkan.
- `PROMPT DATA-1` **Bagian B3 selesai**: tampilan S6b, takaran, dialog gram, dan
  apresiasi S4; bukti HP dicatat di bawah.
- `PROMPT DATA-2` **D1 selesai**: seed v4 disalin ke server/front-end dan
  `CatalogSeeder` dijalankan dua kali (idempoten) setelah konfirmasi pemilik.
- `PROMPT DATA-2` **D2 selesai**: katalog lokal di HP termuat ulang dari aset v4;
  `pantry_items` tidak berubah, 20 resep/126 baris, dua kali buka tanpa duplikasi.
- `PROMPT DATA-2` **D3 selesai**: kartu S6b bermutu membuka S3 dengan id stok
  terdekat; kartu "Belum Tersedia" tanpa efek; status dihitung ulang saat kembali.
- `PROMPT UI-3` **selesai**: tampilan baris S13 dibangun ulang sesuai design.md
  13.12; pemilih periode, S5, logika, dan data tidak diubah.
- `PROMPT UI-3b` **selesai**: grid tiga baris × dua kolom pada baris S13;
  lencana, rupiah, dan karbon lurus di tepi dalam kartu yang sama.
- Berikutnya: **tidak ada**. Menunggu pemilik memeriksa tangkapan layar S13
  di HP sesuai `PROMPT_UI-3b` (saya tidak dapat melihat gambar/Figma).

## UI-3 — S13 Rincian Bahan (design.md 13.12)

Selesai:

- `front-end/lib/features/impact/breakdown_page.dart`: `_BreakdownRow` (widget
  privat yang hanya dipakai S13) dibangun ulang menjadi kartu putih berbayang
  radius 16, padding vertikal 16/horizontal 15, kotak gambar kategori 48x48
  radius 8 berisi `tileBg`. Dua kolom rata atas: kiri nama (elipsis satu
  baris), lalu jumlah + jarak 20 + rupiah, lalu tanggal (format dan isi
  tidak diubah, jarak 4); kanan rata kanan badge sejajar nama dan karbon
  sejajar baris jumlah/rupiah. Badge solid tanpa ikon: Primary 500/putih
  untuk "Sudah Dimasak", Danger 600/putih untuk "Terbuang". Rupiah dan
  karbon `cooked` hijau Primary 500, `wasted` merah Danger 600, nilai null
  "-" berwarna `ink`. Margin horizontal daftar diubah ke 24.
- `front-end/test/s13_breakdown_v2_test.dart` (baru): tiga tes widget untuk
  badge solid, warna nilai, dan tanggal pada skala font 1,3x; nilai null
  "-"; daftar 20 baris yang masih bisa digulir.
- Pemilih periode, S5 Ringkasan, rute, query, perhitungan, data, seed, dan
  widget bersama tidak diubah. Berkas docs yang disentuh hanya catatan ini.

Perintah uji:

- `flutter analyze` (di `front-end/`) -> `No issues found!`
- `flutter test` (di `front-end/`) -> 128 tes lulus
- `php artisan test` (di `back-end/`, PHP 8.3.33 Laragon) -> 8 tes lulus,
  23 assertion
- `.\\tool\\check_tokens.ps1` (di `front-end/`) -> `Tidak ada pelanggaran token.`
- `git ls-files | Select-String -Pattern "\.env$|..."` -> kosong

Bukti HP (IZ85F6MZAUBU99YL, full restart lewat `flutter run -d ... --no-pub`):

- Setelah restart penuh, S13 "Bulan ini" langsung terbuka dengan judul
  "Rincian Bahan" dan 4 baris; tidak ada crash. Tombol kembali pertama
  menuju Profil karena tumpukan rute bawaan, jadi navigasi diulang lewat
  tab Ringkasan.
- Beranda -> tab "Ringkasan" (S5) -> "Lihat Rincian" pertama membuka S13
  "Bulan ini" dengan 4 baris (Telur Ayam, Jamur Tiram, Paha Ayam,
  Kangkung). Tidak ada exception Flutter di log.
- Mengetuk "Semua Waktu" membuat segmen tersebut `selected=true`; daftar
  tetap menampilkan 4 baris yang sama (semua data selesai memang bulan ini)
  dan tidak crash.
- Saya tidak dapat melihat PNG/Figma, jadi tidak ada klaim pencocokan
  visual. Pemilik perlu memeriksa tangkapan layar sendiri.

## UI-3b — grid 3 baris × 2 kolom pada baris S13

Selesai:

- `front-end/lib/features/impact/breakdown_page.dart`: hanya `_BreakdownRow`
  (pemakaiannya sudah dicari: satu-satunya di S13). Isi teks kini satu
  `Column` berisi tiga `Row` dengan `crossAxisAlignment: center`:
  1) nama (`Expanded`, satu baris, elipsis) | lencana;
  2) jumlah+satuan (`Expanded`, satu baris, elipsis) | rupiah;
  3) tanggal (`Expanded`, satu baris) | karbon.
  Rupiah dan karbon memakai `SizedBox(width: constraints.maxWidth / 2)` dari
  `LayoutBuilder` + `FittedBox(fit: BoxFit.scaleDown,
  alignment: Alignment.centerRight)`, `maxLines: 1`, `softWrap: false`.
  Tidak ada `Spacer` dan tidak ada jarak tetap pemisah jumlah dari rupiah.
  Baris tanggal tetap ada walau tanggal null (kiri `SizedBox.shrink()`).
  Padding kartu, bayangan, radius, kotak gambar 48x48, warna, teks nilai,
  lencana, pemilih periode, query, dan perhitungan tidak diubah.
- `front-end/lib/core/dimens.dart`: token `AppSpacing.tight = 2.0` untuk jarak
  vertikal antar baris (sebelumnya tidak ada).
- `front-end/test/s13_breakdown_v2_test.dart`: dua tes grid baru untuk skala
  font 1,0 dan 1,3. Kasus: nama sangat panjang, `100 gram`/`Rp5.000`,
  `1 kg`/`Rp40.000`, `2 ikat` dengan rupiah dan karbon "-", baris `Terbuang`,
  dan angka besar `Rp1.250.000`. Tes mengukur tepi kanan lencana, rupiah,
  dan karbon lewat `DecoratedBox` lencana (bukan teks di dalamnya yang
  ber-padding) dan menuntut selisih <= 1 dp.
- `docs/DECISIONS.md`: empat catatan keputusan UI-3b.

Perintah uji:

- `flutter test test/s13_breakdown_v2_test.dart` -> 5 tes lulus
- `flutter analyze` (di `front-end/`) -> `No issues found!`
- `flutter test` (di `front-end/`) -> 130 tes lulus
- `.\\tool\\check_tokens.ps1` (di `front-end/`) -> `Tidak ada pelanggaran token.`
- `git ls-files | Select-String -Pattern "\\.env$|..."` -> kosong
- `php artisan test` (di `back-end/`, PHP 8.3.33 Laragon) -> 8 tes lulus,
  23 assertion
- `git diff --stat` -> tiga berkas kode/test + dua berkas docs (catatan ini
  dan `DECISIONS.md`); tidak ada berkas lain.

Bukti HP (IZ85F6MZAUBU99YL / M2101K7BNY, full restart lewat `flutter run -d ...`):

- Setelah `am force-stop`, `flutter run --no-pub` memasang dan membuka aplikasi
  dari awal. Sempat ada gangguan dari HP (panggilan WhatsApp masuk dan
  `ConfirmAccessControl` / app lock MIUI); keduanya diatasi tanpa menebak pola
  kunci, lalu aplikasi dibuka normal.
- Beranda -> tab "Ringkasan" (S5) tampil persis seperti sebelumnya (judul,
  dua segmen periode, tiga kartu akumulasi, dua tombol "Lihat Rincian").
- Tombol "Lihat Rincian" pertama membuka S13 "Bulan ini" dengan 4 baris.
  `uiautomator dump` menunjukkan urutan teks per kartu berubah menjadi
  `nama / lencana / jumlah / rupiah / tanggal / karbon` (sebelumnya karbon
  sebelum tanggal), sesuai grid tiga baris. Contoh: `100 gram / Rp5.000 /
  23 Nov 2026 / 0,05 kg CO2e` dan `2 ikat / -Rp8.000 / 20 Nov 2026 / -`.
  Tidak ada baris yang hilang, nilai "-" tetap tampil di posisinya.
- Mengetuk "Semua Waktu" mengubah `selected=true` pada segmen tersebut;
  keempat baris tetap tampil dan tidak crash. Tidak ada `Exception`,
  `RenderFlex`, atau `overflow` di log Flutter (hanya `mi_exception_log`
  bawaan sistem MIUI).
- Saya tidak dapat melihat PNG/Figma, jadi tidak ada klaim pencocokan visual.
  Kesiapan garis tepi kanan dibuktikan oleh tes widget pada lebar 392,7 dp
  skala 1,0 dan 1,3; pemilik tetap perlu memeriksa tangkapan layar sendiri.

## DATA-2 — D3 (ketuk kartu S6b ke S3)

Selesai:

- `core/calc.dart`: fungsi murni `pickCardStock(row, active)` memilih satu stok
  `active` dari bahan utama + pengganti dengan `expires_at` terdekat; null bila
  tidak ada. Ties dipecah id terkecil agar selaras dengan `displayStock`.
- `test/calc_test.dart`: lima tes unit (satu stok, beberapa stok → terdekat,
  pengganti saja, tanpa stok/bukan kartu, ties → id terkecil).
- `recipe_detail_v2.dart`: kartu menerima `onOpenStock` opsional dan memakai id
  dari `pickCardStock`; kartu tanpa stok mempertahankan `onTap = null`. Tampilan
  kartu (judul, lokasi, jumlah, penanda) tidak diubah.
- `recipe_detail_page.dart`: `context.push('/item/$id')`, lalu
  `ref.invalidate(recipeDetailProvider(id))` setelah kembali agar seluruh status
  dihitung ulang. S3 dan rutenya tidak diubah.
- `test/s6b_detail_v2_test.dart`: tes widget membuktikan tiga kartu (cukup, stok
  kurang, belum tersedia) menghasilkan bukaan `[5, 6]` saja; kartu ketiga tidak
  memanggil rute.

Perintah uji: `flutter analyze` → No issues found!; `flutter test` → 125 tes
lulus; `php artisan test` → 8 tes/23 assertion lulus; `check_tokens.ps1` → tidak
ada pelanggaran; secret scan → kosong.

Belum selesai / diragukan:

- Saya tidak dapat melihat layar HP. Saat percobaan otomatisasi, HP dalam keadaan
  terkunci (`mWakefulness=Awake` tetapi keyguard pola/sidik jari masih aktif),
  jadi bukti ketuk (c) dan kartu "Belum Tersedia" (d) belum diverifikasi di HP.
  Pemilik perlu memeriksa keduanya setelah membuka HP.

## DATA-2 — D2 (katalog lokal di HP)

Selesai:

- Database HP sebelum update disalin ke
  `C:\Users\ASUS\AppData\Local\Temp\opencode\d2\sebelum.db` (106.496 byte).
- `flutter run -d IZ85F6MZAUBU99YL --no-pub` memasang aplikasi dengan aset seed
  v4 (bukan hot reload). Tidak ada galat Dart di keluaran `flutter run`.
- Setelah buka pertama dan buka kedua (`am force-stop` + `monkey`), database HP
  disalin ke `sesudah1.db` dan `sesudah2.db` di folder temp yang sama.
- Inspector sementara `front-end/test/_d2_inspect_test.dart` dipakai untuk
  membaca hitungan, lalu **dihapus** sebelum komit (tidak masuk git).
- Kelima berkas gambar yang diminta ada; folder `assets/images/recipes/` sudah
  terdaftar di `pubspec.yaml`. Seluruh 20 nama berkas gambar yang dirujuk seed
  juga ada; tidak ada berkas gambar yang dibuat atau diganti nama.

Hitungan database HP (sebelum → sesudah buka pertama → buka kedua):

| Ukuran | Sebelum | Sesudah 1 | Sesudah 2 |
|---|---:|---:|---:|
| pantry_items | 4 | 4 | 4 |
| stok `active` | 2 | 2 | 2 |
| catalog_recipes | 15 | 20 | 20 |
| catalog_recipe_ingredients | 88 | 126 | 126 |
| catalog_categories | 5 | 5 | 5 |
| catalog_ingredients | 25 | 25 | 25 |
| catalog_articles | 5 | 5 | 5 |
| notification_log | 7 | 7 | 7 |
| `bundled_seed_version` | 3 | 4 | 4 |
| `catalog_version` | 3 | 4 | 4 |

Empat baris `pantry_items` (id, nama, status, jumlah, satuan, `expires_at`)
identik di ketiga salinan. `last_sync_at` tidak berubah antara buka pertama dan
kedua, sehingga tidak ada muat ulang/duplikasi kedua kalinya. Tidak ada
`E/flutter`, `Fatal signal`, atau `FATAL EXCEPTION` pada logcat setelah buka kedua.

Bukti katalog (dari `sesudah2.db`): delapan resep baru dari seed v4 semuanya
ada (Oseng Jamur Tiram, Semur Daging Sapi, Cumi Tumis Cabai, Sayur Sop Daging,
Pisang Goreng, Telur Balado, Tumis Brokoli Udang, Rujak Buah). Cabai Merah,
Daging Sapi, Udang, Telur Ayam, Pisang, dan Pepaya masing-masing memiliki
minimal satu resep (query `catalog_recipe_ingredients` gabung kandidat).

Belum selesai / diragukan:

- Saya tidak dapat melihat tangkapan layar, jadi daftar Resep dan halaman Detail
  Bahan belum diperiksa secara visual. Pemilik diminta memeriksanya di HP.

## DATA-2 — D1 (seed v4 di server)

Selesai:

- Prasyarat terpenuhi: seed v4 berisi 5 kategori, 25 bahan, 25 satuan, 20 resep,
  126 baris resep (36 kartu ber-`ingredient_id`, 90 teks), 5 artikel; PRD memuat
  butir "Seed versi 4" dan "Ketuk kartu (rute saja)". Berkas PRD yang dilampirkan
  pemilik identik (SHA-256) dengan `docs/PRD_Teknis_Habisin.md`.
- `database/sync-seed.ps1` dijalankan. Tiga berkas (sumber, salinan back-end,
  salinan front-end) memiliki SHA-256 sama.
- MySQL Laragon dinyalakan memakai `my.ini` bawaan (sebelumnya mati).
- `php artisan db:seed --class=CatalogSeeder` dijalankan **dua kali** setelah
  konfirmasi pemilik; tidak ada galat dan hitungan tidak berubah (idempoten).
- `front-end/test/app_database_migration_test.dart`: ekspektasi hitungan migrasi
  diperbarui dari seed v3 (15/88/26/62/versi 3) ke seed v4
  (20/126/36/90/versi 4). Tidak ada logika aplikasi yang diubah.

Hitungan sebelum → sesudah:

| Ukuran | Sebelum | Sesudah |
|---|---:|---:|
| recipes | 15 | 20 |
| recipe_ingredients | 88 | 126 |
| baris kartu (`ingredient_id` terisi) | — | 36 |
| baris teks (`ingredient_id` null) | — | 90 |
| `catalog_meta.version` | 3 | 4 |
| users | 4 | 4 |
| pantry_items (MySQL) | 4 | 4 |

Perintah uji:

- `php artisan test` (PHP 8.3.33) → 8 tes, 23 assertion, lulus.
- `flutter analyze` → `No issues found!`
- `flutter test` → 119 tes lulus (setelah ekspektasi seed diperbarui).
- `tool\check_tokens.ps1` → "Tidak ada pelanggaran token."
- Secret scan → kosong; `git status --short` bersih.

Belum selesai / diragukan:

- Saya tidak menemukan berkas cadangan bertanggal 23 Nov di jalur yang diusulkan;
  yang ada adalah cadangan DATA-1 (22 Nov) di `database/backup/`. Pemilik
  mengonfirmasi cadangan sudah dibuat di lokasinya, jadi saya melanjutkan tanpa
  menimpa atau menghapus berkas cadangan apa pun.
- D2 dan D3 belum dikerjakan.

## DATA-1 — Bagian B3 (tampilan Detail Resep)

Selesai:

- `front-end/lib/core/format.dart`: `recipeAmount` dan `recipeIngredientLine`
  untuk blok "Bahan dan takaran"; tes di `front-end/test/format_test.dart`.
- `front-end/lib/data/repositories/recipe_repository.dart`: `RecipeIngredientStatus`
  kini memuat semua kandidat (utama + pengganti), `matchRow`, urutan cukup →
  kurang → belum tersedia, serta `RecipeDetail.hasCookableStock`.
- `front-end/lib/features/recipes/recipe_detail_v2.dart`: kartu S6b memakai nama
  dan kategori kandidat terdekat, stok total kandidat, dan tiga penanda
  (centang / pil "Stok kurang" / silang).
- `front-end/lib/data/repositories/catalog_repository.dart`: `recipesContainingIngredient`
  mencakup `alt_ingredient_ids` untuk "Inspirasi Masak" S3.
- `front-end/lib/core/calc.dart` + `recipe_detail_page.dart`: dialog "Kurangi
  stok untuk {n} bahan?" menampilkan nama dan gram (`cookConfirmation`), tombol
  nonaktif bila tidak ada baris cukup/kurang, apresiasi S4 menjumlahkan semua
  `saved_*` bagian yang terpakai.
- Tes: `format_test.dart` (5), `calc_test.dart` (3 kasus dialog),
  `s6b_detail_v2_test.dart` (2 kasus kartu), `app_database_migration_test.dart`
  (4 kasus status/alt), `cook_success_test.dart` (2 kasus apresiasi).

Perintah uji:

- `flutter analyze` → `No issues found!`
- `flutter test` → 119 tes lulus (sebelumnya 103).
- `php artisan test` (PHP 8.3.33) → 8 tes, 23 assertion lulus.
- `tool\check_tokens.ps1` → "Tidak ada pelanggaran token."
- Secret scan → kosong.

Belum selesai / diragukan:

- Saya tidak bisa membaca PNG Figma di sesi ini; S6b dibuat dari teks PRD
  10.6/10.7 dan design.md 13.9/13.2. Perlu pemeriksaan tangkapan layar pengguna.
- Uji widget kartu memakai kanvas lebar karena font Ahem di `flutter test`
  membuat "Stok kurang" artifisial terlalu lebar; potongan segmen tetap diuji
  pada 360 dp / 1,3x.

## DATA-1 — Bagian B2 (transaksi Sudah Dimasak)

Selesai:

- `front-end/lib/data/repositories/pantry_repository.dart`: `cookPlan` menulis
  semua perubahan dalam satu transaksi SQLite. Stok habis/berat tidak
  diketahui → `cooked` utuh; stok sebagian → baris asli tetap `active` dengan
  sisa proporsional dan baris baru `cooked` berisi bagian terpakai. Harga
  dibulatkan ke rupiah dan tidak negatif; `null` tetap `null`; galat desimal
  kecil dibulatkan ke 0; tidak ada pembagian dengan nol.
- Notifikasi: baris habis dibatalkan, baris asli yang tersisa dijadwalkan
  ulang, baris cooked baru tidak dijadwalkan. Efek notifikasi dijalankan
  setelah transaksi sukses.
- `front-end/lib/data/repositories/recipe_repository.dart`: `cookRecipe`
  sekarang memanggil `planCooking` + `cookPlan` (menggantikan pemilihan satu
  stok terdekat per bahan yang lama).
- `front-end/test/app_database_migration_test.dart`: 6 tes baru — habis,
  sebagian, berat tidak diketahui, rollback saat gram melebihi stok,
  integrasi `cookRecipe`, dan uji bolak-balik cadangan–pulihkan (PRD 4.5).
- Tidak ada perubahan tampilan, skema, seed, atau API di B2.

Perintah uji:

- `flutter analyze` → `No issues found!`
- `flutter test` → 103 tes lulus (sebelumnya 97).
- `php artisan test` (PHP 8.3.33) → 8 tes, 23 assertion lulus.
- `tool\check_tokens.ps1` → "Tidak ada pelanggaran token."
- Secret scan → kosong.

Belum selesai / diragukan:

- B3 belum dikerjakan. Dialog konfirmasi, tombol nonaktif, teks apresiasi S4,
  dan kondisi "Stok kurang" di detail resep adalah bagian tampilan (B3);
  B2 hanya menyiapkan transaksi dan nilainya.

## DATA-1 — Bagian B1 (hitungan/resep/stok murni dan tes)

Selesai:

- `front-end/lib/core/calc.dart`: `stockGrams`, `RowStatus`, `RowMatch`,
  `matchRow`, `RecipeMatch`, `matchRecipe`, `isFullMatch`, `CookStep`, dan
  `planCooking` mengikuti PRD 9.2 apa adanya. Logika lama `matchRecipe` yang
  hanya mengecek keberadaan `ingredientId` dihapus.
- `matchRow` menjumlahkan stok dari `ingredientId` + `altIngredientIds`,
  memakai `quantityKg * 1000` sebagai gram, dan menganggap cukup bila berat
  stok atau takaran tidak diketahui. `planCooking` mengambil stok kandidat
  berurutan `expiresAt` terdekat sampai takaran terpenuhi.
- `front-end/test/calc_test.dart`: semua 26 baris tabel PRD 15.2 ditambahkan
  sebagai kasus eksplisit, plus 6 kasus tepi (takaran null, stok kosong,
  `quantityKg` 0/null, takaran melebihi stok, stok kurang tetap menyumbang
  `soonestDaysLeft`).
- Tidak ada perubahan tampilan, model, database, atau API di B1.

Perintah uji:

- `flutter analyze` → `No issues found!`
- `flutter test` → 97 tes lulus (sebelumnya 65).
- `php artisan test` (PHP 8.3.33) → 8 tes, 23 assertion lulus.
- `tool\check_tokens.ps1` → "Tidak ada pelanggaran token."
- Secret scan `git ls-files | Select-String ...` → kosong.

Belum selesai / diragukan:

- B2 dan B3 belum dikerjakan. Urutan resep/baris di PRD 9.2 (catatan setelah
  blok kode) belum dipakai karena menyentuh tampilan; menjadi bagian B2/B3.

## DATA-1 — Bagian A (skema, seed, API, SQLite lokal, model, tes)

Selesai:

- A1: `database/sync-seed.ps1` disalin ke backend dan front-end; hash SHA-256
  ketiga berkas seed sama; versi 3, 5/25/25/15/88/5.
- A2: migrasi baru `2026_11_22_000001_add_alt_ingredient_ids_to_recipe_ingredients_table.php`
  dijalankan di MySQL; cast `array`, resource, dan validasi ditambahkan;
  `mysql_schema.sql`, `ERD.md`, dan `sqlite_local.sql` diperbarui.
- A3: `CatalogSeeder` memakai `DB::transaction` + `upsert` berdasarkan `id`;
  hanya `recipe_ingredients` yang dikosongkan. Seeder dijalankan dua kali
  setelah konfirmasi; hitungan identik.
- A4: SQLite naik ke versi skema 3; `onUpgrade` menambah kolom bila belum ada
  dan memuat ulang katalog dari seed dengan UPSERT `ON CONFLICT(id) DO UPDATE`.
- A5: `RecipeIngredient` membaca `quantity` dan `altIngredientIds` secara
  toleran (angka, teks, JSON, nilai rusak → `null`).
- A6: tes validasi API (6 kasus), tes parse Dart, dan tes migrasi SQLite
  (upgrade dua kali) ditambahkan. `sqflite_common_ffi` menjadi dev dependency,
  dicatat di `DECISIONS.md`.
- A7: MySQL dan SQLite: recipes 15, recipe_ingredients 88 (26 kartu/62 teks),
  versi katalog 3, bahan tanpa resep 0. `users`/`pantry_items`/stok `active`
  tetap 4/4/2 di MySQL dan 3 di tes SQLite.

Cadangan dibuat sebelum perubahan DB:
`database/backup/mysql_before_data1.sql` (49.085 byte) dan
`database/backup/habisin_before_data1.db` (98.304 byte). Folder ini diabaikan
git.

Perintah uji:

- `php artisan migrate` → 1 migrasi baru DONE.
- `php artisan db:seed --class=CatalogSeeder` → DONE, dijalankan dua kali.
- `php artisan test` (PHP 8.3.33) → 8 tes, 23 assertion lulus.
- `flutter analyze` → `No issues found!`
- `flutter test` → 65 tes lulus.
- `tool\check_tokens.ps1` → "Tidak ada pelanggaran token."
- Secret scan `git ls-files | Select-String ...` → kosong.

Belum selesai / diragukan:

- Belum ada verifikasi visual di HP untuk perubahan data v3; B3 akan memuat
  bukti layar.
- B1/B2/B3 belum dikerjakan.

## WP-0 — Audit dan baseline

Selesai:

- Audit kode terhadap PRD v2.2 dan design v1.1 ditulis di
  `docs/GAP_ANALYSIS.md` (FR-1..FR-17, layar S0..S18, tabel, endpoint, risiko,
  usulan WP).
- Baseline pekerjaan lama di-commit di `feat/align-v2.2`:
  `4685d75 chore: tambahkan .gitignore`, lalu
  `35c768c chore: baseline sebelum align v2.2`.
- Keputusan pemilik produk dicatat di `docs/DECISIONS.md` bagian
  "Keputusan audit WP-0":
  - seed tunggal `database/seed/catalog.seed.json` versi 2, disalin ke
    backend dan mobile; nilai emisi/`kg_per_unit` lama `DRAFT_VERIFY`
    dikosongkan;
  - default API `http://127.0.0.1:8000/api` untuk HP fisik dengan
    `adb reverse`;
  - FR-7 dan FR-11 di luar target;
  - alamat privasi memakai penanda `[email kontak diisi pemilik produk]`;
  - gambar dipasok bertahap;
  - `php artisan` memakai PHP 8.3.33.
- Teks Kebijakan Privasi tidak lagi memuat `halo@habisin.app`.

Perintah uji terakhir WP-0:

- `flutter analyze` (saat itu di `mobile/`) → `No issues found!`
- `flutter test` (saat itu di `mobile/`) → 22 tes lulus
- `php -l backend/database/seeders/CatalogSeeder.php` (PHP 8.3.33) → tidak ada
  galat sintaks
- Validasi JSON tiga berkas seed → `version = 2`, 5 kategori, 25 bahan,
  25 satuan, 12 resep, 66 baris resep, 5 artikel
- `git ls-files` filter secret → kosong

Catatan: `php artisan test` dan `php artisan migrate:fresh --seed` tidak
dijalankan pada WP-0 karena keduanya menyentuh basis data pengembangan dan
baru menjadi syarat sejak WP-2/WP-3.

## WP-1 — Struktur repo dan kebersihan

Selesai:

- Folder kode diganti nama: `mobile/` → `front-end/`, `backend/` → `back-end/`
  (commit rename terpisah).
- `.gitignore` root diperbarui ke nama folder baru;
  `front-end/android/local.properties` tetap terabaikan.
- `README.md` diperbarui: struktur tiga folder, jalur baru, `adb reverse`,
  jalur build APK, dan data katalog versi 2. Isi lama yang masih benar
  dipertahankan.
- `database/README.md` dan `database/sync-seed.ps1` dibuat. Skrip menyalin
  `database/seed/catalog.seed.json` ke
  `back-end/database/seeders/catalog.json` dan
  `front-end/assets/seed/catalog.json`.
- `AGENTS.md`, `docs/DECISIONS.md`, dan catatan `docs/GAP_ANALYSIS.md`
  diperbarui agar menunjuk folder baru.
- Tidak ada secret ter-track sebelum maupun sesudah rename; tidak ada berkas
  secret yang perlu dihapus dari indeks.
- Push cabang `feat/align-v2.2` ke `origin` berhasil; cabang baru terpasang
  sebagai upstream. PR dapat dibuat di
  `https://github.com/Diaengellina119/habisin-app/pull/new/feat/align-v2.2`.

Perintah uji:

- `.\database\sync-seed.ps1` → kedua tujuan disalin, seed versi 2,
  5/25/25/12/66/5.
- `flutter pub get` (di `front-end/`) → berhasil.
- `flutter analyze` (di `front-end/`) → `No issues found!`
- `flutter test` (di `front-end/`) → 22 tes lulus.
- `php artisan route:list` dengan PHP 8.3.33 → 50 rute tampil.
- `php artisan test` dengan PHP 8.3.33 (SQLite `:memory:`) → 2 tes lulus,
  2 assertion.

Belum selesai / terhalang:

- `flutter run` ke HP belum diuji: `adb devices` kosong dan `flutter devices`
  hanya mendeteksi Windows, Chrome, dan Edge. Tidak ada HP Android tersambung
  saat WP-1 dijalankan.

DoD WP-1 yang masih GAGAL: satu kali `flutter run` ke HP membuka aplikasi
(belum dapat diuji tanpa perangkat).
