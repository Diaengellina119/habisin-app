# design.md: Panduan Desain Habisin

| | |
|---|---|
| Versi | 1.1 (6 November 2026) |
| Pasangan | `PRD_Teknis_Habisin.md` v2.2 dan ekspor Figma di `figma/` |
| Platform | Android (Flutter, Material 3), mode terang saja |
| Sumber | Kit UI referensi "Wastless" (komponen, palet, tipografi, ikon). Dipakai sebagai acuan gaya. **Nama, logo, dan ilustrasi merek referensi tidak boleh dipakai** |

## 0. Cara memakai dokumen ini

- **Untuk perilaku dan alur, PRD menang. Untuk tampilan, dokumen ini menang.**
- **Tata letak mengikuti ekspor Figma pemilik produk (`figma/`).** Warna latar krem di Figma adalah efek tone layar, abaikan: latar tetap putih. Bila Figma dan dokumen ini berbeda soal warna, font, atau ukuran, dokumen ini menang. Teks Inggris dan foto makanan di Figma hanyalah penampung.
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
- **Elevasi:** datar. Kartu dibedakan lewat warna isi (Background 300), bukan bayangan. Satu-satunya bayangan ringan hanya pada bilah navigasi bawah dan tombol tengahnya.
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
Kartu radius 16, isi Background 300, padding 16, garis penanda kiri tebal **~**4 dp dengan warna status (bagian 2.3). Isi: lingkaran emoji bahan (Primary 100), nama bahan (Paragraph 1 SemiBold), baris info (lokasi simpan dan jumlah, Paragraph 2, `textSecondary`), dan **chip status di kanan atas** (ikon + teks sisa hari). Seluruh kartu dapat diketuk menuju S3.

### 6.5 Kartu pilihan kategori (opsional, dropdown S2)
Kartu persegi, radius 16, isi Background 300: emoji besar di atas, nama bahan di bawah (Paragraph 2 SemiBold). Bila dipilih: garis tepi Primary 500 (2 dp), isi Primary 100, dan **tanda centang bulat** Primary 500 di pojok kanan atas. Tombol "Simpan (N)" tertambat di bawah, tombol primer besar, nonaktif bila N = 0.

### 6.6 Chip dan lencana
Pil, tinggi **~**24, padding horizontal 8, Label 1 SemiBold, ikon 14–16. Warna sesuai bagian 2.3. Lencana jumlah (mis. "2 tersisa" di referensi) memakai Primary 100 dengan teks Primary 700.

### 6.7 Pemilih segmen (periode di S5, tab Bahan dan Cara Masak di S6b)
Wadah pil berlatar Background 300 berisi dua atau tiga opsi. Opsi aktif: pil putih dengan teks Text 500 SemiBold. Opsi tidak aktif: teks `textSecondary`.

### 6.8 Kartu hero (Beranda S1)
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
Frame 1: latar Primary 500, lingkaran garis besar samar (Primary 400, transparansi ~30%), logo di lingkaran Primary 100, nama "habisin" putih, pil tagline (isi Primary 600, teks putih), teks bawah Primary 100. Frame 2: latar putih, logo di lingkaran Primary 500, nama Heading 3 Bold, tagline Primary 500 SemiBold, indikator kemajuan Primary 500. Transisi memudar 250 ms.

### 6.20 Kartu resep dan kartu artikel
**Resep:** kartu radius 16, isi Background 300, foto atas (rasio **~**4:3, sudut atas 16), judul Paragraph 2 SemiBold maksimal 2 baris, baris info Label 1 `textSecondary` dengan ikon (bahan tersedia, durasi). Tanpa foto: penampung lingkaran Primary 100 berisi 🍽️. **Resep di S3** memakai kartu ini lebih kecil (lebar **~**160) dalam daftar tergulir. **Artikel:** baris kartu dengan gambar kiri (**~**88 × 88, radius 12), judul Paragraph 2 SemiBold (2 baris), ringkasan Label 1 `textSecondary` (2 baris), tanggal Label 1. Tanpa gambar: penampung Primary 100 berisi 📰.

### 6.21 Detail resep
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
2. Jangan menambah warna di luar palet kecuali `textSecondary` (`#666666`).
3. Jangan memakai gaya Display, Heading 1, Label 2, atau ukuran di bawah 12 px.
4. Jangan memakai nama, logo, atau ilustrasi "Wastless". Logo Habisin diekspor dari Figma ke `assets/images/logo.png`.
5. Jangan mengunduh font saat runtime. Jangan menambah paket ikon tanpa mencatatnya di `DECISIONS.md`.
6. Tidak ada mode gelap.
7. Bila komponen yang dibutuhkan tidak ada di dokumen ini, bangun dengan token yang sama dan catat di `DECISIONS.md`.

## 12. Belum pasti dan perlu dilengkapi pemilik produk

| Hal | Catatan |
|---|---|
| Radius, padding, dan ukuran bertanda **~** | Cek di Figma lalu perbarui bagian 4 dan 6 |
| Ikon peluncur Android (launcher icon) | Buat dari logo Figma. Sampai tersedia, gunakan lingkaran Primary 500 dengan huruf "H" putih |
| Berkas font Poppins | Unduh dari sumber resmi (lisensi OFL) dan taruh di `assets/fonts/` |
| Ekspor ikon SVG (opsional) | Hanya bila ingin ikon sama persis dengan referensi |
| Ilustrasi bahan makanan | Sementara emoji. Ganti bila ada aset sendiri |
| Lisensi kit referensi | Pastikan kit boleh dijadikan acuan. Cantumkan sumbernya di laporan |
