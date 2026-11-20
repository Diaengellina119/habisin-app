# Catatan Perkembangan

Diperbarui: 2026-11-17

## Status ringkas

- Cabang kerja: `feat/align-v2.2`.
- WP-0 (audit dan keputusan awal): **selesai**.
- WP-1 (struktur repo dan kebersihan): **selesai kecuali uji `flutter run` ke HP**.
- WP berikutnya: **WP-2** (database dan seed). Belum dimulai.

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
