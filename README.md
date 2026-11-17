# Habisin

Aplikasi Android untuk mencatat bahan makanan, mengingatkan tanggal
kedaluwarsa, menyarankan resep dari stok yang ada, dan merangkum penghematan
biaya serta emisi karbon. Dibangun sebagai monorepo berisi aplikasi Flutter
(`front-end/`), REST API Laravel (`back-end/`), dan folder `database/` sebagai
sumber skema serta seed dengan MySQL.

Tagline: **Dapur Hemat, Bumi Selamat.**

## Fitur utama

- **Offline-first.** Data bahan, resep, artikel, dan riwayat notifikasi disimpan
  di SQLite perangkat. Aplikasi tetap bisa dipakai tanpa internet.
- **Pengingat H-2 dan H-1.** Notifikasi lokal dijadwalkan pukul 08.00 waktu
  perangkat, dengan saklar global di Pengaturan.
- **Dapur pintar.** Tambah bahan dengan kategori, umur simpan otomatis per jenis
  penyimpanan, konversi satuan, estimasi harga, dan estimasi emisi karbon.
- **Resep dari stok.** Pencocokan bahan utama, status ketersediaan, dan aksi
  "Sudah Dimasak" yang menyimpan penghematan.
- **Ringkasan dampak.** Grafik penghematan rupiah, emisi karbon, dan rincian
  bahan per periode.
- **Akun dan cadangan.** Autentikasi email/nomor telepon dengan Laravel Sanctum,
  foto profil, ubah kata sandi, serta cadangkan/pulihkan data ke MySQL.

## Struktur repositori

```text
habisin-app-v2/
├─ front-end/               Aplikasi Flutter (Android)
│  ├─ assets/fonts/          Poppins Regular/Medium/SemiBold/Bold
│  ├─ assets/seed/           Salinan katalog untuk seed SQLite (hasil sync)
│  ├─ lib/
│  │  ├─ app/                Router, provider Riverpod, sesi
│  │  ├─ core/               Token desain, kalkulasi, format, validasi
│  │  ├─ data/               Model, SQLite, klien API, repositori
│  │  ├─ features/           Layar per fitur (auth, home, pantry, recipes, …)
│  │  ├─ services/           Notifikasi lokal dan sinkron katalog
│  │  └─ shared/widgets/     Komponen bersama
│  └─ test/                  Unit test fungsi murni
├─ back-end/                 REST API Laravel 13 + Sanctum
│  ├─ app/                   Controller, model, request, resource
│  ├─ database/
│  │  ├─ migrations/         Skema MySQL
│  │  └─ seeders/            Seeder katalog + catalog.json (hasil sync)
│  └─ routes/api.php         Kontrak endpoint
├─ database/                 Sumber skema dan data (bukan kode aplikasi)
│  ├─ seed/catalog.seed.json Satu-satunya sumber seed katalog
│  ├─ schema/                Dump skema MySQL dan SQLite (WP-2)
│  ├─ ERD.md                 Diagram relasi (WP-2)
│  ├─ sync-seed.ps1          Menyalin seed ke back-end dan front-end
│  └─ README.md              Cara membangun ulang database
└─ docs/                     PRD, design, figma, WP, progress, keputusan
```

## Prasyarat

| Perangkat | Versi yang dipakai |
|---|---|
| Flutter | 3.47.2 (Dart 3.13.2) |
| Laravel | 13.x |
| PHP | 8.3+ |
| Composer | 2.x |
| MySQL | 8.x (Laragon) |
| Android SDK | compileSdk 37, minSdk 26 |

## Menjalankan back-end

1. Nyalakan MySQL dari Laragon, lalu buat basis data:

   ```sql
   CREATE DATABASE habisin CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

2. Siapkan dependensi dan konfigurasi:

   ```powershell
   cd back-end
   composer install
   Copy-Item .env.example .env
   php artisan key:generate
   ```

3. Sesuaikan `.env` bila perlu. Nilai bawaan proyek:

   ```dotenv
   APP_URL=http://localhost:8000
   APP_TIMEZONE=Asia/Jakarta
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=habisin
   DB_USERNAME=root
   DB_PASSWORD=
   ```

   `HABISIN_API_KEY` hanya dipakai untuk endpoint admin katalog
   (`POST/PUT/DELETE` kategori, bahan, resep, artikel). Ganti nilainya di
   `.env`; jangan pernah commit `.env`.

4. Jalankan migrasi dan seeder katalog:

   ```powershell
   php artisan migrate:fresh --seed
   ```

5. Jalankan server agar bisa dijangkau emulator Android:

   ```powershell
   php artisan serve --host=0.0.0.0 --port=8000
   ```

   Alamat API bawaan adalah `http://127.0.0.1:8000/api`. Untuk emulator Android,
   `127.0.0.1` menunjuk ke emulator itu sendiri; gunakan `10.0.2.2` lewat
   **Pengaturan → Pengembangan → Alamat server** bila server Laravel berjalan
   di komputer host.

> Di Windows, jalankan `php` dan `composer` dengan PHP 8.3 dari Laragon, misalnya
> `C:\laragon\bin\php\php-8.3.33-Win32-vs16-x64\php.exe`. Konfigurasi default
> XAMPP (PHP 8.2) tidak memenuhi kebutuhan Laravel 13; PATH sistem tidak perlu
> diubah.

### Endpoint utama

| Metode | Path | Keterangan |
|---|---|---|
| `GET` | `/api/catalog/version` | Versi katalog untuk sinkronisasi |
| `GET` | `/api/catalog` | Unduhan katalog lengkap |
| `POST` | `/api/register` | Daftar akun, mengembalikan token |
| `POST` | `/api/login` | Masuk dengan email atau nomor telepon |
| `POST` | `/api/forgot-password` | Kirim kode reset 6 digit |
| `POST` | `/api/reset-password` | Atur ulang kata sandi |
| `GET` | `/api/me` | Profil pengguna aktif |
| `PUT` | `/api/profile` | Ubah nama, email, nomor telepon |
| `POST` | `/api/profile/photo` | Unggah foto profil (multipart) |
| `DELETE` | `/api/profile/photo` | Hapus foto profil |
| `POST` | `/api/change-password` | Ubah kata sandi |
| `GET` | `/api/pantry` | Ambil cadangan bahan milik akun |
| `PUT` | `/api/pantry` | Ganti seluruh cadangan bahan |

Semua endpoint selain katalog, registrasi, login, dan reset kata sandi
memerlukan header `Authorization: Bearer <token>`.

## Menjalankan aplikasi Flutter

```powershell
cd front-end
flutter pub get
flutter run
```

### Menghubungkan HP fisik

Server lokal di komputer diteruskan ke HP Android lewat kabel USB:

```powershell
adb reverse tcp:8000 tcp:8000
flutter run
```

Dengan `adb reverse`, alamat `http://127.0.0.1:8000/api` di HP menunjuk ke
server Laravel di komputer. Untuk emulator, gunakan `10.0.2.2` (lihat bagian
back-end di atas). Alamat server juga dapat diubah di dalam aplikasi.

> Bila `adb` tidak dikenali, jalankan dari
> `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`.

- Alamat API bawaan ada di `lib/core/constants.dart`
  (`http://127.0.0.1:8000/api`). Alamat juga bisa diubah saat aplikasi berjalan
  melalui **Pengaturan → Pengembangan → Alamat server**.
- Saat pertama dibuka, katalog awal dibaca dari `assets/seed/catalog.json` lalu
  disimpan ke SQLite. Sinkronisasi katalog berjalan diam-diam saat aplikasi
  dibuka/resume dan bisa dipicu manual dari Pengaturan.
- Build APK:

  ```powershell
  flutter build apk --release
  ```

  Hasil build ada di `front-end/build/app/outputs/flutter-apk/`.

### Izin Android

Manifest sudah memuat `INTERNET`, `POST_NOTIFICATIONS`,
`RECEIVE_BOOT_COMPLETED`, dan `VIBRATE`, serta receiver notifikasi terjadwal.
`usesCleartextTraffic` hanya diaktifkan pada manifest **debug** karena server
Laravel lokal memakai HTTP. Untuk rilis produksi, gunakan HTTPS.

## Pengujian

```powershell
cd front-end
flutter analyze
flutter test
```

Unit test mencakup perhitungan tanggal kedaluwarsa, konversi satuan, emisi,
slot pengingat, pencocokan resep, format tanggal, dan validasi input.

Back-end dapat diuji dengan:

```powershell
cd back-end
php artisan test
```

## Data katalog

Sumber tunggal katalog adalah `database/seed/catalog.seed.json` (versi 2):
5 kategori, 25 bahan, 25 satuan, 12 resep, 66 baris bahan resep, dan 5 artikel.
Nilai yang belum ada di sumber tetap `null`; aplikasi menampilkan "-" atau tanpa
angka dan tidak boleh diisi angka karangan.

Setelah mengubah seed, salin ke backend dan front-end dengan:

```powershell
.\database\sync-seed.ps1
```

Salinan `back-end/database/seeders/catalog.json` dan
`front-end/assets/seed/catalog.json` dihasilkan oleh skrip itu dan tidak boleh
diedit tangan. Lihat `database/README.md` dan `docs/DECISIONS.md`.

## Lisensi dan atribusi

Font **Poppins** digunakan berdasarkan SIL Open Font License. Nama produk,
teks antarmuka, dan alur mengikuti dokumen PRD Teknis Habisin v2.2 dan
design system v1.1 milik pemilik produk.
