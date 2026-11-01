# Habisin App

**Aplikasi Android untuk mencatat bahan dapur, mengingatkan sebelum kedaluwarsa, dan menunjukkan berapa uang serta emisi karbon yang berhasil dihemat.**

> Tugas mata kuliah **[Nama Mata Kuliah]** · **[Nama Mahasiswa]** (NIM [NIM]) · [Kampus] · 2026
> Status: dalam pengembangan (versi pertama ditargetkan 3 Desember 2026)

## Latar belakang

Ibu rumah tangga yang berbelanja borongan sering lupa bahan yang tersimpan di kulkas atau lemari. Bahan membusuk, terbuang sebagai *food waste*, anggaran belanja ikut terbuang, dan muncul rasa bersalah. Habisin membantu pengguna **memantau umur simpan bahan, diingatkan tepat waktu, dan langsung mendapat ide memasaknya**, tanpa menambah beban pikiran.

## Fitur utama

| Fitur | Penjelasan |
|---|---|
| Catat bahan cepat | Pilih beberapa bahan sekaligus dari daftar populer. Lokasi simpan, jumlah, harga, dan tanggal kedaluwarsa terisi otomatis (*smart defaults*) |
| Pengingat kedaluwarsa | Notifikasi lokal pada H-2 dan H-1, tetap berfungsi tanpa internet |
| Penghematan | Setiap bahan yang dimasak sebelum kedaluwarsa dihitung sebagai rupiah dan emisi karbon (kg CO₂e) yang dihemat |
| Ide resep | Cheat sheet resep sederhana per kategori bahan, tanpa pencocokan rumit |
| Akun dan cadangan | Daftar dan masuk lewat server. Data bahan dapat dicadangkan ke server dan dipulihkan di perangkat lain |
| Offline-first | Setelah masuk pertama kali, semua fitur harian berjalan tanpa internet |

## Alur penggunaan

```mermaid
flowchart LR
    A[Daftar / Masuk] --> B[Beranda: daftar bahan<br/>urut kedaluwarsa terdekat]
    B --> C[Tambah bahan<br/>pilih banyak sekaligus]
    C --> D[Notifikasi H-2 dan H-1]
    D --> E[Detail bahan + ide resep]
    E --> F{Hasilnya?}
    F -->|Sudah dimasak| G[Apresiasi: rupiah dan<br/>karbon yang dihemat]
    F -->|Dibuang| H[Tercatat sebagai<br/>food waste]
    G --> I[Ringkasan bulanan]
    H --> I
    I -.-> J[Cadangkan ke server]
```

Warna status bahan: **hijau** (lebih dari 2 hari), **kuning** (1 sampai 2 hari), **merah** (hari ini atau sudah lewat). Selalu disertai teks sisa hari.

## Arsitektur dan tech stack

```
Android (Flutter) ── SQLite lokal (data kerja, offline-first)
        │
        └── HTTP/JSON ──► Laravel API ──► MySQL
                           (katalog, akun, cadangan)
```

| Lapisan | Teknologi |
|---|---|
| **Frontend** | Flutter (Dart 3), Material 3, Riverpod, go_router |
| **Database lokal** | SQLite (`sqflite`) |
| **Notifikasi** | `flutter_local_notifications` (terjadwal, lokal) |
| **Backend / API** | Laravel (PHP), REST JSON |
| **Autentikasi** | Laravel Sanctum (token), disimpan di `flutter_secure_storage` |
| **Database server** | MySQL |
| **HTTP client** | `dio` |
| **Desain** | Font Manrope, token warna dan komponen di [`design.md`](design.md) |
| **Lingkungan dev** | Laragon (Windows), Android emulator |

**Pembagian data:** SQLite di perangkat adalah tempat bekerja. Server menyimpan **katalog bahan dan resep** (dikelola lewat API CRUD), **akun pengguna**, dan **salinan cadangan data bahan per akun** (mode ganti semua, dipicu manual oleh pengguna).

## Endpoint API (ringkas)

| Method | Path | Fungsi | Akses |
|---|---|---|---|
| GET | `/api/catalog`, `/api/catalog/version` | Katalog dan versinya (untuk sinkronisasi) | Publik |
| GET | `/api/categories`, `/ingredients`, `/recipes` | Daftar dan detail data katalog | Publik |
| POST / PUT / DELETE | `/api/{categories\|ingredients\|recipes}` | Kelola katalog | `X-API-KEY` (admin) |
| POST | `/api/register`, `/api/login` | Daftar dan masuk, mengembalikan token | Publik |
| POST | `/api/logout` | Cabut token | Token |
| GET | `/api/me` | Data pengguna aktif | Token |
| GET / PUT | `/api/pantry` | Ambil dan ganti cadangan data bahan akun | Token |

Spesifikasi lengkap (validasi, bentuk respons, contoh `curl`) ada di PRD bagian 8.

## Struktur repositori

```
.
├── app/            # Aplikasi Flutter
├── backend/        # Laravel API
├── PRD_Teknis_Habisin.md   # Spesifikasi lengkap produk dan teknis
├── design.md               # Panduan desain (warna, tipografi, komponen)
├── catalog.seed.json       # Data awal katalog (kategori, bahan, resep)
└── README.md
```

## Cara menjalankan

**Backend** (butuh PHP, Composer, MySQL; paling mudah dengan Laragon):
```bash
cd backend
composer install
cp .env.example .env          # isi DB_*, dan HABISIN_API_KEY dengan string acak
php artisan key:generate
php artisan migrate:fresh --seed
php artisan serve --host=0.0.0.0 --port=8000
```

**Aplikasi** (butuh Flutter SDK dan emulator Android atau HP fisik):
```bash
cd app
flutter pub get
flutter run
```
Alamat server diatur di layar Pengaturan aplikasi: emulator memakai `http://10.0.2.2:8000/api`, HP fisik memakai `http://<IP-laptop>:8000/api` (satu WiFi dengan laptop).

APK untuk demo: `flutter build apk --release`.

## Rencana pengerjaan (RAD, 5 minggu)

| Minggu | Tanggal | Fokus |
|---|---|---|
| 1 | 30 Okt – 5 Nov | Perencanaan, purwarupa, fondasi proyek |
| 2 | 6 – 12 Nov | Backend, API, autentikasi, sinkronisasi katalog |
| 3 | 13 – 19 Nov | Pencatatan bahan dan notifikasi lokal |
| 4 | 20 – 26 Nov | Penghematan (gamifikasi), resep, cadangan data |
| 5 | 27 Nov – 3 Des | Pengujian, perbaikan, rilis versi pertama |

## Di luar cakupan

Jejaring sosial, pencocokan resep dinamis, sinkronisasi real-time antar perangkat, reset password lewat email, iOS, dan mode gelap.

## Dokumen terkait

- [`PRD_Teknis_Habisin.md`](PRD_Teknis_Habisin.md): kebutuhan fungsional, model data, aturan bisnis, layar, dan rencana uji.
- [`design.md`](design.md): panduan tampilan. Gaya visual mengacu pada kit UI referensi "Wastless" (hanya sebagai acuan gaya).
