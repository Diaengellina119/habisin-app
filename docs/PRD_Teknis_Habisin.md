# PRD Teknis: Aplikasi Habisin

| | |
|---|---|
| Versi | 2.3 (lengkap, untuk agen AI dan manusia) |
| Tanggal | 22 November 2026 (revisi dari v2.2, 6 November 2026) |
| Platform | Android (Flutter) + Laravel + MySQL |
| Berkas pendamping | `design.md` v1.2.2, `catalog.seed.json` (struktur v2.3, bagian 7), ekspor Figma di `figma/*.png` |
| Status | Siap dikerjakan setelah aset disiapkan (Fase 0). Bagian 20 berisi keputusan terbuka. |

**Perubahan dari v2.2 (keputusan pemilik produk 22 Nov 2026):**
- Resep kini **bertakaran**. Baris resep untuk bahan katalog (`ingredient_id` terisi) wajib berjumlah dalam gram (`unit` = `gr`). Bumbu, pelengkap, dan bahan opsional (`ingredient_id` null) hanya tampil sebagai teks "Bahan dan takaran" di balik "Selengkapnya".
- Baris resep dapat punya **bahan pengganti** (`alt_ingredient_ids`), mis. dada atau paha ayam, kembung atau nila. Stok semua bahan setara dihitung bersama.
- Status baris di detail resep ada tiga: **cukup**, **stok kurang** (stok ada tetapi kurang dari takaran), **belum tersedia**. "Sudah Dimasak" kini **mengurangi stok sebesar takaran resep** (stok terdekat kedaluwarsa dulu) dan memecah baris stok bila terpakai sebagian. Batasan lama "seluruh stok dianggap terpakai" dihapus (bagian 9.3).
- Seed versi 4: 20 resep (12 resep lama bertakaran, tambah Oseng Jamur Tiram, Semur Daging Sapi, Cumi Tumis Cabai, Sayur Sop Daging, Pisang Goreng, Telur Balado, Tumis Brokoli Udang, Rujak Buah), semua 25 bahan katalog punya resep.
- Bagian yang berubah: 6.1, 6.3, 7, 8.4, 9.2, 9.3, 10.6, 10.7, 15.2.

**Perubahan dari v2.1 (UI Figma selesai, keputusan pemilik produk 6 Nov 2026):**
- Masuk dan daftar memakai **email atau no. telp** + kata sandi (username dihapus). Baru: lupa sandi lewat kode email, ubah kata sandi, profil dan foto profil (FR-12, FR-13, P1).
- Layar baru dari Figma: Splash, Login Sukses, Notifikasi (riwayat), Daftar Bahan Tersimpan, Rincian Bahan, Profil Saya, Kebijakan Privasi, Detail Artikel. Beranda kini berisi ringkasan bulanan, filter bahan hampir kedaluwarsa, dan 5 artikel (FR-14, FR-15).
- S2 Tambah Bahan menjadi **form bertahap** (kategori, nama, penyimpanan, tanggal beli, jumlah dan satuan, harga). Grid multi-pilih dihapus. Emisi karbon dihitung otomatis dari berat × faktor emisi katalog. Satuan pcs, ikat, bungkus dikonversi ke kg lewat tabel `ingredient_units`.
- Resep kini **terstruktur** (bahan per baris) dan dicocokkan dengan stok bahan pengguna (FR-16). Tombol "Sudah Dimasak" di resep menandai bahan yang cocok sebagai `cooked`.
- S5 Ringkasan memakai diagram lingkaran dan grafik batang mingguan atau bulanan, plus layar Rincian Bahan.
- Font **Poppins** (menggantikan Manrope). Latar putih bersih. Warna krem di Figma hanyalah efek tone layar dan diabaikan.
- Tabel `users` memakai `email`, `phone`, `photo_path`. Tabel baru: `ingredient_units`, `recipe_ingredients`, `articles`, `password_reset_codes`. Tabel `pantry_items` mendapat `quantity`, `unit`, `co2e_kg`.
- Bagian 0, 1.6, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21 disesuaikan.

---

## 0. Cara Memakai Dokumen Ini

- Dokumen ini berdiri sendiri: ringkasan produk ada di bagian 1, sehingga agen tidak perlu dokumen lain.
- Prioritas: **P0** = wajib untuk demo, **P1** = penting bila waktu cukup, **P2** = opsional.
- Kata "harus" berarti syarat. Kata "sebaiknya" berarti default yang boleh diganti dengan alasan yang dicatat di `DECISIONS.md`.
- Tanda `TODO_VERIFY` berarti data belum diverifikasi dan tidak boleh dianggap benar.
- Bagian 18 (aturan agen) dan bagian 19 (prompt per fase) dirancang untuk disalin ke Antigravity atau agen sejenis.
- Tampilan mengikuti `design.md` (token warna, tipografi, komponen, pemetaan layar) dan ekspor Figma di `figma/` (tata letak). Untuk perilaku dan alur, dokumen ini menang. Untuk warna, font, dan ukuran, `design.md` menang. Teks Inggris, Lorem Ipsum, dan foto makanan di Figma hanyalah penampung.

---

## 1. Ringkasan Produk

### 1.1 Masalah
Pengelola dapur rumah tangga yang berbelanja dalam jumlah besar sering lupa bahan apa yang tersimpan di kulkas atau lemari dan kapan bahan itu harus dipakai, terutama bahan cepat busuk (sayur, daging, ikan, telur, buah). Bahan yang terlupakan membusuk dan terbuang, uang belanja hilang percuma, dan muncul rasa bersalah. Pencatatan stok manual rawan ditinggalkan bila terasa merepotkan, sehingga pencatatan harus sangat cepat.

Catatan: "lupa" sebagai penyebab adalah **asumsi** yang belum diuji ke pengguna.

### 1.2 Pengguna
Persona utama: ibu rumah tangga atau pengelola dapur yang belanja borongan dan memiliki rutinitas padat. Persona sekunder: pasangan pekerja yang jarang memasak di hari kerja, dan pengelola dapur laki-laki atau anak kos yang menyetok bahan.

### 1.3 Tujuan
Pengguna dapat menghemat belanja, mengurangi food waste, dan mendapat inspirasi memasak cepat dari bahan yang hampir kedaluwarsa tanpa menambah beban pikiran.

### 1.4 User story
Sebagai pengelola dapur, saya ingin pengingat kedaluwarsa otomatis dan panduan resep sederhana, agar bahan tidak terbuang, uang belanja lebih hemat, dan keluarga tetap makan enak tanpa repot.

### 1.5 Success metrics
| Metrik | Target | Cara ukur |
|---|---|---|
| Aktivasi | Mencatat minimal 10 bahan di minggu pertama | Jumlah entri `pantry_items` per pengguna dalam 7 hari sejak pertama dipakai |
| Efektivitas | Minimal 40% bahan yang dicatat berstatus `cooked` dalam 1 bulan | `cooked` dibagi total bahan yang dicatat pada periode itu |
| Dampak | Total rupiah dan karbon dihemat bertambah tiap kali "Sudah dimasak" | Akumulasi di halaman ringkasan |

Target ini adalah target desain. Karena pengujian ke pengguna tidak dilakukan pada tahap ini, nilainya tidak dilaporkan sebagai hasil, hanya sebagai target.

### 1.6 Alur utama
1. Splash, lalu pengguna mendaftar atau masuk dengan email atau no. telp (butuh internet sekali). Sesi tersimpan, sehingga pembukaan berikutnya langsung ke Beranda.
2. Pengguna mencatat bahan yang baru dibeli lewat form: kategori, nama bahan, penyimpanan, tanggal beli, jumlah dan satuan, harga. Tanggal kedaluwarsa dan estimasi emisi karbon terisi otomatis.
3. Aplikasi mengirim notifikasi lokal pada H-2 dan H-1 sebelum tanggal kedaluwarsa. Notifikasi yang diketuk membuka Daftar Bahan Tersimpan.
4. Pengguna membuka Resep. Aplikasi mencocokkan resep dengan stok dan mengutamakan bahan yang paling dekat kedaluwarsa.
5. Pengguna memasak lalu menekan "Sudah Dimasak" (dari resep atau dari detail bahan).
6. Aplikasi menampilkan apresiasi: rupiah dan estimasi karbon yang dihemat. Angka itu masuk ke Beranda dan Ringkasan Dampak.
7. Kapan saja, pengguna dapat mencadangkan data bahan ke server, dan memulihkannya di perangkat lain atau setelah instal ulang.

---

## 2. Ruang Lingkup

### 2.1 Fitur dan prioritas
| ID | Fitur | Prioritas |
|---|---|---|
| FR-1 | Pencatatan bahan lewat form bertahap (kategori, nama, penyimpanan, tanggal, jumlah dan satuan, harga) dengan smart defaults dan emisi karbon otomatis | P0 |
| FR-2 | Pengingat kedaluwarsa lewat local notification (H-2, H-1) | P0 |
| FR-3 | Penghematan rupiah dan karbon: total bulanan di Beranda, Ringkasan dengan diagram lingkaran dan grafik batang, Rincian Bahan | P0 |
| FR-4 | Resep Indonesia 10–15 buah, terstruktur per bahan, dengan filter kategori dan pencarian | P0 |
| FR-5 | Backend Laravel: API CRUD katalog (kategori, bahan, satuan bahan, resep, bahan resep, artikel) + endpoint versi katalog untuk sinkronisasi | P0 (kebutuhan mata kuliah) |
| FR-6 | Tombol "Tes notifikasi" untuk demo | P1 |
| FR-7 | Template belanja rutin | P2 |
| FR-8 | Cadangkan dan pulihkan data bahan per akun ke server (manual, mode ganti semua) | P0 (kebutuhan mata kuliah) |
| FR-9 | Unit test rumus dan logika (konversi satuan, jadwal, pencocokan resep) | P2 |
| FR-10 | Autentikasi lewat server: daftar, masuk (email atau no. telp), keluar (Laravel Sanctum). Sesi tersimpan di perangkat | P0 (kebutuhan mata kuliah) |
| FR-11 | Cadangan otomatis diam-diam saat aplikasi dibuka | P2 |
| FR-12 | Lupa sandi (kode 6 digit lewat email) dan ubah kata sandi | P1 |
| FR-13 | Profil Saya: ubah nama, email, no. telp, dan foto profil | P1 |
| FR-14 | Artikel edukasi (5 artikel) di Beranda, bersumber dari katalog | P0 |
| FR-15 | Layar Notifikasi: riwayat pengingat dan pesan sambutan, tombol "Tandai Sudah Dibaca" | P0 |
| FR-16 | Pencocokan resep dengan stok bahan (v2.3: membandingkan jumlah stok dengan takaran, mendukung bahan pengganti, tiga status: cukup, stok kurang, belum tersedia) | P0 |
| FR-17 | Splash dan layar Login Sukses | P1 |

### 2.2 Di luar cakupan
iOS, sinkronisasi cloud real-time, sinkronisasi dua arah atau penggabungan data per baris (cadangan bersifat ganti semua), verifikasi email atau nomor telepon saat daftar, kode OTP lewat SMS, pengaturan ulang sandi lewat no. telp, login lewat pihak ketiga (Google dan sejenisnya), beberapa akun aktif bersamaan, jejaring sosial, pembandingan jumlah stok dengan kebutuhan resep, unggah foto bahan, pemindai barcode, sinkronisasi di latar belakang, mode gelap, pilihan bahasa (baris "Bahasa" di Pengaturan hanya informasi), panel admin berbasis layar (admin lewat Postman).

---

## 3. Tech Stack

| Lapisan | Pilihan | Catatan |
|---|---|---|
| Mobile | Flutter (Dart 3), Material 3 | Hanya Android. `minSdk` 26 (Android 8.0) |
| State management | `flutter_riverpod` | Satu pola di seluruh aplikasi |
| Navigasi | `go_router` | Termasuk membuka halaman dari ketukan notifikasi |
| Database lokal | `sqflite` + `path` | Alternatif: `drift`. Tidak memakai ORM agar sederhana |
| HTTP | `dio` | Timeout 5 detik |
| Notifikasi | `flutter_local_notifications`, `timezone`, `flutter_timezone` | Lihat bagian 11 |
| Format | `intl` | Rupiah dan tanggal berlokal `id_ID` |
| Grafik | `fl_chart` | Diagram lingkaran dan batang di S5 |
| Foto profil | `image_picker`, `path_provider` | Memilih dan memperkecil gambar, menyimpan salinan lokal (bagian 4.6) |
| Izin | bawaan plugin notifikasi | Paket `permission_handler` hanya bila perlu membuka pengaturan aplikasi |
| Penyimpanan token | `flutter_secure_storage` | Token sesi tidak boleh disimpan di SQLite atau log |
| Font | Poppins (OFL), di-bundle di `assets/fonts/` | Jangan memakai `google_fonts` yang mengunduh saat runtime: aplikasi harus offline-first |
| Ikon | Material Icons bawaan Flutter | SVG referensi hanya bila berkasnya ada di `assets/icons/` (lihat `design.md` bagian 5) |
| Backend | Laravel (versi yang terpasang di Laragon), PHP | REST JSON. Autentikasi pengguna memakai Laravel Sanctum (token). Kode reset sandi lewat Laravel Mail, foto profil di disk `public` |
| Database server | MySQL (bawaan Laragon) | |

Tambahkan paket dengan `flutter pub add <nama>` agar mendapat versi stabil terbaru yang kompatibel. Jangan menyalin nomor versi dari sumber lain tanpa memeriksa kompatibilitasnya. Bila API paket berbeda dari contoh kode di dokumen ini, **ikuti dokumentasi versi yang terpasang** dan catat di `DECISIONS.md`.

---

## 4. Arsitektur

```
+-------------------------- Android (Flutter) --------------------------+
|  UI (features/*)  ->  Riverpod providers  ->  Repositories            |
|                                                  |            |       |
|                                           SQLite (sqflite)   ApiClient|
|  NotificationService  <---- dijadwalkan dari PantryRepository         |
|  assets/seed/catalog.json  -> dimuat ke SQLite saat pertama dibuka    |
|  Token sesi -> flutter_secure_storage                                 |
+--------------------------------------------------|--------------------+
                                                   | HTTP
                                       +-----------v-----------+
                                       | Laravel API + MySQL   |
                                       | katalog, akun (token),|
                                       | cadangan bahan/akun   |
                                       +-----------------------+
```

### 4.1 Prinsip
1. **Offline-first.** Setelah masuk pertama kali, semua fitur P0 harian berjalan hanya dengan SQLite. Server tidak diperlukan untuk memakai aplikasi sehari-hari.
2. **Katalog bawaan.** `assets/seed/catalog.json` dimuat ke SQLite saat instalasi pertama (bila `catalog_version` belum ada di `app_meta`). Aplikasi langsung berfungsi tanpa internet.
3. **Satu sumber seed.** File yang sama disalin ke `database/seeders/catalog.json` di Laravel.
4. **Perangkat adalah tempat bekerja, server adalah tempat menyimpan salinan.** Data bahan dikirim ke server hanya saat pengguna menekan "Cadangkan sekarang", per akun, dengan mode ganti semua (bagian 4.5). Tidak ada sinkronisasi dua arah.
5. **Sederhana.** Tidak ada background service. Autentikasi memakai token Sanctum tanpa verifikasi email dan tanpa reset password.

### 4.2 Alur sinkronisasi katalog (P0)
1. Saat aplikasi dibuka (setelah UI tampil) dan saat tombol "Sinkronkan" ditekan: `GET {api_base_url}/catalog/version`.
2. Jika `version` server berbeda dari `catalog_version` lokal: `GET {api_base_url}/catalog`.
3. Dalam **satu transaksi** SQLite: hapus isi semua tabel katalog (kategori, bahan, satuan bahan, resep, bahan resep, artikel), masukkan data baru, simpan `catalog_version` dan `last_sync_at`. Bila gagal di tengah, rollback.
4. Pembukaan otomatis yang gagal (offline, timeout, server mati) **tidak boleh** menampilkan error. Sinkronisasi manual yang gagal menampilkan snackbar.
5. `pantry_items` menyimpan salinan `name` dan `category_id`, sehingga tidak rusak bila item katalog dihapus.
6. Endpoint katalog bersifat publik, jadi sinkronisasi katalog tidak memerlukan token.

### 4.3 Penanganan error
| Situasi | Perilaku |
|---|---|
| Server tidak dapat dijangkau | Pakai katalog lokal, tanpa error pada sinkronisasi otomatis |
| Respons API tidak valid (JSON rusak, field hilang) | Batalkan transaksi, pertahankan katalog lama, snackbar bila manual |
| Operasi SQLite gagal | Tampilkan snackbar "Terjadi kesalahan, coba lagi", catat ke log debug |
| Notifikasi gagal dijadwalkan | Aplikasi tetap berjalan, catat ke log debug |
| Baris riwayat notifikasi diketuk untuk bahan yang sudah dihapus atau bukan milik pengguna aktif | Tetap di layar Notifikasi dengan snackbar "Bahan tidak ditemukan" |
| Daftar atau masuk saat offline atau server mati | Pesan "Butuh koneksi internet untuk masuk." tanpa crash |
| Server menjawab 401 saat cadangkan, pulihkan, atau `/me` | Hapus token. Fitur lokal tetap berjalan. Pengaturan menampilkan "Sesi berakhir" dan tombol "Masuk ulang" |
| Cadangkan gagal (jaringan, 422, 5xx) | Snackbar "Cadangan gagal, coba lagi." Data lokal tidak berubah. Cadangan lama di server utuh karena server memakai transaksi |
| Respons pulihkan tidak valid | Batalkan sebelum menyentuh data lokal, snackbar "Pemulihan gagal, data di HP tidak berubah." |
| Transaksi pemulihan gagal di tengah | Rollback, data lokal tetap seperti sebelum pemulihan |
| Lupa sandi, ubah sandi, simpan profil, atau unggah foto saat offline atau server mati | Pesan "Butuh koneksi internet." (foto: "Nyalakan koneksi internet untuk memperbarui foto."). Data lokal tidak berubah |
| Kode reset salah atau kedaluwarsa | Pesan "Kode salah atau sudah kedaluwarsa." Setelah 5 percobaan salah, kode dibatalkan dan pengguna meminta kode baru |

### 4.4 Autentikasi dan sesi (P0)
1. **Daftar** (`POST /api/register`) dan **Masuk** (`POST /api/login`) memerlukan internet. Masuk memakai **email atau no. telp** (satu kolom "Email/Nomor Telepon") dan kata sandi. Daftar mewajibkan nama, no. telp, email, kata sandi, dan konfirmasi kata sandi.
2. No. telp disimpan dalam satu format: `+62` diikuti digit tanpa angka 0 di depan (mis. `+62812345678`). Klien menampilkan awalan "+62" tetap dan membuang angka 0 di depan yang diketik pengguna. Server menormalkan juga (bagian 8.8). Email disimpan huruf kecil.
3. Setelah berhasil, token disimpan di `flutter_secure_storage`. `current_user_id` dan `current_user_name` disimpan di `app_meta`.
4. Redirect `go_router` setelah Splash: ada token dan `current_user_id` berarti ke Beranda, selain itu ke Masuk. **Pemeriksaan ini lokal, tanpa permintaan jaringan**, sehingga aplikasi langsung terbuka walau offline.
5. Token tidak divalidasi saat aplikasi dibuka. Token hanya diperiksa saat dipakai (cadangkan, pulihkan, profil, ubah sandi, `/me`). Bila server menjawab 401, perilakunya mengikuti tabel 4.3. Setelah "Masuk ulang" dengan akun yang sama, data lokal akun itu tetap utuh.
6. **Keluar:** coba `POST /api/logout` (gagal diabaikan), hapus token dan sesi lokal, batalkan semua notifikasi terjadwal, kembali ke Masuk. **Data bahan di SQLite tidak dihapus.** Data itu terlihat lagi saat akun yang sama masuk.
7. Akun lain yang masuk di perangkat yang sama tidak melihat data akun sebelumnya (filter `user_id`, bagian 9.6).
8. **Lupa sandi (P1, butuh internet):** pengguna memasukkan email, server mengirim kode 6 digit (berlaku 15 menit, maksimal 5 percobaan, disimpan ter-hash). Jawaban server selalu sama, entah email terdaftar atau tidak, agar email tidak dapat ditebak. Setelah kode benar dan sandi baru diisi, semua token akun itu dicabut dan pengguna kembali ke Masuk. Pengaturan ulang hanya lewat email.
9. **Ubah kata sandi (P1, butuh internet):** wajib mengisi kata sandi saat ini. Token lain milik akun itu dicabut, token perangkat ini tetap.

### 4.5 Pencadangan dan pemulihan: mode ganti semua (P0)

**Cadangkan**
1. Pengguna menekan "Cadangkan sekarang" di Pengaturan. Tombol nonaktif bila belum ada bahan (server juga menolak daftar kosong dengan 422, agar cadangan tidak terhapus tak sengaja).
2. Bila sudah ada cadangan, tampilkan dialog: "Cadangan sebelumnya ({tanggal}) akan diganti."
3. Klien mengirim `PUT /api/pantry` berisi **seluruh** baris `pantry_items` milik pengguna aktif, dari semua status (`active`, `cooked`, `wasted`), agar ringkasan penghematan ikut pulih.
4. Server, dalam satu transaksi, menghapus semua baris `pantry_items` milik pengguna itu lalu memasukkan baris baru. Bila gagal, rollback dan cadangan lama tetap utuh.
5. Bila sukses: simpan `last_backup_at` di `app_meta`, tampilkan snackbar "Cadangan berhasil. {n} bahan tersimpan."

**Pulihkan**
1. Lewat tombol "Pulihkan dari cadangan" di Pengaturan, atau tawaran otomatis setelah Masuk bila akun itu **belum punya** bahan lokal sama sekali dan server memiliki cadangan.
2. Klien memanggil `GET /api/pantry` lebih dulu dan memvalidasi isinya. Lalu tampilkan dialog: "Data di HP ini ({n} bahan) akan diganti dengan cadangan {tanggal} ({m} bahan)."
3. Dalam **satu transaksi SQLite**: hapus baris milik pengguna aktif, masukkan baris dari server dengan `user_id` pengguna aktif (id lokal dibuat baru). Bila gagal, rollback.
4. Setelah transaksi: batalkan notifikasi lama milik pengguna itu, jadwalkan ulang bahan `active`, jalankan pengecekan `wasted` otomatis (bagian 9.3), lalu segarkan daftar.

**Batasan yang diketahui (catat di laporan):** mode ini cocok untuk satu pengguna di satu atau dua perangkat. Tidak ada penggabungan data. Pemulihan menimpa data lokal, sehingga perubahan setelah cadangan terakhir hilang. Bila dua perangkat memakai akun yang sama, cadangan terakhir yang menang.

### 4.6 Foto profil (P1)
- Diunggah dari layar Profil Saya (`POST /api/profile/photo`, multipart). Sebelum dikirim, klien memperkecil gambar (sisi terpanjang 1024 px, JPEG kualitas 80, maksimal 2 MB).
- Setelah sukses, klien mengunduh `photo_url` ke folder dokumen aplikasi (`profile_{user_id}.jpg`) dan menyimpan jalurnya di `app_meta` (`photo_path_{user_id}`). Layar membaca berkas lokal, jadi foto tetap tampil saat offline.
- Tanpa foto: lingkaran Primary 100 berisi inisial nama.
- Tanpa internet: pengunggahan gagal dengan pesan "Nyalakan koneksi internet untuk memperbarui foto." dan foto lama tetap tampil. Di bawah tombol "Ubah Foto" selalu ada teks kecil "Memperbarui foto membutuhkan koneksi internet."
- Foto tidak ikut cadangan data bahan dan tidak dihapus saat Keluar.


---

## 5. Struktur Proyek

### 5.1 Flutter
```
habisin/
  pubspec.yaml
  figma/                          # ekspor PNG tiap layar dari Figma (referensi visual)
  assets/
    seed/catalog.json
    fonts/                        # Poppins-Regular, -Medium, -SemiBold, -Bold
    images/logo.png               # logo Habisin dari Figma
    images/categories/            # 1.png sampai 5.png (nama = id kategori), opsional, emoji bila kosong
    images/recipes/               # foto resep, nama berkas = kolom recipes.image
    images/articles/              # gambar artikel, nama berkas = kolom articles.image
  android/app/src/main/AndroidManifest.xml
  lib/
    main.dart
    app/
      router.dart                 # go_router (rute di bagian 10.1)
    core/
      constants.dart              # nama channel, jam notifikasi, dll
      calc.dart                   # fungsi murni: expiry, satuan, emisi, jadwal, pencocokan resep
      format.dart                 # rupiah, tanggal
      theme/                      # app_colors.dart, app_text_styles.dart, app_theme.dart (design.md)
    shared/widgets/               # tombol, chip, kartu, kolom isian, dll (design.md bagian 6)
    data/
      local/app_database.dart     # skema, migrasi, seed awal
      remote/api_client.dart
      models/                     # category, ingredient, ingredient_unit, recipe,
                                  # recipe_ingredient, article, pantry_item, app_notification
      repositories/
        catalog_repository.dart
        pantry_repository.dart
        recipe_repository.dart       # daftar resep + pencocokan stok + "sudah dimasak"
        savings_repository.dart      # donut, batang, rincian, total bulanan
        notification_repository.dart # notification_log, syncExpiryLog
        auth_repository.dart         # daftar, masuk, keluar, lupa/ubah sandi, token
        profile_repository.dart      # ubah profil, unggah dan simpan foto lokal
        backup_repository.dart       # cadangkan dan pulihkan data bahan
    services/
      notification_service.dart
      catalog_sync_service.dart
    features/
      auth/        splash_page, login_page, register_page, forgot_password_page, login_success_page
      home/        home_page, notifications_page, article_detail_page
      pantry/      pantry_list_page, add_item_page (juga mode ubah), item_detail_page
      recipes/     recipes_page, recipe_detail_page, cook_success_page
      savings/     savings_page, breakdown_page
      settings/    settings_page, profile_page, change_password_page, privacy_page
  test/            calc_test.dart (P2)
```

### 5.2 Laravel
```
app/Models/                   Category, Ingredient, IngredientUnit, Recipe, RecipeIngredient,
                              Article, User, PantryItem
app/Models/Concerns/          BumpsCatalogVersion.php
app/Support/PhoneNumber.php   normalisasi no. telp ke +62...
app/Mail/ResetCodeMail.php    + resources/views/emails/reset-code.blade.php
app/Http/Controllers/Api/     CatalogController, CategoryController, IngredientController,
                              IngredientUnitController, RecipeController,
                              RecipeIngredientController, ArticleController,
                              AuthController, PasswordController, ProfileController,
                              PantryBackupController
app/Http/Middleware/          ApiKeyMiddleware.php
app/Http/Requests/            Store/Update request tiap resource katalog,
                              RegisterRequest, LoginRequest, ForgotRequest, ResetRequest,
                              ChangePasswordRequest, ProfileRequest, PhotoRequest, BackupRequest
app/Http/Resources/           CategoryResource, IngredientResource, RecipeResource, ...
config/habisin.php            api_key dari .env
database/migrations/          categories, ingredients, ingredient_units, recipes,
                              recipe_ingredients, articles, catalog_meta, users,
                              password_reset_codes, pantry_items
database/seeders/             CatalogSeeder.php, catalog.json
routes/api.php
```
Laravel 11 ke atas: jalankan `php artisan install:api` untuk membuat `routes/api.php`. Sanctum ikut terpasang dan **dipakai** untuk autentikasi pengguna (bagian 8.8). Pastikan model `User` memakai trait `HasApiTokens`.

---

## 6. Model Data

### 6.1 Server (migrasi Laravel)
```php
Schema::create('categories', function (Blueprint $t) {
    $t->id();
    $t->string('name');
    $t->string('icon')->nullable();          // emoji
    $t->unsignedSmallInteger('sort_order')->default(0);
    $t->timestamps();
});

Schema::create('ingredients', function (Blueprint $t) {
    $t->id();
    $t->foreignId('category_id')->constrained()->cascadeOnDelete();
    $t->string('name');
    $t->string('icon')->nullable();
    $t->enum('default_storage', ['fridge', 'freezer', 'pantry'])->default('fridge');
    $t->unsignedSmallInteger('shelf_life_fridge_days')->nullable();
    $t->unsignedSmallInteger('shelf_life_freezer_days')->nullable();
    $t->unsignedSmallInteger('shelf_life_pantry_days')->nullable();
    $t->decimal('standard_weight_kg', 6, 3)->nullable();
    $t->unsignedInteger('avg_price_per_kg_idr')->nullable();
    $t->decimal('emission_factor_kgco2e_per_kg', 8, 3)->nullable();
    $t->string('source_note', 500)->nullable();
    $t->boolean('is_popular')->default(false);
    $t->timestamps();
});

// Berat rata-rata per satuan non-berat (pcs, ikat, bungkus) untuk konversi ke kg
Schema::create('ingredient_units', function (Blueprint $t) {
    $t->id();
    $t->foreignId('ingredient_id')->constrained()->cascadeOnDelete();
    $t->enum('unit', ['pcs', 'ikat', 'bungkus']);
    $t->decimal('kg_per_unit', 6, 3)->nullable();   // null = belum diverifikasi
    $t->string('source_note', 500)->nullable();
    $t->unique(['ingredient_id', 'unit']);
    $t->timestamps();
});

Schema::create('recipes', function (Blueprint $t) {
    $t->id();
    $t->foreignId('category_id')->constrained()->cascadeOnDelete();
    $t->string('title');
    $t->string('summary', 300)->nullable();
    $t->string('image', 100)->nullable();          // nama berkas di assets/images/recipes/
    $t->text('steps_text');                        // satu baris = satu langkah
    $t->unsignedSmallInteger('cook_time_minutes')->nullable();
    $t->string('source_note', 300)->nullable();
    $t->timestamps();
});

// Bahan per resep. ingredient_id terisi = bahan katalog (kartu di detail resep, dicocokkan dengan stok,
// quantity dalam gram dan unit 'gr'). ingredient_id null = bumbu, pelengkap, atau bahan opsional
// (hanya teks "Bahan dan takaran", tanpa status ketersediaan).
Schema::create('recipe_ingredients', function (Blueprint $t) {
    $t->id();
    $t->foreignId('recipe_id')->constrained()->cascadeOnDelete();
    $t->foreignId('ingredient_id')->nullable()->constrained()->nullOnDelete();
    $t->string('name', 100);
    $t->decimal('quantity', 8, 2)->nullable();
    $t->string('unit', 20)->nullable();            // baris kartu: 'gr'. Baris teks: bebas (siung, sdm, sdt, ml, ...)
    $t->json('alt_ingredient_ids')->nullable();    // id bahan pengganti yang setara, hanya bila ingredient_id terisi
    $t->unsignedSmallInteger('sort_order')->default(0);
    $t->timestamps();
});

Schema::create('articles', function (Blueprint $t) {
    $t->id();
    $t->string('title', 150);
    $t->string('summary', 300);
    $t->text('body');                              // satu baris kosong = pemisah paragraf
    $t->string('image', 100)->nullable();          // nama berkas di assets/images/articles/
    $t->string('source_name', 150);
    $t->string('source_url', 500)->nullable();
    $t->date('published_at');
    $t->unsignedSmallInteger('sort_order')->default(0);
    $t->timestamps();
});

Schema::create('catalog_meta', function (Blueprint $t) {
    $t->unsignedTinyInteger('id')->primary();   // selalu 1
    $t->unsignedInteger('version')->default(1);
});
```
**Tabel `users`** (ubah migrasi bawaan Laravel: masuk memakai email atau no. telp, tanpa `email_verified_at`):
```php
Schema::create('users', function (Blueprint $t) {
    $t->id();
    $t->string('name', 100);
    $t->string('email', 150)->unique();               // disimpan huruf kecil
    $t->string('phone', 16)->unique();                // format +62812..., dinormalkan
    $t->string('password');                           // ter-hash lewat cast 'hashed'
    $t->string('photo_path')->nullable();             // jalur di disk 'public'
    $t->timestamp('pantry_backed_up_at')->nullable(); // waktu cadangan terakhir
    $t->timestamps();
});

Schema::create('password_reset_codes', function (Blueprint $t) {
    $t->id();
    $t->string('email', 150)->index();
    $t->string('code_hash');
    $t->unsignedTinyInteger('attempts')->default(0);
    $t->timestamp('expires_at');
    $t->timestamp('created_at')->nullable();
});
```
Hapus tabel bawaan `password_reset_tokens` dan `sessions` dari migrasi (tidak dipakai). **`DatabaseSeeder` hanya memanggil `CatalogSeeder`.** Hapus pembuatan pengguna contoh bawaan Laravel karena memakai kolom lama dan akan membuat `migrate:fresh --seed` gagal.

**Tabel `pantry_items`** (salinan cadangan per akun):
```php
Schema::create('pantry_items', function (Blueprint $t) {
    $t->id();
    $t->foreignId('user_id')->constrained()->cascadeOnDelete();
    $t->unsignedBigInteger('ingredient_id')->nullable(); // tanpa foreign key
    $t->string('name', 150);
    $t->unsignedBigInteger('category_id');               // tanpa foreign key
    $t->enum('storage', ['fridge', 'freezer', 'pantry']);
    $t->decimal('quantity', 8, 3);                       // jumlah sesuai satuan yang dipilih
    $t->enum('unit', ['kg', 'gram', 'ons', 'pcs', 'ikat', 'bungkus']);
    $t->decimal('quantity_kg', 8, 3)->nullable();        // hasil konversi, null bila tak terhitung
    $t->unsignedInteger('price_idr')->nullable();
    $t->decimal('co2e_kg', 10, 3)->nullable();           // estimasi saat dicatat, null bila tak terhitung
    $t->date('bought_at');
    $t->date('expires_at');
    $t->enum('status', ['active', 'cooked', 'wasted'])->default('active');
    $t->string('status_changed_at', 40)->nullable();     // teks apa adanya dari klien
    $t->unsignedInteger('saved_idr')->nullable();
    $t->decimal('saved_co2e_kg', 10, 3)->nullable();
    $t->timestamps();
    $t->index(['user_id', 'status']);
});
```
`ingredient_id` dan `category_id` **sengaja tanpa foreign key**. Katalog dikelola admin dan dapat berubah atau dihapus. Dengan foreign key, penghapusan satu kategori akan menghapus atau memblokir data cadangan pengguna. Ini selaras dengan prinsip bagian 4.2 (`pantry_items` menyimpan salinan sendiri).

Casts wajib di model `PantryItem`. Tanpa `date:Y-m-d`, Laravel mengirim tanggal sebagai datetime ISO dan klien salah membacanya:
```php
protected $casts = [
    'bought_at' => 'date:Y-m-d',
    'expires_at' => 'date:Y-m-d',
    'quantity' => 'float',
    'quantity_kg' => 'float',
    'co2e_kg' => 'float',
    'saved_co2e_kg' => 'float',
    'price_idr' => 'integer',
    'saved_idr' => 'integer',
];
```
**Jangan** memakai trait `BumpsCatalogVersion` di `User` atau `PantryItem`. Data pengguna bukan katalog dan tidak boleh menaikkan versi katalog. Atur `APP_TIMEZONE=Asia/Jakarta` di `.env`.

**Casts wajib** di model `Ingredient`, `IngredientUnit`, dan `RecipeIngredient`: kolom `decimal` dikembalikan Laravel sebagai string, jadi cast ke `float`:
```php
// Ingredient
protected $casts = [
    'standard_weight_kg' => 'float',
    'emission_factor_kgco2e_per_kg' => 'float',
    'avg_price_per_kg_idr' => 'integer',
    'is_popular' => 'boolean',
];
// IngredientUnit: 'kg_per_unit' => 'float'.  RecipeIngredient: 'quantity' => 'float'.
// Article: 'published_at' => 'date:Y-m-d'.
```

### 6.2 Penaikan versi katalog
```php
// app/Models/Concerns/BumpsCatalogVersion.php
trait BumpsCatalogVersion
{
    protected static function bootBumpsCatalogVersion(): void
    {
        $bump = fn () => DB::table('catalog_meta')->where('id', 1)->increment('version');
        static::saved($bump);
        static::deleted($bump);
    }
}
```
Pakai trait ini di `Category`, `Ingredient`, `IngredientUnit`, `Recipe`, `RecipeIngredient`, `Article`. Seeder harus mengisi `catalog_meta` (id 1, version 1).

### 6.3 Lokal (SQLite)
```sql
CREATE TABLE catalog_categories (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  icon TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE catalog_ingredients (
  id INTEGER PRIMARY KEY,
  category_id INTEGER NOT NULL,
  name TEXT NOT NULL,
  icon TEXT,
  default_storage TEXT NOT NULL CHECK (default_storage IN ('fridge','freezer','pantry')),
  shelf_life_fridge_days INTEGER,
  shelf_life_freezer_days INTEGER,
  shelf_life_pantry_days INTEGER,
  standard_weight_kg REAL,
  avg_price_per_kg_idr INTEGER,
  emission_factor_kgco2e_per_kg REAL,
  source_note TEXT,
  is_popular INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE catalog_ingredient_units (
  id INTEGER PRIMARY KEY,
  ingredient_id INTEGER NOT NULL,
  unit TEXT NOT NULL CHECK (unit IN ('pcs','ikat','bungkus')),
  kg_per_unit REAL,
  source_note TEXT
);

CREATE TABLE catalog_recipes (
  id INTEGER PRIMARY KEY,
  category_id INTEGER NOT NULL,
  title TEXT NOT NULL,
  summary TEXT,
  image TEXT,
  steps_text TEXT NOT NULL,
  cook_time_minutes INTEGER,
  source_note TEXT
);

CREATE TABLE catalog_recipe_ingredients (
  id INTEGER PRIMARY KEY,
  recipe_id INTEGER NOT NULL,
  ingredient_id INTEGER,                      -- null = bumbu atau pelengkap
  name TEXT NOT NULL,
  quantity REAL,                              -- baris kartu: gram
  unit TEXT,
  alt_ingredient_ids TEXT,                    -- larik JSON id bahan pengganti, atau null (kolom baru v2.3: migrasi onUpgrade dengan ALTER TABLE ADD COLUMN; katalog dimuat ulang dari seed bila catalog_version lebih rendah; baris pantry_items tidak boleh hilang)
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE catalog_articles (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  summary TEXT NOT NULL,
  body TEXT NOT NULL,
  image TEXT,
  source_name TEXT NOT NULL,
  source_url TEXT,
  published_at TEXT NOT NULL,                 -- 'yyyy-MM-dd'
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE pantry_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,                   -- id pengguna dari server (bagian 9.6)
  ingredient_id INTEGER,                      -- null untuk bahan manual ("Lainnya")
  name TEXT NOT NULL,
  category_id INTEGER NOT NULL,
  storage TEXT NOT NULL CHECK (storage IN ('fridge','freezer','pantry')),
  quantity REAL NOT NULL,                     -- sesuai satuan yang dipilih
  unit TEXT NOT NULL CHECK (unit IN ('kg','gram','ons','pcs','ikat','bungkus')),
  quantity_kg REAL,                           -- hasil konversi, boleh null
  price_idr INTEGER,                          -- boleh null
  co2e_kg REAL,                               -- estimasi saat dicatat, boleh null
  bought_at TEXT NOT NULL,                    -- 'yyyy-MM-dd'
  expires_at TEXT NOT NULL,                   -- 'yyyy-MM-dd'
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','cooked','wasted')),
  status_changed_at TEXT,                     -- waktu lokal TANPA offset: 'yyyy-MM-ddTHH:mm:ss'
  saved_idr INTEGER,                          -- diisi saat cooked
  saved_co2e_kg REAL                          -- diisi saat cooked
);
CREATE INDEX idx_pantry_user_status_expires ON pantry_items (user_id, status, expires_at);

-- Riwayat layar Notifikasi (S11)
CREATE TABLE notification_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('welcome','expiry')),
  pantry_item_id INTEGER,                     -- null untuk 'welcome'
  slot INTEGER,                               -- 1 = H-2, 2 = H-1; null untuk 'welcome'
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  created_at TEXT NOT NULL,                   -- 'yyyy-MM-ddTHH:mm:ss', waktu notifikasi seharusnya muncul
  read_at TEXT,
  UNIQUE (user_id, pantry_item_id, slot)
);
CREATE INDEX idx_notif_user_created ON notification_log (user_id, created_at DESC);

-- P2
CREATE TABLE shopping_templates (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL);
CREATE TABLE template_items (template_id INTEGER NOT NULL, ingredient_id INTEGER NOT NULL,
  PRIMARY KEY (template_id, ingredient_id));

CREATE TABLE app_meta (key TEXT PRIMARY KEY, value TEXT);
-- kunci: catalog_version, last_sync_at, api_base_url, onboarding_done,
--        current_user_id, current_user_name, last_backup_at,
--        notif_enabled ('1' atau '0', default '1'), photo_path_{user_id}
-- token sesi TIDAK disimpan di sini, tetapi di flutter_secure_storage
```
Tanggal tanpa jam disimpan sebagai teks `yyyy-MM-dd` agar perbandingan teks sama dengan perbandingan tanggal. `status_changed_at` disimpan sebagai waktu lokal tanpa offset (`yyyy-MM-ddTHH:mm:ss`) supaya `strftime` dan `BETWEEN` di SQLite tidak menggeser tanggal ke UTC. Cadangan ke server mengirim teks itu apa adanya.

---

## 7. Data Seed Katalog

Berkas `catalog.seed.json` bentuknya sama persis dengan respons `GET /api/catalog` (bagian 8.5). Bentuk v2.2 (nilai di bawah hanya penjelas tipe, bukan data):
```
{
  "version": 1,
  "categories":         [{"id", "name", "icon", "sort_order"}],
  "ingredients":        [{"id", "category_id", "name", "icon", "default_storage",
                          "shelf_life_fridge_days", "shelf_life_freezer_days", "shelf_life_pantry_days",
                          "standard_weight_kg", "avg_price_per_kg_idr",
                          "emission_factor_kgco2e_per_kg", "source_note", "is_popular"}],
  "ingredient_units":   [{"id", "ingredient_id", "unit": "pcs|ikat|bungkus", "kg_per_unit", "source_note"}],
  "recipes":            [{"id", "category_id", "title", "summary", "image", "steps_text",
                          "cook_time_minutes", "source_note"}],
  "recipe_ingredients": [{"id", "recipe_id", "ingredient_id" /* null = bumbu atau opsional */, "name",
                          "quantity", "unit", "alt_ingredient_ids" /* larik id atau null */, "sort_order"}],
  "articles":           [{"id", "title", "summary", "body", "image", "source_name",
                          "source_url", "published_at", "sort_order"}]
}
```

**Status data (penting):**
- Seed v2.1 (5 kategori, 25 bahan, 12 resep berbentuk teks) **tidak lagi cukup**: resepnya tidak memuat bahan terstruktur, dan tidak ada satuan bahan maupun artikel. Seed v2.2 disiapkan pemilik produk sebagai berkas terpisah. Agen AI memakainya apa adanya dan **tidak mengarang isinya**.
- `shelf_life_*_days` adalah perkiraan umum, ditandai `DRAFT_VERIFY` di `source_note`. Verifikasi ke sumber resmi sebelum klaim apa pun dibuat di laporan. Iklim tropis dan suhu ruang membuat umur simpan di luar kulkas lebih singkat dari referensi luar negeri.
- `standard_weight_kg` dan `avg_price_per_kg_idr` sengaja **kosong (`null`)**. Pengisian nilai baru atau penggantian nilai [E] hanya dari sumber yang bisa dikutip (catat di `source_note`). Rumus emisi: `berat (kg) × faktor emisi (kg CO₂e per kg)`. Angka 0,53 untuk kangkung berasal dari kategori "Other Vegetables" pada Poore & Nemecek (2018) lewat Our World in Data (sumber [P]), bukan dari FAO atau Crippa dkk. (2021) seperti tertulis di catatan awal pemilik produk.
- **Seed versi 4 (23 Nov 2026):** versi 2 ditambah takaran resep, bahan pengganti, dan delapan resep baru (tiga resep sudah ada di versi 3, lima lainnya di versi 4). Angka `version` seed menjadi 4. Hitungan: 5 kategori, 25 bahan, 25 satuan, 20 resep (4 per kategori), 126 baris resep (36 baris kartu dan 90 baris teks), 5 artikel.
- **Seed versi 2:** faktor emisi ([P]), umur simpan untuk ketiga penyimpanan, dan `kg_per_unit` sudah terisi, sebagian berstatus [E] (ESTIMASI_AWAL, persetujuan pemilik produk agar estimasi selalu tampil). Legenda kode ada di `database/SUMBER_DATA.md`. Nilai [E] boleh dipakai aplikasi dan ditampilkan sebagai "perkiraan", tetapi tidak boleh dilaporkan sebagai data terverifikasi. Bila suatu nilai `null` (mis. bahan yang ditambahkan nanti tanpa faktor): emisi tampil "-", penghematan karbon 0, apresiasi tanpa angka 0. Aplikasi **tidak boleh crash** karena `null`.
- Resep: 20 resep Indonesia (seed versi 4). Bahan katalog memakai `ingredient_id` dengan `quantity` dalam gram (`unit` = `gr`), dan boleh punya `alt_ingredient_ids` untuk bahan setara. Setiap bahan katalog harus muncul di minimal satu resep (sebagai bahan utama atau pengganti). Bumbu, pelengkap, dan bahan opsional (garam, bawang, minyak, kecap, cabai opsional, dll) memakai `ingredient_id: null` dengan `quantity` dan `unit` bebas dan tidak punya pengganti. Takaran adalah perkiraan 2–3 porsi, berlabel [E] di `source_note`. Langkah ditulis ulang, tidak disalin dari sumber, dan sumbernya dicatat di `source_note`.
- Artikel: 5 buah (food waste, jejak karbon, penyimpanan dan pengolahan makanan), ditulis dengan bahasa sendiri, tiap artikel mencantumkan `source_name` dan `source_url`. Angka hanya yang ada di sumber.
- Gambar (`image`): nama berkas di `assets/images/...`. Konvensi: kategori `<id>.png` (256×256 px), resep `<slug>.jpg` dan artikel `artikel-<id>.jpg` (JPG 800×600 px, maks 150 KB). Bila `null` atau berkasnya tidak ada, tampilkan penampung (design.md 6.20).

Agen **tidak boleh** mengisi nilai `null` yang tersisa atau mengubah nilai seed dari ingatan atau perkiraan sendiri.

---

## 8. Spesifikasi API Laravel

Format JSON, `Accept: application/json`. Baca katalog bersifat publik. Tulis katalog dilindungi header `X-API-KEY` (peran admin lewat Postman). Endpoint akun dan data bahan dilindungi token Sanctum (`Authorization: Bearer <token>`).

### 8.1 Daftar endpoint
| Method | Path | Fungsi | Akses | Sukses |
|---|---|---|---|---|
| GET | `/api/catalog/version` | `{"version": 12}` | Publik | 200 |
| GET | `/api/catalog` | `{version, categories[], ingredients[], ingredient_units[], recipes[], recipe_ingredients[], articles[]}` | Publik | 200 |
| GET | `/api/{resource}` | Daftar | Publik | 200 |
| GET | `/api/{resource}/{id}` | Detail | Publik | 200 / 404 |
| POST | `/api/{resource}` | Tambah | X-API-KEY | 201 / 422 |
| PUT | `/api/{resource}/{id}` | Ubah | X-API-KEY | 200 / 422 / 404 |
| DELETE | `/api/{resource}/{id}` | Hapus | X-API-KEY | 204 / 404 |
| POST | `/api/register` | Daftar. Body `{name, phone, email, password, password_confirmation}`, balasan `{user, token}` | Publik, dibatasi | 201 / 422 |
| POST | `/api/login` | Masuk. Body `{identifier, password}` (identifier = email atau no. telp), balasan `{user, token}` | Publik, dibatasi | 200 / 401 / 422 |
| POST | `/api/forgot-password` | Kirim kode reset. Body `{email}`. Balasan selalu sama | Publik, dibatasi | 200 / 422 |
| POST | `/api/reset-password` | Body `{email, code, password, password_confirmation}` | Publik, dibatasi | 204 / 422 |
| POST | `/api/logout` | Cabut token saat ini | Bearer token | 204 / 401 |
| GET | `/api/me` | Data pengguna aktif `{user}` | Bearer token | 200 / 401 |
| PUT | `/api/profile` | Ubah `{name, email, phone}`, balasan `{user}` | Bearer token | 200 / 401 / 422 |
| POST | `/api/profile/photo` | Unggah foto (multipart, kolom `photo`), balasan `{user}` | Bearer token | 200 / 401 / 422 |
| DELETE | `/api/profile/photo` | Hapus foto | Bearer token | 200 / 401 |
| POST | `/api/change-password` | Body `{current_password, password, password_confirmation}` | Bearer token | 204 / 401 / 422 |
| GET | `/api/pantry` | Ambil cadangan `{backed_up_at, items[]}`. `items` kosong bila belum ada cadangan | Bearer token | 200 / 401 |
| PUT | `/api/pantry` | Ganti seluruh cadangan akun dengan `{items[]}` | Bearer token | 200 / 401 / 422 |

`{resource}` = `categories`, `ingredients`, `ingredient-units`, `recipes`, `recipe-ingredients`, atau `articles`.

### 8.2 Routes
```php
// routes/api.php
Route::get('/catalog/version', [CatalogController::class, 'version']);
Route::get('/catalog', [CatalogController::class, 'index']);

foreach ([
    'categories'          => CategoryController::class,
    'ingredients'         => IngredientController::class,
    'ingredient-units'    => IngredientUnitController::class,
    'recipes'             => RecipeController::class,
    'recipe-ingredients'  => RecipeIngredientController::class,
    'articles'            => ArticleController::class,
] as $path => $controller) {
    Route::apiResource($path, $controller)->only(['index', 'show']);
    Route::middleware('api.key')->group(function () use ($path, $controller) {
        Route::apiResource($path, $controller)->only(['store', 'update', 'destroy']);
    });
}
```

### 8.3 Middleware API key
```php
// app/Http/Middleware/ApiKeyMiddleware.php
public function handle(Request $request, Closure $next)
{
    $key = config('habisin.api_key');
    if (!$key || !hash_equals($key, (string) $request->header('X-API-KEY'))) {
        return response()->json(['message' => 'API key tidak valid'], 401);
    }
    return $next($request);
}
```
```php
// bootstrap/app.php (Laravel 11+)
->withMiddleware(function (Middleware $middleware) {
    $middleware->alias(['api.key' => \App\Http\Middleware\ApiKeyMiddleware::class]);
})
```
```php
// config/habisin.php
return ['api_key' => env('HABISIN_API_KEY')];
```

### 8.4 Validasi (katalog)
| Resource | Aturan |
|---|---|
| category | `name` wajib, string maks 100. `sort_order` integer ≥ 0 |
| ingredient | `category_id` wajib dan ada. `name` wajib. `default_storage` salah satu dari fridge, freezer, pantry. Kolom `shelf_life_*_days` integer 0–3650 (0 = harus dikonsumsi pada hari pembelian). **Ketiganya wajib terisi**, karena aplikasi selalu menampilkan estimasi kedaluwarsa untuk semua penyimpanan. `standard_weight_kg` > 0 atau null. `avg_price_per_kg_idr` ≥ 0 atau null. `emission_factor_kgco2e_per_kg` ≥ 0 atau null |
| ingredient-unit | `ingredient_id` wajib dan ada. `unit` salah satu dari pcs, ikat, bungkus. Pasangan (`ingredient_id`, `unit`) unik. `kg_per_unit` > 0 atau null |
| recipe | `category_id` wajib dan ada. `title` dan `steps_text` wajib. `cook_time_minutes` integer > 0 atau null. `image` string maks 100 atau null |
| recipe-ingredient | `recipe_id` wajib dan ada. `ingredient_id` ada atau null. `name` wajib, maks 100. `quantity` > 0 atau null. `unit` maks 20 atau null. Bila `ingredient_id` terisi dan `quantity` terisi, `unit` harus `gr`. `alt_ingredient_ids`: larik id bahan yang ada, tanpa duplikat dan tanpa `ingredient_id` baris itu sendiri, atau null; hanya boleh terisi bila `ingredient_id` terisi |
| article | `title` wajib maks 150. `summary` wajib maks 300. `body` wajib. `source_name` wajib. `source_url` URL atau null. `published_at` format `Y-m-d` |

Kegagalan validasi: HTTP 422 dengan format bawaan Laravel (`message`, `errors`).

### 8.5 Bentuk respons `GET /api/catalog`
Kunci memakai `snake_case`, persis sama dengan `catalog.seed.json` (bagian 7). Boleh memakai `JsonResource`, asalkan tanpa pembungkus `data` untuk endpoint `/catalog`.

### 8.6 Seeder
- `CatalogSeeder` membaca `database/seeders/catalog.json` dan mengisi tabel dengan **id eksplisit**, berurutan: categories, ingredients, ingredient_units, recipes, recipe_ingredients, articles.
- Gunakan `DB::table()->insert()` (bukan model) agar event penaik versi tidak terpicu, lalu set `catalog_meta` ke `(id 1, version 1)`.
- Perintah: `php artisan migrate:fresh --seed` harus berhasil dari database kosong.

### 8.7 Contoh uji manual (curl atau Postman)
```bash
curl http://localhost:8000/api/catalog/version

curl -X PUT http://localhost:8000/api/ingredients/1 \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -H "X-API-KEY: <isi dari .env>" \
  -d '{"emission_factor_kgco2e_per_kg": 0.5}'
# harus 200, lalu /catalog/version naik 1
```

### 8.8 Autentikasi, profil, dan cadangan (Sanctum)

**Routes** (tambahkan di `routes/api.php`):
```php
Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:5,1');
Route::post('/forgot-password', [PasswordController::class, 'forgot'])->middleware('throttle:3,1');
Route::post('/reset-password', [PasswordController::class, 'reset'])->middleware('throttle:5,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    Route::put('/profile', [ProfileController::class, 'update']);
    Route::post('/profile/photo', [ProfileController::class, 'uploadPhoto']);
    Route::delete('/profile/photo', [ProfileController::class, 'deletePhoto']);
    Route::post('/change-password', [PasswordController::class, 'change']);
    Route::get('/pantry', [PantryBackupController::class, 'show']);
    Route::put('/pantry', [PantryBackupController::class, 'replace']);
});
```
`X-API-KEY` (bagian 8.3) tetap hanya untuk tulis katalog dan tidak menggantikan token pengguna.

**Normalisasi (di `prepareForValidation` request yang memakainya)**
```php
// app/Support/PhoneNumber.php
public static function normalize(string $raw): string
{
    $d = preg_replace('/\D+/', '', $raw);              // hanya digit
    if (str_starts_with($d, '62')) $d = substr($d, 2);
    elseif (str_starts_with($d, '0')) $d = substr($d, 1);
    return '+62' . $d;
}
```
Email di-`trim` dan di-`mb_strtolower`. Nama di-`trim`.

**Validasi**
| Endpoint | Aturan |
|---|---|
| register | `name` wajib, 2–100. `phone` wajib, setelah normalisasi cocok `/^\+62[0-9]{8,13}$/`, unik. `email` wajib, `email`, maks 150, unik. `password` wajib, `confirmed`, `Password::min(8)->mixedCase()->symbols()`, maks 64 |
| login | `identifier` dan `password` wajib. Mengandung `@` dicocokkan ke email, selain itu ke no. telp yang dinormalkan. Salah satu keliru: HTTP 401 `{"message": "Email/No. telepon atau kata sandi salah."}` (jangan membedakan mana yang salah) |
| forgot-password | `email` wajib, format email |
| reset-password | `email` wajib. `code` wajib, 6 digit. `password` aturan sama seperti register, `confirmed` |
| change-password | `current_password` wajib. `password` aturan sama seperti register, `confirmed`, harus berbeda dari `current_password` |
| profile | `name`, `email`, `phone` aturan sama seperti register, `unique` mengabaikan pengguna sendiri |
| profile/photo | `photo` wajib, `image`, `mimes:jpg,jpeg,png`, `max:2048` (KB) |
| PUT pantry | `items` wajib, array, **min 1**, maks 2000 |
| item | `name` wajib, tidak kosong atau hanya spasi, maks 150. `category_id` integer wajib. `ingredient_id` integer atau null. `storage` salah satu dari fridge, freezer, pantry. `quantity` wajib, > 0, maks 9999.999. `unit` salah satu dari kg, gram, ons, pcs, ikat, bungkus. `quantity_kg` > 0 atau null. `price_idr` ≥ 0 atau null. `co2e_kg` ≥ 0 atau null. `bought_at` dan `expires_at` wajib, format `Y-m-d`, `expires_at` tidak sebelum `bought_at`. `status` salah satu dari active, cooked, wasted. `status_changed_at` string maks 40 atau null. `saved_idr` ≥ 0 atau null. `saved_co2e_kg` ≥ 0 atau null |

**Bentuk respons.** Kunci `snake_case`.
```json
// POST /api/register dan /api/login
{"user": {"id": 1, "name": "Ibu Sari", "email": "sari@mail.com", "phone": "+62812345678",
          "photo_url": null},
 "token": "..."}

// GET /api/pantry (item memuat kolom lokal tanpa id dan user_id)
{"backed_up_at": "2026-11-20T08:00:00+07:00", "items": [
  {"ingredient_id": 3, "name": "Bayam", "category_id": 1, "storage": "fridge",
   "quantity": 2, "unit": "ikat", "quantity_kg": 0.5, "price_idr": 5000, "co2e_kg": null,
   "bought_at": "2026-11-18", "expires_at": "2026-11-21", "status": "active",
   "status_changed_at": null, "saved_idr": null, "saved_co2e_kg": null}]}

// PUT /api/pantry: balasan
{"count": 12, "backed_up_at": "2026-11-20T08:00:00+07:00"}
```
`photo_url` = `asset('storage/' . $user->photo_path)` atau `null`. Jalankan `php artisan storage:link` sekali.

**Kerangka controller** (sesuaikan dengan versi Laravel terpasang):
```php
// AuthController
private function userData(User $u): array
{
    return ['id' => $u->id, 'name' => $u->name, 'email' => $u->email, 'phone' => $u->phone,
            'photo_url' => $u->photo_path ? asset('storage/' . $u->photo_path) : null];
}

public function register(RegisterRequest $r)
{
    $user = User::create($r->safe()->only(['name', 'email', 'phone', 'password']));
    return response()->json([
        'user' => $this->userData($user),
        'token' => $user->createToken('habisin-android')->plainTextToken,
    ], 201);
}

public function login(LoginRequest $r)
{
    $id = trim($r->identifier);
    $user = str_contains($id, '@')
        ? User::where('email', mb_strtolower($id))->first()
        : User::where('phone', PhoneNumber::normalize($id))->first();
    if (!$user || !Hash::check($r->password, $user->password)) {
        return response()->json(['message' => 'Email/No. telepon atau kata sandi salah.'], 401);
    }
    return response()->json([
        'user' => $this->userData($user),
        'token' => $user->createToken('habisin-android')->plainTextToken,
    ]);
}

public function logout(Request $r)
{
    $r->user()->currentAccessToken()->delete();
    return response()->noContent();
}
```
```php
// PasswordController
public function forgot(ForgotRequest $r)
{
    $user = User::where('email', $r->email)->first();
    if ($user) {
        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        DB::table('password_reset_codes')->where('email', $user->email)->delete();
        DB::table('password_reset_codes')->insert([
            'email' => $user->email, 'code_hash' => Hash::make($code), 'attempts' => 0,
            'expires_at' => now()->addMinutes(15), 'created_at' => now(),
        ]);
        Mail::to($user->email)->send(new ResetCodeMail($code));
    }
    return response()->json(['message' => 'Jika email terdaftar, kode telah dikirim.']);
}

public function reset(ResetRequest $r)
{
    $row = DB::table('password_reset_codes')->where('email', $r->email)->first();
    $ok = $row && $row->attempts < 5 && now()->lt($row->expires_at)
        && Hash::check($r->code, $row->code_hash);
    if (!$ok) {
        if ($row) DB::table('password_reset_codes')->where('id', $row->id)->increment('attempts');
        return response()->json(['message' => 'Kode salah atau sudah kedaluwarsa.'], 422);
    }
    $user = User::where('email', $row->email)->firstOrFail();
    $user->forceFill(['password' => $r->password])->save();   // cast 'hashed'
    $user->tokens()->delete();                                 // cabut semua sesi
    DB::table('password_reset_codes')->where('id', $row->id)->delete();
    return response()->noContent();
}

public function change(ChangePasswordRequest $r)
{
    $user = $r->user();
    if (!Hash::check($r->current_password, $user->password)) {
        return response()->json(['message' => 'Kata sandi saat ini salah.',
            'errors' => ['current_password' => ['Kata sandi saat ini salah.']]], 422);
    }
    $user->forceFill(['password' => $r->password])->save();
    $user->tokens()->where('id', '!=', $user->currentAccessToken()->id)->delete();
    return response()->noContent();
}
```
```php
// ProfileController
public function update(ProfileRequest $r)
{
    $r->user()->update($r->validated());
    return response()->json(['user' => $this->userData($r->user()->fresh())]);
}

public function uploadPhoto(PhotoRequest $r)
{
    $user = $r->user();
    $path = $r->file('photo')->store('profile-photos', 'public');
    if ($user->photo_path) Storage::disk('public')->delete($user->photo_path);
    $user->forceFill(['photo_path' => $path])->save();
    return response()->json(['user' => $this->userData($user->fresh())]);
}
```
(`userData` dipakai bersama: taruh di trait atau `UserResource`.)
```php
// PantryBackupController
private const COLS = ['ingredient_id', 'name', 'category_id', 'storage', 'quantity', 'unit',
    'quantity_kg', 'price_idr', 'co2e_kg', 'bought_at', 'expires_at', 'status',
    'status_changed_at', 'saved_idr', 'saved_co2e_kg'];

public function show(Request $r)
{
    $u = $r->user();
    return response()->json([
        'backed_up_at' => $u->pantry_backed_up_at?->toIso8601String(),
        'items' => $u->pantryItems()->get(self::COLS),
    ]);
}

public function replace(BackupRequest $r)
{
    $u = $r->user();
    $now = now();
    // Setiap baris harus punya semua kunci (isi null) agar insert massal tidak gagal.
    $rows = collect($r->validated('items'))->map(fn ($i) =>
        collect(self::COLS)->mapWithKeys(fn ($c) => [$c => $i[$c] ?? null])->all()
        + ['user_id' => $u->id, 'created_at' => $now, 'updated_at' => $now]
    )->all();

    DB::transaction(function () use ($u, $rows, $now) {
        PantryItem::where('user_id', $u->id)->delete();
        foreach (array_chunk($rows, 200) as $chunk) {
            PantryItem::insert($chunk);
        }
        $u->forceFill(['pantry_backed_up_at' => $now])->save();
    });

    return response()->json(['count' => count($rows), 'backed_up_at' => $now->toIso8601String()]);
}
```
Model `User`: trait `HasApiTokens`, `$fillable = ['name', 'email', 'phone', 'password']`, `$hidden = ['password']`, cast `'password' => 'hashed'` dan `'pantry_backed_up_at' => 'datetime'`, relasi `pantryItems()` (`hasMany`). Email kode reset (`ResetCodeMail`) cukup berisi: "Kode atur ulang kata sandi Habisin: {kode}. Berlaku 15 menit. Abaikan email ini bila bukan kamu yang meminta."

### 8.9 Contoh uji manual autentikasi, profil, dan cadangan
```bash
curl -X POST http://localhost:8000/api/register -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{"name":"Ibu Sari","phone":"0812345678","email":"sari@mail.com","password":"Rahasia#123","password_confirmation":"Rahasia#123"}'
# harus 201, phone tersimpan +62812345678, ada token. Salin token ke variabel TOKEN.
# Password tanpa simbol atau huruf kapital harus 422. Email atau telp ganda harus 422.

curl -X POST http://localhost:8000/api/login -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"identifier":"+62812345678","password":"Rahasia#123"}'
# harus 200. identifier "sari@mail.com" juga harus 200. Password salah harus 401.

curl http://localhost:8000/api/me -H "Accept: application/json" -H "Authorization: Bearer $TOKEN"
# harus 200. Tanpa header Authorization harus 401.

curl -X POST http://localhost:8000/api/forgot-password -H "Accept: application/json" \
  -H "Content-Type: application/json" -d '{"email":"sari@mail.com"}'
# harus 200 (juga untuk email tak terdaftar). Kode ada di storage/logs/laravel.log bila MAIL_MAILER=log.
curl -X POST http://localhost:8000/api/reset-password -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{"email":"sari@mail.com","code":"123456","password":"Baru#12345","password_confirmation":"Baru#12345"}'
# kode benar harus 204 dan token lama jadi 401. Kode salah harus 422.

curl -X POST http://localhost:8000/api/change-password -H "Accept: application/json" \
  -H "Content-Type: application/json" -H "Authorization: Bearer $TOKEN" \
  -d '{"current_password":"Baru#12345","password":"Lagi#12345","password_confirmation":"Lagi#12345"}'
# harus 204. current_password salah harus 422.

curl -X POST http://localhost:8000/api/profile/photo -H "Accept: application/json" \
  -H "Authorization: Bearer $TOKEN" -F "photo=@foto.jpg"
# harus 200 dengan photo_url yang dapat dibuka di browser. Berkas gif atau di atas 2 MB harus 422.

curl -X PUT http://localhost:8000/api/pantry -H "Accept: application/json" \
  -H "Content-Type: application/json" -H "Authorization: Bearer $TOKEN" \
  -d '{"items":[{"name":"Bayam","category_id":1,"storage":"fridge","quantity":2,"unit":"ikat","bought_at":"2026-11-18","expires_at":"2026-11-21","status":"active"}]}'
# harus 200 {"count":1,...}. Dengan "items":[] harus 422.

curl http://localhost:8000/api/pantry -H "Accept: application/json" -H "Authorization: Bearer $TOKEN"
curl -X POST http://localhost:8000/api/logout -H "Accept: application/json" -H "Authorization: Bearer $TOKEN"
# harus 204. Memakai token yang sama lagi harus 401.
```

---

## 9. Aturan Bisnis

### 9.1 Nilai default saat mencatat bahan (form S2, P0)
- Urutan isian: kategori, nama bahan, penyimpanan, tanggal beli, perkiraan tanggal kedaluwarsa, jumlah dan satuan, harga beli, estimasi emisi (otomatis, tidak dapat diisi).
- **Kategori** dipilih dulu. Daftar **nama bahan** lalu menyaring bahan katalog pada kategori itu (dropdown dengan kolom ketik). Pengguna dapat memilih dari saran atau mengetik. Bila yang diketik **sama persis** dengan nama bahan katalog (tanpa membedakan huruf besar atau kecil, spasi di ujung diabaikan), bahan itu **otomatis terpilih** seperti mengetuk saran (`ingredient_id` terisi, penyimpanan dan emisi mengikuti katalog). Hanya nama yang tidak ada di katalog atau opsi "Lainnya" menjadi **bahan manual** (`ingredient_id` null).
- `bought_at` = hari ini (dapat diubah lewat kalender, tidak boleh di masa depan).
- Bahan katalog: `storage` = `default_storage`. `expires_at` = `bought_at` + umur simpan sesuai `storage`. Semua bahan katalog memiliki umur simpan untuk **ketiga penyimpanan** (Suhu Ruang, Chiller, Freezer), jadi tanggal kedaluwarsa **selalu terisi sebagai estimasi** (diberi label "Perkiraan"), apa pun penyimpanan yang dipilih, dan dapat diubah pengguna. Bila `storage` atau `bought_at` diubah, `expires_at` dihitung ulang **kecuali** pengguna sudah mengubah tanggal itu sendiri. Nilai 0 hari berarti kedaluwarsa pada hari pembelian.
- Bahan manual: tanggal kedaluwarsa terisi awal dari konstanta `kManualShelfLifeDays` (`pantry` 2, `fridge` 5, `freezer` 90 hari, berstatus ESTIMASI_AWAL) dan dapat diubah. Emisi tidak terhitung.
- Jumlah default 1 dan satuan default `pcs` bila tersedia untuk bahan itu (mengikuti Figma), selain itu `kg`. Satuan yang boleh dipilih: `kg`, `gram`, `ons`, ditambah satuan yang punya baris di `ingredient_units` untuk bahan itu (mis. kangkung: `ikat`). Bahan manual: `kg`, `gram`, `ons`.
- `quantity_kg` = `toKg(...)` (bagian 9.2). Pengguna **tidak perlu menimbang**: sistem memperkirakan berat dari `kg_per_unit` katalog (mis. 2 ikat kangkung = 2 × `kg_per_unit`). Di bawah kolom jumlah tampil keterangan "≈ {n} kg (perkiraan)". Kolom "Perkiraan berat total (gram)" **dihapus** dari S2 (parameter `overrideTotalKg` di `calc.dart` boleh tetap ada tetapi tidak dipakai UI).
- `co2e_kg` = `quantity_kg × emission_factor`, `null` bila salah satunya `null`. Karena `kg_per_unit` dan faktor emisi terisi di seed untuk bahan katalog, **emisi selalu muncul untuk bahan katalog** (kecuali bahan yang faktornya `null`). Emisi "-" hanya untuk bahan manual atau bahan tanpa faktor. Kolom emisi di form menampilkan "≈ {n} kg CO₂e" atau "-".
- `price_idr` diisi pengguna (opsional). Bila kosong dan `avg_price_per_kg_idr` serta `quantity_kg` ada, kolom diisi awal dengan `round(avg_price_per_kg_idr × quantity_kg)` dan tetap dapat diubah.
- Wajib minimal: kategori, nama, penyimpanan, tanggal beli, jumlah dan satuan, tanggal kedaluwarsa.
- Validasi: `quantity` > 0 dan ≤ 9999,999. `price_idr` ≥ 0 bilangan bulat. `expires_at` tidak boleh sebelum `bought_at`.
- Mengubah bahan (S2 mode ubah): kategori dan nama bahan terkunci. Menyimpan perubahan jumlah, satuan, atau penyimpanan menghitung ulang `quantity_kg` dan `co2e_kg`, lalu menjadwalkan ulang notifikasi.

### 9.2 Fungsi murni (taruh di `core/calc.dart`)
```dart
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int? shelfLifeDays(Ingredient ing, String storage) => switch (storage) {
  'fridge'  => ing.shelfLifeFridgeDays,
  'freezer' => ing.shelfLifeFreezerDays,
  'pantry'  => ing.shelfLifePantryDays,
  _ => null,
};

DateTime? computeExpiry(DateTime boughtAt, int? shelfDays) =>
    shelfDays == null ? null : dateOnly(boughtAt).add(Duration(days: shelfDays));

int daysLeft(DateTime expiresAt, DateTime now) =>
    dateOnly(expiresAt).difference(dateOnly(now)).inDays;

/// Berat total dalam kg. kg/gram/ons tetap, pcs/ikat/bungkus memakai kgPerUnit katalog.
/// overrideTotalKg adalah isian "Perkiraan berat total" dari pengguna (sudah dalam kg).
/// Mengembalikan null bila tidak dapat dihitung.
double? toKg(double quantity, String unit,
    {double? kgPerUnit, double? overrideTotalKg}) {
  if (overrideTotalKg != null && overrideTotalKg > 0) return overrideTotalKg;
  const fixed = {'kg': 1.0, 'gram': 0.001, 'ons': 0.1};
  final f = fixed[unit];
  if (f != null) return quantity * f;
  return kgPerUnit == null ? null : quantity * kgPerUnit;
}

double? co2eKg(double? weightKg, double? emissionFactor) =>
    (weightKg == null || emissionFactor == null) ? null : weightKg * emissionFactor;

int savedIdr(int? priceIdr) => priceIdr ?? 0;
double savedCo2eKg(double? co2e) => co2e ?? 0;

enum FreshStatus { fresh, soon, critical }
FreshStatus freshStatus(int days) =>
    days <= 0 ? FreshStatus.critical : days <= 2 ? FreshStatus.soon : FreshStatus.fresh;

String daysLeftLabel(int days) => days < 0 ? 'Lewat ${-days} hari'
    : days == 0 ? 'Hari ini' : days == 1 ? 'Besok' : '$days hari lagi';

/// Filter chip di Beranda.
enum HomeFilter { today, tomorrow, dayAfter, thisWeek }
bool inFilter(int days, HomeFilter f) => switch (f) {
  HomeFilter.today    => days <= 0,
  HomeFilter.tomorrow => days == 1,
  HomeFilter.dayAfter => days == 2,
  HomeFilter.thisWeek => days >= 3 && days <= 7,
};

/// Slot pengingat: H-2 -> slot 1, H-1 -> slot 2. Hanya yang waktunya masih di masa depan.
List<({int notificationId, DateTime at})> reminderSlots(
    int itemId, DateTime expiresAt, DateTime now) {
  final e = dateOnly(expiresAt);
  final out = <({int notificationId, DateTime at})>[];
  for (final (daysBefore, slot) in [(2, 1), (1, 2)]) {
    final at = DateTime(e.year, e.month, e.day - daysBefore, 8); // pukul 08:00
    if (at.isAfter(now)) out.add((notificationId: itemId * 10 + slot, at: at));
  }
  return out;
}

/// Minggu ke-1..4 dalam bulan (indeks 0..3): tanggal 1-7, 8-14, 15-21, 22-akhir.
int weekBucket(DateTime d) => ((d.day - 1) ~/ 7).clamp(0, 3);

/// Berat stok dalam gram. null = tidak diketahui (satuan tanpa kg_per_unit dan tanpa isian pengguna).
double? stockGrams(PantryItem p) => p.quantityKg == null ? null : p.quantityKg! * 1000;

enum RowStatus { enough, short, missing }

typedef RowMatch = ({RowStatus status, double? stockGrams, int? soonestDaysLeft});

/// Satu baris kartu (ingredientId != null). Kandidat = ingredientId + altIngredientIds.
/// Stok semua kandidat dijumlahkan. Berat stok atau takaran tidak diketahui => dianggap cukup.
RowMatch matchRow(RecipeIngredient r, List<PantryItem> active, DateTime now) {
  final ids = {r.ingredientId!, ...?r.altIngredientIds};
  final stock = active.where((p) => ids.contains(p.ingredientId)).toList();
  if (stock.isEmpty) {
    return (status: RowStatus.missing, stockGrams: 0, soonestDaysLeft: null);
  }
  final soonest = stock
      .map((p) => daysLeft(p.expiresAt, now))
      .reduce((a, b) => a < b ? a : b);
  final known = stock.every((p) => stockGrams(p) != null);
  final total = known ? stock.fold<double>(0, (s, p) => s + stockGrams(p)!) : null;
  final need = r.quantity; // gram
  final status = (total == null || need == null || total >= need)
      ? RowStatus.enough
      : RowStatus.short;
  return (status: status, stockGrams: total, soonestDaysLeft: soonest);
}

/// Pencocokan resep. Hanya baris kartu (ingredientId != null) yang dihitung.
/// available = jumlah baris berstatus cukup. soonestDaysLeft = stok terdekat kedaluwarsa
/// di antara baris yang punya stok (cukup atau kurang).
typedef RecipeMatch = ({int available, int total, int? soonestDaysLeft});

RecipeMatch matchRecipe(
    List<RecipeIngredient> rows, List<PantryItem> active, DateTime now) {
  final cards = rows.where((r) => r.ingredientId != null).toList();
  var available = 0;
  int? soonest;
  for (final r in cards) {
    final m = matchRow(r, active, now);
    if (m.status == RowStatus.missing) continue;
    final d = m.soonestDaysLeft!;
    if (soonest == null || d < soonest) soonest = d;
    if (m.status == RowStatus.enough) available++;
  }
  return (available: available, total: cards.length, soonestDaysLeft: soonest);
}

/// Resep "cocok" = semua baris kartunya berstatus cukup.
bool isFullMatch(RecipeMatch m) => m.total > 0 && m.available == m.total;

/// Rencana pengurangan stok untuk "Sudah Dimasak". Per baris kartu: ambil dari stok kandidat
/// berurutan expiresAt terdekat sampai takaran terpenuhi atau stok habis.
/// usedGrams null = seluruh item dipakai (berat atau takaran tidak diketahui, perilaku lama).
typedef CookStep = ({PantryItem item, double? usedGrams});

List<CookStep> planCooking(List<RecipeIngredient> rows, List<PantryItem> active) {
  final steps = <CookStep>[];
  for (final r in rows.where((r) => r.ingredientId != null)) {
    final ids = {r.ingredientId!, ...?r.altIngredientIds};
    final stock = active.where((p) => ids.contains(p.ingredientId)).toList()
      ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
    var need = r.quantity; // gram
    for (final p in stock) {
      final g = stockGrams(p);
      if (g == null || need == null) {
        steps.add((item: p, usedGrams: null));
        break;
      }
      final used = g < need ? g : need;
      steps.add((item: p, usedGrams: used));
      need -= used;
      if (need <= 0) break;
    }
  }
  return steps;
}
```
**Urutan daftar resep:** (1) resep yang memuat stok dengan `soonestDaysLeft` terkecil lebih dulu, resep tanpa stok sama sekali di akhir; (2) `available` terbanyak; (3) judul A–Z. Dalam tab "Bahan" di detail resep, urutan baris kartu: cukup (stok terdekat kedaluwarsa dulu), lalu stok kurang, lalu belum tersedia.

`co2eKg` dan `savedCo2eKg` memakai `null` sebagai tidak terhitung atau 0, sehingga data katalog yang belum terisi tidak membuat aplikasi error.

### 9.3 Status bahan (P0)
| Dari | Ke | Pemicu | Efek |
|---|---|---|---|
| active | cooked | Tombol "Sudah Dimasak" di S3 (satu bahan) atau di detail resep S6b (semua bahan yang cocok, lihat bawah) | Simpan `saved_idr` = `price_idr` (atau 0), `saved_co2e_kg` = `co2e_kg` (atau 0), `status_changed_at`. Batalkan notifikasi. Tampilkan S4 |
| active | wasted | Tombol "Buang Bahan" (dengan konfirmasi) | Simpan `status_changed_at`. Batalkan notifikasi. Penghematan tetap `null` |
| active | wasted | Otomatis: hari ini **lebih dari** `expires_at` + 1 hari | Sama seperti di atas. Dicek saat aplikasi dibuka dan saat kembali ke foreground |
| cooked / wasted | active | Tidak ada | Tidak didukung. Tombol "Edit Detail" tidak mengubah status |

Contoh: bahan kedaluwarsa 4 Nov. Pada 5 Nov masih `active` dan tampil merah ("Lewat 1 hari"). Pada 6 Nov otomatis `wasted`.

**"Sudah Dimasak" dari resep (v2.3):** `planCooking` (9.2) mengurangi stok sebesar takaran tiap baris kartu, dari stok kandidat (bahan utama dan penggantinya) dengan `expires_at` terdekat lebih dulu. Semua perubahan dalam **satu transaksi** SQLite (gagal berarti rollback).
- Stok terpakai **seluruhnya** (sisa 0 atau kurang, atau `usedGrams` null): baris itu langsung `cooked` utuh dengan `saved_idr` = `price_idr` (atau 0) dan `saved_co2e_kg` = `co2e_kg` (atau 0).
- Stok terpakai **sebagian**: baris **dipecah**. Baris asli tetap `active` dengan `quantity`, `quantity_kg`, `price_idr`, dan `co2e_kg` berkurang sebanding (harga dibulatkan ke rupiah). Baris baru berstatus `cooked` berisi bagian yang terpakai: `unit` sama dengan stok asli, `quantity` dan `quantity_kg` sebesar terpakai, `price_idr` dan `co2e_kg` sebanding, `saved_idr` dan `saved_co2e_kg` dihitung dari bagian itu, `purchased_at`, `expires_at`, dan lokasi simpan disalin, `status_changed_at` sekarang. Dengan begitu total di Beranda, S5, dan S13 tetap dihitung dari baris `cooked` tanpa perubahan rumus.
- Notifikasi (bagian 11): tidak ada jadwal untuk baris baru; jadwal baris yang habis dibatalkan; jadwal baris asli yang masih ada dihitung ulang.
- Tombol nonaktif bila tidak ada baris berstatus cukup atau kurang. Dialog konfirmasi: "Kurangi stok untuk {n} bahan?" dengan daftar nama dan gram yang dipakai, mis. "Dada Ayam, 500 gr". Apresiasi S4 menjumlahkan `saved_idr` dan `saved_co2e_kg` semua bagian yang terpakai.
- Batasan (catat di laporan): takaran resep adalah perkiraan untuk 2–3 porsi, dan satuan stok tanpa `kg_per_unit` tidak dapat dikurangi sebagian (seluruh stok dianggap terpakai).

### 9.4 Metrik halaman ringkasan (P0)
- Periode: **Bulan ini** (bulan kalender berjalan, default, label "Bulan ini (Nov 2026)") dan **Semua waktu**. Semua perhitungan memakai `status_changed_at` sebagai tanggal kejadian.
- **Diagram lingkaran (Akumulasi Foodwaste):** jumlah `cooked` dan `wasted` dengan `status_changed_at` dalam periode. Angka di tengah = `cooked ÷ (cooked + wasted)` dibulatkan ke persen. Legenda: "{n} Bahan Berhasil Dimasak", "{m} Bahan Terbuang". Bila keduanya 0: tampilkan "-" dan keadaan kosong.
- **Batang emisi:** jumlah `saved_co2e_kg` bahan `cooked`. "Bulan ini": 4 batang mingguan (`weekBucket`, label "Minggu 1" sampai "Minggu 4"). "Semua waktu": satu batang per bulan, maksimal 6 bulan terakhir yang memiliki data, urut dari yang lama.
- **Batang hemat rupiah (Akumulasi Biaya Dihemat):** sama dengan batang emisi tetapi jumlah `saved_idr`.
- Setiap batang menampilkan nilainya di atas batang. Sumbu Y mulai dari 0. Tanpa data: keadaan kosong, bukan grafik datar.
- **Total di Beranda:** jumlah `saved_co2e_kg` dan `saved_idr` bahan `cooked` pada bulan kalender berjalan (selalu bulan ini).
- **Rincian Bahan (S13):** bahan `cooked` dan `wasted` pada periode terpilih, terbaru dulu. Baris `cooked`: rupiah `saved_idr` dan karbon `saved_co2e_kg` (hijau). Baris `wasted`: "-Rp {price_idr}" dan karbon `co2e_kg` (merah). Nilai `null` tampil "-".
- Bila pembagi 0, tampilkan "-" bukan 0% atau error. Metrik "Efektivitas" di bagian 1.5 dipakai untuk laporan (pembaginya bahan yang dicatat pada periode). Aplikasi menampilkan persen donut.
```sql
-- donut
SELECT status, COUNT(*) AS c FROM pantry_items
WHERE user_id = ? AND status IN ('cooked','wasted') AND status_changed_at BETWEEN ? AND ?
GROUP BY status;

-- batang "Bulan ini" (kelompokkan di Dart dengan weekBucket, atau lewat CAST(strftime('%d', ...)))
SELECT status_changed_at, saved_idr, saved_co2e_kg FROM pantry_items
WHERE user_id = ? AND status = 'cooked' AND status_changed_at BETWEEN ? AND ?;

-- batang "Semua waktu"
SELECT strftime('%Y-%m', status_changed_at) AS ym,
       COALESCE(SUM(saved_idr),0), COALESCE(SUM(saved_co2e_kg),0)
FROM pantry_items WHERE user_id = ? AND status = 'cooked'
GROUP BY ym ORDER BY ym DESC LIMIT 6;
```
Batas periode memakai teks `yyyy-MM-01T00:00:00` sampai `yyyy-MM-{akhir}T23:59:59`.

### 9.5 Kasus tepi yang harus ditangani
- Daftar bahan kosong: tampilkan keadaan kosong dengan ajakan menambah bahan.
- Nama bahan ganda diperbolehkan (belanja berbeda hari).
- Nama bahan manual kosong atau hanya spasi: ditolak.
- Pengguna mengganti tanggal perangkat atau zona waktu: jadwal diperbarui ulang saat aplikasi dibuka.
- `expires_at` diubah: batalkan dan jadwalkan ulang notifikasi bahan itu.
- Bahan dihapus ("Hapus catatan"): batalkan notifikasinya dan hapus baris `notification_log` miliknya.
- Bahan dicatat sehari sebelum kedaluwarsa atau pada hari kedaluwarsa: tidak ada notifikasi untuk slot yang sudah lewat, tampilan tetap merah atau kuning.
- Sinkronisasi katalog terjadi saat pengguna sedang mengisi form tambah bahan: data form tidak berubah, daftar dropdown diperbarui setelah selesai.
- Item katalog yang dipakai `pantry_items` dihapus dari katalog: bahan pengguna tetap tampil (memakai salinan `name` dan `category_id`), pencocokan resep untuk bahan itu berhenti.
- Resep tanpa bahan utama (semua `ingredient_id` null): tidak pernah "cocok", tombol "Sudah Dimasak" nonaktif.
- Teks resep dan artikel panjang: layar harus dapat di-scroll.
- Satuan `pcs`, `ikat`, atau `bungkus` tanpa `kg_per_unit` dan tanpa isian berat: bahan tetap tersimpan, emisi "-", apresiasi tanpa angka karbon.
- Angka desimal: kolom jumlah menerima koma atau titik, disimpan sebagai titik.
- Cadangkan saat daftar bahan kosong: tombol nonaktif, server menolak dengan 422.
- Server mati atau offline saat "Cadangkan sekarang" atau "Pulihkan": snackbar, data lokal tidak berubah.
- Pemulihan gagal di tengah transaksi: rollback, data lokal tetap seperti semula. Setelah pemulihan sukses, hapus baris `notification_log` kind `expiry` milik pengguna itu (id bahan berubah) lalu jalankan `syncExpiryLog`.
- Dua perangkat memakai akun yang sama: cadangan terakhir menang (batasan, bagian 4.5).
- Sesi berakhir (401): fitur lokal tetap berjalan, hanya cadangkan, pulihkan, profil, dan ubah sandi yang menunggu "Masuk ulang".
- `syncExpiryLog` (dijalankan saat aplikasi dibuka): untuk setiap bahan `active` pengguna aktif dan tiap slot H-2 atau H-1 yang waktunya (pukul 08:00) sudah lewat, buat baris `notification_log` (kind `expiry`, `created_at` = waktu slot) bila belum ada. Judul dan isi memakai teks bagian 10.9. Saat Masuk atau Daftar pertama kali, buat satu baris `welcome` bila belum ada.

### 9.6 Aturan akun (P0)
- Pengguna aktif adalah `current_user_id` dari `app_meta`. **Semua** baca dan tulis `pantry_items` wajib memakai `WHERE user_id = ?`, termasuk daftar Beranda, ringkasan (9.4), penjadwalan ulang notifikasi, dan penanda `wasted` otomatis.
- Bahan baru otomatis diberi `user_id` pengguna aktif.
- **Keluar:** batalkan semua notifikasi terjadwal. Data lokal tidak dihapus.
- **Masuk:** batalkan sisa notifikasi lama, lalu jadwalkan ulang bahan `active` milik pengguna yang masuk.
- Ketukan notifikasi untuk bahan yang bukan milik pengguna aktif diperlakukan sebagai "tidak ditemukan".
- Cadangan dan pemulihan bersifat ganti semua per akun (bagian 4.5). Tidak ada penggabungan.

---

## 10. Layar dan Acceptance Criteria

Semua teks antarmuka berbahasa Indonesia. Referensi visual tiap layar ada di `figma/` (nama berkas sama dengan nama frame). **Bila Figma berbeda dari dokumen ini: warna, font, ukuran mengikuti `design.md`, perilaku dan teks mengikuti PRD.** Teks berbahasa Inggris atau Lorem Ipsum di Figma adalah penampung dan diganti sesuai bagian 10.9. Foto makanan di Figma (taco salad, burger, dll) hanyalah penampung desain.

### 10.1 Peta layar dan rute
| ID | Layar | Rute | Frame Figma | Prioritas |
|---|---|---|---|---|
| S0 | Splash | `/splash` | Splash Screen (2 frame) | P1 |
| S8 | Masuk | `/login` | 01_Login | P0 |
| S9 | Daftar | `/register` | 02_Register | P0 |
| S10 | Login Sukses | `/login-success` | 03_Login_Success | P1 |
| S16 | Lupa Sandi | `/forgot` | **belum ada di Figma** | P1 |
| S1 | Beranda (tab) | `/` | 04_Homepage_Standart, 05_Homepage_Expand | P0 |
| S11 | Notifikasi | `/notifications` | 06_Notifikasi | P0 |
| S18 | Detail Artikel | `/article/:id` | **belum ada di Figma** | P0 |
| S12 | Daftar Bahan Tersimpan | `/pantry` | 11_Daftar_Bahan_Tersimpan | P0 |
| S2 | Tambah Bahan (juga mode ubah) | `/add`, `/edit/:id` | 10_Tambah_Bahan, Card_pilih_* | P0 |
| S3 | Detail Bahan | `/item/:id` | 12_Detail_Bahan | P0 |
| S6 | Resep (tab) | `/recipes` | 06_Resep | P0 |
| S6b | Detail Resep (tab Bahan dan Cara Masak) | `/recipe/:id` | 07_Detail_Bahan_Resep, 08_Detail_Cara_Masak | P0 |
| S4 | Masak Sukses | `/cook-success` | 09_Masak_Sukses | P0 |
| S5 | Ringkasan Dampak (tab) | `/impact` | 13_..._Per_Bulan, 14_..._Semua_Waktu | P0 |
| S13 | Rincian Bahan | `/breakdown` | 15_Rincian_Bahan | P0 |
| S7 | Pengaturan (tab) | `/settings` | 16_Pengaturan | P0 |
| S14 | Profil Saya | `/profile` | 17_Profile | P1 |
| S15 | Ubah Kata Sandi | `/change-password` | **belum ada di Figma** | P1 |
| S17 | Kebijakan Privasi | `/privacy` | **belum ada di Figma** | P1 |

Navigasi bawah (4 tab + tombol tengah): **Beranda, Resep, [+], Ringkasan, Pengaturan**. Tombol + membuka S2 dari semua tab. Navigasi bawah hanya tampil di empat layar tab. Layar lain memakai title bar dengan tombol kembali. Layar tanpa Figma dibangun dengan komponen `design.md` dan mengikuti pola layar sejenis (S16 seperti S8, S15 seperti S14, S17 dan S18 halaman teks bergulir).

### 10.2 Token desain
Sumber kebenaran tampilan adalah `design.md` (warna, tipografi, bentuk, ikon, komponen). Ringkasannya:

| Token | Nilai |
|---|---|
| Warna utama | Primary 500 `#13783E`. Merah Danger 600 `#DB2E33`. Teks sekunder `#666666`. `ColorScheme` eksplisit, bukan `fromSeed` |
| Latar | Putih. Kartu Background 300 `#F3F3F3`. **Bukan krem** |
| Font | Poppins, di-bundle di aplikasi. Teks minimum 12 px |
| Status segar | Chip Success 100, teks Success 800, ikon centang |
| Status segera | Chip Warning 100, teks Warning 900, ikon jam |
| Status kritis | Chip Danger 100, teks Danger 700, ikon peringatan |
| Target sentuh | Minimal 48×48 dp |
| Status tidak hanya warna | Selalu sertakan ikon dan teks sisa hari |

### 10.3 S0 Splash dan S10 Login Sukses (P1)
**S0.** Frame 1: latar Primary 500 dengan logo, nama "habisin" (putih), pil "Dapur Hemat, Bumi Selamat", dan teks bawah "Aplikasi Pengingat Bahan & Resep Dapur" serta "v{versi aplikasi} • Offline-First Android". Setelah ±1 detik, latar memudar ke putih (frame 2): logo hijau, "Habisin", "Dapur Hemat, Bumi Selamat", "Habisin sebelum basi, masak tanpa sisa.", indikator kemajuan dan "Memuat data bahan dapur...". Pemuatan itu **nyata**: membuka database dan memuat seed katalog bila perlu. Total tidak lebih dari 3 detik di perangkat normal. Setelah selesai: sesi ada berarti ke Beranda, selain itu ke Masuk (layar Masuk muncul naik dari bawah). Animasi mengikuti `design.md` bagian 9.
**S10.** Layar penuh setelah Masuk atau Daftar berhasil: "Login Sukses", ikon segel centang, "Selamat!" dan kalimat bagian 10.9. Otomatis ke Beranda setelah 2 detik, ketukan di mana saja melewati.
**Acceptance:** instalasi baru tanpa internet membuka Splash lalu Masuk. Dengan sesi tersimpan membuka Splash lalu Beranda tanpa jaringan.

### 10.4 S8 Masuk, S9 Daftar, S16 Lupa Sandi
**S8 Masuk (P0).** Logo, judul "Login", kolom "Email/Nomor Telepon" dan "Kata Sandi" (tombol tampilkan atau sembunyikan), tautan "Lupa Sandi?" (ke S16), tombol "Masuk", tautan "Belum punya akun? Daftar sekarang". Tombol nonaktif dengan indikator selama permintaan berjalan. Gagal: 401 menampilkan pesan bagian 10.9, offline atau timeout menampilkan "Butuh koneksi internet untuk masuk." Berhasil: simpan token dan `current_user_id`, buat pesan sambutan, jadwalkan ulang notifikasi (9.6), ke S10 lalu Beranda (tawaran pemulihan bila akun belum punya bahan lokal dan server memiliki cadangan).
**S9 Daftar (P0).** Panah kembali, judul "Daftar Akun Baru", sub-judul "Yuk Mulai Selamatkan Bumi!", kolom Nama Lengkap, Nomor Telepon (awalan "+62" tetap), Email, Kata Sandi, Konfirmasi Kata Sandi, tombol "Daftar Akun", tautan "Sudah punya akun? Masuk di sini". Teks bantu bawah kata sandi: "Minimal 8 karakter, memuat huruf kecil, kapital, dan simbol." (Figma menulis "8-12", ikuti aturan 8–64 ini dan perbarui Figma.) Validasi klien sama dengan server (bagian 8.8). Berhasil (201): masuk otomatis, ke S10. Duplikat (422): "Email sudah terdaftar." atau "Nomor telepon sudah terdaftar."
**S16 Lupa Sandi (P1).** Langkah 1: kolom email, tombol "Kirim Kode". Langkah 2: kolom kode 6 digit, kata sandi baru, konfirmasi, tombol "Atur Ulang Kata Sandi", tautan "Kirim ulang kode" (aktif setelah hitung mundur 60 detik). Berhasil: kembali ke S8 dengan snackbar "Kata sandi diperbarui. Silakan masuk."
**Acceptance:** login benar (dengan email maupun no. telp) membuka Beranda. Login salah menampilkan pesan. Server mati menampilkan pesan tanpa crash. Setelah masuk, matikan WiFi, tutup lalu buka aplikasi: langsung ke Beranda. Daftar valid membuat akun. Email atau telp ganda ditolak. Kata sandi tanpa simbol ditolak. Kode reset salah ditolak, kode benar mengganti sandi dan sandi lama tidak lagi berlaku.

### 10.5 S1 Beranda, S11 Notifikasi, S18 Detail Artikel
**S1 Beranda (P0)** dapat di-scroll:
- Header: foto atau inisial pengguna, "Hai, {nama}!" dan "Selamat Datang Kembali", ikon lonceng (titik penanda bila ada notifikasi belum dibaca) menuju S11.
- Kartu hero (design.md 6.8): "Total Emisi Karbon Berhasil Dihemat" dengan angka kg CO₂e bulan ini, "Hemat Rp {x}", tombol teks "Lihat Detail" menuju S5. Tanpa data: "0 kg CO₂e" dan "Hemat Rp 0".
- "Bahan Hampir Kedaluwarsa" dengan tautan "Lihat Semua" (menuju S12), chip filter **Hari Ini, Besok, Lusa, Minggu Ini** (aturan `inFilter`, default Hari Ini), lalu kartu bahan (design.md 6.4) urut `expires_at` terdekat. Ketukan kartu membuka S3. Keadaan kosong: "Belum ada bahan. Ketuk + untuk mencatat belanjaanmu." atau, bila ada bahan tetapi tidak untuk filter itu, "Tidak ada bahan untuk filter ini."
- "Artikel": 5 artikel dari katalog (gambar, judul, ringkasan dua baris, tanggal), ketukan membuka S18.
- Banner bila izin notifikasi ditolak (bagian 11.4).
**S11 Notifikasi (P0).** Title bar "Notifikasi", daftar `notification_log` pengguna aktif, terbaru dulu, dengan penanda belum dibaca. Tombol bawah "Tandai Sudah Dibaca" menandai semua. Ketukan baris `expiry` membuka S3 bahan itu (bila bahan tidak ada: snackbar "Bahan tidak ditemukan"). Keadaan kosong: "Belum ada notifikasi."
**S18 Detail Artikel (P0).** Gambar, judul, tanggal, isi (paragraf dipisah baris kosong), dan "Sumber: {source_name}" (teks, boleh dapat diketuk membuka `source_url`).
**Acceptance:** dengan 3 bahan berbeda tanggal, filter dan urutan benar. Total hero berubah segera setelah "Sudah dimasak". Lonceng menandai notifikasi belum dibaca dan hilang setelah "Tandai Sudah Dibaca". Layar dapat di-scroll sampai artikel terakhir.

### 10.6 S12 Daftar Bahan, S2 Tambah Bahan, S3 Detail Bahan
**S12 Daftar Bahan Tersimpan (P0).** Title bar "Daftar Bahan Makanan". Semua bahan `active`, urut `expires_at` terdekat. Kartu: gambar atau emoji **kategori** (pengguna tidak dapat mengunggah gambar bahan), nama, lokasi simpan dan jumlah dengan satuan, chip status (ikon + teks `daysLeftLabel`, warna `freshStatus`). Tombol tertambat "Tambah Item +" menuju S2. Keadaan kosong seperti S1.
**S2 Tambah Bahan (P0).** Title bar "Tambah Bahan Makanan". Urutan kolom dan aturan isian di bagian 9.1:
1. Kategori (dropdown, tiap opsi berikon atau gambar kategori, dapat di-scroll).
2. Nama Bahan (dropdown berpencarian: ketik untuk menyaring, ketuk saran untuk memilih, "Lainnya" untuk bahan manual).
3. Jenis Penyimpanan: tiga pilihan **Suhu Ruang** (`pantry`), **Chiller** (`fridge`), **Freezer** (`freezer`). Pilihan terpilih berlatar Primary 500 dengan teks putih.
4. Tanggal Beli (pemilih tanggal). 5. Perkiraan Tanggal Kedaluwarsa (terisi otomatis, dapat diubah lewat kalender).
6. Jumlah (pencacah − dan +, dapat diketik) dan pemilih satuan (hanya satuan yang valid untuk bahan itu, bagian 9.1), dengan keterangan "≈ {n} kg (perkiraan)" di bawahnya.
7. Harga Beli (rupiah). 8. Estimasi Emisi Karbon (hanya baca, otomatis).
Tombol "Simpan" tertambat di bawah. Setelah simpan: kembali ke layar asal dan snackbar "{nama} aman sampai {hari}. Kami ingatkan H-2." Pertama kali menyimpan: dialog penjelasan lalu permintaan izin notifikasi (11.4). **Mode ubah** (`/edit/:id`): isian terisi, kategori dan nama terkunci, ada tautan teks "Hapus catatan" (dialog konfirmasi).
**Acceptance:** memilih Kategori Sayuran lalu "Bayam" mengisi penyimpanan dan tanggal kedaluwarsa otomatis. Mengetik "Bayam" lengkap (huruf besar atau kecil) memilih bahan katalog tanpa mengetuk saran. Memilih Suhu Ruang, Chiller, atau Freezer **selalu** menghasilkan tanggal kedaluwarsa terisi. Memasukkan 2 ikat Kangkung menampilkan "≈ 0,5 kg (perkiraan)" dan emisi "≈ 0,27 kg CO₂e" (0,5 × 0,53) tanpa pengguna menimbang atau mengisi apa pun. Mengetik "Daging Giling" lengkap memilih bahan katalog, bukan bahan manual. Tanggal kedaluwarsa sebelum tanggal beli ditolak. Notifikasi terjadwal setelah simpan.
**S3 Detail Bahan (P0).**
- Kartu atas: gambar atau emoji kategori, nama, jumlah dengan satuan, harga, chip status.
- "Informasi Penyimpanan": Lokasi Simpan, Tanggal Beli, Tanggal Kedaluwarsa (dengan sisa hari), Potensi Emisi Karbon (`co2e_kg`, "-" bila null, dengan keterangan "Estimasi").
- "Inspirasi Masak Dari {nama}": daftar resep yang memuat bahan ini sebagai bahan utama (`recipe_ingredients.ingredient_id`) atau pengganti (`alt_ingredient_ids`), maksimal 5, tergulir ke samping. Kartu: gambar atau penampung, judul, "{n} Bahan Tersedia", durasi. Ketukan membuka S6b.
- **Tombol (tata letak persis Figma 12_Detail_Bahan):** baris pertama "Sudah Dimasak" (Primer, lebar penuh, tinggi sedang), baris kedua dua tombol **sejajar sama lebar**: "Edit Detail" (Sekunder, kiri) dan "Buang Bahan" (Bahaya, kanan), tinggi sedang (44). Ketiga tombol berada **di dalam konten yang di-scroll**, tepat di bawah bagian "Inspirasi Masak", bukan panel tertambat yang menutupi layar. Seluruh bagian "Inspirasi Masak" harus terlihat penuh saat di-scroll. "Edit Detail" menuju S2 mode ubah, "Buang Bahan" membuka dialog konfirmasi dan mengubah status ke `wasted`.
- Bahan berstatus selain `active`: tombol aksi disembunyikan, tampilkan status dan tanggal perubahan.
**Acceptance:** "Sudah Dimasak" mengubah status, menyimpan `saved_*`, membatalkan notifikasi, dan membuka S4.

### 10.7 S6 Resep, S6b Detail Resep, S4 Masak Sukses
**S6 Resep (P0).** Title bar "Inspirasi Resep" dengan ikon cari. Chip filter: "Semua" dan satu chip per kategori katalog. Ikon cari membuka kolom pencarian (judul atau nama bahan). Banner "Wah, ada {n} resep cocok untuk stokmu!" (n = jumlah resep `isFullMatch`, disembunyikan bila 0). Grid dua kolom kartu resep (design.md 6.20): foto atau penampung, judul, "{n} Bahan Tersedia", durasi. Urutan mengikuti bagian 9.2.
**S6b Detail Resep (P0).** Gambar atas, judul, durasi, ringkasan (teks terlipat dengan "View More" diganti "Selengkapnya"), pemilih segmen **Bahan | Cara Masak**.
- Tab Bahan (v2.3): **hanya baris kartu** (`ingredient_id` terisi), bukan bumbu. Tiap kartu: gambar kategori bahan itu, nama (bila ada stok kandidat, nama bahan yang stoknya terdekat kedaluwarsa, mis. "Paha Ayam"; bila tidak ada, nama baris resep, mis. "Dada ayam atau paha ayam"), baris kedua lokasi simpan dan jumlah total stok kandidat (satuan seperti di S12) atau teks "Belum Tersedia", dan penanda di kanan: **cukup** = lingkaran centang hijau; **stok kurang** = label kuning "Stok kurang" (menggantikan centang dan silang); **belum tersedia** = lingkaran silang merah. Takaran **tidak** ditulis di kartu. Urutan: cukup (terdekat kedaluwarsa dulu), stok kurang, belum tersedia.
- **Ketuk kartu (rute saja):** kartu yang punya stok membuka S3 (Detail Bahan) dengan `push` ke rute S3 yang sudah ada, untuk stok dengan `expires_at` terdekat di antara kandidat (bahan utama dan penggantinya). Kartu **belum tersedia** tidak dapat diketuk (tanpa efek ketuk). Saat kembali ke S6b, status semua baris dihitung ulang (stok dapat berubah, terhapus, atau dimasak di S3). Tidak ada perubahan pada S3.
- **Selengkapnya** (di bawah gambar dan judul): membuka ringkasan penuh dan blok **"Bahan dan takaran"**, satu baris per bahan resep, **semua** baris (kartu dan teks), format "nama, jumlah satuan", mis. "Dada ayam atau paha ayam, 500 gr" dan "Bawang putih, 3 siung". Angka bulat tanpa desimal, 0,5 ditulis "½", 0,25 ditulis "¼", selain itu maksimal dua desimal dengan koma. Daftar dibuat dari data baris yang sama dengan hitungan stok.
- Tab Cara Masak: langkah bernomor, satu baris `steps_text` = satu langkah, mudah dibaca dan dapat di-scroll.
- Tombol tertambat "Sudah Dimasak" (aturan 9.3, nonaktif bila tidak ada baris berstatus cukup atau kurang).
**S4 Masak Sukses (P0).** Layar penuh: "Luar Biasa!", ikon segel centang, "Selamat!", kalimat apresiasi bagian 10.9 dengan Rp dan kg CO₂e, "*estimasi emisi", tombol "Tutup" (kembali ke layar asal, atau ke S12 bila bahan asal sudah tidak aktif). Bila Rp dan karbon bernilai 0 karena data belum terisi: "Mantap, bahan terselamatkan!" tanpa angka 0. Bila hanya salah satu yang terhitung, tampilkan yang terhitung saja.
**Acceptance (v2.3):** dengan stok Dada Ayam 800 gr, kartu Ayam Tumis Kecap bercentang hijau dan menampilkan lokasi dan "800 gr"; dengan stok hanya Paha Ayam 300 gr, kartu bercentang dan bernama Paha Ayam; dengan stok 200 gr kartu menampilkan label "Stok kurang" tanpa centang atau silang; tanpa stok, kartu menampilkan "Belum Tersedia" dan silang merah. "N Bahan Tersedia" hanya menghitung baris cukup. Bumbu tidak pernah tampil sebagai kartu. "Sudah Dimasak" untuk Ayam Tumis Kecap dengan stok Dada Ayam 800 gr menyisakan satu baris active 300 gr dan menambah satu baris cooked 500 gr, dan total di Beranda naik sebanding.

### 10.8 S5 Ringkasan Dampak dan S13 Rincian Bahan (P0)
**S5.** Title bar "Ringkasan Dampak". Pemilih segmen "Bulan ini (Nov 2026)" | "Semua Waktu". Tiga kartu dengan tautan "Lihat Rincian" ke S13 (periode ikut terbawa): (1) **Akumulasi Foodwaste** diagram lingkaran dengan persen di tengah dan dua legenda, (2) **Akumulasi Emisi Karbon** grafik batang, (3) **Akumulasi Biaya Dihemat** grafik batang. Definisi data di bagian 9.4. Grafik memakai `fl_chart`, warna dan label mengikuti `design.md` 6.17.
**S13 Rincian Bahan.** Title bar "Rincian Bahan". Baris: gambar atau emoji kategori, nama, jumlah dengan satuan, nilai rupiah, nilai karbon, dan lencana "Sudah Dimasak" (hijau, ikon centang) atau "Terbuang" (merah, ikon peringatan). Definisi di 9.4. Keadaan kosong: "Belum ada bahan yang selesai pada periode ini."
**Acceptance:** dengan 2 `cooked` dan 1 `wasted` pada bulan ini, lingkaran menunjukkan 67% dan legenda "2 Bahan Berhasil Dimasak" dan "1 Bahan Terbuang". Jumlah batang emisi dan rupiah sama dengan penjumlahan S13. "Semua Waktu" menampilkan batang per bulan.

### 10.9 Teks antarmuka kunci
| Konteks | Teks |
|---|---|
| Notifikasi H-2, judul | "{nama} hampir kedaluwarsa" |
| Notifikasi H-2, isi | "Tinggal 2 hari lagi. Yuk dimasak hari ini." |
| Notifikasi H-1, isi | "Besok kedaluwarsa. Ketuk untuk lihat bahan tersimpan." |
| Pesan sambutan (S11) | Judul "Selamat datang di Habisin!", isi "Catat bahan belanjamu dan kami ingatkan sebelum kedaluwarsa." |
| Izin ditolak | "Notifikasi dimatikan, pengingat tidak akan muncul." + tombol "Buka pengaturan" |
| Sinkron berhasil | "Katalog diperbarui." |
| Sinkron gagal | "Tidak bisa terhubung ke server. Katalog lokal tetap dipakai." |
| Hapus catatan bahan | "Hapus {nama}? Tindakan ini tidak bisa dibatalkan." |
| Buang bahan | "Tandai {nama} sebagai terbuang?" |
| Sudah dimasak dari resep | "Tandai {n} bahan sebagai sudah dimasak?" |
| Banner resep | "Wah, ada {n} resep cocok untuk stokmu!" |
| Masuk gagal | "Email/No. telepon atau kata sandi salah." |
| Masuk, daftar, lupa sandi, ubah sandi, atau simpan profil tanpa koneksi | "Butuh koneksi internet untuk masuk." (daftar dan masuk). Untuk lainnya: "Butuh koneksi internet." |
| Email atau telp ganda | "Email sudah terdaftar." / "Nomor telepon sudah terdaftar." |
| Validasi kolom | "Email tidak valid." / "Nomor telepon tidak valid." / "Kata sandi minimal 8 karakter, memuat huruf kecil, kapital, dan simbol." / "Konfirmasi kata sandi tidak sama." |
| Login sukses (S10) | "Login Sukses" / "Selamat!" / "Kamu kini menjadi salah satu pahlawan yang mengurangi food waste." |
| Masak sukses (S4) | "Luar Biasa!" / "Selamat!" / "Kamu sudah mengurangi foodwaste dan menghemat biaya sebesar Rp {x} dan mencegah ~{y} kg CO₂e* emisi karbon" / "*estimasi emisi" / tombol "Tutup" |
| Masak sukses tanpa angka | "Mantap, bahan terselamatkan!" |
| Lupa sandi | "Jika email terdaftar, kode telah dikirim." / "Kode salah atau sudah kedaluwarsa." / "Kata sandi diperbarui. Silakan masuk." |
| Ubah sandi | "Kata sandi saat ini salah." / "Kata sandi diperbarui." |
| Foto profil | "Memperbarui foto membutuhkan koneksi internet." (teks bantu tetap) / "Nyalakan koneksi internet untuk memperbarui foto." (saat gagal) |
| Profil disimpan | "Profil diperbarui." / "Butuh koneksi internet untuk menyimpan profil." |
| Konfirmasi keluar | "Keluar? Data di HP ini tetap tersimpan dan pengingat akun ini dimatikan." |
| Cadangan berhasil | "Cadangan berhasil. {n} bahan tersimpan." |
| Cadangan gagal | "Cadangan gagal, coba lagi." |
| Konfirmasi cadangkan | "Cadangan sebelumnya ({tanggal}) akan diganti." |
| Konfirmasi pulihkan | "Data di HP ini ({n} bahan) akan diganti dengan cadangan {tanggal} ({m} bahan)." |
| Tawaran pulihkan setelah masuk | "Ditemukan cadangan tanggal {tanggal} ({m} bahan). Pulihkan sekarang?" |
| Sesi berakhir | "Sesi berakhir. Masuk ulang untuk mencadangkan data." |
| Keadaan kosong lainnya | "Belum ada notifikasi." / "Belum ada bahan yang selesai pada periode ini." |
| Ganti teks Inggris di Figma | "Change Photo" menjadi "Ubah Foto", "Change Password" menjadi "Ubah Kata Sandi", "Log Out" menjadi "Keluar", "View More" menjadi "Selengkapnya", "Congratulations..." menjadi kalimat Login sukses di atas |

Format rupiah: `NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0)`. Karbon: 1–2 desimal, koma sebagai pemisah desimal.

### 10.10 S7 Pengaturan, S14 Profil, S15 Ubah Kata Sandi, S17 Kebijakan Privasi
**S7 Pengaturan (P0).** Seksi mengikuti Figma, ditambah yang belum ada di Figma (**perlu ditambahkan ke desain**):
- **Umum:** "Notifikasi" (saklar; mati membatalkan semua notifikasi terjadwal dan menyimpan `notif_enabled = '0'`, hidup meminta izin bila perlu lalu menjadwalkan ulang), "Bahasa: Bahasa Indonesia" (informasi, tanpa pilihan).
- **Akun dan Privasi:** "Profil Saya" (S14), "Ubah Kata Sandi" (S15). Bila sesi berakhir (401): "Sesi berakhir. Masuk ulang untuk mencadangkan data." dan tombol "Masuk ulang".
- **Data (baru):** "Cadangkan sekarang" (nonaktif bila belum ada bahan), "Pulihkan dari cadangan", teks "Cadangan terakhir: {tanggal jam}" atau "Belum pernah", "Sinkronkan katalog" dengan "Terakhir: {tanggal jam}" dan versi katalog. Dialog konfirmasi mengikuti bagian 4.5.
- **Pengembangan (baru):** kolom "Alamat server" (`api_base_url`, default `http://10.0.2.2:8000/api`), status izin notifikasi dengan tombol memintanya, "Tes notifikasi" (P1: menampilkan notifikasi contoh dengan bahan nyata terbaru, atau pesan bila belum ada bahan).
- **Tentang Aplikasi:** "Versi Aplikasi" (dibaca dari `pubspec.yaml`, bukan teks tetap), "Kebijakan Privasi" (S17).
- Tombol merah "Keluar" (dialog konfirmasi).
**S14 Profil Saya (P1).** Foto bulat (atau inisial), tombol "Ubah Foto" dan teks bantu bagian 4.6, kolom Nama Lengkap, Email, No. Telepon (awalan +62), tombol "Simpan" dan "Batalkan". Kolom kata sandi di Figma **dipindah** ke S15 (perbarui Figma). Simpan memanggil `PUT /api/profile` (dan unggah foto bila diganti), butuh internet.
**S15 Ubah Kata Sandi (P1).** Kolom Kata Sandi Saat Ini, Kata Sandi Baru, Konfirmasi, tombol "Simpan".
**S17 Kebijakan Privasi (P1).** Halaman teks statis. Isi draf (`TODO_VERIFY`, ditinjau pemilik produk): data bahan disimpan di perangkat, dikirim ke server hanya saat "Cadangkan sekarang"; email, no. telp, dan foto dipakai hanya untuk akun; data tidak dijual atau dibagikan; cara meminta penghapusan akun.
**Acceptance:** setelah "Cadangkan sekarang", tabel `pantry_items` di MySQL berisi baris milik akun itu. Setelah data aplikasi dihapus lalu Masuk lagi, tawaran "Pulihkan" muncul dan daftar bahan kembali sama. "Keluar" membuat notifikasi terjadwal akun itu tidak muncul lagi. Saklar Notifikasi mati membuat tidak ada notifikasi baru. Ubah foto tanpa internet menampilkan pesan dan foto lama tetap.

### 10.11 Tipe data kolom input
| Kolom | Tipe dan aturan di Flutter | Tipe penyimpanan |
|---|---|---|
| Nama lengkap | teks, `TextInputType.name`, trim, 2–100 | `string(100)` |
| No. telp | hanya digit, `TextInputType.phone`, awalan "+62" tetap, 8–13 digit setelah awalan | `string(16)` `+62...` |
| Email | `TextInputType.emailAddress`, huruf kecil, maks 150 | `string(150)` |
| Kata sandi | tersamar, 8–64 karakter, huruf kecil, kapital, simbol | hash |
| Kode reset | hanya digit, tepat 6 | teks (hash di server) |
| Nama bahan | teks, trim, 1–150, tidak boleh hanya spasi | `string(150)` |
| Kategori, penyimpanan, satuan | pilihan tertutup | id atau enum |
| Tanggal beli dan kedaluwarsa | pemilih tanggal (kolom hanya baca) | `date` / teks `yyyy-MM-dd` |
| Jumlah | desimal, `numberWithOptions(decimal: true)`, koma atau titik, > 0, maks 9999,999, 3 desimal | `decimal(8,3)` / `REAL` |
| Harga beli | bilangan bulat rupiah ≥ 0, hanya digit, tampil dengan pemisah ribuan, awalan "Rp" | `unsignedInteger` / `INTEGER` |
| Estimasi emisi | hanya baca, otomatis | `decimal(10,3)` / `REAL` |
| Foto profil | jpg atau png, diperkecil, maks 2 MB | berkas di disk `public` |

---

## 11. Notifikasi Lokal

### 11.1 Aturan
- Jadwal: pukul 08:00 waktu setempat pada H-2 dan H-1 dari `expires_at`, lewat `reminderSlots` (bagian 9.2). Slot yang sudah lewat dilewati.
- ID notifikasi: `item_id × 10 + 1` (H-2) dan `item_id × 10 + 2` (H-1).
- Payload: `pantry_item:{id}`. Ketukan notifikasi membuka Daftar Bahan Tersimpan (S12, rute `/pantry`).
- Pembatalan: saat status berubah, bahan dihapus, atau `expires_at` diubah.
- Penjadwalan ulang seluruh bahan `active` **milik pengguna aktif** setiap aplikasi dibuka (pengaman).
- **Mode penjadwalan inexact** (tanpa izin exact alarm). Pengingat harian tidak membutuhkan ketepatan detik. Konsekuensi: notifikasi dapat terlambat beberapa menit.
- Channel: id `expiry_reminders`, nama "Pengingat kedaluwarsa", importance tinggi.
- Penjadwalan hanya berjalan bila saklar Notifikasi di Pengaturan aktif (`app_meta.notif_enabled`, default `1`). Saklar mati: `cancelAll`. Saklar hidup: minta izin bila perlu lalu jadwalkan ulang.
- Riwayat untuk layar Notifikasi (S11) dibuat lewat `syncExpiryLog` (bagian 9.5) saat aplikasi dibuka, bukan dari callback notifikasi.
- Keluar akun: batalkan semua notifikasi terjadwal (`cancelAll`). Masuk akun: jadwalkan ulang bahan `active` milik akun itu. Setelah pemulihan cadangan: batalkan jadwal lama lalu jadwalkan ulang.

### 11.2 Kerangka kode (sesuaikan dengan versi plugin terpasang)
```dart
final _plugin = FlutterLocalNotificationsPlugin();

Future<void> init(void Function(String? payload) onTap) async {
  tz_data.initializeTimeZones();
  // Atur tz.local ke zona perangkat lewat flutter_timezone.
  // Tipe kembalian flutter_timezone berbeda antar versi, cek dokumentasinya.
  // Cadangan: tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  await _plugin.initialize(
    const InitializationSettings(android: android),
    onDidReceiveNotificationResponse: (r) => onTap(r.payload),
  );

  // Aplikasi dibuka dari keadaan tertutup lewat ketukan notifikasi:
  final launch = await _plugin.getNotificationAppLaunchDetails();
  if (launch?.didNotificationLaunchApp ?? false) {
    onTap(launch!.notificationResponse?.payload);
  }
}

Future<bool> requestPermission() async {
  final android = _plugin.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();
  return await android?.requestNotificationsPermission() ?? false;
}

Future<void> scheduleFor(PantryItem item, DateTime now) async {
  await cancelFor(item.id);
  for (final s in reminderSlots(item.id, item.expiresAt, now)) {
    await _plugin.zonedSchedule(
      s.notificationId,
      '${item.name} hampir kedaluwarsa',
      s.notificationId % 10 == 1
          ? 'Tinggal 2 hari lagi. Yuk dimasak hari ini.'
          : 'Besok kedaluwarsa. Ketuk untuk lihat bahan tersimpan.',
      tz.TZDateTime.from(s.at, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'expiry_reminders', 'Pengingat kedaluwarsa',
          importance: Importance.high, priority: Priority.high),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'pantry_item:${item.id}',
      // Parameter wajib dapat berbeda antar versi plugin. Ikuti versi terpasang.
    );
  }
}

Future<void> cancelFor(int itemId) async {
  await _plugin.cancel(itemId * 10 + 1);
  await _plugin.cancel(itemId * 10 + 2);
}
```
Penanganan ketukan: abaikan isi payload dan arahkan ke `router.go('/pantry')`. Ketukan dari keadaan tertutup baru boleh dinavigasi **setelah** router dan database siap. Bila tidak ada sesi, arahkan ke Masuk.

### 11.3 AndroidManifest (ringkas)
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>

<application ... android:usesCleartextTraffic="true"> <!-- HANYA build debug -->
  <receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
  <receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
      <action android:name="android.intent.action.BOOT_COMPLETED"/>
      <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
      <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
      <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
  </receiver>
</application>
```
Plugin ini juga memerlukan pengaturan Gradle (misalnya core library desugaring). **Ikuti README plugin versi terpasang**, karena syaratnya berubah antar versi. `usesCleartextTraffic` dipasang di `src/debug/AndroidManifest.xml` agar tidak ikut build rilis.

### 11.4 Alur izin
1. Saat pertama kali pengguna menyimpan bahan, tampilkan dialog penjelasan ("Aktifkan notifikasi agar kami bisa mengingatkan sebelum bahan kedaluwarsa"), lalu panggil `requestPermission()`.
2. Jika ditolak: tampilkan banner di Beranda dan di Pengaturan dengan tombol menuju pengaturan aplikasi. Jangan menahan pengguna menyimpan bahan.
3. Jadwal tetap dibuat walau izin ditolak, agar langsung bekerja bila izin diaktifkan nanti.

### 11.5 Batasan yang diketahui
Pada sebagian perangkat dengan penghemat baterai agresif, notifikasi terjadwal dapat tertunda atau tidak muncul. Catat ini di laporan sebagai batasan, dan tampilkan tombol "Tes notifikasi" saat demo.

---

## 12. Non-functional Teknis

| Aspek | Syarat |
|---|---|
| Platform | Android, `minSdk` 26 |
| Kinerja | Aplikasi terbuka ≤ 2 detik (target) dan lancar dengan 300 bahan |
| Offline | Setelah masuk pertama kali, semua fitur harian (termasuk resep, pencocokan stok, ringkasan, notifikasi) berjalan tanpa internet. Daftar, masuk, lupa sandi, ubah sandi, profil dan foto, cadangkan, pulihkan, dan sinkronisasi katalog membutuhkan server |
| Responsif | Operasi database asinkron, tidak memblokir UI. Daftar memakai `ListView.builder` |
| Ketahanan | Tidak crash saat server mati, JSON rusak, atau data katalog `null` |
| Keamanan | `X-API-KEY` dan kredensial hanya di `.env`. Password di-hash (bcrypt bawaan Laravel), kode reset di-hash dan berlaku 15 menit, token sesi di `flutter_secure_storage`. Data bahan dikirim ke server hanya saat pengguna menekan "Cadangkan sekarang". Foto profil maks 2 MB (jpg atau png). Pada pengembangan lalu lintas memakai HTTP (hanya build debug). Penggunaan nyata wajib HTTPS |
| Aksesibilitas dasar | Teks cukup kontras, target sentuh 48 dp, status tidak hanya warna |
| Lokalisasi | Bahasa Indonesia, format `id_ID` |
| Kualitas kode | `flutter analyze` tanpa peringatan. Nama berbahasa Inggris. Komentar singkat berbahasa Indonesia |

---

## 13. Lingkungan Pengembangan (Laragon)

### 13.1 Laravel
```bash
composer create-project laravel/laravel habisin-api
cd habisin-api
php artisan install:api            # Laravel 11+, memasang Sanctum (dipakai untuk login)
# buat database di MySQL Laragon, mis. 'habisin'
```
`.env`:
```
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=habisin
DB_USERNAME=root
DB_PASSWORD=          # default Laragon kosong, hanya untuk pengembangan
HABISIN_API_KEY=ganti-dengan-string-acak-panjang
MAIL_MAILER=log          # kode reset sandi tampil di storage/logs/laravel.log. Untuk demo email sungguhan pakai Mailtrap
MAIL_FROM_ADDRESS=no-reply@habisin.test
MAIL_FROM_NAME=Habisin
```
```bash
php artisan migrate:fresh --seed
php artisan storage:link           # agar foto profil dapat diakses
php artisan serve --host=0.0.0.0 --port=8000
```
Gunakan `php artisan serve`, bukan alamat virtual host seperti `habisin.test`, karena emulator tidak dapat membuka alamat itu.

### 13.2 Koneksi dari aplikasi
| Perangkat | `api_base_url` |
|---|---|
| Emulator Android | `http://10.0.2.2:8000/api` |
| HP fisik (satu WiFi dengan laptop) | `http://<IP-laptop>:8000/api` (cek dengan `ipconfig`) |

Izinkan port 8000 di Windows Firewall untuk jaringan privat. Pastikan `Accept: application/json` dikirim `dio` agar error Laravel berupa JSON.

### 13.3 Flutter
```bash
flutter create --org com.example --platforms=android habisin   # ganti org sesuai kebutuhan
cd habisin
flutter pub add flutter_riverpod go_router sqflite path dio intl timezone flutter_timezone flutter_local_notifications flutter_secure_storage fl_chart image_picker path_provider
flutter analyze
flutter run
flutter build apk --release        # APK untuk demo
```
Tambahkan `assets/seed/catalog.json` ke `pubspec.yaml` pada bagian `flutter: assets:`. Daftarkan juga font Poppins (Regular, Medium, SemiBold, Bold) di bagian `flutter: fonts:` dengan berkas di `assets/fonts/`.

---

## 14. Rencana Pengerjaan

Mengikuti timeline PRD produk. Tanggal di bawah berasal dari v2.1. **Geser sesuai tanggal mulai pengerjaan yang sebenarnya.** Setiap fase punya Definition of Done (DoD).

### Fase 0: Menyiapkan aset (sebelum Fase 1)
- [ ] Ekspor PNG semua layar Figma ke `figma/` (nama berkas = nama frame), logo ke `assets/images/logo.png`
- [ ] Font Poppins (Regular, Medium, SemiBold, Bold) ke `assets/fonts/`
- [ ] Gambar kategori (opsional), foto resep, gambar artikel ke `assets/images/...` (boleh menyusul, aplikasi memakai penampung)
- [ ] `catalog.seed.json` v2.2 (bagian 7) tersedia. Bagian yang masih `null` boleh menyusul sebelum demo
- [ ] Figma diperbarui: layar Lupa Sandi, Ubah Kata Sandi, Detail Artikel, Kebijakan Privasi (opsional, bagian 10.1), baris Data di Pengaturan, S14 tanpa kolom sandi, teks Inggris diganti (10.9)

**DoD:** folder `figma/`, font, logo, dan seed v2.2 siap dipakai agen.

### Fase 1: Fondasi (Minggu 1, 30 Okt – 5 Nov 2026)
- [ ] Proyek Flutter dibuat, struktur folder bagian 5, tema dari `design.md` (`app_colors`, `app_text_styles`, `app_theme`, font Poppins di-bundle), router dengan rute bagian 10.1, navigasi bawah 4 tab dengan tombol tengah (kerangka)
- [ ] Skema SQLite bagian 6.3 (termasuk `user_id` dan `notification_log`) dan pemuatan `catalog.seed.json` saat pertama dibuka
- [ ] Model dan `catalog_repository`, `pantry_repository` dasar
- [ ] S1, S12, dan S3 kerangka menampilkan data dari SQLite (sementara memakai pengguna uji dengan `user_id` tetap, diganti sesi sungguhan di Fase 2)
- [ ] Proyek Laravel, koneksi MySQL, migrasi bagian 6.1, `CatalogSeeder`. `DatabaseSeeder` hanya memanggil `CatalogSeeder`
- [ ] Flowchart dan purwarupa direvisi sesuai alur bagian 1.6

**DoD:** aplikasi berjalan di emulator tanpa server dan menampilkan katalog bawaan. `migrate:fresh --seed` berhasil dan membuat semua tabel bagian 6.1.

### Fase 2: Backend, Autentikasi, dan Sinkronisasi (Minggu 2, 6 – 12 Nov 2026)
- [ ] Endpoint katalog (enam resource), CRUD, validasi, `ApiKeyMiddleware`, `catalog_meta.version`
- [ ] Autentikasi Sanctum: register, login (email atau no. telp), logout, me, dengan pembatasan laju (bagian 8.8)
- [ ] Endpoint cadangan `GET` dan `PUT /api/pantry` (sisi server)
- [ ] (P1) lupa sandi, ubah sandi, profil, foto profil di server (`ResetCodeMail`, `storage:link`)
- [ ] `ApiClient` dengan interceptor token, `auth_repository`, redirect sesi di `go_router`
- [ ] S0 Splash, S8 Masuk, S9 Daftar, S10 Login Sukses, `catalog_sync_service`, S7 Pengaturan (akun, Keluar, sinkron, `api_base_url`, saklar notifikasi)
- [ ] (P1) S16 Lupa Sandi, S14 Profil, S15 Ubah Kata Sandi
- [ ] Uji manual semua endpoint dengan Postman atau curl (bagian 8.7 dan 8.9)

**DoD:** mengubah bahan lewat `PUT` lalu menekan "Sinkronkan" membuat perubahan muncul di aplikasi. Server mati tidak membuat aplikasi error. Daftar, tutup aplikasi, matikan WiFi, buka lagi: langsung ke Beranda. Keluar mengembalikan ke Masuk.

### Fase 3: Fitur Inti dan Pengingat (Minggu 3, 13 – 19 Nov 2026)
- [ ] S2 form bertahap lengkap (bagian 9.1 dan 10.6): dropdown kategori dan nama, penyimpanan, tanggal, jumlah dan satuan, harga, emisi otomatis, mode ubah
- [ ] `calc.dart` (bagian 9.2) lengkap dan penerapan nilai default
- [ ] `notification_service`, alur izin, saklar notifikasi, penjadwalan H-2 dan H-1, ketukan membuka S12
- [ ] Penjadwalan ulang saat aplikasi dibuka, pembatalan saat status berubah
- [ ] S1 Beranda (hero, filter, artikel), S11 Notifikasi (`syncExpiryLog`), S18 Detail Artikel
- [ ] Semua query `pantry_items` memfilter `user_id`. `cancelAll` saat Keluar, jadwal ulang saat Masuk (bagian 9.6)

**DoD:** bahan tersimpan lewat form, notifikasi terjadwal, ketukan membuka Daftar Bahan. Satuan ikat dikonversi benar. Akun kedua tidak melihat bahan akun pertama.

### Fase 4: Resep, Ringkasan, dan Cadangan (Minggu 4, 20 – 26 Nov 2026)
- [ ] S6 Resep (filter, cari, banner), S6b Detail Resep dengan pencocokan stok, S4 Masak Sukses
- [ ] "Sudah Dimasak" dari S3 dan dari resep (transaksi tunggal), penanda `wasted` otomatis
- [ ] S5 Ringkasan (donut dan batang dengan `fl_chart`), S13 Rincian Bahan
- [ ] Cadangkan dan Pulihkan di S7 (bagian 4.5): dialog konfirmasi, transaksi lokal dengan rollback, penjadwalan ulang notifikasi setelah pemulihan
- [ ] Data katalog nyata (umur simpan terverifikasi, harga, faktor emisi, berat per satuan) diisi
- [ ] P1/P2 hanya bila waktu ada: tes notifikasi, template, cadangan otomatis

**DoD:** alur utama (bagian 1.6) berjalan dari awal sampai akhir dengan angka penghematan bukan 0. Cadangan dari satu instalasi dapat dipulihkan di instalasi bersih dan menghasilkan daftar serta ringkasan yang sama.

Catatan beban: Minggu 2 dan 4 paling padat. Bila terlambat, tunda P1 (lupa sandi, foto profil, splash, tes notifikasi) dan kerapian S6 lebih dulu. Cadangkan dan Pulihkan (P0) tidak ditunda.

### Fase 5: Penyelesaian (Minggu 5, 27 Nov – 3 Des 2026)
- [ ] Merapikan UI dan teks, menangani keadaan kosong dan error
- [ ] Menjalankan checklist QA (bagian 15) dan skenario demo (bagian 16)
- [ ] Build APK rilis, salinan cadangan APK dan rekaman layar demo
- [ ] Perbaikan bug

**DoD:** seluruh skenario demo lulus di emulator **dan** satu HP fisik.

---

## 15. Rencana Uji

Pengujian oleh pengguna sengaja ditunda. Berikut uji oleh pengembang.

### 15.1 Checklist QA manual
- [ ] Instalasi bersih tanpa internet: layar Masuk tampil, katalog bawaan sudah termuat, tidak ada crash
- [ ] Tambah 1 bahan lewat grid: baris tersimpan, tanggal kedaluwarsa benar
- [ ] Tambah 3 bahan sekaligus lewat "Simpan (3)"
- [ ] Bahan manual dengan tanggal wajib
- [ ] Ubah `expires_at`: notifikasi dijadwalkan ulang
- [ ] "Sudah dimasak": status berubah, ringkasan bertambah, notifikasi dibatalkan
- [ ] "Buang" dan penanda otomatis `wasted` (ubah tanggal perangkat untuk menguji)
- [ ] Izin notifikasi ditolak: banner muncul, aplikasi tetap bisa dipakai
- [ ] Ketukan notifikasi dari keadaan aplikasi tertutup dan sedang berjalan
- [ ] Restart perangkat: notifikasi terjadwal tetap ada (bila perangkat mendukung)
- [ ] Sinkronisasi dengan server hidup, mati, dan JSON rusak
- [ ] Katalog dengan nilai `null`: tidak ada crash, apresiasi tanpa angka 0
- [ ] Daftar akun baru: langsung masuk Beranda. Username ganda dan password 7 karakter ditolak
- [ ] Masuk dengan password salah: pesan benar. Masuk saat server mati: pesan koneksi, tidak crash
- [ ] Tutup lalu buka aplikasi dengan WiFi mati setelah masuk: langsung ke Beranda
- [ ] Keluar: notifikasi akun itu tidak muncul. Masuk lagi: jadwal kembali dan data utuh
- [ ] Dua akun di satu perangkat: data dan ringkasan terpisah, ketukan notifikasi akun lain menampilkan "Bahan tidak ditemukan"
- [ ] Cadangkan lalu cek tabel `pantry_items` di MySQL. Cadangkan dengan daftar kosong: tombol nonaktif, server menolak 422
- [ ] Hapus data aplikasi, masuk lagi: tawaran Pulihkan muncul, daftar dan ringkasan kembali sama, notifikasi terjadwal ulang
- [ ] Pulihkan dengan server mati atau JSON rusak: data lokal tidak berubah
- [ ] Token dicabut (401) lalu cadangkan: muncul "Sesi berakhir", fitur lokal tetap berjalan
- [ ] Masuk dengan email dan dengan no. telp (0812..., +62812..., 812...) ke akun yang sama
- [ ] Daftar dengan email atau no. telp yang sudah ada ditolak. Kata sandi tanpa simbol atau huruf kapital ditolak
- [ ] Lupa sandi: kode dari log email diterima, kode salah ditolak, kode benar mengganti sandi dan sesi lama menjadi 401. Offline: pesan koneksi
- [ ] Ubah kata sandi: sandi saat ini salah ditolak, benar berhasil
- [ ] Foto profil: unggah saat online tampil. Offline: foto lama tetap dan muncul "Nyalakan koneksi internet untuk memperbarui foto."
- [ ] Form S2: memilih kategori menyaring nama bahan. Mengetik "bay" menampilkan Bayam. "Lainnya" tersimpan tanpa emisi. Tanggal kedaluwarsa dihitung ulang saat penyimpanan diubah, kecuali sudah diubah manual
- [ ] Satuan: 2 ikat dengan `kg_per_unit` terisi menghasilkan emisi. Tanpa `kg_per_unit`: emisi "-" dan kolom berat opsional muncul
- [ ] Beranda: filter Hari Ini, Besok, Lusa, Minggu Ini benar. Total hero bulan ini bertambah setelah "Sudah Dimasak"
- [ ] Notifikasi: lonceng menandai belum dibaca, "Tandai Sudah Dibaca" menghapus penanda. Saklar Notifikasi mati membatalkan jadwal. Ketukan notifikasi sistem membuka Daftar Bahan Tersimpan
- [ ] Resep: banner jumlah resep cocok, pencarian, filter kategori. Bahan tersedia bercentang, belum dimiliki bersilang. "Sudah Dimasak" mengubah semua bahan yang cocok dalam satu transaksi
- [ ] Ringkasan: persen donut, batang mingguan dan bulanan cocok dengan Rincian Bahan. Tanpa data menampilkan keadaan kosong
- [ ] Artikel: 5 artikel tampil, detail menampilkan sumber

### 15.2 Kasus uji fungsi murni (P2, untuk `calc_test.dart`)
| Kasus | Input | Hasil yang diharapkan |
|---|---|---|
| Expiry | beli 2026-11-01, umur 3 hari | 2026-11-04 |
| Expiry, umur null | beli 2026-11-01, `null` | `null` |
| Sisa hari | expires 2026-11-04, now 2026-11-02 14:00 | 2 |
| Slot pengingat normal | id 7, expires 2026-11-04, now 2026-11-01 10:00 | (71, 2026-11-02 08:00), (72, 2026-11-03 08:00) |
| Slot sebagian lewat | id 7, expires 2026-11-04, now 2026-11-02 09:00 | hanya (72, 2026-11-03 08:00) |
| Slot semua lewat | id 7, expires 2026-11-04, now 2026-11-03 09:00 | kosong |
| Karbon | `co2eKg(0.5, 2.0)` | 1,0 |
| Karbon, faktor null | `co2eKg(0.5, null)` | `null` (`savedCo2eKg` = 0) |
| Berat, ons | `toKg(3, 'ons')` | 0,3 |
| Berat, ikat dengan `kgPerUnit` 0,2 | `toKg(2, 'ikat', kgPerUnit: 0.2)` | 0,4 |
| Berat, ikat tanpa `kgPerUnit` | `toKg(2, 'ikat')` | `null` |
| Berat, isian pengguna | `toKg(2, 'ikat', overrideTotalKg: 0.35)` | 0,35 |
| Pencocokan penuh | resep [A, B, bumbu], stok active A dan B | available 2, total 2, `isFullMatch` benar |
| Pencocokan sebagian | resep [A, B], stok A kedaluwarsa 1 hari lagi | available 1, total 2, soonest 1 |
| Resep tanpa bahan utama | resep [bumbu] | total 0, `isFullMatch` salah |
| Baris cukup | takaran 500 gr, stok A 800 gr | `enough` |
| Baris stok kurang | takaran 500 gr, stok A 200 gr | `short`, `available` 0 |
| Baris belum tersedia | takaran 500 gr, tanpa stok | `missing` |
| Bahan pengganti | baris A (pengganti B), hanya ada stok B 600 gr, takaran 500 gr | `enough` |
| Stok digabung | takaran 500 gr, stok A 300 gr dan stok pengganti B 300 gr | `enough` |
| Berat stok tidak diketahui | stok A tanpa `kg_per_unit` | `enough` |
| `planCooking`, terdekat kedaluwarsa dulu | takaran 500 gr, A 300 gr (kedaluwarsa 1 hari), B 400 gr (3 hari) | [(A, 300), (B, 200)] |
| `planCooking`, sebagian | takaran 500 gr, A 800 gr | [(A, 500)] |
| `planCooking`, berat tidak diketahui | stok A tanpa berat | [(A, `null`)] |
| Minggu ke- | tanggal 7, 8, 22, 31 | 0, 1, 3, 3 |
| Filter Beranda | sisa hari 0, 1, 2, 5, 9 | today, tomorrow, dayAfter, thisWeek, tidak ada |

---

## 16. Skenario Demo

1. Dengan WiFi dan server hidup: daftar akun baru (email, no. telp, kata sandi), tampil Login Sukses, masuk Beranda. Matikan WiFi, tutup lalu buka aplikasi: langsung ke Beranda dan katalog bawaan tersedia.
2. Tambah 3 bahan lewat form (satu memakai satuan ikat): muncul di Beranda dan Daftar Bahan dengan warna, sisa hari, dan emisi otomatis.
3. Buka Pengaturan, "Tes notifikasi": notifikasi muncul, ketuk, Daftar Bahan terbuka. Buka lonceng: riwayat notifikasi tampil.
4. Buka Resep: banner "resep cocok", detail resep menampilkan bahan bercentang dan bersilang. "Sudah Dimasak": layar apresiasi dengan angka rupiah dan karbon.
5. Buka Ringkasan: diagram lingkaran dan batang berubah. Buka Rincian Bahan.
6. Nyalakan WiFi dan server. Ubah satu bahan lewat Postman (mis. faktor emisi). "Sinkronkan": data baru berlaku.
7. "Cadangkan sekarang", lalu tunjukkan tabel `pantry_items` di MySQL (Laragon) berisi baris akun itu.
8. Hapus data aplikasi, masuk lagi: tawaran "Pulihkan" muncul, setelah dipulihkan daftar bahan dan ringkasan kembali.
9. (P1) Ubah foto profil dengan internet hidup, lalu matikan WiFi: foto tetap tampil, ubah foto menampilkan pesan koneksi.
10. Matikan WiFi lagi: semua fitur inti tetap berjalan.

**Rencana cadangan:** buat akun dan masuk di HP demo **sebelum** presentasi, sehingga sesi sudah tersimpan. Siapkan APK, rekaman layar demo, dan tangkapan layar Postman serta MySQL. Jika server atau WiFi bermasalah di ruang presentasi, langkah 6 sampai 9 diganti rekaman. Langkah lain tidak bergantung pada server.

---

## 17. Risiko Teknis

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Notifikasi terjadwal tidak muncul di HP tertentu (penghemat baterai) | Demo notifikasi gagal | Tombol "Tes notifikasi", uji di HP yang akan dipakai, catat sebagai batasan |
| API paket berubah dari contoh kode | Kode tidak dapat dikompilasi | Ikuti dokumentasi versi terpasang, catat di `DECISIONS.md` |
| Emulator tidak dapat menjangkau Laravel | Sinkronisasi gagal | `php artisan serve --host=0.0.0.0`, `10.0.2.2`, firewall |
| Data katalog `null` atau tidak akurat | Apresiasi 0 atau klaim salah | Isi dan verifikasi data sebelum Fase 4 selesai |
| Agen AI mengarang data atau menambah fitur | Data salah, waktu terbuang | Aturan bagian 18 |
| Timeline padat | Fitur P0 terlambat | Kerjakan P0 dulu, P1/P2 hanya bila ada sisa waktu |
| Input manual tetap terasa merepotkan | Aplikasi tidak dipakai | Hanya bahan cepat busuk, pilih banyak, nilai default. Diakui sebagai asumsi belum teruji |
| Daftar, masuk, atau cadangan butuh server saat demo | Demo gagal di langkah awal | Buat akun dan masuk sebelum presentasi (sesi tersimpan). Langkah yang butuh server punya rekaman cadangan |
| Pemulihan menimpa data lokal yang lebih baru | Data hilang | Dialog konfirmasi dengan jumlah dan tanggal, cadangan kosong ditolak, dicatat sebagai batasan |
| Password dan token dikirim lewat HTTP pada pengembangan | Dapat dibaca di jaringan yang sama | Hanya jaringan lokal pengembangan. Catat di laporan bahwa penggunaan nyata wajib HTTPS |
| Beban Minggu 2 dan 4 bertambah karena autentikasi dan cadangan | Fitur P0 lain terlambat | Tunda P1/P2 lebih dulu (bagian 14). Cadangan memakai mode ganti semua yang sederhana |
| Beban naik karena fitur baru (resep terstruktur, grafik, artikel, notifikasi, profil) | Fitur P0 terlambat | Fitur dipisah P0 dan P1 (bagian 2.1). Tunda P1 lebih dulu. Seed resep dan artikel disiapkan paralel |
| Kode reset sandi butuh layanan email | Lupa sandi gagal saat demo | Driver `log` untuk pengembangan, Mailtrap untuk demo. Fitur P1 |
| Resep dan artikel tidak akurat atau menyalin sumber | Klaim salah atau pelanggaran hak cipta | Ditulis ulang dengan bahasa sendiri, sumber dicatat, diverifikasi pemilik produk |
| Pencocokan resep hanya menilai keberadaan bahan | Resep tampil cocok padahal jumlah kurang | Diakui sebagai batasan (bagian 9.3) |
| Teks atau gambar Figma berbeda dari PRD | Agen membangun versi yang salah | Aturan di bagian 10 dan 18 |

---

## 18. Aturan untuk Agen AI

1. Baca dokumen ini seluruhnya sebelum menulis kode. Kerjakan per fase (bagian 14) secara berurutan, dan **berhenti di akhir tiap fase** untuk ditinjau.
2. Jangan menambah fitur di luar bagian 2. Bila ada ide, usulkan dulu.
3. **Jangan mengarang data**: umur simpan, harga, berat standar, faktor emisi, dan sumbernya. Gunakan `null` atau `TODO_VERIFY`.
4. Teks antarmuka berbahasa Indonesia, mengikuti bagian 10.9. Nama kelas, fungsi, dan variabel berbahasa Inggris.
5. Kode sederhana dan mudah dijelaskan saat presentasi. Hindari abstraksi berlebihan. Satu pola state management.
6. Taruh logika perhitungan di `core/calc.dart` sebagai fungsi murni, bukan di widget.
7. Jangan menyimpan secret di repositori. `X-API-KEY` hanya di `.env`.
8. Setelah tiap fase jalankan: `flutter analyze` (harus bersih), jalankan aplikasi di emulator, dan `php artisan migrate:fresh --seed` (harus berhasil). Laporkan hasilnya.
9. Bila API paket berbeda dari contoh di dokumen ini, ikuti dokumentasi paket dan catat di `DECISIONS.md`.
10. Bila ada ambiguitas, tanyakan. Catat setiap asumsi dan keputusan di `DECISIONS.md`.
11. Jangan menghapus atau menulis ulang berkas di luar cakupan tugas fase berjalan.
12. Token sesi hanya di `flutter_secure_storage`, bukan di SQLite, `app_meta`, atau log. Data bahan hanya dikirim ke server lewat aksi "Cadangkan sekarang".
13. Semua query `pantry_items` wajib memfilter `user_id` pengguna aktif (bagian 9.6).
14. Jangan menulis warna, ukuran font, radius, atau jarak langsung di widget. Semuanya lewat token dan tema dari `design.md`. Jangan mengunduh font saat runtime.
15. Figma (`figma/`) adalah referensi tata letak. Jangan menyalin teks Inggris, Lorem Ipsum, atau foto penampung darinya. Ganti sesuai bagian 10.9 dan 7.
16. Layar yang belum ada di Figma (S15, S16, S17, S18) dibangun dengan komponen `design.md`. Jangan meminta desain tambahan, catat asumsi di `DECISIONS.md`.
17. Jangan mengarang isi resep, artikel, umur simpan, harga, faktor emisi, atau berat per satuan. Pakai seed apa adanya.
18. Perhitungan penghematan, emisi, satuan, dan pencocokan resep hanya di `core/calc.dart` dan repository, bukan di widget.

---

## 19. Prompt Awal per Fase (untuk disalin ke agen)

**Prompt umum (awal proyek):**
> Kamu membangun aplikasi Android "Habisin" dengan Flutter dan backend Laravel. Baca `PRD_Teknis_Habisin.md`, `design.md`, `catalog.seed.json`, dan lihat semua gambar di `figma/` sampai selesai, lalu ikuti bagian 18 sebagai aturan kerja. Jangan menulis kode dulu. Ringkas pemahamanmu dalam 10 poin, sebutkan hal yang ambigu, dan usulkan struktur tugas untuk Fase 1.

**Fase 1:**
> Kerjakan Fase 1 pada bagian 14. Buat proyek Flutter sesuai bagian 5.1, tema dari `design.md` (font Poppins), router dengan rute bagian 10.1, skema SQLite bagian 6.3 (termasuk `user_id`, `notification_log`), muat `catalog.seed.json` saat pertama dibuka, dan kerangka S1, S12, S3 dengan pengguna uji sementara. Buat juga proyek Laravel dengan migrasi bagian 6.1 dan `CatalogSeeder`. `DatabaseSeeder` hanya memanggil `CatalogSeeder`. Berhenti setelah DoD Fase 1 terpenuhi dan laporkan hasil `flutter analyze` serta `migrate:fresh --seed`.

**Fase 2:**
> Kerjakan Fase 2. Implementasikan endpoint katalog bagian 8 (enam resource, middleware API key, validasi, penaikan versi katalog), autentikasi Sanctum dengan email atau no. telp, endpoint cadangan, serta lupa sandi, ubah sandi, profil, dan foto profil (bagian 8.8). Sisi Flutter: `ApiClient` dengan interceptor token, `auth_repository` (token di `flutter_secure_storage`), redirect sesi di `go_router`, `catalog_sync_service`, S0, S7, S8, S9, S10, lalu S14, S15, S16. Pengecekan sesi saat aplikasi dibuka harus lokal tanpa jaringan. Jangan menampilkan error pada sinkronisasi katalog otomatis. Berikan contoh perintah curl untuk menguji setiap endpoint.

**Fase 3:**
> Kerjakan Fase 3. Implementasikan S2 sesuai bagian 9.1 dan 10.6 (form bertahap, konversi satuan, emisi otomatis), fungsi di `core/calc.dart` sesuai bagian 9.2, `notification_service` sesuai bagian 11 (mode inexact, saklar notifikasi, ketukan membuka S12), serta S1, S11, S18. Jangan mengarang data katalog yang masih `null`. Semua query `pantry_items` wajib memfilter `user_id` (bagian 9.6). Batalkan semua notifikasi saat Keluar dan jadwalkan ulang saat Masuk.

**Fase 4:**
> Kerjakan Fase 4: S6, S6b (pencocokan stok bagian 9.2 dan 9.3), S4, "Sudah Dimasak" dari S3 dan resep, penanda `wasted` otomatis, S5 dan S13 (bagian 9.4, `fl_chart`), serta Cadangkan dan Pulihkan di S7 (bagian 4.5). Pastikan aplikasi tidak crash saat nilai katalog `null` dan apresiasi tidak menampilkan angka 0. Pemulihan harus berjalan dalam satu transaksi dengan rollback, dan notifikasi dijadwalkan ulang setelahnya.

**Fase 5:**
> Kerjakan Fase 5: jalankan checklist QA bagian 15.1, perbaiki bug, rapikan teks sesuai bagian 10.9, dan siapkan build APK rilis. Laporkan item QA yang belum lulus beserta penyebabnya.

---

## 20. Keputusan Terbuka

| Keputusan | Default di dokumen ini | Perlu diputuskan oleh |
|---|---|---|
| State management | Riverpod | Kamu |
| Library SQLite | sqflite (alternatif drift) | Kamu |
| Autentikasi API | **Diputuskan:** `X-API-KEY` untuk tulis katalog (admin), token Sanctum untuk akun dan cadangan pengguna | Selesai |
| Identitas masuk | **Diputuskan:** email atau no. telp (keduanya wajib saat daftar) | Selesai |
| Font dan latar | **Diputuskan:** Poppins, putih bersih | Selesai |
| Lupa sandi, ubah sandi, foto profil, artikel, notifikasi, pencocokan resep | **Diputuskan:** masuk cakupan (bagian 2.1) | Selesai |
| Emisi karbon | **Diputuskan:** dihitung sistem (berat × faktor katalog) | Selesai |
| Data lokal saat Keluar | Tidak dihapus (terlihat lagi saat akun itu masuk). Alternatif: hapus demi privasi di perangkat bersama | Kamu |
| Aturan kata sandi | Min 8, maks 64, huruf kecil, kapital, dan simbol (teks Figma "8-12" diganti) | Kamu / dosen |
| Pengaturan ulang sandi | Hanya lewat email (kode 6 digit). Tanpa SMS | Kamu |
| Jam notifikasi | 08:00 tetap (P2: dapat diatur) | Kamu |
| `applicationId` Android | `com.example.habisin` | Kamu |
| Cadangan data (FR-8) | **Diputuskan:** P0, mode ganti semua (bagian 4.5). Cadangan otomatis (FR-11) tetap P2 | Selesai |
| Sumber data umur simpan, harga, emisi, berat per satuan | Belum dipilih | Kamu |
| Periode ringkasan default | Bulan kalender berjalan | Kamu |
| Kategori di Figma (mis. "Susu dan Olahannya", "Makanan Kemasan") | Daftar kategori mengikuti katalog server. Samakan Figma dengan katalog, atau tambah kategorinya ke seed | Kamu |
| Judul grafik ketiga di Figma ("Akumulasi Biaya Pengeluaran") | Diartikan rupiah yang **dihemat**, judul menjadi "Akumulasi Biaya Dihemat". Bila maksudnya total belanja, ubah definisi di 9.4 | Kamu |
| Daftar satuan di Figma | Enam satuan: kg, gram, ons, pcs, ikat, bungkus (bagian 9.1) | Kamu |
| Label penyimpanan "Chiller" | Dipakai sesuai Figma (`fridge`). Alternatif: "Kulkas" | Kamu |
| Gambar resep dan artikel | Sementara penampung. Isi bila ada aset berlisensi | Kamu |
| Teks Kebijakan Privasi | Draf bagian 10.10, perlu ditinjau | Kamu / dosen |

---

## 21. Glosarium dan Referensi

| Istilah | Arti |
|---|---|
| Smart defaults | Nilai isian otomatis (lokasi simpan, tanggal kedaluwarsa, jumlah, harga) dari katalog |
| Katalog | Data referensi: kategori, bahan, resep. Dikelola di server, disalin ke SQLite |
| Offline-first | Fitur utama bekerja tanpa internet, server bersifat tambahan |
| CO₂e | Setara karbon dioksida, satuan emisi gas rumah kaca |
| H-2 / H-1 | Dua hari / satu hari sebelum tanggal kedaluwarsa |
| Cadangan (ganti semua) | Salinan seluruh data bahan satu akun di server. Setiap cadangan atau pemulihan menimpa seluruh data di sisi tujuan, tanpa penggabungan |
| Sesi | Token login yang tersimpan di perangkat. Pengecekannya lokal, tanpa jaringan |
| Pencocokan resep | Membandingkan baris kartu resep (bahan utama dan penggantinya) dengan stok `active` berdasarkan `ingredient_id`, jumlah stok dibanding takaran dalam gram (9.2) |
| Satuan | kg, gram, ons, pcs, ikat, bungkus. Pcs, ikat, dan bungkus dikonversi ke kg lewat berat rata-rata per satuan di katalog |
| Kode reset | Kode 6 digit yang dikirim ke email untuk mengatur ulang kata sandi, berlaku 15 menit |

Rujukan latar belakang masalah (untuk laporan): UNEP Food Waste Index Report 2024 dan kajian food loss and waste Bappenas. Kutip dokumen aslinya, bukan situs yang mengutipnya. Angka sampah makanan rumah tangga Indonesia dari UNEP berstatus tingkat kepercayaan sedang. Angka Bappenas mencakup seluruh rantai pasok, bukan hanya rumah tangga.
