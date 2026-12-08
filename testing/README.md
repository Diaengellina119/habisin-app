# Pengujian Habisin

Pelaksana: opencode (penguji, bukan pengembang). Semua laporan dan catatan dalam bahasa Indonesia.

## Perangkat uji

- HP: Xiaomi `M2101K7BNY`, serial `IZ85F6MZAUBU99YL`, Android 13, API 33.
- Koneksi: kabel USB. `adb reverse --list` memuat `tcp:8000` (terverifikasi
  2026-12-08). HP menjangkau server di `http://127.0.0.1:8000/api`.
- Status `adb devices`: tepat satu perangkat berstatus `device`.

## Versi yang dipakai

| Komponen | Versi |
|---|---|
| Flutter | 3.47.2 (stable, Dart 3.13.2) |
| PHP di PATH | 8.2.12 (terlalu lama untuk Laravel 13) |
| PHP yang dipakai | 8.3.33 (Laragon) |
| Laravel | 13.40.0 |
| Newman | 6.2.3 |
| Git HEAD aplikasi | `408f18d5298f87254f586c38fabc1ac523401a34` |

`front-end/` dan `back-end/` berada dalam satu repositori, jadi hash komitnya sama.
Cabang kerja: `feat/testing`, dibuat dari cabang aktif `main` yang juga berada
di komit `408f18d`.

## Server dan basis data

- Server dijalankan dengan
  `php artisan serve --host=127.0.0.1 --port=8000` memakai PHP 8.3.33 Laragon.
  PID launcher `12396` dicatat di `testing/_server.pid` (terabaikan git).
- MySQL Laragon dijalankan dengan `my.ini` bawaan tanpa mengubah konfigurasi.
  PID launcher `17200`; proses yang mendengar port 3306 adalah `4892`.
- Environment aplikasi: `local`. Koneksi: `mysql`. Nama basis data: `habisin`.
- **Keputusan pengguna 2026-12-08:** karena `back-end/.env.testing` tidak ada,
  pengguna menyetujui memakai basis data yang tersedia (`habisin`). Ini
  menyimpang dari bagian 6 butir 4 prompt dan dicatat di sini. Konsekuensinya,
  akun uji dan data uji ditulis ke basis data ini. `php artisan migrate:fresh`,
  `pm clear`, dan uninstall **tidak** dijalankan tanpa konfirmasi terpisah.
- `GET http://localhost:8000/api/catalog/version` -> HTTP 200,
  `{"version":4}` (2026-12-08).

## Akun uji

- Email unik, nomor telepon, kata sandi, dan token disimpan hanya di
  `testing/.akun_uji.local` (terabaikan git). Berkas ini tidak boleh dikomit
  atau ditampilkan di chat.
- Akun dibuat lewat `POST /api/register` dan menjawab HTTP 201.

## Kunci API

- Variabel lingkungan `HABISIN_API_KEY` **belum diset** di sesi penguji.
- Kunci itu diperlukan oleh middleware `api.key`, yaitu untuk A22 dan A24.
  A23 (tanpa kunci) tetap dapat diuji.
- Bila pengguna tidak menyediakan kunci lewat `--env-var` saat menjalankan
  Newman, A22 dan A24 akan dicatat `TIDAK_DAPAT_DIUJI`, bukan ditebak.

## Struktur dan penamaan

- Prompt memakai nama `mobile/` dan `backend/`; sesuai konfirmasi pengguna,
  pemetaannya adalah `mobile/` -> `front-end/` dan `backend/` -> `back-end/`.
- Spesifikasi disalin apa adanya dari tiga CSV pemberian pengguna ke
  `testing/spesifikasi/tabel5.csv`, `tabel6.csv`, `tabel7.csv`. Kolom
  "Hasil Aktual", "Status", dan "Catatan" tidak dipakai sebagai dasar keputusan.
- ID memakai persis F1..F36, A1..A31, N1..N7.

## Cara menjalankan per batch

Perintah ditulis di masing-masing batch saat skrip dibuat. Setiap batch
menghasilkan `testing/hasil/RINGKASAN.md`, lalu di-commit dan dihentikan sampai
pengguna mengetik "lanjut".

## Riwayat komit

- Skrip awal (batch 0): `1293581f782e88d9bcab4c029eab387a944210ed`
  (`test: skrip pengujian`). Komit ini dibuat sebelum tes apa pun dijalankan.
