# Habisin: aturan kerja agen (baca penuh setiap sesi baru)

## 1. Konteks dan tujuan
- Aplikasi Habisin **sudah berjalan** (Flutter di `mobile/`, Laravel di `backend/`). Tugasmu sekarang: **menyelaraskan aplikasi yang sudah ada dengan dokumen v2.2**. Ini bukan membangun dari nol dan bukan menulis ulang. Pertahankan kode yang sudah sesuai, ubah yang berbeda, tambah yang belum ada.
- Sumber kebenaran:
  - Perilaku, data, API, aturan bisnis: `docs/PRD_Teknis_Habisin.md` (v2.2).
  - Tampilan: `docs/design.md` (v1.1). Tata letak: `docs/figma/*.png`.
  - Data katalog: `database/seed/catalog.seed.json`.
- **Bila kode berbeda dari dokumen, dokumen yang benar.** Bila dua dokumen bertentangan atau ada yang ambigu: berhenti dan tanya pengguna. Jangan memilih sendiri.
- Daftar pekerjaan ada di `docs/WORK_PACKAGES.md`. Catatan perkembangan ada di `docs/PROGRESS.md`. Keputusan dan asumsi ada di `docs/DECISIONS.md`.

## 2. Lingkungan (jangan disalahpahami)
- Windows, Laragon (MySQL), `php artisan serve --host=0.0.0.0 --port=8000`.
- Uji di **HP Android fisik lewat kabel USB** dengan `adb reverse tcp:8000 tcp:8000`. Alamat server di HP: `http://127.0.0.1:8000/api`. Emulator memakai `http://10.0.2.2:8000/api`.
- Laptop dikelola organisasi: **firewall tidak dapat diubah**. Jangan mencoba atau menyarankan mengubahnya.
- Perintah memakai PowerShell. Jangan memakai sintaks bash khusus Linux.

## 3. Struktur repo yang harus dicapai (3 folder utama)
```
habisin/
  front-end/     aplikasi Flutter (sebelumnya mobile/)
  back-end/      API Laravel (sebelumnya backend/)
  database/      sumber skema dan data, BUKAN kode aplikasi
    seed/catalog.seed.json     SATU-SATUNYA sumber seed katalog
    schema/mysql_schema.sql    hasil dump skema MySQL (dibuat ulang tiap skema berubah)
    schema/sqlite_local.sql    dokumentasi skema SQLite lokal (PRD 6.3)
    ERD.md                     diagram relasi (Mermaid)
    sync-seed.ps1              menyalin seed ke back-end dan front-end
    README.md                  cara membangun ulang database
  docs/          PRD, design.md, figma/, GAP_ANALYSIS.md, WORK_PACKAGES.md, PROGRESS.md, DECISIONS.md
  AGENTS.md  README.md  .gitignore
```
- `back-end/database/` (migrasi dan seeder Laravel) **tetap ada**, karena Laravel mewajibkannya. Folder `database/` di root adalah sumber dan dokumentasi, bukan pengganti.
- Seed hanya diubah di `database/seed/catalog.seed.json`. Salinannya (`back-end/database/seeders/catalog.json` dan `front-end/assets/seed/catalog.json`) dibuat lewat `sync-seed.ps1`, jangan diedit tangan.

## 4. Cara kerja (supaya tidak lama dan tidak melenceng)
1. **Satu paket kerja (WP) sekali jalan.** Setelah WP selesai: tulis laporan (format bagian 6), commit, **berhenti dan tunggu perintah "lanjut WP-n"** dari pengguna. Jangan mengerjakan WP berikutnya sendiri.
2. **Mulai dengan WP-0 (audit, hanya baca).** Jangan mengubah kode sebelum pengguna menyetujui `docs/GAP_ANALYSIS.md`.
3. **Perubahan sekecil mungkin.** Ubah file yang perlu saja. Dilarang menulis ulang seluruh file atau folder bila hanya sebagian yang salah. Dilarang refactor di luar WP berjalan.
4. **Batas percobaan:** bila perintah atau perbaikan yang sama gagal **3 kali** dengan galat yang sama, berhenti, jelaskan galat dan dugaan penyebab, tanya pengguna. Jangan berputar mencoba variasi tanpa batas.
5. **Hemat waktu build.** Pakai `flutter analyze` dan `flutter test` untuk pengecekan harian. `flutter run` secukupnya (hot reload). `flutter build apk --release` **hanya sekali di WP-13**. Jangan `flutter clean` atau `flutter pub upgrade` kecuali pengguna menyetujui.
6. **Commit per WP** di cabang `feat/align-v2.2` (bukan `main`). Pesan commit: `feat(wp-N): ringkasan`. Commit sebelum mulai WP, supaya mudah dibatalkan.
7. **Tulis `docs/PROGRESS.md`** tiap akhir WP (apa selesai, apa tersisa, perintah uji). Bila sesi putus, sesi berikutnya melanjutkan dari berkas itu.
8. **Soal gambar Figma:** sebelum mengerjakan layar, nyatakan jujur apakah kamu **bisa melihat gambar PNG**. Bila ya, bandingkan hasil dengan `docs/figma/` dan tulis tabel selisihnya. Bila tidak, jangan mengaku sudah mencocokkan: ikuti spesifikasi teks di PRD (tata letak, urutan, ukuran) dan minta pengguna memeriksa tangkapan layar dari HP. Tata letak di PRD bagian 10 dan design.md yang menang atas tebakanmu.
9. Bila ada keputusan kecil yang tidak diatur dokumen, putuskan yang paling sederhana, **catat di `docs/DECISIONS.md`**, lanjutkan. Bila keputusannya besar (mengubah skema, API, alur layar), tanya.

## 5. Larangan keras
- Dilarang mengarang data: umur simpan, harga, faktor emisi, berat per satuan, resep, artikel, tanggal, sumber. **Seed versi 2 sudah berisi nilai yang disetujui pemilik**, termasuk yang berlabel [E] (ESTIMASI_AWAL, lihat `database/SUMBER_DATA.md`). Pakai apa adanya, jangan ubah dan jangan membuat nilai baru. Nilai `null` yang tersisa tetap `null` dan aplikasi menampilkan "-" tanpa crash.
- Dilarang menambah bahan atau resep baru. Data tambahan disiapkan pengguna dan Claude di luar sesi ini.
- Dilarang menulis hex warna, ukuran font, radius, atau jarak langsung di widget. Semuanya lewat token di `core/theme` (design.md bagian 11). Dilarang `google_fonts` (font di-bundle).
- Dilarang menyimpan secret di git: `.env`, `key.properties`, `*.jks`, `local.properties`, token, `HABISIN_API_KEY`. Jangan mencetak isi `.env` ke keluaran.
- Dilarang `git push --force`, `git reset --hard`, `git clean -fd`, `rm -rf` di luar folder build, dan menghapus berkas tanpa menyebut daftarnya di laporan.
- Dilarang menjalankan `php artisan migrate:fresh` pada database yang ada isinya **tanpa konfirmasi pengguna** di sesi itu (data uji pengguna ada di sana).
- Dilarang mematikan lint, melonggarkan tes, atau menghapus tes supaya "lulus".
- Dilarang menambah paket di luar PRD bagian 3 tanpa mencatat di `DECISIONS.md`. Dilarang menaikkan versi Flutter, Dart, atau Laravel.
- Dilarang mengubah dokumen di `docs/` (PRD, design.md). Bila ada kesalahan di dokumen, laporkan.
- Dilarang memakai nama, logo, atau gambar penampung dari Figma (taco salad, burger, dll) sebagai data nyata.

## 6. Format laporan akhir tiap WP (pakai persis)
```
WP-N selesai: <judul>
Ubah: <daftar berkas, singkat>
Perintah yang dijalankan dan hasilnya: <flutter analyze: 0 issues, flutter test: x lulus, dst>
Kriteria selesai: <tiap butir DoD WP: LULUS atau GAGAL + bukti>
Belum selesai atau diragukan: <daftar, jujur>
Keputusan/asumsi baru: <atau "tidak ada">
Perlu tindakan pengguna: <atau "tidak ada">
```
Jangan menulis "selesai" bila ada butir DoD yang GAGAL atau belum diuji. Tulis apa adanya.

## 7. Definition of Done global (berlaku di setiap WP, selain DoD khusus WP)
- `flutter analyze` (di `front-end/`): 0 masalah.
- `flutter test`: semua lulus.
- `php artisan test` (di `back-end/`): semua lulus (sejak WP-3).
- `php artisan migrate:fresh --seed` berhasil dari database kosong (sejak WP-2), dijalankan hanya dengan konfirmasi pengguna.
- Tidak ada secret yang ter-track: `git ls-files | Select-String -Pattern "\.env$|\.jks$|key\.properties|local\.properties"` kosong.
- Tidak ada hex warna atau `fontSize:` di luar `core/theme` (sejak WP-4): perintah pengecekan ada di `front-end/tool/check_tokens.ps1`.
- Kriteria penerimaan PRD yang dirujuk WP itu terpenuhi dan dibuktikan di laporan.
- Pohon kerja git bersih, perubahan sudah di-commit.

## 8. Penyelesaian seluruh proyek
Proyek dianggap selesai bila: semua WP lulus DoD, checklist QA PRD 15.1 lulus semua, skenario demo PRD 16 berjalan di HP fisik, APK rilis berhasil dibuat sekali, dan `docs/FINAL_REPORT.md` memuat bukti serta daftar batasan yang diketahui.
