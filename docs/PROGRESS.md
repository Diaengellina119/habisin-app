# Catatan Perkembangan

Diperbarui: 2026-11-17

## Status ringkas

- Cabang kerja: `feat/align-v2.2`.
- WP-0 (audit dan keputusan awal): **selesai**.
- WP berikutnya: **WP-1** (struktur repo dan kebersihan). Belum dimulai.

## WP-0 â€” Audit dan baseline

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

Tersisa / menjadi pekerjaan WP berikutnya:

- WP-1: ganti nama `mobile/` â†’ `front-end/`, `backend/` â†’ `back-end/`, buat
  `database/sync-seed.ps1` dan `database/README.md`, perbarui jalur di README.
- WP-2: `seedCatalogIfNeeded()` harus membandingkan `version` seed dengan
  `catalog_version` lokal agar perangkat lama memuat ulang katalog v2.
- WP-2: migrasi skema SQLite untuk perangkat lama (lihat `GAP_ANALYSIS.md` 6.1).

Perintah uji terakhir:

- `flutter analyze` (di `mobile/`) â†’ `No issues found!`
- `flutter test` (di `mobile/`) â†’ 22 tes lulus
- `php -l backend/database/seeders/CatalogSeeder.php` (PHP 8.3.33) â†’ tidak ada
  galat sintaks
- Validasi JSON tiga berkas seed â†’ `version = 2`, 5 kategori, 25 bahan,
  25 satuan, 12 resep, 66 baris resep, 5 artikel
- `git ls-files` filter secret â†’ kosong

Catatan: `php artisan test` dan `php artisan migrate:fresh --seed` belum
dijalankan pada WP-0 karena keduanya menyentuh basis data pengembangan dan
baru menjadi syarat sejak WP-2/WP-3.

## WP-1 â€” Struktur repo dan kebersihan

Selesai:

- Folder kode diganti nama: `mobile/` â†’ `front-end/`, `backend/` â†’ `back-end/`
  (commit rename terpisah).
- `.gitignore` root diperbarui ke nama folder baru; `front-end/android/local.properties`
  tetap terabaikan.
- `README.md` diperbarui: struktur tiga folder, jalur baru, `adb reverse`,
  jalur build APK, dan data katalog versi 2. Isi lama yang masih benar
  dipertahankan.
- `database/README.md` dan `database/sync-seed.ps1` dibuat. Skrip menyalin
  `database/seed/catalog.seed.json` ke `back-end/database/seeders/catalog.json`
  dan `front-end/assets/seed/catalog.json`.
- `AGENTS.md`, `docs/DECISIONS.md`, dan catatan `docs/GAP_ANALYSIS.md`
  diperbarui agar menunjuk folder baru.
- Tidak ada secret ter-track sebelum maupun sesudah rename; tidak ada berkas
  secret yang perlu dihapus dari indeks.

Perintah uji:

- `.\database\sync-seed.ps1` â†’ kedua tujuan disalin, seed versi 2, 5/25/25/12/66/5.
- `flutter pub get` (di `front-end/`) â†’ berhasil.
- `flutter analyze` (di `front-end/`) â†’ `No issues found!`
- `flutter test` (di `front-end/`) â†’ 22 tes lulus.
- `php artisan route:list` dengan PHP 8.3.33 â†’ 50 rute tampil.

Belum selesai / terhalang:

- `flutter run` ke HP belum diuji: `adb devices` kosong dan `flutter devices`
  hanya mendeteksi Windows, Chrome, dan Edge. Tidak ada HP Android tersambung
  saat WP-1 dijalankan.
- Push cabang `feat/align-v2.2` ke `origin` berhasil; cabang baru terpasang
  sebagai upstream. PR dapat dibuat di
  `https://github.com/Diaengellina119/habisin-app/pull/new/feat/align-v2.2`.

DoD WP-1 yang masih GAGAL: satu kali `flutter run` ke HP membuka aplikasi
(belum dapat diuji tanpa perangkat).
