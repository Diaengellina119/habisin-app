# Habisin: paket kerja (WP) untuk menyelaraskan aplikasi dengan dokumen v2.2

Aturan umum ada di `AGENTS.md`. Setiap WP: kerjakan, laporkan dengan format AGENTS.md bagian 6, commit, **berhenti**. Rujukan "PRD x.y" berarti bagian di `docs/PRD_Teknis_Habisin.md`. Ukuran: S kecil, M sedang, L besar. Urutan sengaja begitu: fondasi dulu, layar kemudian.

## Cacat yang sudah diketahui (harus tertutup di WP yang disebut)
| Cacat | Ditutup di |
|---|---|
| Tampilan terasa generik ("AI banget"): tidak mengikuti Figma dan design.md | WP-4 dan tiap WP layar |
| Tanggal kedaluwarsa dan karbon kosong | WP-8 (tanggal terisi otomatis bila umur simpan ada, emisi "-" bila faktor `null`) |
| Foto profil tidak bulat penuh dan unggah gagal | WP-3 (server) dan WP-12 (klien) |
| Gambar kategori, resep, artikel belum ada | WP-4 (penampung) dan WP-7, 10 |
| Nama bahan terlalu sedikit | Bukan tugas agen: data tambahan menyusul dari pengguna |

## WP-0 Audit (hanya baca, ukuran M)
Bandingkan kode yang ada dengan PRD dan design.md. **Jangan mengubah kode.** Hasil: `docs/GAP_ANALYSIS.md` berisi:
1. Tabel per kebutuhan: FR-1 sampai FR-17, layar S0 sampai S18 (PRD 10.1), tabel dan kolom (PRD 6), endpoint (PRD 8.1). Kolom: ID, status (**Ada**, **Sebagian**, **Beda**, **Belum**), bukti (path berkas), ukuran (S/M/L), WP yang menangani.
2. Temuan teknis: versi sqflite dan versi skema SQLite saat ini, cara `api_base_url` dibaca, apakah ada secret ter-track di git, paket yang terpasang versus PRD bagian 3, ada atau tidaknya tes.
3. Risiko: perubahan yang merusak data lama (kolom baru `pantry_items`, `users` dari username ke email dan no. telp, tabel baru) dan usulan cara migrasinya.
4. Usulan perubahan urutan atau pemecahan WP (jangan menghapus WP).
**DoD:** `git status` hanya menunjukkan berkas baru di `docs/`. Semua baris FR-1..17, S0..S18, dan tabel/endpoint terisi dengan bukti. Berhenti menunggu persetujuan.

## WP-1 Struktur repo dan kebersihan (S)
PRD: tidak ada (aturan AGENTS.md bagian 3). Langkah:
- Buat cabang `feat/align-v2.2`. `git mv mobile front-end`, `git mv backend back-end` (satu commit sendiri). Buat `database/` dan `docs/`, taruh dokumen yang pengguna siapkan (PRD, design.md, figma/, seed) sesuai AGENTS.md bagian 3.
- Perbarui semua jalur yang menunjuk folder lama (README, skrip, konfigurasi).
- `.gitignore` untuk Flutter, Laravel, Android, IDE. Hapus dari indeks git (tanpa menghapus berkas) semua secret yang ter-track dan **laporkan** agar pengguna memutar kuncinya bila sudah pernah di-push. Buat `back-end/.env.example` dan `front-end/.env.example` (bila dipakai) tanpa nilai rahasia.
- `README.md` root **sudah ada**: jangan menimpanya. Pertahankan isi yang masih benar, perbarui jalur folder lama (`mobile`, `backend`) menjadi `front-end`, `back-end`, dan tambahkan bagian yang belum ada: prasyarat, cara menjalankan back-end, `adb reverse`, cara menjalankan front-end, cara mengisi `api_base_url`, dan struktur tiga folder. Tunjukkan perbedaannya (diff) di laporan.
- `database/README.md` dan `database/sync-seed.ps1` (menyalin seed ke dua tujuan).
- Push cabang ke `origin` bila sudah dikonfigurasi. Jika belum, tulis perintahnya di laporan.
**DoD:** pohon repo di GitHub memiliki tepat tiga folder kode `front-end/`, `back-end/`, `database/` plus `docs/`. `flutter pub get` dan `flutter analyze` hasilnya sama seperti sebelum dipindah. `php artisan route:list` berhasil. Cek secret kosong. Satu kali `flutter run` ke HP berhasil membuka aplikasi.

## WP-2 Database dan seed (M)
PRD: 6.1, 6.2, 6.3, 7, 8.6. Langkah:
- Migrasi Laravel disesuaikan persis dengan PRD 6.1: `categories`, `ingredients`, `ingredient_units`, `recipes`, `recipe_ingredients`, `articles`, `catalog_meta`, `users` (email, phone, photo_path), `password_reset_codes`, `pantry_items` (quantity, unit, quantity_kg, co2e_kg). Karena belum rilis, ubah migrasi yang ada (bukan menumpuk migrasi tambalan), **setelah konfirmasi pengguna**.
- Model, cast, trait `BumpsCatalogVersion` sesuai PRD 6.1 dan 6.2. `CatalogSeeder` membaca seed, id eksplisit, `DB::table()->insert()`. `DatabaseSeeder` hanya memanggil `CatalogSeeder`.
- SQLite lokal: skema PRD 6.3 dengan **migrasi `onUpgrade`** dari versi yang ada. Baris `pantry_items` lama tidak boleh hilang: isi `quantity` dari `quantity_kg` bila ada (satuan `kg`), selain itu `quantity` 1 satuan `pcs`; `co2e_kg` null. Seed dimuat ulang bila `catalog_version` di `app_meta` lebih rendah dari seed.
- `database/schema/mysql_schema.sql` (dump), `database/schema/sqlite_local.sql`, `database/ERD.md` (Mermaid).
**DoD:** `migrate:fresh --seed` dari database kosong berhasil. Hitungan tabel: categories 5, ingredients 25, ingredient_units 25, recipes 12, recipe_ingredients 66, articles 5, `catalog_meta.version` 2 (sama dengan field version di seed). Di HP, aplikasi yang sudah terpasang naik ke skema baru tanpa crash dan tanpa kehilangan baris `pantry_items` lama (bukti: jumlah baris sebelum dan sesudah). Query SQLite menunjukkan tabel katalog terisi sama dengan seed. `ERD.md` mencakup semua tabel MySQL.

## WP-3 Back-end API (L)
PRD: 4.4, 4.5, 8 (semua), 9.6. Kerjakan berurutan dalam satu WP, commit per sub-langkah:
- **3a Katalog:** enam resource (`categories`, `ingredients`, `ingredient-units`, `recipes`, `recipe-ingredients`, `articles`), `GET /catalog`, `GET /catalog/version`, tulis dilindungi `X-API-KEY`, validasi 422 sesuai 8.4, versi katalog naik tiap tulis.
- **3b Akun:** register (nama, telp, email, sandi), login (`identifier` email atau telp), logout, me, lupa dan atur ulang sandi (kode 6 digit di-hash, 15 menit, maks 5 percobaan, jawaban lupa sandi selalu sama), ubah sandi, `PUT /profile`, unggah dan hapus foto (jpg atau png, maks 2 MB, disk `public`, `storage:link`), `throttle` sesuai 8.8, normalisasi no. telp `+62`.
- **3c Cadangan:** `GET` dan `PUT /api/pantry` dengan kolom baru, transaksi, `items` kosong ditolak 422.
- `back-end/tests` (feature test) dan `docs/api-tests.md` berisi perintah curl beserta status yang sebenarnya.
**DoD:** `php artisan test` lulus dengan minimal kasus berikut: register valid, email ganda 422, telp ganda 422, kata sandi lemah 422, login dengan email, login dengan telp (`0812...` dan `+62812...` sama), login salah 401, lupa sandi balasan identik untuk email ada dan tidak ada, atur ulang dengan kode benar 204 dan sesi lama 401, kode salah 422, ubah sandi salah 422, foto png 200, foto gif 422, foto di atas 2 MB 422, `PUT /pantry` kosong 422, `PUT` lalu `GET` mengembalikan data sama, semua endpoint Bearer tanpa token 401, tulis katalog tanpa API key 401, dengan key 200 dan versi naik 1. Dari HP fisik, `photo_url` dapat dibuka di browser HP.

## WP-4 Tema, komponen bersama, rute (M)
PRD: 3, 5.1, 10.1, 10.2. design.md: semua. Langkah:
- Font Poppins (Regular, Medium, SemiBold, Bold) di-bundle dan terdaftar di `pubspec.yaml`. `ColorScheme` eksplisit dari token (bukan `fromSeed`).
- `core/theme/app_colors.dart`, `app_text_styles.dart`, `app_theme.dart` persis design.md bagian 2, 3, 8. Komponen bersama di `shared/widgets/` sesuai design.md bagian 6 (tombol, chip, kartu bahan, kolom isian, dialog, snackbar, navigasi bawah dengan tombol tengah, pemilih segmen, banner, keadaan kosong, penampung gambar, dan lainnya di 6.14 sampai 6.24).
- `go_router` dengan semua rute di PRD 10.1 (layar yang belum dibuat berisi kerangka kosong). Navigasi bawah hanya di empat layar tab.
- `front-end/tool/check_tokens.ps1` yang gagal bila ada `Color(0x`, `fontSize:`, `GoogleFonts`, atau radius literal di luar `core/theme` dan `shared/widgets`.
- Rute debug `/dev/gallery` (hanya mode debug) yang menampilkan semua komponen.
**DoD:** `check_tokens.ps1` 0 temuan. Galeri komponen dibandingkan dengan `figma/` dan design.md, dan perbedaannya (bila ada) ditulis di laporan. Teks tidak pernah di bawah 12 px. Di skala font 1,3x, tidak ada overflow pada galeri. Penampung gambar tampil bila berkas gambar tidak ada, tanpa crash.

## WP-5 `calc.dart` dan tes (S)
PRD: 9.2, 15.2. Fungsi murni persis PRD 9.2 (`toKg`, `co2eKg`, `daysLeft`, `computeExpiry`, `reminderSlots`, `weekBucket`, `matchRecipe`, `isFullMatch`, `freshStatus`, `daysLeftLabel`, `inFilter`, dan lainnya di sana). Tidak ada logika hitung di widget.
**DoD:** `flutter test` memuat semua kasus tabel PRD 15.2 dan lulus. `toKg` untuk ons, ikat dengan `kgPerUnit`, ikat tanpa `kgPerUnit` (hasil `null`), dan isian pengguna terbukti.

## WP-6 Autentikasi dan Splash (M)
PRD: 4.4, 10.3, 10.4, 10.9. Layar S0, S8, S9, S10, S16. `auth_repository` dengan token di `flutter_secure_storage`, `ApiClient` (interceptor token, timeout 5 detik, header `Accept: application/json`), redirect sesi **lokal tanpa jaringan**, `catalog_sync_service` otomatis tanpa error ke pengguna. Awalan "+62" tetap, validasi klien sama dengan server, teks sesuai 10.9. Pesan sambutan dibuat saat masuk atau daftar pertama.
**DoD (didemokan di HP):** masuk dengan email dan dengan telp. Daftar valid membuka S10 lalu Beranda. Email atau telp ganda menampilkan pesan yang benar. Kata sandi 7 karakter atau tanpa simbol ditolak. Server mati: pesan "Butuh koneksi internet untuk masuk." tanpa crash. Setelah masuk, matikan data seluler dan WiFi, tutup lalu buka aplikasi: langsung ke Beranda. Lupa sandi: kode muncul di `storage/logs/laravel.log`, kode benar mengganti sandi, kode salah ditolak.

## WP-7 Beranda, Daftar Bahan, Notifikasi, Artikel (L)
PRD: 10.5, 10.6 (S12), 9.5 (`syncExpiryLog`), 6.3 (`notification_log`). Layar S1, S12, S11, S18. Semua data dari SQLite. Total bulanan hero dari bahan `cooked` bulan ini. Gambar artikel dan kategori dari `assets/images/` bila ada, penampung bila tidak.
**DoD:** dengan 3 bahan berbeda tanggal, filter Hari Ini, Besok, Lusa, Minggu Ini dan urutan benar. Warna dan teks status sesuai ambang PRD 10.2 (ikon dan teks, bukan warna saja). Lonceng menandai belum dibaca dan hilang setelah "Tandai Sudah Dibaca". Lima artikel tampil dan detail menampilkan sumber. Layar dapat di-scroll sampai artikel terakhir. Keadaan kosong benar.

## WP-8 Tambah, Ubah, dan Detail Bahan (L)
PRD: 9.1, 10.6 (S2, S3), 10.11. Form bertahap persis urutan PRD (kategori, nama berpencarian, penyimpanan, tanggal beli, kedaluwarsa, jumlah dan satuan, harga, emisi otomatis), mode ubah, detail bahan dengan "Inspirasi masak" berdasar resep yang memuat bahan itu. Tipe input sesuai tabel 10.11. Konversi satuan lewat `calc.dart` dan `ingredient_units`.
**DoD:** memilih Sayur lalu Bayam mengisi penyimpanan dan tanggal kedaluwarsa otomatis. Mengetik "Bayam" lengkap memilih bahan katalog tanpa mengetuk saran. Suhu Ruang, Chiller, dan Freezer **semuanya** menghasilkan tanggal kedaluwarsa terisi (label "Perkiraan"). 2 ikat Kangkung menampilkan "≈ 0,5 kg (perkiraan)" dan emisi "≈ 0,27 kg CO₂e" tanpa pengguna menimbang atau mengisi kolom tambahan. Pilihan satuan hanya yang valid untuk bahan itu. Kolom "Perkiraan berat total" tidak ada lagi. Bahan "Lainnya" tersimpan tanpa emisi. Tombol di S3 sesuai PRD 10.6 (Sudah Dimasak penuh, Edit Detail dan Buang Bahan sejajar, di dalam konten yang di-scroll). Kedaluwarsa sebelum tanggal beli ditolak. Angka desimal dengan koma diterima. "Sudah Dimasak" dari detail menyimpan `saved_*` dan membuka S4. Bukti berupa tangkapan layar atau log.

## WP-9 Notifikasi sistem (M)
PRD: 11 seluruhnya, 9.6. `notification_service` (mode inexact), alur izin, saklar Notifikasi, H-2 dan H-1 pukul 08:00, pembatalan saat status berubah atau bahan dihapus, jadwal ulang saat aplikasi dibuka, `cancelAll` saat Keluar, ketukan membuka `/pantry`, tombol Tes notifikasi.
**DoD:** Tes notifikasi muncul di HP dan ketukannya membuka Daftar Bahan (dari keadaan aplikasi berjalan dan tertutup). Bahan yang disimpan menghasilkan jadwal (bukti: daftar `pendingNotificationRequests`). Saklar mati membatalkan semuanya. Keluar membatalkan semuanya. Izin ditolak: banner tampil dan aplikasi tetap bisa dipakai.

## WP-10 Resep dan pencocokan stok (L)
PRD: 9.2 (`matchRecipe`), 9.3, 10.7. Layar S6, S6b, S4. Filter kategori, pencarian, banner jumlah resep cocok, urutan sesuai PRD, tab Bahan (centang dan silang berbeda bentuk) dan Cara Masak, tombol "Sudah Dimasak" dalam satu transaksi dengan dialog konfirmasi, layar sukses tanpa angka 0.
**DoD:** dengan stok Ayam dan Kangkung, resep yang memuat keduanya menampilkan "2 Bahan Tersedia" dan keduanya bercentang. "Sudah Dimasak" mengubah semua bahan yang cocok jadi `cooked` atomik (gagal berarti tidak ada yang berubah) dan S4 menjumlahkan penghematannya. Resep tanpa stok menampilkan silang merah dan tombol nonaktif bila tidak ada bahan tersedia. Foto resep memakai penampung bila berkas tidak ada.

## WP-11 Ringkasan dan Rincian (M)
PRD: 9.4, 10.8. `fl_chart`, tiga kartu (donut, batang emisi, batang rupiah), pemilih periode, S13. Warna grafik dari design.md 2.2.
**DoD:** dengan 2 `cooked` dan 1 `wasted` bulan ini: donut 67%, legenda benar. Jumlah batang sama dengan penjumlahan baris S13. "Semua Waktu" menampilkan batang per bulan. Tanpa data: keadaan kosong. Angka dibuktikan dengan query SQL yang sama di laporan.

## WP-12 Pengaturan, Profil, Cadangan (L)
PRD: 4.5, 4.6, 10.10. Layar S7, S14, S15, S17. Cadangkan dan Pulihkan dengan dialog konfirmasi dan transaksi lokal (rollback bila gagal), tawaran pulihkan setelah masuk, foto profil **bulat penuh** (`ClipOval` atau `CircleAvatar` dengan `BoxFit.cover`), unggah foto dengan perkecilan gambar, salinan lokal untuk offline, pesan "Nyalakan koneksi internet untuk memperbarui foto." saat gagal, "Keluar".
**DoD:** setelah Cadangkan, `pantry_items` di MySQL berisi baris akun itu. Hapus data aplikasi, masuk lagi, Pulihkan: daftar dan ringkasan kembali sama. Pulihkan dengan server mati atau JSON rusak: data lokal tidak berubah. Foto: unggah dari HP berhasil, tampil bulat penuh, tetap tampil saat offline, unggah offline menampilkan pesan dan foto lama bertahan. Ubah sandi berhasil dan kata sandi lama tidak berlaku. Sesi 401: muncul "Sesi berakhir" dan fitur lokal tetap jalan.

## WP-13 QA, kerapian, dan rilis (M)
PRD: 15.1, 16, 12. Jalankan seluruh checklist 15.1 dan skenario demo 16 di HP fisik. Bandingkan setiap layar dengan `figma/` dan design.md (bila model tidak dapat membaca gambar, minta pengguna membandingkan dan berhenti). Perbaiki selisih. Satu kali `flutter build apk --release`. Tulis `docs/FINAL_REPORT.md`.
**DoD:** setiap butir 15.1 berstatus LULUS dengan bukti, atau GAGAL dengan penyebab. Skenario demo 1 sampai 10 berjalan. APK rilis terbentuk. Daftar batasan diketahui ditulis jujur (PRD 4.5, 9.3, 11.5, dan temuan baru).
