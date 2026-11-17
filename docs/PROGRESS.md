# Catatan Perkembangan

Diperbarui: 2026-11-17

## Status ringkas

- Cabang kerja: `feat/align-v2.2`.
- WP-0 (audit dan keputusan awal): **selesai**.
- WP berikutnya: **WP-1** (struktur repo dan kebersihan). Belum dimulai.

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

Tersisa / menjadi pekerjaan WP berikutnya:

- WP-1: ganti nama `mobile/` → `front-end/`, `backend/` → `back-end/`, buat
  `database/sync-seed.ps1` dan `database/README.md`, perbarui jalur di README.
- WP-2: `seedCatalogIfNeeded()` harus membandingkan `version` seed dengan
  `catalog_version` lokal agar perangkat lama memuat ulang katalog v2.
- WP-2: migrasi skema SQLite untuk perangkat lama (lihat `GAP_ANALYSIS.md` 6.1).

Perintah uji terakhir:

- `flutter analyze` (di `mobile/`) → `No issues found!`
- `flutter test` (di `mobile/`) → 22 tes lulus
- `php -l backend/database/seeders/CatalogSeeder.php` (PHP 8.3.33) → tidak ada
  galat sintaks
- Validasi JSON tiga berkas seed → `version = 2`, 5 kategori, 25 bahan,
  25 satuan, 12 resep, 66 baris resep, 5 artikel
- `git ls-files` filter secret → kosong

Catatan: `php artisan test` dan `php artisan migrate:fresh --seed` belum
dijalankan pada WP-0 karena keduanya menyentuh basis data pengembangan dan
baru menjadi syarat sejak WP-2/WP-3.
