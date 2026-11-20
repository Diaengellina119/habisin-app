# Gap Analysis Habisin terhadap PRD v2.2 dan design.md v1.1

| | |
|---|---|
| Tanggal audit | 17 November 2026 |
| Cabang | `feat/align-v2.2` |
| Commit terakhir | `5a3d75b feat: simpan progres kodingan habisin` |
| Lingkup | WP-0: audit baca-saja. Tidak ada kode aplikasi yang diubah. |
| Sumber acuan | `docs/PRD_Teknis_Habisin.md` v2.2, `docs/design.md` v1.1, `docs/figma/*.png`, `database/seed/catalog.seed.json` |
| Path aktual | Kode masih di `mobile/` dan `backend/`. Rename ke `front-end/` dan `back-end/` adalah WP-1, jadi audit memakai path aktual. |

> **Catatan setelah WP-1:** seluruh path `mobile/` dan `backend/` di dokumen ini
> adalah nama saat audit. Setelah rename di WP-1, folder tersebut bernama
> `front-end/` dan `back-end/`; isi berkasnya tidak berubah.

## 0. Cara membaca dan batas audit

Status pada tabel berarti **cakupan perilaku/fungsi di kode**, bukan kemiripan piksel dengan Figma:

- **Ada**: fitur/perilaku sudah diimplementasikan dan buktinya ditemukan di kode.
- **Sebagian**: sudah ada, tetapi ada bagian PRD yang belum lengkap atau belum terbukti.
- **Beda**: ada implementasi, tetapi berbeda dari PRD.
- **Belum**: belum ada implementasi.

Kemiripan visual dengan Figma **belum dinilai pada WP-0** karena memerlukan perbandingan tangkapan layar per layar. Catatan visual dicantumkan di kolom catatan dan akan ditutup WP-4 serta WP layar terkait. Audit ini statis (membaca kode, migrasi, seed, dan konfigurasi). Perintah yang dijalankan ulang pada sesi ini hanya `flutter analyze` dan `flutter test`; aplikasi tidak dijalankan ulang.

Ringkasan jumlah:

| Cakupan | Ada | Sebagian | Beda | Belum | Jumlah |
|---|---:|---:|---:|---:|---:|
| Kebutuhan FR-1..FR-17 | 14 | 1 | 0 | 2 | 17 |
| Layar S0..S18 (termasuk S6b) | 20 | 0 | 0 | 0 | 20 |
| Tabel PRD 6 (server + lokal) | 21 | 0 | 0 | 0 | 21 |
| Endpoint PRD 8.1 | 19 | 0 | 0 | 0 | 19 |

Catatan: dua FR yang **Belum** adalah fitur P2 (template belanja dan cadangan otomatis). Keduanya tidak menghambat demo P0, tetapi tetap harus dicatat karena termasuk ruang lingkup PRD.

---

## 1. Kebutuhan fungsional (FR-1..FR-17)

| ID | Status | Bukti (path) | Ukuran | WP | Catatan |
|---|---|---|---|---|---|
| FR-1 Form bertahap tambah bahan, smart default, emisi otomatis | Ada | `mobile/lib/features/pantry/item_form_page.dart`; `mobile/lib/core/calc.dart`; `mobile/lib/data/repositories/catalog_repository.dart` | L | WP-8 | Urutan kategori → nama → penyimpanan → tanggal → jumlah/satuan → berat opsional → harga → emisi sudah ada. Saran harga dari `avg_price_per_kg_idr` ada di baris 179-185. Tampilan belum dirapikan ke Figma. |
| FR-2 Pengingat H-2 dan H-1 lewat notifikasi lokal | Ada | `mobile/lib/services/notification_service.dart`; `mobile/lib/core/calc.dart` (`reminderSlots`) | M | WP-9 | Mode inexact, pukul 08.00, ID `itemId*10+1/2`, channel `expiry_reminders`. Belum diuji ulang di HP pada sesi ini. |
| FR-3 Penghematan rupiah dan karbon (Beranda, ringkasan, rincian) | Ada | `mobile/lib/data/repositories/savings_repository.dart`; `mobile/lib/features/impact/impact_page.dart`; `mobile/lib/features/impact/breakdown_page.dart`; `mobile/lib/features/home/home_page.dart` | L | WP-11 | Donut dan dua grafik batang memakai `fl_chart`. Total Beranda memakai `saved_idr`/`saved_co2e_kg` bulan berjalan. |
| FR-4 Resep Indonesia 10–15, terstruktur, filter, pencarian | Ada | `database/seed/catalog.seed.json` (12 resep); `mobile/lib/features/recipes/recipes_page.dart`; `mobile/lib/data/repositories/recipe_repository.dart` | L | WP-10 | Jumlah 12 memenuhi rentang. Filter kategori, pencarian judul/bahan, urutan `soonestDaysLeft`/`available`/judul sudah ada. Berkas gambar resep belum ada di `assets/images/`. |
| FR-5 API katalog Laravel + endpoint versi | Ada | `backend/routes/api.php`; `backend/app/Http/Controllers/Api/CatalogController.php`; `backend/app/Http/Controllers/Api/*ResourceController.php`; `backend/app/Models/Concerns/BumpsCatalogVersion.php` | L | WP-3 | Enam resource, `/catalog`, `/catalog/version`, middleware `X-API-KEY`, trait penaik versi, resource JSON. Belum ada feature test. |
| FR-6 Tombol "Tes notifikasi" | Ada | `mobile/lib/services/notification_service.dart:159`; `mobile/lib/features/settings/settings_page.dart:232,417` | S | WP-9 | Memakai bahan aktif terbaru bila ada. |
| FR-7 Template belanja rutin (P2) | Belum | `mobile/lib/data/local/app_database.dart` hanya membuat `shopping_templates` dan `template_items`; tidak ada layar/repositori yang memakainya | M | Tidak ada WP khusus | Tabel sudah disediakan PRD 6.3, tetapi fitur P2 belum dikerjakan. Perlu ditambahkan ke salah satu WP atau WP baru bila P2 dikejar. |
| FR-8 Cadangkan/pulihkan per akun, mode ganti semua | Ada | `mobile/lib/data/repositories/backup_repository.dart`; `mobile/lib/features/settings/settings_page.dart`; `mobile/lib/features/auth/login_page.dart:83`; `backend/app/Http/Controllers/Api/PantryBackupController.php`; `backend/app/Http/Requests/BackupRequest.php` | L | WP-3, WP-12 | Transaksi replace-all, validasi minimal 1 item, tawaran pulihkan setelah masuk, rollback lokal. |
| FR-9 Unit test rumus dan logika (P2) | Sebagian | `mobile/test/calc_test.dart` (22 tes); `backend/tests/Feature/ExampleTest.php`; `backend/tests/Unit/ExampleTest.php` | M | WP-3, WP-5 | Rumus utama Flutter sudah diuji. Feature test backend untuk kasus WP-3 belum ada, dan tabel kasus PRD 15.2 belum lengkap. `docs/api-tests.md` belum ada. |
| FR-10 Autentikasi server (daftar, masuk email/telp, keluar, token) | Ada | `mobile/lib/data/repositories/auth_repository.dart`; `mobile/lib/features/auth/*`; `backend/routes/api.php`; `backend/app/Http/Controllers/Api/AuthController.php`; `backend/app/Http/Requests/LoginRequest.php` | L | WP-3, WP-6 | Token di secure storage, sesi lokal, normalisasi `+62`, throttle, 401 menandai sesi berakhir. |
| FR-11 Cadangan otomatis diam-diam saat aplikasi dibuka (P2) | Belum | Tidak ditemukan pemanggilan backup otomatis; hanya `SettingsPage._backup()` di `mobile/lib/features/settings/settings_page.dart:74` | M | Tidak ada WP khusus | Perlu keputusan apakah P2 dikerjakan. PRD 2.1 menandainya P2, bukan P0. |
| FR-12 Lupa sandi dan ubah kata sandi | Ada | `mobile/lib/features/auth/forgot_password_page.dart`; `mobile/lib/features/settings/change_password_page.dart`; `backend/app/Http/Controllers/Api/PasswordController.php`; migrasi `2026_11_06_140643_create_password_reset_codes_table.php` | M | WP-3, WP-6 | Kode 6 digit, hash, 15 menit, maksimal 5 percobaan, cabut token. Email reset memakai `MAIL_MAILER=log`. |
| FR-13 Profil Saya: nama, email, telp, foto | Ada | `mobile/lib/features/profile/profile_page.dart`; `mobile/lib/data/repositories/profile_repository.dart`; `backend/app/Http/Controllers/Api/ProfileController.php` | M | WP-3, WP-12 | Foto sudah `ClipOval`/`BoxFit.cover`, validasi JPG/PNG ≤2 MB, timeout 60 detik, salinan lokal, URL di-rebase ke host API. Perbaikan klien sudah ada, tetapi APK yang terpasang belum memuat perbaikan ini. |
| FR-14 Artikel edukasi 5 buah di Beranda | Ada | `database/seed/catalog.seed.json` (5 artikel); `mobile/lib/features/home/home_page.dart`; `mobile/lib/features/home/article_detail_page.dart` | M | WP-7 | Judul, ringkasan, tanggal, isi, sumber, dan tautan sumber ada. Nama berkas gambar ada di seed, tetapi berkasnya belum ada; penampung emoji dipakai. |
| FR-15 Layar Notifikasi (riwayat + tandai dibaca) | Ada | `mobile/lib/features/home/notifications_page.dart`; `mobile/lib/data/repositories/notification_repository.dart`; tabel `notification_log` di `mobile/lib/data/local/app_database.dart` | M | WP-7 | Riwayat per pengguna, belum dibaca, tandai semua, ketukan ke detail bahan, snackbar bila tidak ditemukan. |
| FR-16 Pencocokan resep dengan stok (keberadaan bahan) | Ada | `mobile/lib/core/calc.dart` (`matchRecipe`, `isFullMatch`); `mobile/lib/data/repositories/recipe_repository.dart` | M | WP-5, WP-10 | Hanya bahan utama (`ingredient_id != null`) yang dihitung; jumlah tidak dibandingkan. |
| FR-17 Splash dan Login Sukses | Ada | `mobile/lib/features/auth/splash_page.dart`; `mobile/lib/features/auth/login_success_page.dart`; rute `/splash`, `/login-success` di `mobile/lib/app/router.dart` | S | WP-6 | Splash memuat database nyata dan versi dari `package_info_plus`; sesi dicek lokal tanpa jaringan. |

---

## 2. Layar S0..S18 (PRD 10.1)

| ID | Status | Bukti (path) | Ukuran | WP | Catatan |
|---|---|---|---|---|---|
| S0 Splash | Ada | `mobile/lib/features/auth/splash_page.dart`; rute `/splash` | S | WP-6 | Dua fase warna, pemuatan database/seed, sesi lokal, versi aplikasi. Animasi detail perlu dibandingkan dengan design.md 9. |
| S1 Beranda | Ada | `mobile/lib/features/home/home_page.dart`; `mobile/lib/shared/widgets/pantry_card.dart`; `article_card.dart`; `user_avatar.dart` | L | WP-7 | Header, hero, banner izin, filter 4 chip, kartu bahan, 5 artikel, lonceng. Artikel memakai emoji sampai berkas gambar tersedia. |
| S2 Tambah/Ubah Bahan | Ada | `mobile/lib/features/pantry/item_form_page.dart`; rute `/add`, `/edit/:id` | L | WP-8 | Form bertahap lengkap, mode ubah mengunci kategori/nama, hapus catatan, perhitungan ulang. |
| S3 Detail Bahan | Ada | `mobile/lib/features/pantry/item_detail_page.dart`; rute `/item/:id` | M | WP-8 | Kartu atas, informasi penyimpanan, inspirasi masak maksimal 5 resep, tombol aksi hanya untuk `active`. |
| S4 Masak Sukses | Ada | `mobile/lib/features/recipes/cook_success_page.dart`; rute `/cook-success` | S | WP-10 | Angka Rp/karbon dan fallback tanpa angka 0 ada. |
| S5 Ringkasan Dampak | Ada | `mobile/lib/features/impact/impact_page.dart`; rute `/impact` | L | WP-11 | Donut, grafik emisi, grafik rupiah, pemilih periode, tautan rincian. |
| S6 Resep | Ada | `mobile/lib/features/recipes/recipes_page.dart`; rute `/recipes` | L | WP-10 | Filter kategori, pencarian, banner resep cocok, grid dua kolom. |
| S6b Detail Resep | Ada | `mobile/lib/features/recipes/recipe_detail_page.dart`; rute `/recipe/:id` | L | WP-10 | Tab Bahan/Cara Masak, status centang/silang, tombol masak, konfirmasi. |
| S7 Pengaturan | Ada | `mobile/lib/features/settings/settings_page.dart`; rute `/settings` | L | WP-12 | Notifikasi, bahasa informasi, profil, ubah sandi, cadangkan/pulihkan, sinkron katalog, alamat server, tes notifikasi, versi, privasi, keluar, sesi berakhir. |
| S8 Masuk | Ada | `mobile/lib/features/auth/login_page.dart`; rute `/login` | M | WP-6 | Email/telp, tampilkan sandi, lupa sandi, daftar, pesan offline, tawaran pulihkan setelah masuk. |
| S9 Daftar | Ada | `mobile/lib/features/auth/register_page.dart`; rute `/register` | M | WP-6 | Awalan `+62`, validasi klien, pesan duplikat dari server. |
| S10 Login Sukses | Ada | `mobile/lib/features/auth/login_success_page.dart`; rute `/login-success` | S | WP-6 | Layar penuh, otomatis lanjut, dapat diketuk. |
| S11 Notifikasi | Ada | `mobile/lib/features/home/notifications_page.dart`; rute `/notifications` | M | WP-7 | Riwayat, penanda belum dibaca, tandai semua, navigasi ke bahan. |
| S12 Daftar Bahan Tersimpan | Ada | `mobile/lib/features/pantry/pantry_list_page.dart`; rute `/pantry` | M | WP-7 | Daftar `active`, urut kedaluwarsa, kartu kategori, tombol tambah. |
| S13 Rincian Bahan | Ada | `mobile/lib/features/impact/breakdown_page.dart`; rute `/breakdown` | M | WP-11 | Baris cooked/wasted, nilai rupiah/karbon, lencana, keadaan kosong. |
| S14 Profil Saya | Ada | `mobile/lib/features/profile/profile_page.dart`; rute `/profile` | M | WP-12 | Foto bulat, ubah foto, nama/email/telp, simpan/batalkan, pesan offline. |
| S15 Ubah Kata Sandi | Ada | `mobile/lib/features/settings/change_password_page.dart`; rute `/change-password` | S | WP-12 | Tiga kolom, pesan salah/berhasil. |
| S16 Lupa Sandi | Ada | `mobile/lib/features/auth/forgot_password_page.dart`; rute `/forgot` | M | WP-6 | Dua langkah, hitung mundur kirim ulang, pesan sesuai PRD 10.9. |
| S17 Kebijakan Privasi | Ada | `mobile/lib/features/settings/privacy_page.dart`; rute `/privacy` | S | WP-12 | Halaman teks statis sesuai draf PRD. Masih ditandai `TODO_VERIFY` dan surel dukungan placeholder; perlu tinjauan pemilik produk. |
| S18 Detail Artikel | Ada | `mobile/lib/features/home/article_detail_page.dart`; rute `/article/:id` | S | WP-7 | Gambar/penampung, judul, tanggal, paragraf, sumber yang dapat diketuk. |

Catatan lintas layar: navigasi bawah 4 tab + tombol tengah ada di `mobile/lib/shared/widgets/main_shell.dart`; rute lengkap ada di `mobile/lib/app/router.dart`. Figma memiliki 20 berkas di `docs/figma/`, sedangkan PRD 10.1 menyebut beberapa layar belum ada di Figma (S16, S17, S18); layar itu dibangun dari pola design.md.

---

## 3. Tabel dan kolom PRD 6

### 3.1 Server (MySQL, migrasi Laravel)

| Tabel | Status | Bukti (path) | Ukuran | WP | Kolom/ catatan |
|---|---|---|---|---|---|
| `categories` | Ada | `backend/database/migrations/2026_11_06_140642_create_catalog_tables.php` | S | WP-2 | `id`, `name`, `icon`, `sort_order`, `timestamps`. |
| `ingredients` | Ada | migrasi yang sama | M | WP-2 | Semua kolom PRD 6.1 ada, termasuk tiga `shelf_life_*`, `standard_weight_kg`, `avg_price_per_kg_idr`, `emission_factor_kgco2e_per_kg`, `source_note`, `is_popular`. |
| `ingredient_units` | Ada | migrasi yang sama | S | WP-2 | `unit` enum `pcs/ikat/bungkus`, `kg_per_unit` nullable, unik `(ingredient_id, unit)`. |
| `recipes` | Ada | migrasi yang sama | M | WP-2 | `summary` 300, `image` 100, `steps_text`, `cook_time_minutes`, `source_note`. |
| `recipe_ingredients` | Ada | migrasi yang sama | M | WP-2 | `ingredient_id` nullable, `quantity` 8,2, `unit` teks bebas, `sort_order`. |
| `articles` | Ada | migrasi yang sama | M | WP-2 | `title`, `summary`, `body`, `image`, `source_name`, `source_url`, `published_at`, `sort_order`. |
| `catalog_meta` | Ada | migrasi yang sama | S | WP-2 | `id` tinyint primary, `version` unsigned integer. Seeder mengisi id 1. |
| `users` | Ada | `backend/database/migrations/0001_01_01_000000_create_users_table.php` | M | WP-2 | `name` 100, `email` 150 unik, `phone` 16 unik, `password`, `photo_path`, `pantry_backed_up_at`, `timestamps`. Tidak ada `username`/`email_verified_at`. |
| `password_reset_codes` | Ada | `backend/database/migrations/2026_11_06_140643_create_password_reset_codes_table.php` | S | WP-2 | `email` index, `code_hash`, `attempts`, `expires_at`, `created_at`. Tabel bawaan `password_reset_tokens`/`sessions` tidak dipakai. |
| `pantry_items` | Ada | `backend/database/migrations/2026_11_06_140644_create_pantry_items_table.php` | L | WP-2, WP-3 | Semua kolom PRD 6.1: `quantity`, `unit`, `quantity_kg`, `price_idr`, `co2e_kg`, `status`, `status_changed_at`, `saved_idr`, `saved_co2e_kg`; index `(user_id, status)`; `ingredient_id`/`category_id` tanpa FK. |

### 3.2 Lokal (SQLite)

| Tabel | Status | Bukti (path) | Ukuran | WP | Kolom/ catatan |
|---|---|---|---|---|---|
| `catalog_categories` | Ada | `mobile/lib/data/local/app_database.dart:56` | S | WP-2 | `id`, `name`, `icon`, `sort_order`. |
| `catalog_ingredients` | Ada | `mobile/lib/data/local/app_database.dart:64` | M | WP-2 | Semua kolom PRD 6.3; `default_storage` dengan CHECK. |
| `catalog_ingredient_units` | Ada | `mobile/lib/data/local/app_database.dart:81` | S | WP-2 | `unit` CHECK `pcs/ikat/bungkus`, `kg_per_unit` nullable. |
| `catalog_recipes` | Ada | `mobile/lib/data/local/app_database.dart:90` | M | WP-2 | Sesuai PRD 6.3. |
| `catalog_recipe_ingredients` | Ada | `mobile/lib/data/local/app_database.dart:102` | M | WP-2 | `ingredient_id` nullable untuk bumbu. |
| `catalog_articles` | Ada | `mobile/lib/data/local/app_database.dart:113` | M | WP-2 | `published_at` teks, `source_url` nullable. |
| `pantry_items` | Ada | `mobile/lib/data/local/app_database.dart:126` | L | WP-2 | Semua kolom PRD 6.3 dan index `idx_pantry_user_status_expires`. **Skema masih versi 1 dan belum ada `onUpgrade`.** |
| `notification_log` | Ada | `mobile/lib/data/local/app_database.dart:151` | M | WP-2, WP-7 | `kind` CHECK `welcome/expiry`, `slot`, unik `(user_id, pantry_item_id, slot)`, index created. |
| `shopping_templates` | Ada | `mobile/lib/data/local/app_database.dart:169` | S | WP-2 | Tabel P2 sudah dibuat, belum dipakai UI. |
| `template_items` | Ada | `mobile/lib/data/local/app_database.dart:172` | S | WP-2 | Tabel P2 sudah dibuat, belum dipakai UI. |
| `app_meta` | Ada | `mobile/lib/data/local/app_database.dart:179` | S | WP-2 | Kunci yang dipakai: `catalog_version`, `last_sync_at`, `api_base_url`, `current_user_id`, `current_user_name`, `current_user_email`, `current_user_phone`, `last_backup_at`, `notif_enabled`, `photo_path_{id}`, `photo_url_{id}`, `session_expired`. `onboarding_done` belum dipakai. |

Catatan: PRD 6.3 tidak meminta kolom `updated_at` di SQLite; skema lokal saat ini juga tidak memilikinya. Ini konsisten.

---

## 4. Endpoint PRD 8.1

| Method dan path | Status | Bukti (path) | Ukuran | WP | Catatan |
|---|---|---|---|---|---|
| `GET /api/catalog/version` | Ada | `backend/routes/api.php:16`; `backend/app/Http/Controllers/Api/CatalogController.php` | S | WP-3 | Publik, mengembalikan `{version}`. |
| `GET /api/catalog` | Ada | `backend/routes/api.php:17`; `CatalogController` | M | WP-3 | Tanpa pembungkus `data`, kunci snake_case. |
| `GET /api/{resource}` | Ada | `backend/routes/api.php:19-30` | M | WP-3 | Enam resource: categories, ingredients, ingredient-units, recipes, recipe-ingredients, articles. |
| `GET /api/{resource}/{id}` | Ada | route loop yang sama | S | WP-3 | 404 untuk id tidak ada. |
| `POST /api/{resource}` | Ada | route loop + middleware `api.key` | M | WP-3 | 201/422; tanpa API key 401. |
| `PUT /api/{resource}/{id}` | Ada | route loop + middleware `api.key` | M | WP-3 | 200/422/404; versi katalog naik lewat trait. |
| `DELETE /api/{resource}/{id}` | Ada | route loop + middleware `api.key` | S | WP-3 | 204/404. |
| `POST /api/register` | Ada | `AuthController`; `RegisterRequest` | M | WP-3 | Throttle 10/menit, normalisasi, unik email/telp. |
| `POST /api/login` | Ada | `AuthController`; `LoginRequest` | M | WP-3 | Identifier email/telp, 401 pesan seragam, throttle 5/menit. |
| `POST /api/forgot-password` | Ada | `PasswordController::forgot`; `ForgotRequest` | M | WP-3 | Balasan selalu sama; kode di log mail. |
| `POST /api/reset-password` | Ada | `PasswordController::reset`; `ResetRequest` | M | WP-3 | 204/422, cabut semua token. |
| `POST /api/logout` | Ada | `AuthController::logout` | S | WP-3 | 204/401. |
| `GET /api/me` | Ada | `AuthController::me` | S | WP-3 | `{user}`. |
| `PUT /api/profile` | Ada | `ProfileController::update`; `ProfileRequest` | M | WP-3 | Unik mengabaikan pengguna sendiri. |
| `POST /api/profile/photo` | Ada | `ProfileController::uploadPhoto`; `PhotoRequest` | M | WP-3 | Multipart `photo`, JPG/JPEG/PNG, maks 2048 KB, disk `public`. |
| `DELETE /api/profile/photo` | Ada | `ProfileController::deletePhoto` | S | WP-3 | 200/401. |
| `POST /api/change-password` | Ada | `PasswordController::change`; `ChangePasswordRequest` | M | WP-3 | 204/401/422; token lain dicabut. |
| `GET /api/pantry` | Ada | `PantryBackupController::show` | M | WP-3 | `{backed_up_at, items[]}`, item tanpa id/user_id. |
| `PUT /api/pantry` | Ada | `PantryBackupController::replace`; `BackupRequest` | L | WP-3 | Transaksi replace-all, minimal 1 item, maks 2000, balasan `{count, backed_up_at}`. |

Catatan: semua endpoint sudah ada di kode, tetapi **belum ada feature test** yang membuktikan status 200/201/204/401/422 seperti DoD WP-3. `docs/api-tests.md` juga belum ada. Pengujian manual sebelumnya hanya membuktikan register/login/me/pantry/profile/change-password.

---

## 5. Temuan teknis

### 5.1 Versi dan skema SQLite

- `sqflite` terpasang **2.4.5** (`mobile/pubspec.lock`).
- Skema SQLite saat ini **versi 1** (`mobile/lib/data/local/app_database.dart:53`).
- Belum ada `onUpgrade`. Semua tabel PRD 6.3 sudah ada di `onCreate`, termasuk kolom `quantity`, `unit`, `quantity_kg`, `co2e_kg`.
- Risiko: perangkat yang masih memakai skema lama (sebelum kolom-kolom itu) akan gagal membuka database bila kolom baru ditambahkan tanpa `onUpgrade`. WP-2 wajib menaikkan versi dan menulis migrasi + backfill.

### 5.2 Cara `api_base_url` dibaca

- Nilai disimpan di `app_meta` dengan kunci `api_base_url` dan dibaca `ApiClient.baseUrl()` (`mobile/lib/data/remote/api_client.dart:75-81`).
- Bila kosong, dipakai `AppConstants.defaultApiBaseUrl` = **`http://127.0.0.1:8000/api`** (`mobile/lib/core/constants.dart:9`).
- Pengguna dapat mengubahnya di S7 "Alamat server" (`mobile/lib/features/settings/settings_page.dart:401`).
- **Beda dari PRD 10.10 dan 13.2**, yang menulis default `http://10.0.2.2:8000/api`. Perubahan ke `127.0.0.1` adalah permintaan pengguna untuk pengujian HP fisik dengan `adb reverse`. Nilai ini sudah dicatat di `docs/DECISIONS.md` (Keputusan audit WP-0).

### 5.3 Secret ter-track

- `git ls-files | Select-String -Pattern "\.env$|\.jks$|key\.properties|local\.properties"` → **kosong**.
- `backend/.env.example` ada; `.env` asli tidak ter-track. `HABISIN_API_KEY` hanya ada di `.env`.
- Tidak ada token atau kata sandi yang tercetak di laporan ini.

### 5.4 Paket terpasang versus PRD bagian 3

| Paket | Versi | Status |
|---|---|---|
| `flutter_riverpod` | 3.5.0 | Sesuai |
| `go_router` | 18.1.3 | Sesuai |
| `sqflite` | 2.4.5 | Sesuai |
| `dio` | 5.11.1 | Sesuai |
| `intl` | 0.20.3 | Sesuai |
| `timezone` | 0.11.2 | Sesuai |
| `flutter_timezone` | 5.1.1 | Sesuai |
| `flutter_local_notifications` | 23.0.0 | Sesuai |
| `flutter_secure_storage` | 11.2.0 | Sesuai |
| `fl_chart` | 1.3.0 | Sesuai |
| `image_picker` | 1.2.4 | Sesuai |
| `path_provider` | 2.1.6 | Sesuai |
| `url_launcher` | 6.3.3 | Tambahan, dipakai untuk membuka `source_url` artikel |
| `package_info_plus` | 10.2.2 | Tambahan, dipakai untuk versi aplikasi di S0/S7 |
| `flutter_localizations` | SDK | Tambahan, dipakai untuk lokalisasi `id_ID` |
| `permission_handler` | tidak ada | Tidak diperlukan; izin notifikasi memakai plugin notifikasi |

Tiga paket tambahan belum dicatat di `docs/DECISIONS.md`. Tidak ada `google_fonts`; font Poppins di-bundle di `mobile/assets/fonts/`.

### 5.5 Tes

- Flutter: hanya `mobile/test/calc_test.dart`, **22 tes lulus**. `flutter analyze`: **0 masalah** (dijalankan ulang pada sesi ini).
- Backend: hanya `tests/Feature/ExampleTest.php` dan `tests/Unit/ExampleTest.php`. Belum ada feature test untuk register/login/profil/cadangan/API key.
- Tidak ada widget test (berkas `mobile/test/widget_test.dart` sudah tidak ada).
- `docs/api-tests.md` belum ada.

### 5.6 Struktur repo dan aset

- Struktur saat ini: `mobile/`, `backend/`, `database/`, `docs/`; belum `front-end/` dan `back-end/` (WP-1).
- `database/` saat ini hanya berisi `seed/catalog.seed.json`; belum ada `schema/mysql_schema.sql`, `schema/sqlite_local.sql`, `ERD.md`, `sync-seed.ps1`, atau `README.md` (WP-1/WP-2).
- `mobile/assets/images/` belum ada. Seed menyebut nama berkas gambar untuk 12 resep dan 5 artikel, serta ikon kategori, tetapi berkasnya tidak ada. Widget memakai emoji/penampung, sehingga tidak crash.
- `mobile/tool/check_tokens.ps1` belum ada; rute `/dev/gallery` belum ada (WP-4).
- Pelanggaran token yang terlihat:
  - `mobile/lib/features/recipes/recipe_detail_page.dart:154` → `TextStyle(fontSize: 40)`.
  - `mobile/lib/features/home/article_detail_page.dart:57` → `TextStyle(fontSize: AppSizes.iconLarge)` (masih `fontSize:` di luar `core/theme`).
  - `mobile/lib/shared/widgets/recipe_card.dart:44`, `empty_state.dart:43`, `article_card.dart:32`, `category_avatar.dart:32` → ukuran font langsung di widget.
  - Hex warna hanya ditemukan di `mobile/lib/core/theme/app_colors.dart` (sesuai aturan).
  - Radius memakai token `AppRadius`, bukan angka literal.

### 5.7 Data seed

| Sumber | Kategori | Bahan | Satuan | Resep | Baris resep | Artikel | Emisi | `kg_per_unit` | Gambar |
|---|---:|---:|---:|---:|---:|---:|---|---|---|
| `database/seed/catalog.seed.json` (target) | 5 | 25 | 25 | 12 | 66 | 5 | semua `null` | semua `null` | nama berkas ada |
| `backend/database/seeders/catalog.json` (disamakan di WP-0) | 5 | 25 | 25 | 12 | 66 | 5 | semua `null` | semua `null` | nama berkas ada |
| `mobile/assets/seed/catalog.json` (disamakan di WP-0) | 5 | 25 | 25 | 12 | 66 | 5 | semua `null` | semua `null` | nama berkas ada |

Temuan saat audit (sudah ditindaklanjuti di WP-0):

- Sebelum WP-0, salinan backend/mobile **berbeda isi** dari seed target, bukan hanya jumlah. Salinan lama berisi faktor emisi dan berat per satuan yang dibuat-buat dengan label `DRAFT_VERIFY`. Seed target sengaja mengosongkannya (`null`) karena belum ada sumber yang diverifikasi.
- Aplikasi yang sudah terpasang sebelumnya memakai salinan lama, sehingga dapat menampilkan angka karbon yang tidak boleh dipakai sebagai klaim.
- `sync-seed.ps1` belum ada; WP-1 (struktur repo) harus menambahkannya agar salinan tidak diedit tangan.
- WP-2 harus memastikan database lokal ikut memuat ulang seed v2 (lihat risiko 6.3).

### 5.8 Lingkungan

- Flutter analyze/test berjalan normal.
- PHP default di PATH adalah **8.2.12**, sedangkan dependensi Laravel 13 memerlukan **>= 8.3.0**. `php artisan` gagal dengan PHP default. Gunakan `C:\laragon\bin\php\php-8.3.33-Win32-vs16-x64\php.exe` untuk semua perintah artisan.
- Laravel 13.17, Sanctum 4.3, MySQL Laragon 8.4.3 (dinyalakan manual).
- APK debug terpasang di HP `M2101K7BNY` (Android 13/API 33), `adb reverse tcp:8000 tcp:8000` aktif. APK itu dibangun **sebelum** perbaikan foto profil; perbaikan foto baru lolos analyze, belum dipasang ulang.

### 5.9 Keadaan git

Pohon kerja **kotor** sejak sesi sebelumnya. `git status --short` menunjukkan banyak berkas termodifikasi dan untracked, antara lain:

- Untracked: `.gitignore`, `AGENTS.md`, `database/`, `docs/`, `mobile/lib/app/router.dart`, `mobile/lib/features/profile/`, `mobile/lib/features/settings/change_password_page.dart`, `mobile/lib/features/settings/privacy_page.dart`, `mobile/test/calc_test.dart`.
- Terhapus: `backend/AGENTS.md`, `mobile/test/widget_test.dart`.
- Termodifikasi: `README.md`, `backend/bootstrap/app.php`, manifest Android, banyak berkas `mobile/lib/`, `mobile/pubspec.lock`.

Karena itu **DoD WP-0 "`git status` hanya menunjukkan berkas baru di `docs/`" belum dapat dipenuhi** tanpa keputusan pengguna tentang cara memperlakukan pekerjaan yang belum di-commit. Tidak ada commit, stash, atau reset yang dilakukan pada WP-0.

---

## 6. Risiko perubahan yang merusak data lama

### 6.1 Skema lokal SQLite

- Skema saat ini versi 1 dan belum punya `onUpgrade` (`mobile/lib/data/local/app_database.dart`).
- WP-2 akan menambah/menyesuaikan kolom. Tanpa migrasi, aplikasi yang sudah terpasang bisa crash saat membuka database.
- Usulan:
  1. Naikkan `version` ke 2.
  2. Tulis `onUpgrade` dengan `ALTER TABLE` untuk kolom yang belum ada (mis. `quantity`, `unit`, `quantity_kg`, `co2e_kg` bila instalasi lama belum memilikinya).
  3. Backfill baris lama: `quantity` = `quantity_kg` bila ada (satuan `kg`), selain itu `1` dengan satuan `pcs`; `co2e_kg` = `null`; `price_idr` tetap.
  4. Uji dengan database lama: jumlah baris `pantry_items` sebelum dan sesudah harus sama.
  5. Jangan memakai `DROP TABLE` pada `pantry_items`.

### 6.2 Skema server dan akun

- Migrasi `users` saat ini sudah memakai `email`/`phone` (bukan `username`). Namun database MySQL pengembangan mungkin masih menyimpan data dari versi migrasi lama.
- Usulan: dump database sebelum perubahan, lalu jalankan `php artisan migrate:fresh --seed` **hanya dengan konfirmasi pengguna**. Bila data akun harus dipertahankan, buat migrasi ALTER + backfill, bukan fresh.
- Tabel `password_reset_codes` sudah ada; jangan menambah `password_reset_tokens`/`sessions`.

### 6.3 Versi katalog dan penggantian seed

- Seed target **sudah dinaikkan ke `version: 2`** dan disalin ke backend/mobile pada WP-0; database lokal yang sudah ada masih menyimpan `catalog_version = 1`.
- `seedCatalogIfNeeded()` hanya memuat ulang bila versi lokal `null` atau tabel katalog kosong (`mobile/lib/data/local/app_database.dart:210-216`). Fungsi ini **tidak membandingkan** versi seed dengan `catalog_version` lokal. Bila versi lokal tidak `null` dan katalog berisi, data lama tidak diganti.
- Akibatnya, setelah WP-2 menyalin seed v2, perangkat yang sudah terpasang tetap memakai katalog lama. WP-2 wajib menambahkan perbandingan versi seed (muat berkas seed, bandingkan `version` dengan `catalog_version`, lalu panggil `replaceCatalog` bila berbeda).

### 6.4 ID katalog dan data bahan pengguna

- Seed target memiliki 25 satuan dan 66 baris resep; salinan lama 21/69. Setelah katalog diganti, sebagian `ingredient_id` pada `pantry_items` bisa tidak lagi cocok dengan resep.
- `pantry_items` menyimpan salinan `name` dan `category_id`, jadi daftar bahan tetap tampil. Pencocokan resep untuk bahan yang hilang dari katalog akan berhenti (sesuai PRD 9.5).
- Usulan: sebelum mengganti seed, catat jumlah baris dan `ingredient_id` yang dipakai; setelah penggantian, laporkan item yang kehilangan pencocokan. Jangan menghapus atau mengubah baris pengguna.

### 6.5 Foto profil dan URL server

- `photo_url` dari Laravel memakai `APP_URL` (`http://localhost:8000`). Klien sudah me-rebase ke host API aktif (`mobile/lib/data/remote/api_client.dart:95-124`).
- Bila `api_base_url` pengguna salah, foto tidak dapat diunduh. Pesan galat sudah dibedakan, tetapi perlu diuji di HP setelah APK baru dipasang.

### 6.6 Perbedaan default API

- PRD 10.10/13.2: `http://10.0.2.2:8000/api` untuk emulator; HP fisik memakai IP laptop.
- Kode: `http://127.0.0.1:8000/api` untuk HP fisik dengan `adb reverse`.
- Ini **Beda yang disengaja** atas permintaan pengguna, tetapi belum tercatat. Bila tidak dicatat, pembaca dokumen akan menganggapnya cacat.

### 6.7 PHP default

- `php` di PATH 8.2.12 tidak dapat menjalankan Laravel 13. Ini bukan cacat aplikasi, tetapi menghambat `php artisan test` dan `migrate:fresh --seed` bila perintah dijalankan tanpa path 8.3.

---

## 7. Usulan urutan dan pemecahan WP

Tidak ada WP yang dihapus. Urutan besar tetap seperti `docs/WORK_PACKAGES.md`; usulan penyesuaian:

1. **Sebelum WP-1**: selesaikan keadaan git. Pilih satu: commit pekerjaan yang sudah ada sebagai baseline, atau minta pengguna memutuskan berkas mana yang di-commit. Tanpa ini, DoD WP-0/WP-1 tidak bisa bersih.
2. **WP-1**: rename `mobile` → `front-end`, `backend` → `back-end`; buat `database/README.md`, `database/sync-seed.ps1`, `.gitignore`; perbarui README. Jangan menimpa `README.md` root.
3. **WP-2**: salin seed target lebih dulu, tambahkan `onUpgrade` SQLite + backfill, putuskan versi seed, buat dump MySQL/SQLite dan ERD. Uji jumlah baris pengguna sebelum/sesudah.
4. **WP-3**: kerjakan 3a/3b/3c seperti sekarang; tambahkan feature test dan `docs/api-tests.md`. Perbaiki jalur PHP 8.3 di dokumentasi perintah.
5. **WP-4**: tambahkan `check_tokens.ps1`, `/dev/gallery`, perbaiki pelanggaran `fontSize:`, siapkan penampung gambar. Berkas gambar asli menunggu pasokan pengguna.
6. **WP-5**: lengkapi tes `calc.dart` sesuai tabel PRD 15.2; jangan mengubah rumus yang sudah benar.
7. **WP-6 sampai WP-12**: tetap. WP-7/WP-10 perlu berkas gambar; bila belum ada, pakai penampung dan catat.
8. **WP-13**: QA, bandingkan setiap layar dengan `docs/figma/`, build APK rilis sekali, tulis `FINAL_REPORT.md`.

Usulan pemecahan tambahan bila waktu terbatas:

- **WP-3a/3b/3c** sudah cukup jelas; jangan digabung.
- **WP-7** dapat dipecah menjadi 7a (Beranda + Daftar Bahan) dan 7b (Notifikasi + Artikel) bila satu sesi tidak cukup, tetapi keduanya harus selesai sebelum WP-13.
- **WP-10** dapat dipecah menjadi 10a (daftar/filter/detail resep) dan 10b (masak atomik + S4), dengan tes transaksi di 10b.
- **FR-7 dan FR-11 (P2)** dinyatakan di luar target akhir v2.2 oleh pemilik produk (lihat `docs/DECISIONS.md`). Keduanya tidak perlu WP baru.

---

## 8. Pertanyaan terbuka (perlu keputusan pengguna)

> **Status WP-0:** seluruh pertanyaan di bawah sudah dijawab pemilik produk.
> Ringkasan keputusan ada di `docs/DECISIONS.md` bagian "Keputusan audit WP-0".
> Butir di bawah dipertahankan sebagai catatan audit.

1. **Git/DoD WP-0**: pohon kerja sudah kotor sebelum WP-0. Bolehkah saya (a) meng-commit seluruh pekerjaan yang ada sebagai baseline lebih dulu, (b) hanya meng-commit `docs/GAP_ANALYSIS.md` dan membiarkan sisanya, atau (c) menunda commit? Tanpa keputusan ini, DoD "git status hanya berkas baru di docs/" tidak dapat dipenuhi.
2. **Seed**: konfirmasi bahwa `database/seed/catalog.seed.json` (25 satuan, 66 baris resep, emisi dan `kg_per_unit` `null`) adalah sumber yang benar dan harus menggantikan salinan backend/mobile yang berisi `DRAFT_VERIFY`. Bolehkah saya menaikkan `version` seed menjadi 2 agar perangkat lama memuat ulang katalog?
3. **Default API**: konfirmasi `http://127.0.0.1:8000/api` dipertahankan untuk HP fisik dengan `adb reverse`, dan dicatat di `DECISIONS.md` sebagai penyimpangan dari PRD 10.10/13.2.
4. **Gambar**: apakah berkas `assets/images/` akan dipasok pengguna? Bila tidak, semua gambar memakai penampung sesuai design.md, dan nama berkas di seed tidak akan pernah tampil.
5. **Kebijakan privasi**: surel `halo@habisin.app` dan teks `TODO_VERIFY` perlu ditinjau pemilik produk sebelum rilis.
6. **FR-7/FR-11 (P2)**: apakah kedua fitur ini masuk target akhir? Keduanya belum punya WP.

---

## 9. Bukti perintah

| Perintah | Hasil |
|---|---|
| `flutter analyze` (di `mobile/`) | `No issues found!` |
| `flutter test` (di `mobile/`) | 22 tes lulus |
| `git ls-files` filter `.env`, `.jks`, `key.properties`, `local.properties` | kosong |
| `php artisan --version` dengan PHP default 8.2.12 | gagal: dependensi memerlukan PHP >= 8.3.0 |
| `php -v` dengan `php-8.3.33` | PHP 8.3.33 |
| Hitungan seed target | 5 kategori, 25 bahan, 25 satuan, 12 resep, 66 baris resep, 5 artikel |
| Hitungan seed backend/mobile sebelum tindak lanjut | 5 kategori, 25 bahan, 21 satuan, 12 resep, 69 baris resep, 5 artikel |
| Hitungan seed backend/mobile setelah tindak lanjut | sama dengan seed target (versi 2, 25 satuan, 66 baris) |

Audit ini sendiri tidak mengubah kode aplikasi, migrasi, seed, atau dokumen
PRD/design; berkas baru saat audit hanya dokumen ini. Setelah pengguna
menyetujui keputusan WP-0, seed dinaikkan ke versi 2 dan disalin ke
backend/mobile, teks privasi diganti, dan `docs/DECISIONS.md` diperbarui.
