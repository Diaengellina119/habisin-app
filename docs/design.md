# design.md: Panduan Desain Habisin

| | |
|---|---|
| Versi | 1.2.5 (23 November 2026, 13.12 untuk S13 disesuaikan dengan hasil uji di HP, ditambah 13.13 untuk teks panjang): bagian 13 ditambahkan untuk penyelarasan Figma S0, S1, S12, S3, S6, S6b, dan direvisi setelah pemeriksaan di HP. Bagian 1 sampai 12 tidak berubah selain catatan penunjuk |
| Pasangan | `PRD_Teknis_Habisin.md` v2.2 dan ekspor Figma di `figma/` |
| Platform | Android (Flutter, Material 3), mode terang saja |
| Sumber | Kit UI referensi "Wastless" (komponen, palet, tipografi, ikon). Dipakai sebagai acuan gaya. **Nama, logo, dan ilustrasi merek referensi tidak boleh dipakai** |

## 0. Cara memakai dokumen ini

- **Untuk perilaku dan alur, PRD menang. Untuk tampilan, dokumen ini menang.**
- **Tata letak mengikuti ekspor Figma pemilik produk (`figma/`).** Warna latar krem di Figma adalah efek tone layar, abaikan: latar tetap putih. Bila Figma dan dokumen ini berbeda soal warna, font, atau ukuran, dokumen ini menang, **kecuali** untuk S0, S1 (hero dan daftar bahan), S12, S3, S6 (banner dan grid), dan S6b: di sana bagian 13 berlaku dan tampilan mengikuti Figma. Teks Inggris dan foto makanan di Figma hanyalah penampung.
- Nilai tanpa tanda adalah nilai persis dari referensi (hex warna, ukuran dan tinggi baris font). Nilai bertanda **~** adalah perkiraan dari gambar komponen. Sesuaikan dengan Figma bila sudah dicek.
- Agen **tidak boleh** menulis warna, ukuran font, radius, atau jarak langsung di widget. Semuanya lewat token di bawah dan `ThemeData` (bagian 8).
- Kata "harus" berarti syarat.

## 1. Karakter visual

Bersih, lapang, dan hangat. Dasar putih dengan hijau tua sebagai satu-satunya warna merek. Kartu berwarna abu sangat muda tanpa bayangan. Tombol, chip, dan lencana berbentuk pil. Aplikasi dipakai ibu rumah tangga yang sibuk, jadi teks harus mudah dibaca sekilas, tombol besar, dan satu aksi utama per layar. Tidak ada elemen dekoratif yang tidak membawa informasi, kecuali kartu hero Beranda (bagian 6.8) dan splash (bagian 6.19).

## 2. Warna

### 2.1 Palet (dari referensi)
| Keluarga | 100 | 200 | 300 | 400 | 500 | 600 | 700 | 800 | 900 |
|---|---|---|---|---|---|---|---|---|---|
| Primary | CEF8CF | A0F1AA | 6AD682 | 40AE63 | **13783E** | 0D673C | 095639 | 064534 | 033930 |
| Text | F3F3F3 | E8E8E8 | BBBBBB | 878787 | **1E1E1E** | 191516 | 150F10 | 11090B | 0E0508 |
| Background | FDFDFD | F8F8F8 | F3F3F3 | EEEEEE | EBEBEB | E6E6E6 | | | |
| Surface | FFFFFF | F9FAFC | F2F5F8 | ECEFF5 | E5EAF1 | DFE5EE | | | |
| Success | E3FBD6 | C3F7AE | 96E881 | 6BD25D | 33B52F | 229B29 | 178226 | 0E6823 | 095621 |
| Info | DEECFE | BDD8FE | 9CC2FE | 83AEFD | 5A8EFC | 416DD8 | 2D50B5 | 1C3692 | 112478 |
| Warning | FFF9CD | FFF19B | FFE769 | FFDD43 | FFCD05 | DBAB03 | B78B02 | 936D01 | 7A5800 |
| Danger | FFE7D8 | FFC9B2 | FFA58B | FF826F | FF493F | DB2E33 | B71F31 | 93142D | 7A0C2B |

Buat `lib/core/theme/app_colors.dart` berisi seluruh nilai ini sebagai `const Color`, dengan nama `primary100` sampai `danger900`. Satu-satunya warna di luar palet adalah `textSecondary` (bagian 2.2).

### 2.2 Peran warna (token semantik)
| Peran | Token | Catatan |
|---|---|---|
| Latar layar | Surface 100 `#FFFFFF` | |
| Isi kartu | Background 300 `#F3F3F3` | Tanpa bayangan |
| Garis tepi, pemisah | Background 600 `#E6E6E6` | |
| Aksi utama | Primary 500 `#13783E`, teks putih | Putih di atas Primary 500: 5,55:1 |
| Aksi utama ditekan | Primary 600 `#0D673C` | |
| Wadah hijau muda | Primary 100 `#CEF8CF`, teks dan ikon Primary 700 | |
| Teks utama | Text 500 `#1E1E1E` | |
| **Teks sekunder** | **`#666666` (turunan, bukan dari palet)** | Text 400 `#878787` hanya 3,59:1 di atas putih, tidak lolos untuk teks kecil. `#666666`: 5,74:1 di putih dan 5,17:1 di atas `#F3F3F3` |
| Teks nonaktif | Text 300 `#BBBBBB` | Hanya untuk kontrol nonaktif |
| Banner informasi | Info 100 latar, Info 800 teks dan ikon | Mis. banner izin notifikasi ditolak |
| Banner galat | Danger 100 latar, Danger 700 teks dan ikon | Bentuk pil |
| Diagram lingkaran | Primary 500 (dimasak), Danger 600 (terbuang) | Selalu dengan legenda berisi angka |
| Batang emisi | Primary 500 | Nilai tertulis di atas batang |
| Batang rupiah | Warning 700 `#B78B02` (3,13:1 di putih) | Nilai tertulis di atas batang. Warning 500 dan 600 tidak cukup kontras |
| Sumbu dan label grafik | `textSecondary`, Label 1 | |

### 2.3 Status bahan (menggantikan token status di PRD v2.0)
*Catatan v1.2: badge di S1, S12, S3, dan S6b memakai 13.3, bukan tabel ini.*
Ambang dari PRD bagian 10.2: **Segar** bila sisa lebih dari 2 hari, **Segera** bila 1–2 hari, **Kritis** bila 0 hari atau lewat.

| Status | Latar chip | Teks dan ikon | Penanda (garis kiri kartu) | Ikon |
|---|---|---|---|---|
| Segar | Success 100 | Success 800 (6,30:1) | Success 600 | `check-circle` |
| Segera | Warning 100 | Warning 900 (6,11:1) | Warning 500 | `clock` |
| Kritis | Danger 100 | Danger 700 (5,43:1) | Danger 600 | `alert-circle` |

- **Warning 500 (`#FFCD05`) tidak boleh dipakai sebagai warna teks atau ikon di atas putih** (hanya 1,50:1). Ia hanya boleh menjadi garis penanda atau isian.
- Status **tidak boleh hanya warna**: chip selalu memuat ikon dan teks sisa hari ("3 hari lagi", "Besok", "Hari ini", "Lewat 1 hari").

## 3. Tipografi

**Font: Poppins** (lisensi OFL, bebas dipakai). Bobot: Regular 400, Medium 500, SemiBold 600, Bold 700. Poppins lebih lebar dari font referensi: uji tata letak di skala font 1,3x.

**Font harus di-bundle**: simpan di `assets/fonts/` (`Poppins-Regular.ttf`, `-Medium`, `-SemiBold`, `-Bold`) dan daftarkan di `pubspec.yaml`. **Jangan memakai `google_fonts` yang mengunduh saat runtime**, karena aplikasi harus offline-first.

### 3.1 Skala (dari referensi)
| Gaya | Ukuran | Tinggi baris |
|---|---|---|
| Display 1 / 2 / 3 | 64 / 56 / 48 | 110% |
| Heading 1 | 40 | 110% |
| Heading 2 / 3 / 4 | 32 / 28 / 24 | 120% |
| Subheading 1 / 2 | 20 / 18 | 140% |
| Paragraph 1 / 2 | 16 / 14 | 140% |
| Label 1 | 12 | 140% |
| Label 2 (dan 8 px) | 10 / 8 | 140% |

Di Flutter, `fontSize` = ukuran px di atas (piksel logis) dan `height` = tinggi baris dibagi 100 (mis. 1,4). Buat `lib/core/theme/app_text_styles.dart` dengan nama seperti `paragraph1Regular`, `heading4Bold`, dst.

### 3.2 Gaya yang boleh dipakai
- **Boleh:** Heading 2 sampai 4, Subheading 1–2, Paragraph 1–2, Label 1.
- **Tidak dipakai:** Display 1–3 dan Heading 1 (terlalu besar untuk layar telepon), serta Label 2 dan 8 px (terlalu kecil untuk pengguna ini). **Ukuran teks minimum adalah 12 px.**
- Penskalaan font sistem Android dihormati sampai 1,3x. Tata letak tidak boleh rusak di 1,3x.

### 3.3 Pemakaian
| Elemen | Gaya |
|---|---|
| Judul layar di title bar | Subheading 2 SemiBold (18) |
| Judul seksi | Subheading 1 SemiBold (20) |
| Angka besar kartu hero Ringkasan | Heading 4 SemiBold (24) |
| Angka besar dialog apresiasi | Heading 2 Bold (32) |
| Nama bahan di kartu | Paragraph 1 SemiBold (16) |
| Isi teks, deskripsi | Paragraph 2 Regular (14) |
| Info tambahan (lokasi, tanggal) | Paragraph 2 Regular (14), warna `textSecondary` |
| Teks tombol | Paragraph 2 SemiBold (14) atau Paragraph 1 SemiBold (16) untuk tombol besar |
| Chip, lencana, label tab | Label 1 SemiBold (12) |
| Label kolom isian | Paragraph 2 Medium (14) |
| Pesan galat | Label 1 Medium (12) |

## 4. Bentuk, jarak, elevasi (semua **~**)

- **Skala jarak (dp):** 4, 8, 12, 16, 20, 24, 32, 40. Padding horizontal layar 16. Jarak antar kartu 12. Padding dalam kartu 16.
- **Radius:** tombol, chip, lencana, pemilih segmen, kolom pencarian: pil (radius penuh). Kartu: 16. Kolom isian: 12. Dialog dan bottom sheet (sudut atas): 20.
- **Elevasi:** datar (kecuali kartu di layar bagian 13, yang memakai bayangan Figma). Kartu dibedakan lewat warna isi (Background 300), bukan bayangan. Satu-satunya bayangan ringan hanya pada bilah navigasi bawah dan tombol tengahnya.
- **Target sentuh minimal 48 × 48 dp** (PRD). Tombol kecil yang tampak lebih kecil harus memiliki area sentuh 48 dp.

## 5. Ikon

- **Default: Material Icons gaya outlined bawaan Flutter**, ukuran 24 (20 di dalam chip), warna mengikuti teks. Tanpa paket tambahan.
- Ikon referensi hanya dipakai bila berkas SVG-nya sudah ada di `assets/icons/` (diekspor dari Figma). Bila ada, pakai `flutter_svg` dan catat di `DECISIONS.md`. Bila tidak ada, jangan menebak: pakai padanan Material.
- Ikon bahan makanan tidak ada di referensi. **Default: emoji teks** (🥬 sayur, 🍗 daging dan ayam, 🐟 ikan dan seafood, 🥚 telur/tahu/tempe, 🍎 buah) di dalam lingkaran Primary 100. Ganti dengan ilustrasi bila nanti ada.

| Makna | Nama di referensi (acuan) | Padanan Material |
|---|---|---|
| Beranda | `home-02` | `home_outlined` |
| Resep | `book-open-01` | `menu_book_outlined` |
| Ringkasan | `bar-chart-square-01` | `bar_chart_outlined` |
| Pengaturan | `settings-01` | `settings_outlined` |
| Tambah bahan | `plus` | `add` |
| Kembali | `arrow-left` | `arrow_back` |
| Ubah | `edit-02` | `edit_outlined` |
| Buang | `trash-01` | `delete_outline` |
| Sudah dimasak | `check-circle` | `check_circle_outline` |
| Sisa waktu | `clock` | `schedule` |
| Kulkas / freezer / lemari | (tidak ada) | `kitchen_outlined` / `ac_unit` / `inventory_2_outlined` |
| Uang dihemat | `coins-stacked-01` | `savings_outlined` |
| Karbon dihemat | (tidak ada) | `eco_outlined` |
| Cadangkan / Pulihkan | `upload-cloud-01` / `download-cloud-01` | `cloud_upload_outlined` / `cloud_download_outlined` |
| Sinkronkan | `refresh-cw-01` | `sync` |
| Akun / Keluar | `user-01` / `log-out-01` | `person_outline` / `logout` |
| Tampilkan / sembunyikan password | `eye` / `eye-off` | `visibility_outlined` / `visibility_off_outlined` |
| Notifikasi | `bell-01` | `notifications_outlined` |
| Peringatan | `alert-circle` | `error_outline` |
| Cari | `search-md` | `search` |
| Foto profil | `camera-01` | `photo_camera_outlined` |
| Kata sandi | `lock-01` | `lock_outline` |
| Bahasa | `globe-01` | `language` |
| Info, versi | `info-circle` | `info_outline` |
| Kebijakan | `file-05` | `description_outlined` |
| Sukses (segel) | `check-verified-01` | `verified` |
| Silang, bahan belum dimiliki | `x-circle` | `cancel` |
| Centang, bahan tersedia | `check-circle` | `check_circle` |
| Panah kanan | `chevron-right` | `chevron_right` |

Gambar kategori diletakkan di `assets/images/categories/` dengan nama `<id kategori>.png` bila ada. Ikon bahan di semua layar adalah gambar atau emoji **kategori**, bukan per item.

## 6. Komponen

Setiap komponen dibuat sebagai widget yang dapat dipakai ulang di `lib/shared/widgets/` dan **hanya** memakai token.

### 6.1 Tombol
| Varian | Tampilan | Pemakaian |
|---|---|---|
| Primer | Isi Primary 500, teks putih, pil | Aksi utama (Simpan, Masuk, Sudah dimasak) |
| Sekunder | Isi putih, garis Primary 500, teks Primary 500, pil | Aksi pendamping (Batal, Detail) |
| Teks | Tanpa isi dan garis, teks Primary 500 | Aksi tersier (Lihat semua) |
| Bahaya | Isi Danger 600, teks putih, pil | Hapus, Buang (di dalam dialog konfirmasi) |

Ukuran: kecil (tinggi **~**32, area sentuh 48), sedang (**~**44, area sentuh 48), besar (**~**52). Ikon di depan teks bersifat opsional. Nonaktif: isi Background 600, teks Text 300. Ditekan: Primary 600. Saat memuat: ganti teks dengan indikator, tombol nonaktif.

### 6.1a Kelompok tombol aksi detail (S3)
Tiga tombol dalam dua baris: baris 1 tombol Primer lebar penuh (tinggi sedang, **~**44–52). Baris 2 dua tombol **sejajar sama lebar** dengan jarak 12: Sekunder di kiri, Bahaya di kanan (tinggi sedang, **~**44). Kelompok ini berada **di dalam konten yang di-scroll** di bawah bagian terakhir, bukan panel tertambat yang menutupi isi. Jarak antar baris 12.

### 6.2 Navigasi bawah dengan tombol tengah
Empat tab di bilah putih, dengan **tombol bulat di tengah** (diameter **~**56, Primary 500, ikon `add` putih, terangkat sedikit di atas bilah) sebagai jalan ke S2 Tambah Bahan. Urutan dari kiri: **Beranda, Resep, [tombol +], Ringkasan, Pengaturan**.
- Tab aktif: ikon dan label Primary 500 dengan **garis hijau tipis (~3 dp) di sisi atas tab**. Tab tidak aktif: ikon dan label `textSecondary`.
- Label tab memakai Label 1 (12 px). Tombol tengah tampil di semua tab dan memiliki `Semantics(label: "Tambah bahan")`.
- Menggantikan "FAB hanya di Beranda" pada PRD v2.0 (bagian 10.2 diperbarui).

### 6.3 Title bar
Tinggi **~**56. Tombol kembali (`arrow_back`) di kiri, judul di tengah (Subheading 2 SemiBold), latar putih tanpa garis. Layar tab utama tidak memakai tombol kembali.

### 6.4 Kartu bahan (S1 Beranda dan S12 Daftar Bahan)
*Catatan v1.2: untuk S1, S12, dan S6b kartu bahan mengikuti 13.2. Bagian ini tetap berlaku untuk pemakaian lain (mis. baris notifikasi 6.18).*
Kartu radius 16, isi Background 300, padding 16, garis penanda kiri tebal **~**4 dp dengan warna status (bagian 2.3). Isi: lingkaran emoji bahan (Primary 100), nama bahan (Paragraph 1 SemiBold), baris info (lokasi simpan dan jumlah, Paragraph 2, `textSecondary`), dan **chip status di kanan atas** (ikon + teks sisa hari). Seluruh kartu dapat diketuk menuju S3.

### 6.5 Kartu pilihan kategori (opsional, dropdown S2)
Kartu persegi, radius 16, isi Background 300: emoji besar di atas, nama bahan di bawah (Paragraph 2 SemiBold). Bila dipilih: garis tepi Primary 500 (2 dp), isi Primary 100, dan **tanda centang bulat** Primary 500 di pojok kanan atas. Tombol "Simpan (N)" tertambat di bawah, tombol primer besar, nonaktif bila N = 0.

### 6.6 Chip dan lencana
Pil, tinggi **~**24, padding horizontal 8, Label 1 SemiBold, ikon 14–16. Warna sesuai bagian 2.3. Lencana jumlah (mis. "2 tersisa" di referensi) memakai Primary 100 dengan teks Primary 700.

### 6.7 Pemilih segmen (periode di S5, tab Bahan dan Cara Masak di S6b)
Wadah pil berlatar Background 300 berisi dua atau tiga opsi. Opsi aktif: pil putih dengan teks Text 500 SemiBold. Opsi tidak aktif: teks `textSecondary`.

### 6.8 Kartu hero (Beranda S1)
*Catatan v1.2: kartu hero S1 mengikuti 13.5.*
Satu-satunya elemen dekoratif. Kartu radius 16, isi Primary 500, dengan lingkaran garis besar samar di pojok kanan atas (garis Primary 400 transparansi ~30%, hanya hiasan dan tidak boleh mengganggu teks). Isi: label kecil "Total dihemat bulan ini" (Label 1, Primary 100), angka rupiah (Heading 4 SemiBold, putih), ikon di lingkaran kiri. Karbon tampil di kartu kedua dengan gaya sama atau sebagai baris di dalam kartu yang sama. Teks pendamping di atas Primary 500 memakai Primary 100 (4,74:1) atau putih, **tidak boleh lebih terang dari Primary 200** (4,14:1).

### 6.9 Baris riwayat
Baris dengan garis kiri berwarna (Success 600 untuk "Dimasak", Danger 600 untuk "Terbuang"), nama bahan, tanggal (Label 1, `textSecondary`), dan nilai di kanan (Paragraph 1 SemiBold) dengan warna sesuai: hijau untuk hemat, merah untuk terbuang. Dipakai pada daftar di S5 bila ada.

### 6.10 Kolom isian
Label di atas (ikon opsional + Paragraph 2 Medium), kolom radius 12, isi Background 300, tinggi **~**52, teks Paragraph 1 Regular, placeholder `textSecondary`. Fokus: garis tepi Primary 500 (2 dp). Galat: garis tepi Danger 600 dan **banner galat berbentuk pil** di bawah kolom (Danger 100, ikon `error_outline`, teks Label 1 Medium Danger 700). Kolom password memiliki tombol tampilkan atau sembunyikan.

### 6.11 Dialog
Radius 20, padding 24, rata tengah: ikon atau emoji dalam lingkaran Primary 100, judul (Subheading 1 SemiBold), pesan (Paragraph 2, `textSecondary`), lalu dua tombol pil berdampingan (Sekunder di kiri, Primer di kanan). Dialog konfirmasi destruktif memakai varian Bahaya untuk tombol kanan. **Apresiasi (S4)** bukan dialog: layar penuh (bagian 6.22).

### 6.12 Snackbar
Latar Text 500 `#1E1E1E`, teks putih (Paragraph 2), radius 12, melayang 16 dp di atas bilah navigasi. Aksi (mis. "Urungkan") berwarna Primary 200.

### 6.13 Lain-lain
- **Pencacah jumlah:** pil dengan tombol `−` dan `+` serta angka di tengah (area sentuh tiap tombol 48).
- **Checkbox dan radio:** terisi Primary 500, tanda putih.
- **Keadaan kosong:** lingkaran Primary 100 berisi ikon atau emoji, kalimat Paragraph 1 SemiBold di bawahnya, satu kalimat petunjuk (`textSecondary`). Teks mengikuti PRD bagian 10.9.
- **Indikator memuat:** `CircularProgressIndicator` Primary 500.

### 6.14 Chip filter
*Catatan v1.2: chip filter di S1 mengikuti 13.4. Chip filter S6 tidak berubah.*
Pil tinggi **~**36, Label 1 SemiBold. Aktif: isi Primary 500, teks putih. Tidak aktif: isi putih, garis Background 600, teks `textSecondary`. Deret dapat digulir ke samping. Dipakai di Beranda (Hari Ini, Besok, Lusa, Minggu Ini) dan Resep (kategori).

### 6.15 Pilihan penyimpanan dan satuan
Deretan pil sejenis radio (satu terpilih). Terpilih: isi Primary 500, teks putih, ikon centang kecil. Tidak terpilih: isi Background 300, teks Text 500. Berlaku untuk Jenis Penyimpanan dan pemilih satuan di S2.

### 6.16 Dropdown dan kolom ketik berpencarian
Kolom seperti 6.10 dengan panah bawah. Daftar pilihan muncul sebagai lembar di bawah kolom (radius 12, maksimal tinggi 5 baris, dapat digulir), tiap baris 48 dp dengan ikon kategori bila ada. Kolom ketik menyaring daftar saat mengetik. Opsi "Lainnya" selalu di akhir.

### 6.17 Kartu grafik (S5)
Kartu radius 16, isi Background 300, padding 16. Judul (Subheading 2 SemiBold) di kiri dan tautan Teks "Lihat Rincian" di kanan. **Diagram lingkaran:** cincin tebal, persen di tengah (Heading 4 SemiBold) dengan keterangan Label 1, dua legenda berikon titik di bawah (angka dan teks). **Batang:** lebar batang **~**24, sudut atas bulat, nilai di atas batang (Label 1), label sumbu X (Label 1, `textSecondary`), garis bantu Background 600. Warna di bagian 2.2. Keadaan kosong: ikon dan "Belum ada data" di dalam kartu. Hormati skala font 1,3x: label X boleh dipersingkat ("Mg 1").

### 6.18 Lonceng notifikasi dan baris notifikasi
Lonceng 24 di title bar kanan beranda, area sentuh 48, titik Danger 600 **~**8 di pojok bila ada yang belum dibaca. Baris notifikasi: kartu 6.4 tanpa penanda kiri, judul Paragraph 2 SemiBold (belum dibaca) atau Medium (sudah dibaca), isi Label 1 `textSecondary`, waktu di kanan. Tombol Primer besar "Tandai Sudah Dibaca" tertambat di bawah.

### 6.19 Splash
*Catatan v1.2: frame putih S0 mengikuti 13.10.*
Frame 1: latar Primary 500, lingkaran garis besar samar (Primary 400, transparansi ~30%), logo di lingkaran Primary 100, nama "habisin" putih, pil tagline (isi Primary 600, teks putih), teks bawah Primary 100. Frame 2: latar putih, logo di lingkaran Primary 500, nama Heading 3 Bold, tagline Primary 500 SemiBold, indikator kemajuan Primary 500. Transisi memudar 250 ms.

### 6.20 Kartu resep dan kartu artikel
*Catatan v1.2: grid kartu resep di S6 mengikuti 13.8 dan kartu resep di S3 mengikuti 13.7. Kartu artikel tidak berubah.*
**Resep:** kartu radius 16, isi Background 300, foto atas (rasio **~**4:3, sudut atas 16), judul Paragraph 2 SemiBold maksimal 2 baris, baris info Label 1 `textSecondary` dengan ikon (bahan tersedia, durasi). Tanpa foto: penampung lingkaran Primary 100 berisi 🍽️. **Resep di S3** memakai kartu ini lebih kecil (lebar **~**160) dalam daftar tergulir. **Artikel:** baris kartu dengan gambar kiri (**~**88 × 88, radius 12), judul Paragraph 2 SemiBold (2 baris), ringkasan Label 1 `textSecondary` (2 baris), tanggal Label 1. Tanpa gambar: penampung Primary 100 berisi 📰.

### 6.21 Detail resep
*Catatan v1.2: S6b mengikuti 13.9. Bagian ini tetap sebagai acuan umum untuk hal yang tidak diatur di 13.9.*
Foto penuh lebar di atas, lembar putih naik dengan sudut atas 20 menutupi bagian bawah foto. Judul (Subheading 1 SemiBold), durasi (ikon jam + Label 1), ringkasan (Paragraph 2, tiga baris dengan "Selengkapnya"), pemilih segmen 6.7. **Baris bahan:** kartu 6.4 tanpa penanda kiri: ikon kategori, nama (Paragraph 2 SemiBold), info stok atau kebutuhan (Label 1 `textSecondary`), ikon di kanan: `check_circle` Primary 500 (tersedia) atau `cancel` Danger 600 (belum dimiliki). Ikon dan bentuknya berbeda, jadi status tidak hanya warna. Cara masak: daftar bernomor Paragraph 2, jarak antar langkah 12. Tombol Primer besar "Sudah Dimasak" tertambat di bawah.

### 6.22 Layar sukses (S4 Masak Sukses, S10 Login Sukses)
Layar putih penuh, konten di tengah: judul (Subheading 1 SemiBold, S4 "Luar Biasa!"), ikon `verified` Primary 500 ukuran **~**96, "Selamat!" (Heading 2 Bold untuk S4), kalimat Paragraph 2 `textSecondary` rata tengah dengan angka Rp dan CO₂e ditebalkan (SemiBold, Primary 700), keterangan kecil Label 1 `textSecondary`, tombol Primer "Tutup" (S4). S10 tanpa tombol. Animasi: ikon membesar dari 0,9 ke 1 (bagian 9).

### 6.23 Foto profil
Lingkaran **~**96 dengan garis Primary 100 (3 dp), isi foto atau inisial (Heading 3 SemiBold, Primary 700 di atas Primary 100). Tombol "Ubah Foto" varian Primer kecil di bawahnya, lalu teks bantu Label 1 `textSecondary`. Avatar kecil di Beranda **~**40.

### 6.24 Baris pengaturan
Kartu radius 16 berisi baris 56 dp: ikon (24, Text 500), judul Paragraph 2 Medium, nilai atau panah kanan di sisi kanan, pemisah Background 600. Judul seksi (Label 1 SemiBold, `textSecondary`, huruf besar) di atas kartu. Saklar: terisi Primary 500. Tombol "Keluar": Bahaya penuh lebar di bawah.

## 7. Pemetaan layar ke komponen

| Layar | Komponen utama |
|---|---|
| S0 Splash | Splash (6.19) |
| S8 Masuk | Logo Habisin, kolom isian (6.10), tombol Primer besar, tautan Teks "Lupa Sandi?" dan "Daftar sekarang", banner galat pil |
| S9 Daftar | Title bar kembali, lima kolom isian (nama, telepon dengan awalan +62, email, sandi, konfirmasi), teks bantu, tombol Primer besar, tautan Teks |
| S10 Login Sukses | Layar sukses (6.22) |
| S16 Lupa Sandi | Seperti S8: kolom isian, tombol Primer, hitung mundur "Kirim ulang kode" (tautan Teks) |
| S1 Beranda | Header avatar dan lonceng (6.18, 6.23), kartu hero (6.8), judul seksi dengan tautan Teks, chip filter (6.14), kartu bahan (6.4), kartu artikel (6.20), banner Info izin notifikasi, keadaan kosong, navigasi bawah (6.2) |
| S11 Notifikasi | Title bar kembali, baris notifikasi (6.18), tombol Primer besar |
| S18 Detail Artikel | Title bar kembali, gambar, judul, isi teks, baris sumber |
| S12 Daftar Bahan | Title bar kembali, kartu bahan (6.4), tombol Primer besar "Tambah Item +" tertambat, keadaan kosong |
| S2 Tambah Bahan | Title bar kembali, dropdown (6.16), pilihan penyimpanan dan satuan (6.15), kolom isian tanggal (6.10), pencacah jumlah (6.13), kolom emisi hanya baca, tombol Primer besar "Simpan" |
| S3 Detail Bahan | Title bar kembali, kartu info bahan dengan chip status (6.6), blok "Informasi Penyimpanan", daftar tergulir kartu resep kecil (6.20), tombol Primer "Sudah Dimasak", Sekunder "Edit Detail", Bahaya "Buang Bahan" |
| S6 Resep | Title bar dengan ikon cari, chip filter (6.14), banner informasi, grid kartu resep (6.20), navigasi bawah |
| S6b Detail Resep | Detail resep (6.21), pemilih segmen (6.7), tombol Primer besar |
| S4 Masak Sukses | Layar sukses (6.22) |
| S5 Ringkasan | Pemilih segmen periode (6.7), tiga kartu grafik (6.17), navigasi bawah |
| S13 Rincian Bahan | Title bar kembali, baris riwayat (6.9) dengan lencana (6.6) |
| S7 Pengaturan | Baris pengaturan (6.24), dialog konfirmasi untuk Keluar, Cadangkan, Pulihkan (6.11), navigasi bawah |
| S14 Profil Saya | Foto profil (6.23), tiga kolom isian (6.10), tombol Primer dan Sekunder berdampingan |
| S15 Ubah Kata Sandi | Tiga kolom isian dengan tombol tampilkan, tombol Primer |
| S17 Kebijakan Privasi | Title bar kembali, teks bergulir |

*Catatan v1.2: untuk S0, S1, S12, S3, S6, dan S6b komponen yang berlaku ada di bagian 13, bukan di kolom "Komponen utama" di atas.*

## 8. Implementasi tema Flutter

- `useMaterial3: true`, **`ColorScheme` dibuat eksplisit dari token** (bukan `ColorScheme.fromSeed`): `primary` = Primary 500, `onPrimary` = putih, `primaryContainer` = Primary 100, `onPrimaryContainer` = Primary 700, `surface` = putih, `onSurface` = Text 500, `error` = Danger 600, `outline` = Background 600.
- `fontFamily: 'Poppins'`, `textTheme` dipetakan dari `app_text_styles.dart`.
- Atur tema komponen: `FilledButtonTheme`, `OutlinedButtonTheme`, `InputDecorationTheme`, `CardTheme`, `DialogTheme`, `SnackBarTheme`, `BottomSheetTheme`, dan `NavigationBarTheme` sesuai bagian 4 dan 6.
- Berkas: `lib/core/theme/app_colors.dart`, `app_text_styles.dart`, `app_theme.dart`.

## 9. Gerak

- Durasi 150–250 ms, kurva `easeOut`. Tidak ada animasi berulang.
- Layar sukses (S4, S10): ikon membesar dari 0,9 ke 1 dan teks memudar. Dialog: memudar dan membesar dari 0,95 ke 1. Kartu hilang saat statusnya berubah: memudar dan mengecil tinggi 200 ms.
- Hormati `MediaQuery.disableAnimations`: bila aktif, tanpa animasi.

## 10. Aksesibilitas

- Kontras teks minimal 4,5:1 (nilai sudah dihitung di bagian 2). Komponen non-teks minimal 3:1.
- Target sentuh 48 dp. Semua tombol ikon memiliki `Semantics` atau `tooltip` berbahasa Indonesia.
- Status tidak hanya warna (bagian 2.3).
- Urutan fokus mengikuti urutan baca. Pesan galat dibacakan pembaca layar (`liveRegion`).

## 11. Aturan untuk agen AI

1. Jangan menulis hex, ukuran font, radius, atau jarak langsung di widget. Pakai token dan tema.
2. Jangan menambah warna di luar palet kecuali `textSecondary` (`#666666`) dan token di 13.1.
3. Jangan memakai gaya Display, Heading 1, Label 2, atau ukuran di bawah 12 px.
4. Jangan memakai nama, logo, atau ilustrasi "Wastless". Logo Habisin diekspor dari Figma ke `assets/images/logo.png`.
5. Jangan mengunduh font saat runtime. Jangan menambah paket ikon tanpa mencatatnya di `DECISIONS.md`.
6. Tidak ada mode gelap.
7. Bila komponen yang dibutuhkan tidak ada di dokumen ini, bangun dengan token yang sama dan catat di `DECISIONS.md`.

## 12. Belum pasti dan perlu dilengkapi pemilik produk

| Hal | Catatan |
|---|---|
| Radius, padding, dan ukuran bertanda **~** | Cek di Figma lalu perbarui bagian 4 dan 6. Nilai [~] di bagian 13 diperiksa pemilik lewat tangkapan layar HP |
| Ikon peluncur Android (launcher icon) | Buat dari logo Figma. Sampai tersedia, gunakan lingkaran Primary 500 dengan huruf "H" putih |
| Berkas font Poppins | Unduh dari sumber resmi (lisensi OFL) dan taruh di `assets/fonts/` |
| Ekspor ikon SVG (opsional) | Hanya bila ingin ikon sama persis dengan referensi |
| Ilustrasi bahan makanan | Sementara emoji. Ganti bila ada aset sendiri |
| Lisensi kit referensi | Pastikan kit boleh dijadikan acuan. Cantumkan sumbernya di laporan |

## 13. Penyelarasan Figma v1.2 (S0, S1, S12, S3, S6, S6b)

### 13.0 Lingkup dan prioritas
- Bagian ini berlaku **hanya** untuk: S0 Splash (frame putih), S1 Beranda (kartu hero dan daftar "Bahan Hampir Kedaluwarsa"), S12 Daftar Bahan, S3 Detail Bahan, S6 Resep (banner dan grid), S6b Detail Resep, S13 Rincian Bahan (13.12). Untuk layar dan komponen ini, **bagian 13 mengalahkan bagian lain dokumen ini dan Figma-PNG**. Untuk semua yang lain, bagian 1 sampai 12 tetap berlaku dan tidak boleh diubah.
- Untuk layar-layar ini tampilan **mengikuti Figma**: kartu putih dengan bayangan, bukan abu datar (menyimpang dari bagian 1 dan 4 hanya di sini).
- Tanda **[F]** = nilai persis dari ekspor kode Figma. Tanda **[~]** = perkiraan dari gambar Figma (ukuran dp = piksel gambar dibagi 2), boleh disetel setelah pemilik memeriksa tangkapan layar HP; catat nilai akhir di `DECISIONS.md`.
- Keputusan pemilik: (1) teks 10 dan 11 px di Figma dinaikkan menjadi 12; (2) badge kuning memakai teks gelap; (3) teks sekunder di kartu memakai warna `ink` seperti Figma; (4) warna status mengikuti ambang PRD 10.2, bukan warna di Figma.
- **Teks panjang dan data baru:** aturan 13.13 berlaku untuk semua layar bagian 13 dan menang bila ada rincian lain yang tampak bertentangan.
- Larangan tetap: tidak ada hex, `fontSize`, radius, atau jarak literal di widget. Semua lewat token di `core/theme`. `check_tokens.ps1` harus tetap 0 temuan.
- **Tidak boleh berubah** (selain yang tertulis di bagian 13): header Beranda, seksi Artikel (kartu dan detail), navigasi bawah dan tombol tengah, title bar dan chip filter S6, S5, S7, S14, S15, S8, S9, S16, S2, S11, S4, dialog, snackbar, serta semua logika, data, API, dan skema.

### 13.1 Token baru (tambahkan, jangan mengganti yang lama)
Warna [F]:

| Token | Nilai | Dipakai untuk |
|---|---|---|
| `ink` | `#0A2533` | Judul dan info kartu, nilai di kartu informasi |
| `tileBg` | `#E6EBF2` | Latar kotak gambar bahan |
| `badgeYellow` | `#F1C40F` | Badge status "Segera" |
| `amber` | `#F39C12` | Teks "Hemat Rp" dan ikon banner Resep |
| `chipIdleBg` | `#F1F5F5` | Chip filter tidak aktif |
| `chipIdleBorder` | `#8A94A6` alfa 20% | Garis chip filter |
| `shadowTint` | `#053336` alfa 10% | Bayangan kartu |

Warna palet yang dipakai ulang: Primary 500, Danger 600, Success 600 `#229B29` (chip aktif Beranda), Background 200, Text 200, Text 100, `textSecondary`. Pengecualian untuk aturan 11.2: token di tabel ini sah dipakai.

Gaya teks (Poppins):

| Token | Ukuran / bobot | Dipakai untuk |
|---|---|---|
| `screenTitle` | 18 / 700 | Judul title bar |
| `sectionTitle` | 16 / 700 | Judul seksi |
| `sectionLink` | 13 / 700, Primary 500 | "Lihat Semua" |
| `cardTitle` | 15 / 700, `ink` | Nama bahan di kartu |
| `cardMeta` | 13 / 400, `ink` | Lokasi dan jumlah di kartu |
| `badgeText` | 12 / 600 | Badge status |
| `chipText` | 14 / 400 | Chip filter |
| `heroLabel` | 12 / 400, Text 200 | Label kartu emisi |
| `heroValue` | 20 / 700, Text 100 | Angka emisi |
| `heroSave` | 16 / 500, `amber` | "+Hemat Rp ..." |
| `detailName` | 16 / 700, `ink` | Nama di kartu atas S3 |
| `detailLabel` | 14 / 400, `textSecondary` | Label kartu informasi S3 |
| `detailValue` | 16 / 700, `ink` | Nilai kartu informasi S3 |

Bentuk dan bayangan [F]: radius kartu 16, kotak gambar 8, chip 40, badge pil penuh. Bayangan kartu: warna `shadowTint`, blur 16, offset (0, 2), tanpa spread.

### 13.2 Kartu bahan (S1, S12, S6b)
Sebelum mengubah widget kartu bahan yang ada, cari semua pemakaiannya. Bila dipakai di layar lain (mis. Notifikasi), **buat widget baru** (`KartuBahanV2`) dan biarkan yang lama.

[F] Kartu putih, radius 16, bayangan token, padding vertikal 16 dan horizontal 15, jarak antar kartu 12. **Tanpa garis penanda kiri dan tanpa isi abu.**
- Kiri: kotak gambar 48 × 48, radius 8, isi `tileBg`. Gambar **kategori** (`assets/images/categories/<id>.png`) dengan `BoxFit.cover`, diklip radius 8. Bukan lingkaran.
- Tengah (jarak 16 dari kotak): baris 1 nama (`cardTitle`, satu baris, elipsis), jarak 6, baris 2 lokasi simpan dan jumlah (`cardMeta`). **Lokasi dan jumlah berdampingan, rata kiri, dengan jarak tetap 16** (`Row` dengan `mainAxisSize.min`; tidak boleh ada `Spacer`, `Expanded`, atau `spaceBetween` di antara keduanya). Contoh: `Suhu Ruang    150 gr`. Teks satuan mengikuti yang sudah tampil di aplikasi (mis. "gram"), jangan diubah. **Satu baris dan jumlah tidak boleh terpotong**; bila sempit, lokasi yang boleh terpotong.
- Kanan: badge status (13.3) **di tengah vertikal kartu**, rata kanan (permintaan pemilik v1.2.1; Figma menaruhnya rata atas). Seluruh isi baris (kotak gambar, kolom teks, badge) disejajarkan ke tengah vertikal. Seluruh kartu dapat diketuk menuju S3 (perilaku lama).
- Beranda memakai susunan baris kedua yang sama dengan Daftar Bahan, supaya tidak terpotong seperti "250 gra…".

### 13.3 Badge status
[F] Pil penuh, isi solid, padding vertikal 4 dan horizontal 12, tanpa ikon, teks `badgeText`. Status dibedakan oleh teks, bukan hanya warna. Warna mengikuti ambang PRD 10.2:

| Sisa hari | Teks | Isi | Warna teks |
|---|---|---|---|
| lewat | "Lewat N hari" | Danger 600 | putih |
| 0 | "Hari ini" | Danger 600 | putih |
| 1 | "Besok" | `badgeYellow` | `ink` |
| 2 | "Lusa" | `badgeYellow` | `ink` |
| lebih dari 2 | "N Hari Lagi" | Primary 500 | putih |

Di Figma "Lusa" hijau. Di sini kuning karena ambang PRD (1 sampai 2 hari = Segera) disetujui pemilik. Tabel 2.3 tetap berlaku di layar lain.

### 13.4 Chip filter Beranda (S1)
[F] Pil radius 40, padding vertikal 9 dan horizontal 24, `chipText`, jarak antar chip 8, deret **dapat digulir ke samping** (chip terakhir boleh terpotong di tepi layar, itu disengaja). Aktif: isi Success 600, teks putih, bayangan blur 8 warna `#6AA3A6` alfa 10%. Tidak aktif: isi `chipIdleBg`, garis 1 dp `chipIdleBorder`, teks hitam. Label tetap dari PRD: Hari Ini, Besok, Lusa, Minggu Ini. Perilaku filter tidak berubah.

### 13.5 S1 Beranda
Yang diubah: kartu hero dan seksi "Bahan Hampir Kedaluwarsa". Padding horizontal halaman tidak berubah.

**Kartu hero** (emisi dan rupiah **dipisah**, satu kartu dua bagian, lebar penuh halaman):
- Bagian atas [F]: isi Primary 500, sudut atas radius 16, padding sekitar 12 [~]. Kiri lingkaran ikon 36 (isi Primary 100 alfa 30%, ikon `eco_outlined` putih). Di sebelahnya label "Total Emisi Karbon Berhasil Dicegah" (`heroLabel`) dan angka (`heroValue`), contoh "14,2 kg CO₂e". Hiasan lingkaran garis besar samar di kanan [~], tidak boleh menimpa teks.
- Bagian bawah [F]: sudut bawah radius 16, isi `badgeYellow` alfa 10% di atas putih, padding 12 vertikal dan 25 horizontal. Kiri "+Hemat Rp 120.000" (`heroSave`). Kanan tombol pil "Lihat Detail": isi Background 200, garis 1 dp Text 200, padding 8 vertikal dan 12 horizontal, teks 12 `ink`.
- Data dan tujuan "Lihat Detail" tidak berubah (total bulan berjalan dari bahan `cooked`, tujuan S5).

**Seksi "Bahan Hampir Kedaluwarsa":** baris judul "Bahan Hampir Kedaluwarsa" (`sectionTitle`, **satu baris**, `Expanded`, elipsis bila terpaksa) dengan "Lihat Semua" (`sectionLink`) di kanan, jarak ke chip 7. Lalu chip filter (13.4), jarak 15 ke kartu pertama, lalu kartu bahan (13.2). Aturan daftar lama (urutan, jumlah) dipertahankan.

### 13.6 S12 Daftar Bahan
Title bar: tombol kembali kiri (ikon 16), judul "Daftar Bahan Makanan" (`screenTitle`, tengah). Kartu bahan (13.2) dengan margin horizontal 24 [F], jarak 12, ruang bawah cukup agar kartu terakhir tidak tertutup tombol. Tombol "Tambah Item +", keadaan kosong, dan perilaku lain **tidak diubah**.

### 13.7 S3 Detail Bahan
Padding horizontal halaman 16 [~]. Urutan:
1. **Kartu atas:** kartu putih radius 16 dengan bayangan, padding 16. Kiri kotak gambar 76 × 76 radius 12, isi `tileBg`, garis 1 dp `chipIdleBorder` [~]. Kanan: nama (`detailName`) dan badge status (13.3) di kanan atas; di bawah nama, baris "280 gr    Rp17.000" (14, `textSecondary`, jarak 12). Format rupiah titik ribuan benar (Figma menulis "17.0000", salah ketik).
2. **Kartu "Informasi Penyimpanan":** kartu putih radius 16 dengan bayangan, padding 20, judul `sectionTitle`. **Grid 2 kolom lebar sama**, jarak baris 16 dan kolom 16: baris 1 "Lokasi Simpan" dan "Tanggal Beli", baris 2 "Kedaluwarsa" dan "Potensi Emisi Karbon". Tiap sel: label (`detailLabel`) di atas, nilai (`detailValue`) di bawah, jarak 4, **rata kiri dan sejajar atas**, tinggi baris sama; nilai boleh membungkus di skala 1,3x tanpa merusak sejajar.
   - Kedaluwarsa: "01 Nov 2026 (1 hari)" atau "(Lewat N hari)", warna menurut status (Danger 600, Warning 700 `#B78B02`, Primary 500). Bila tanggal perkiraan, tambah teks 12 "Perkiraan" di bawah nilai.
   - Potensi Emisi: "~2,47 kg CO₂e" (awalan tilde, **tanpa** baris "Estimasi" terpisah), warna Danger 600 [~]. Bila tidak ada: "-".
3. **"Inspirasi Masak Dari {nama}"** (`sectionTitle`) dengan "Lihat Semua" (`sectionLink`). Daftar tergulir ke samping, jarak 12. Kartu resep: lebar 200 [~], putih radius 16 dengan bayangan, padding 12; gambar rasio 4:3 radius 12; judul 14 / 700 `ink` maksimal 2 baris; baris info 12 `textSecondary` ikon 14: "N Bahan Tersedia" dan "20 mnt". Aturan pencocokan tidak berubah.
4. **Tombol** (di dalam konten yang di-scroll, urutan lama): "Sudah Dimasak" Primer lebar penuh, tinggi 52, pil, ikon centang, teks 16 / 700 putih. Di bawahnya dua tombol sejajar sama lebar, jarak 12, tinggi 46: "Edit Detail" (putih, garis Primary 500, teks Primary 500) dan "Buang Bahan" (isi Danger 600, teks putih). Perilaku tombol tidak berubah. Menggantikan ukuran di 6.1a untuk layar ini.

### 13.8 S6 Resep
Yang diubah: banner dan grid. Title bar, ikon cari, chip filter kategori, dan navigasi bawah tidak berubah.
- **Banner** "Wah, ada {n} resep cocok untuk stokmu!": isi `badgeYellow` alfa 15%, radius 12, padding 10 vertikal dan 12 horizontal, ikon yang sudah ada diwarnai `amber`, teks 13 / 500 `ink`. Menggantikan banner biru.
- **Grid** dua kolom, padding horizontal halaman 20, jarak kolom dan baris 12. Kartu putih, radius 16, bayangan token, padding 8. Gambar rasio 16:10 radius 12 (penampung bila tak ada foto, seperti sekarang). Di bawahnya, padding 8: judul 14 / 700 `ink` maksimal 2 baris dan **selalu menyediakan tinggi dua baris** (judul satu baris tetap memakai tinggi dua baris), jarak 4, lalu "N Bahan Tersedia" (ikon `menu_book_outlined` 14) dan durasi "20 mnt" (ikon jam 14), 12 `textSecondary`, masing-masing satu baris.
- **Tinggi kartu mengikuti isi.** Pakai `SliverGridDelegateWithFixedCrossAxisCount` dengan `mainAxisExtent` terhitung: tinggi gambar ((lebar kartu − 16) ÷ 1,6) + blok teks (dua baris judul + dua baris info + jarak, dikali `MediaQuery.textScalerOf(context).scale(1)`) + padding 16. **Tidak boleh ada overflow** (tanda kuning-hitam "BOTTOM OVERFLOWED") pada judul satu maupun dua baris, di skala font 1,0 dan 1,3; bila ada, itu berarti gagal. Beri sedikit ruang cadangan (sekitar 8 dp) di bawah baris info, tetapi **tidak boleh ada ruang kosong besar**.

### 13.9 S6b Detail Resep
- **Foto atas:** penuh lebar, tinggi 240 [~], `BoxFit.cover`, naik sampai di bawah status bar (app bar transparan, **tanpa teks "Detail Resep"**). Tombol kembali: lingkaran putih 40 berisi panah, kiri atas dalam area aman. Penampung bila tak ada foto.
- **Lembar putih** menimpa bagian bawah foto 24 dp, sudut atas radius 24 [~], padding horizontal 20, ikut di-scroll bersama foto.
- **Judul** (20 / 700 `ink`, membungkus) dan di kanan ikon jam dengan durasi (13, `textSecondary`). **Ringkasan** (14, `textSecondary`, maksimal 3 baris) diakhiri "Selengkapnya" (14 / 700, Primary 500). Saat dibuka: ringkasan penuh lalu blok **"Bahan dan takaran"**, daftar teks semua bahan resep (bahan katalog **dan** bumbu), satu baris per bahan: "nama" bila jumlah belum ada, atau "nama, jumlah satuan" bila ada. "Sembunyikan" menutupnya.
- **Pemilih segmen** Bahan | Cara Masak: tinggi 48, pil, isi putih, garis 1 dp Primary 500. Aktif: isi Primary 500, teks putih 14 / 600. Tidak aktif: teks Primary 500 14 / 600 [~]. Dua segmen sama lebar di dalam wadah berpadding 4; segmen aktif adalah pil penuh (radius penuh) di dalam wadah. **Tidak boleh ada bagian yang terpotong**: tepi kiri dan kanan wadah maupun segmen tampak membulat penuh, juga di skala font 1,3 dan saat tab Cara Masak aktif. Menggantikan 6.7 untuk layar ini.
- **Tab Bahan:** hanya bahan dengan `ingredient_id` (bahan katalog). **Bumbu (id null) tidak tampil sebagai kartu**, hanya di teks "Bahan dan takaran". Tiap bahan memakai kartu bahan (13.2) tanpa badge: gambar **kategori bahan itu sendiri** (bukan satu gambar untuk semua baris), nama (`cardTitle`), baris kedua: bila ada stok, lokasi dan jumlah stok dengan kedaluwarsa terdekat ("Chiller    800 gr"); bila tidak ada, "Belum Tersedia". Di kanan, **di tengah vertikal baris** (bukan rata atas), tiga kondisi: **cukup** = lingkaran 24 berisi centang putih (isi Primary 500); **stok kurang** = label pil kecil "Stok kurang" (isi `badgeYellow`, teks `ink`, `badgeText`) yang menggantikan lingkaran; **belum tersedia** = lingkaran 24 berisi silang putih (isi Danger 600) dengan baris kedua kartu "Belum Tersedia". Takaran resep tidak ditulis di kartu (lihat PRD 10.7). Urutan sesuai PRD 10.7.
- **Tab Cara Masak:** tidak berubah.
- **Tombol bawah** "Sudah Dimasak": Primer lebar penuh, tinggi 52, pil, ikon centang, teks 16 / 700, margin horizontal 20, melekat di bawah dengan latar putih dan padding area aman. Nonaktif: isi Background 600, teks Text 300 (logika aktif atau nonaktif tidak berubah).

### 13.10 S0 Splash (frame putih)
Hanya frame putih. Bila ada frame hijau, biarkan.
- **Logo:** tampilkan `assets/images/logo.png` **apa adanya** (`Image.asset`), **tanpa** lingkaran atau latar yang digambar kode di belakangnya dan tanpa klip, diameter 101 dp [~]. Di belakangnya dua lingkaran halo digambar kode: diameter 146 (Primary 100 alfa 25%) dan 128 (Primary 100 alfa 60%) [~], sepusat. **Seluruh kelompok (halo, logo, tiga baris teks) berada di tengah vertikal layar**, di area di atas blok pemuatan, bukan menempel di atas layar atau di bawah status bar.
- **Teks:** "Habisin" 36 / 700 `#1E1E1E`, tagline "Dapur Hemat, Bumi Selamat" 16 / 600 Primary 500, kalimat "Habisin sebelum basi, masak tanpa sisa." 14 / 400 `textSecondary`, rata tengah, jarak antar teks 8.
- **Pemuatan:** ganti indikator lingkaran dengan **bilah linear** di sekitar 90% tinggi layar: lebar 120, tinggi 6, ujung membulat, trek `chipIdleBg`, isian Primary 500 (indeterminate). Di bawahnya "Memuat data bahan dapur..." 14 / 600 `textSecondary`. Logika splash tidak berubah.

### 13.11 Catatan kontras (untuk pemilik)
Mengikuti Figma menghasilkan pasangan warna di bawah 4,5:1: putih di atas Success 600 (chip aktif, sekitar 3,9:1) dan `amber` di atas krem (sekitar 2,3:1). Warna Figma dipertahankan atas permintaan pemilik. Bila sulit dibaca di HP, ganti `amber` ke Warning 800 `#936D01` dan chip aktif ke Primary 500.

### 13.12 S13 Rincian Bahan
Dibuka dari Ringkasan (S5). Aturan nilai dan data tetap di PRD 9.4 dan 10.8; bagian ini hanya mengatur tampilan. Ukuran dp = piksel gambar Figma dibagi 2.
- **Title bar:** panah kembali kiri (ikon 16), judul "Rincian Bahan" (`screenTitle`, tengah).
- **Pemilih periode "Bulan ini | Semua Waktu": tetap ada, tampilan dan perilakunya tidak diubah** (nilai awal dari periode di S5), di bawah title bar seperti sekarang.
- **Daftar:** latar putih, margin horizontal 24, jarak antar kartu 12, ruang bawah cukup. Terbaru dulu. Keadaan kosong tidak berubah.
- **Kartu:** sama dengan kartu bahan (13.2): putih, radius 16, bayangan token, padding vertikal 16 dan horizontal 15; kotak gambar 48 × 48 radius 8 isi `tileBg` dengan gambar kategori (bukan lingkaran), berada di tengah vertikal terhadap tiga baris teks.
- **Isi teks: grid 3 baris × 2 kolom.** Satu `Column` berisi tiga `Row`, masing-masing satu item kiri (`Expanded`) dan satu item kanan yang **rata kanan pada tepi dalam kartu yang sama**, disejajarkan ke tengah vertikal per baris:

| Baris | Kiri | Kanan (rata kanan) |
|---|---|---|
| 1 | Nama (`cardTitle`) | Badge status |
| 2 | Jumlah dengan satuan (`cardMeta`) | Nilai rupiah (`cardMeta`) |
| 3 | Tanggal (12 `textSecondary`) | Nilai karbon (`cardMeta`) |

  Dengan begitu badge, rupiah, dan karbon selalu lurus di satu garis tepi kanan pada semua baris, apa pun panjang jumlahnya. Susunan ini sengaja berbeda dari Figma (rupiah di samping jumlah) karena di lebar sekitar 360 dp susunan Figma tidak muat dan membuat rupiah turun baris dan tidak sejajar.
- **Jarak vertikal:** nama ke jumlah dan jumlah ke tanggal masing-masing sekitar 2 dp (token spasi di `core/theme`). Tinggi baris teks diatur lewat gaya teks di `core/theme`, bukan literal di widget. Padding kartu tidak berubah.
- **Jumlah dan satuan** seperti yang sudah tampil ("150 gram", "2 ikat", "1 kg"), jangan diubah. **Tanggal** tetap tampil, isi dan format tidak diubah.
- **Badge:** pil penuh solid, tanpa ikon, `badgeText`: "Sudah Dimasak" isi Primary 500 teks putih; "Terbuang" isi Danger 600 teks putih. Menggantikan lencana pastel berikon (tampilan diatur design.md, bukan PRD).
- **Nilai (sesuai PRD 10.8):** `cooked`: rupiah dan karbon berwarna Primary 500, tanpa tanda tambahan. `wasted`: rupiah "-Rp8.000" dan karbon berwarna Danger 600. Nilai `null` tampil "-" berwarna `ink` **di posisi kanan barisnya** (baris tidak dihilangkan). Karbon tidak boleh abu-abu. Format rupiah tanpa spasi, semua angka tidak berubah.

### 13.13 Teks panjang dan data baru (semua layar bagian 13)
Prinsip: **tata letak tidak boleh bergantung pada panjang data.** Item kiri mengalah (elipsis), item kanan mengecil (tidak turun baris), dan kartu tidak pernah overflow.

| Elemen | Aturan |
|---|---|
| Nama bahan atau resep di kartu bahan dan baris S13 | Satu baris, elipsis. Tidak boleh mendorong badge atau nilai kanan |
| Judul resep di grid S6 | Maksimal 2 baris dengan elipsis, tinggi 2 baris selalu disediakan (13.8) |
| Judul di S6b dan S3 | Boleh membungkus, tidak dipotong |
| Jumlah dengan satuan | Satu baris, elipsis. Pada baris kedua kartu bahan (13.2), lokasi simpan dipotong lebih dulu daripada jumlah |
| Nilai kanan (badge, rupiah, karbon) | Satu baris, `softWrap` mati, lebar maksimum **50% lebar area teks**; bila lebih lebar, mengecil dengan `FittedBox(scaleDown)`, bukan membungkus. Angka sangat besar tetap harus muat (mis. "Rp1.250.000", "12,34 kg CO₂e") |
| Badge | Teks tetap dari daftar label (13.3 dan 13.12), tidak dipotong dan tidak diperkecil |
| Tanggal | Satu baris, format "d MMM yyyy", tidak dipotong |
| Nilai kosong | Tampil "-" di posisi yang sama, baris tidak dihilangkan |
| Gambar tidak ada | Penampung, ukuran kotak tetap |

Bahan, resep, atau kategori baru **tidak boleh memerlukan perubahan tata letak**: semuanya harus lolos aturan di atas apa adanya.

**Uji wajib** untuk setiap perubahan layar di bagian 13, di skala font 1,0 dan 1,3: nama 40 karakter, "Rp1.250.000", "12,34 kg CO₂e", jumlah "1.250 gram", nilai kosong "-", dan baris dengan nilai terbuang. Hasil yang diterima: tidak ada overflow, tidak ada item kanan yang turun baris, dan badge, rupiah, serta karbon tetap lurus di tepi kanan yang sama.
