# Keputusan Teknis dan Catatan Verifikasi

Dokumen ini mencatat keputusan implementasi yang tidak sepenuhnya eksplisit di
PRD/design, deviasi kecil karena API paket, serta hal yang masih perlu
diverifikasi sebelum rilis produksi.

## Keputusan audit WP-0

Keputusan berikut disetujui pemilik produk setelah audit WP-0 dan menjadi
acuan untuk WP berikutnya.

- **Seed tunggal versi 2.** `database/seed/catalog.seed.json` adalah
  satu-satunya sumber data katalog. Salinan di
  `back-end/database/seeders/catalog.json` dan `front-end/assets/seed/catalog.json`
  dihasilkan dari berkas itu, bukan diedit tangan. Isi seed dinaikkan ke
  `version: 2`: 5 kategori, 25 bahan, 25 satuan, 12 resep, 66 baris bahan
  resep, dan 5 artikel. Seluruh nilai `emission_factor_kgco2e_per_kg` dan
  `kg_per_unit` yang sebelumnya diisi estimasi berlabel `DRAFT_VERIFY`
  dikosongkan menjadi `null`; aplikasi harus menampilkan "-" atau tanpa angka
  untuk nilai kosong. `CatalogSeeder` mengisi `catalog_meta.version` dari
  field `version` seed, sehingga server dan perangkat dapat membandingkan
  versi dengan benar.
- **Alamat API bawaan.** Aplikasi memakai `http://127.0.0.1:8000/api`
  (HP fisik dengan `adb reverse tcp:8000 tcp:8000`), bukan `10.0.2.2` seperti
  contoh di PRD 10.10/13.2. Alamat tetap dapat diubah lewat Pengaturan.
- **FR-7 (template belanja) dan FR-11 (cadangan otomatis)** dinyatakan di luar
  target akhir v2.2 dan tidak diimplementasikan.
- **Kanal privasi.** Alamat `halo@habisin.app` bukan milik pemilik produk.
  Teks Kebijakan Privasi memakai penanda
  `[email kontak diisi pemilik produk]` sampai alamat resmi tersedia.
- **Gambar bertahap.** Gambar kategori dan artikel akan dipasok sebelum WP-7,
  gambar resep sebelum WP-10. Sampai berkas tersedia, aplikasi memakai
  penampung tanpa menunggu.
- **PHP.** `php artisan` dan `php artisan test` dijalankan dengan PHP 8.3
  (`C:\laragon\bin\php\php-8.3.33-Win32-vs16-x64\php.exe`); PHP 8.2 default
  tidak dapat menjalankan Laravel 13. PATH sistem tidak diubah.

## Arsitektur

- **Monorepo.** `back-end/` berisi Laravel 13 + Sanctum; `front-end/` berisi
  Flutter. Keduanya punya `.gitignore` sendiri, ditambah `.gitignore` root
  untuk rahasia dan artefak build.
- **Offline-first.** SQLite adalah sumber data utama di perangkat. API hanya
  dipakai untuk autentikasi, profil, cadangan/pemulihan, dan sinkronisasi
  katalog. Semua layar membaca repositori lokal terlebih dahulu.
- **Manajemen state.** Riverpod 3 (`AsyncNotifier`, `NotifierProvider`,
  `FutureProvider.family`) untuk DI dan state. Tidak ada service locator.
- **Navigasi.** go_router 18 dengan `ShellRoute` untuk empat tab
  (`/`, `/recipes`, `/impact`, `/settings`). Layar lain memakai `AppPage`
  (title bar) dan rute top-level.
- **Sesi.** Routing sesi dilakukan eksplisit dari splash, bukan
  `redirect` go_router. Alasannya: splash juga menjalankan bootstrap berat
  (seed katalog, penjadwalan ulang notifikasi, pemulihan status bahan) yang
  lebih mudah dikendalikan secara berurutan. `appRouter` diekspos global agar
  handler notifikasi dapat berpindah ke `/pantry`.
- **Token.** Disimpan hanya di `flutter_secure_storage`. Saat server membalas
  401, token dihapus, `session_expired = '1'` disimpan, dan identitas lokal
  dipertahankan agar data bahan tetap dapat dibaca. Fitur server dinonaktifkan
  sampai pengguna masuk ulang.
- **Cadangan.** Operasi pulihkan bersifat *replace-all* per akun, sesuai PRD.
  Tabel `pantry_items` sengaja tidak memakai foreign key ke tabel katalog agar
  cadangan tetap valid bila katalog berubah.

## Format data

- Tanggal lokal disimpan sebagai `yyyy-MM-dd`.
- Timestamp lokal (mis. `status_changed_at`, `backed_up_at`) memakai
  `yyyy-MM-ddTHH:mm:ss` tanpa offset, mengikuti PRD.
- Nilai uang disimpan sebagai integer rupiah; karbon sebagai `REAL` kg CO₂e.
- Nomor telepon dinormalisasi menjadi `+62...`; kolom input hanya menerima
  digit setelah awalan `+62`.

## Notifikasi

- ID notifikasi: `itemId * 10 + 1` untuk H-2 dan `itemId * 10 + 2` untuk H-1.
- Jadwal dibuat pukul 08.00 waktu lokal perangkat. Slot yang sudah lewat tidak
  dijadwalkan ulang.
- `flutter_local_notifications` 23 memakai named argument
  (`zonedSchedule(id: ..., notificationDetails: ...)`), sehingga contoh di PRD
  yang masih positional disesuaikan.
- Mode jadwal `AndroidScheduleMode.inexactAllowWhileIdle` dipilih agar tidak
  memerlukan izin exact alarm. Konsekuensinya waktu pengiriman dapat bergeser
  beberapa menit, yang dapat diterima untuk pengingat harian.
- Saklar Notifikasi di Pengaturan memakai `app_meta.notif_enabled`
  (default aktif). Saat dimatikan, semua notifikasi terjadwal dibatalkan.
- `usesCleartextTraffic` hanya ada di `android/app/src/debug/AndroidManifest.xml`
  karena server lokal memakai HTTP. Build rilis harus memakai HTTPS.

## Tampilan dan aset

- Tidak ada berkas logo/ilustrasi dari Figma. Splash dan profil memakai lingkaran
  hijau dengan huruf **H**; kategori memakai emoji dari katalog. Placeholder
  ini perlu diganti bila aset resmi tersedia.
- Semua warna, ukuran, radius, dan gaya teks diambil dari token di
  `lib/core/theme/` dan `lib/core/dimens.dart`. Tidak ada warna hardcoded di
  widget, kecuali kebutuhan transparansi (`Colors.transparent`) dan efek
  overlay.
- `AppColors.textSecondary` (`#666666`) adalah satu-satunya warna di luar palet
  utama. Design system menetapkannya demi kontras 5,74:1; token ini
  didokumentasikan di `app_colors.dart`.
- fl_chart 1.3 tidak lagi mendukung tooltip permanen lewat API lama. Label nilai
  di atas batang dibuat dengan `BarTouchData(enabled: false,
  handleBuiltInTouches: false)`, `showingTooltipIndicators`, dan
  `getTooltipColor`. Label sumbu memakai `SideTitleWidget(meta: ...)`.
- Label ringkasan dampak memakai bentuk ringkas (`Rp 25 rb`, `Rp 1,2 jt`) agar
  tidak meluber. Nilai lengkap tetap tampil di Rincian Bahan.
- Foto profil diperkecil di klien dengan `image_picker`
  (`maxWidth/maxHeight: 1024`, `imageQuality: 80`) untuk mendekati batas PRD
  (sisi terpanjang 1024 px, JPEG 80, maksimal 2 MB). Server tetap memvalidasi
  ukuran/tipe berkas.

## Android

- `compileSdk = 37`, `minSdk = 26`, dan core library desugaring
  (`desugar_jdk_libs:2.1.4`) diperlukan oleh `flutter_local_notifications`
  23.0.0.
- Label aplikasi diubah menjadi **Habisin**.
- Manifest utama memuat izin notifikasi dan receiver boot/reschedule. Manifest
  debug memuat `usesCleartextTraffic` untuk server lokal.

## Item yang perlu diverifikasi (`TODO_VERIFY`)

1. **Katalog awal.** Sejak seed versi 2 (`database/seed/catalog.seed.json`),
   umur simpan, harga, faktor emisi, dan berat per satuan yang belum pasti
   sengaja dikosongkan (`null`), bukan diisi estimasi. Berkas berisi 5 kategori,
   25 bahan, 25 satuan, 12 resep, 66 baris bahan resep, dan 5 artikel. Nilai
   `null` tetap `null` sampai pemilik produk memasok angka resmi.
2. **Kebijakan Privasi.** Isi `lib/features/settings/privacy_page.dart` adalah
   draf sesuai PRD 10.10 dan belum ditinjau pemilik produk. Alamat surel
   memakai penanda `[email kontak diisi pemilik produk]` dan harus diganti
   dengan kanal dukungan resmi.
3. **Aset visual.** Logo, ilustrasi, dan foto contoh dari Figma belum tersedia.
   Placeholder huruf H dan emoji kategori perlu diganti bila aset resmi ada.
4. **Pengujian perangkat.** Validasi yang dilakukan di lingkungan ini adalah
   `flutter analyze`, `flutter test`, dan build APK. Pengujian UI pada emulator
   fisik, notifikasi nyata, kamera/galeri, serta skenario offline perlu
   dijalankan manual.
5. **Produksi.** Build rilis masih memakai signing debug. Sebelum distribusi,
   buat keystore rilis, daftarkan `key.properties`, dan gunakan URL HTTPS pada
   `Alamat server`.

## FIX-A2

- **Penanda tanggal diubah manual tidak disimpan.** `pantry_items` tidak punya
  kolom untuk menandai apakah `expires_at` berasal dari estimasi atau dari
  pemilihan pengguna. Saat mode ubah dibuka, tanggal tersimpan dianggap sebagai
  estimasi, sehingga mengganti penyimpanan atau tanggal beli tetap menghitung
  ulang. Penanda hanya hidup selama form S2 terbuka dan menjadi `true` bila
  pengguna memilih tanggal lewat kalender.

## UI-1 — Penyelarasan Figma v1.2

- Token `AppColors.chipActiveShadow` (`#6AA3A6` alfa 10%) ditambahkan untuk
  bayangan chip aktif S1 (design.md 13.4). Nama ini tidak tercantum di tabel
  13.1, nhưng warnanya disebut eksplisit di 13.4. Token lama tidak diubah.
- Alfa ditulis dalam hex: 20% = `0x33`, 10% = `0x1A` (`chipIdleBorder`,
  `shadowTint`, `chipActiveShadow`).
- Bayangan kartu dan chip ditempatkan di `core/theme/app_shadows.dart`
  (`AppShadows.card`, `AppShadows.chipActive`) agar tidak ada angka literal di
  widget.
- Ukuran, jarak, dan radius turunan bagian 13 ditempatkan di `core/dimens.dart`
  (`AppSizes`, `AppSpacing`, `AppRadius`) memakai nama baru; token lama tetap
  dipertahankan.
- Nilai **[~]** yang dipakai untuk S1: padding kartu hero 12
  (`AppSpacing.heroPad`), diameter hiasan lingkaran hero 154
  (`AppSizes.heroHalo`), padding horizontal bagian bawah hero 25
  (`AppSpacing.headerPad`), dan jarak antar kartu 12 (`AppSpacing.md`). Nilai ini
  perlu diperiksa pemilik lewat tangkapan layar HP.
- Chip filter S1 memakai padding visual 9/24 sesuai 13.4, tetapi tetap dibungkus
  `SizedBox(height: AppSizes.touch)` agar area sentuh 48 dp tetap terpenuhi.
  Perilaku filter, label, dan urutan tidak berubah.
- Nilai **[~]** yang dipakai untuk S3: padding halaman 16 (`AppSpacing.screen`),
  garis kotak gambar atas 1 dp (`AppSizes.hairline`), warna Potensi Emisi
  Danger 600, dan lebar kartu resep 200 (`AppSizes.recipeCardV2Width`). Perlu
  diperiksa lewat tangkapan layar HP.
- Label "Perkiraan" pada tanggal kedaluwarsa S3 ditampilkan bila
  `ingredient_id != null`. Model `PantryItem` tidak menyimpan penanda eksplisit;
  aturan ini mengikuti PRD 978 bahwa semua bahan katalog memakai tanggal
  kedaluwarsa estimasi. Bahan manual tidak diberi label.
- "Lihat Semua" pada seksi Inspirasi Masak S3 hanya tampil sebagai teks tautan,
  tanpa navigasi baru, karena PRD 1233 tidak menentukan tujuan dan perilaku lama
  tidak diubah.
- Token `AppColors.bannerYellow` (`badgeYellow` alfa 15%) ditambahkan untuk
  banner S6 (13.8). Nama ini tidak tercantum di tabel 13.1.
- Padding horizontal grid S6 menjadi 20 dp dengan menambah 4 dp (`AppSpacing.xs`)
  di dalam grid. Judul, ikon cari, dan chip filter tetap memakai padding 16 dp
  karena 13.8 menyebut grid, bukan seluruh halaman.
- Nilai **[~]** yang dipakai untuk S6b: foto 240 (`AppSizes.recipeHeroHeight`),
  tumpang tindih dan radius atas lembar 24 (`AppSpacing.sheetOverlap`,
  `AppRadius.sheetBorder`), padding horizontal lembar 20 (`AppSpacing.xl`),
  tinggi segmen 48 (`AppSizes.touch`), dan teks segmen 14 / 600
  (`AppTextStyles.paragraph2SemiBold`). Perlu diperiksa lewat tangkapan layar HP.
- Sesuai 13.9, bumbu (`ingredient_id` null) tidak dibuat kartu. Bumbu tetap tampil
  di blok teks "Bahan dan takaran" yang muncul saat ringkasan dibuka, mengikuti
  urutan `detail.rows`. Tombol "Sembunyikan" menutup blok itu.
- Gambar tiap kartu bahan S6b diambil dari kategori **bahan itu sendiri** lewat
  `ingredientsProvider(null)` (`_IngredientRowV2._categoryId`). Bila bahan tidak
  ada di katalog, dipakai kategori stok; bila stok juga tidak ada, jatuh ke
  kategori 1 yang menampilkan penampung emoji tanpa crash.
- Lembar putih menimpa foto 24 dp memakai `Stack` (foto 240 dp, lembar mulai pada
  `240 - 24`). `EdgeInsets` negatif tidak dipakai karena Flutter menolaknya;
  pendekatan ini menghasilkan foto tampak 216 dp dengan sudut lembar tetap
  menimpa gambar, sesuai 13.9.
- Nilai **[~]** yang dipakai untuk S0: logo 101 (`AppSizes.splashLogo`), halo
  146 dan 128 (`AppSizes.splashHaloOuter/Inner`), pusat blok logo 41% tinggi
  (`AppSizes.splashContentHeightFactor = 0.82` pada `Align(heightFactor: ...)`),
  bilah pemuatan di 90% (`AppSizes.splashProgressTop`), dan ukuran bilah 120×6.
- Pemeriksaan piksel `assets/images/logo.png` (451×372, ARGB): huruf **H** berwarna
  hijau tua `#13783E` (sama dengan Primary 500) di atas latar transparan; tidak
  ada latar lingkaran di dalam berkas. Karena berkasnya bukan persegi, dipakai
  `Image.asset(width: 101, height: 101, fit: BoxFit.contain)` agar tidak
  terdistorsi dan tidak terklip. Hanya dua halo yang digambar kode di belakangnya.
- Frame hijau S0 sengaja tidak diubah, sesuai catatan 13.10 "Bila ada frame hijau,
  biarkan". Perilaku splash (waktu, bootstrap, navigasi) tidak berubah.

## UI-2 — Perbaikan tampilan setelah pemeriksaan HP

- Nilai **[~]** yang disetel di UI-2: ruang cadangan di bawah baris info kartu
  grid S6 = 8 dp (`AppSizes.recipeCardInfoReserve`, design.md 13.8 "sekitar 8
  dp"). Perlu diperiksa pemilik lewat tangkapan layar HP.
- S0 kini menengahkan kelompok logo di area di atas blok pemuatan memakai
  `Spacer`/`_LogoBlock`/`Spacer`/`SizedBox(loadingArea)`; blok bilah tetap di
  90% tinggi lewat `AppSizes.splashProgressTop`. Token lama
  `AppSizes.splashContentHeightFactor = 0.82` tidak dipakai lagi tetapi sengaja
  dibiarkan agar token lama tidak dihapus.
- Kartu bahan S1/S12 memakai `Row(mainAxisSize: MainAxisSize.min)` dengan
  `Flexible` hanya pada lokasi, jarak tetap 16 (`AppSpacing.metaGap`); jumlah
  tidak menyusut. `KartuBahanV2` juga dipakai S6b, sehingga perubahan
  `crossAxisAlignment` ke tengah sekaligus menengahkan lingkaran centang/silang
  sesuai 13.9.
- Judul grid S6 selalu menyediakan dua baris lewat `recipeTitleBlockHeight()`
  dan `reserveTwoLineTitle` (default `false`, dinyalakan hanya di S6 agar kartu
  S3 tidak berubah). Tinggi ini sudah mengikuti `textScaler`, jadi tidak
  dikalikan ulang.
- `design.md` yang berlaku adalah v1.2.2 dan menambahkan kondisi "Stok kurang"
  pada 13.9, sedangkan `PROMPT_UI-2.md` merujuk v1.2.1 dan tidak memintanya.
  Aturan penentuan "stok kurang" belum ada di model/data (hanya `isAvailable`),
  sehingga membutuhkan perubahan logika. Atas pilihan pemilik, kondisi ini
  **tidak dikerjakan** di UI-2 dan dilaporkan sebagai belum selesai.
- Pemeriksaan aset: pada awal UI-2 `assets/images/recipes/ayam-tumis-kecap.jpg`
  **tidak ada** (yang ada `ayam-kecap.jpg`). Seed menulis
  `"image": "ayam-tumis-kecap.jpg"`, jalur kode `recipes/${recipe.image}` sudah
  sesuai, dan folder `assets/images/recipes/` terdaftar di `pubspec.yaml`.
  Sesuai instruksi, berkas tidak saya buat atau ganti nama; kartu memakai
  penampung. Pemilik kemudian menambahkan `ayam-tumis-kecap.jpg` (736×736) dan
  `salad-buah-sederhana.jpg` (736×1098). Setelah full restart, dump semantik HP
  menunjukkan kartu dan foto S6b tanpa awalan penampung "Resep", jadi kedua
  aset terbaca. Perubahan nama berkas lama (`ayam-kecap.jpg`, `rujak-buah.jpg`)
  adalah milik pemilik dan tidak saya commit di UI-2.

## Deviasi pencatatan

- `README` mencatat perintah `php artisan test`; bila basis data uji belum
  disiapkan, gunakan `php artisan migrate:fresh --seed` pada basis data
  `habisin` terlebih dahulu.
- Halaman Lupa Sandi, Ubah Kata Sandi, Detail Artikel, dan Kebijakan Privasi
  belum memiliki frame Figma. Tata letaknya mengikuti komponen dan token
  design system yang sama.

## DATA-1

- A6: `sqflite_common_ffi` ditambahkan sebagai **dev dependency** agar tes
  migrasi SQLite bisa dijalankan di `flutter test` memakai SQLite asli. Paket
  tidak dipakai di aplikasi (runtime tetap `sqflite`), dan versi Flutter/Dart/
  sqflite tidak dinaikkan.
- B2: bila satu baris stok muncul pada beberapa `CookStep` (kandidat pengganti
  bertumpang tindih), gram yang dipakai dijumlahkan per `id` sebelum ditulis,
  supaya total pengurangan tidak dobel. Bila salah satu langkah memakai berat
  yang tidak diketahui, seluruh baris itu mengikuti perilaku lama (utuh
  `cooked`).
- B2: `used <= 0` (misalnya stok 0 kg) diabaikan tanpa mengubah baris. Gram
  terpakai yang melebihi stok lebih dari galat 1e-6 memicu `ArgumentError`
  di dalam transaksi, sehingga seluruh perubahan di-rollback; ini juga dipakai
  sebagai uji rollback.
- B2: tes transaksi ditaruh di `app_database_migration_test.dart` (bukan berkas
  baru) karena `sqflite_common_ffi` memakai satu jalur `habisin.db`; dua berkas
  tes yang memakainya bersamaan bisa saling menimpa saat `flutter test` paralel.
- B3: simbol "½"/"¼" dipakai hanya untuk nilai tepat 0,5/0,25. Nilai lain
  (mis. 2,5) mengikuti aturan "selain itu" di PRD 10.7, yaitu desimal berkoma
  maksimal dua angka ("2,5").
- B3: "{n} bahan" pada dialog dihitung dari jumlah baris stok yang benar-benar
  dikurangi (`cookConfirmation`), bukan jumlah baris resep. Bila berat tidak
  diketahui, dialog hanya menampilkan nama tanpa angka gram.
- B3: design.md 13.9 tidak memuat label "N Bahan Tersedia" di S6b, jadi label
  itu tidak ditambahkan. Di S6 dan kartu S3 label tersebut sudah berasal dari
  `matchRecipe`; di S6b nilai `match` dipakai untuk status tombol.
- B3: kartu S6b menampilkan stok total kandidat dalam `gr` bila ada lebih dari
  satu kandidat; bila hanya satu, satuan aslinya dipertahankan. Lokasi pada
  baris kedua mengikuti kandidat yang sama dengan nama yang ditampilkan
  (terdekat kedaluwarsa).
- D1: cadangan MySQL/SQLite dianggap sudah dibuat berdasarkan konfirmasi eksplisit
  pemilik, meski berkas bertanggal 23 Nov tidak ditemukan di jalur yang diusulkan.
  Tidak ada berkas cadangan yang ditimpa atau dihapus.
- D1: proses `mysqld` Laragon tidak aktif saat D1 dimulai, jadi saya menyalakannya
  memakai `C:\laragon\bin\mysql\mysql-8.4.3-winx64\my.ini` bawaan (tanpa mengubah
  konfigurasi).
- D1: ekspektasi hitungan pada `app_database_migration_test.dart` disesuaikan dari
  seed v3 (15/88/26/62/versi 3) ke seed v4 (20/126/36/90/versi 4). Ini hanya tes;
  logika pemuatan katalog tidak diubah.
- D2: `catalog_version` lokal ikut menjadi 4 karena sinkronisasi dengan server
  yang sudah v4; `bundled_seed_version` menjadi 4 dari aset. Ini perilaku jalur
  aman yang sudah ada, bukan perubahan logika.
- D2: daftar bukti di prompt menyebut "lima resep baru", tetapi seed v4 dari
  pemilik memuat delapan resep baru (PRD bagian 7). Saya melaporkan yang ada di
  seed dan tidak mengurangi data.
- D3: callback `onOpenStock` di `RecipeDetailBodyV2` dibuat opsional agar tes
  widget lama yang tidak memakai rute tetap berjalan tanpa perubahan tampilan.
  Di halaman S6b callback selalu diisi.
- D3: `pickCardStock` memecah ties dengan id terkecil supaya id yang diketuk
  sama dengan stok yang ditampilkan kartu (`displayStock` di repository).
- UI-3b: jarak 2 dp antar baris grid S13 memakai token baru
  `AppSpacing.tight` di `core/dimens.dart`, bukan angka literal di widget.
- UI-3b: item kanan rupiah/karbon dibatasi lebar `constraints.maxWidth / 2`
  lewat `LayoutBuilder`, lalu `FittedBox(fit: BoxFit.scaleDown,
  alignment: Alignment.centerRight)`. Sisi kiri tetap `Expanded` dan
  mengalah dengan elipsis. Ini menjaga ketiga item kanan lurus di tepi
  dalam kartu yang sama tanpa `Spacer`.
- UI-3b: lencana sengaja tidak dibungkus `FittedBox` dan tetap selebar
  alaminya, sesuai design.md 13.13 yang melarang lencana dipotong/diperkecil.
- UI-3b: baris tanggal tetap dirender walau `statusChangedAt` null; sisi
  kiri memakai `SizedBox.shrink()` supaya karbon tetap berada di kanan.
