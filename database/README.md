# database/ - sumber skema dan data

Folder ini adalah sumber dan dokumentasi data, bukan kode aplikasi.

```text
database/
  seed/catalog.seed.json     satu-satunya sumber seed katalog
  schema/mysql_schema.sql    dump skema MySQL (dibuat pada WP-2)
  schema/sqlite_local.sql    dokumentasi skema SQLite lokal (WP-2)
  ERD.md                     diagram relasi (WP-2)
  sync-seed.ps1              menyalin seed ke back-end dan front-end
  README.md                  berkas ini
```

## Seed katalog

`seed/catalog.seed.json` adalah satu-satunya berkas yang boleh diedit untuk
data katalog. Versi saat ini: **2**, berisi 5 kategori, 25 bahan, 25 satuan,
12 resep, 66 baris bahan resep, dan 5 artikel.

Nilai yang belum ada di sumber tetap `null`. Jangan mengisi umur simpan, harga,
faktor emisi, atau berat per satuan dengan angka karangan.

Setelah mengubah seed, jalankan dari root repositori:

```powershell
.\database\sync-seed.ps1
```

Skrip menyalin berkas yang sama ke:

- `back-end/database/seeders/catalog.json` (dipakai `CatalogSeeder`)
- `front-end/assets/seed/catalog.json` (dipakai seed SQLite perangkat)

Kedua salinan itu **jangan diedit tangan**. Perubahan hanya di
`database/seed/catalog.seed.json`, lalu dijalankan ulang skrip.

`CatalogSeeder` membaca field `version` dari seed dan menyimpannya ke
`catalog_meta.version`, sehingga server dan perangkat dapat membandingkan versi
katalog.

## Membangun ulang database MySQL

1. Pastikan MySQL Laragon menyala dan basis data `habisin` sudah dibuat.
2. Dari folder `back-end/`, jalankan migrasi dan seeder:

   ```powershell
   php artisan migrate:fresh --seed
   ```

   Perintah ini **menghapus seluruh isi basis data** sebelum membangun ulang.
   Cadangkan data pengguna terlebih dahulu dan minta konfirmasi bila basis data
   berisi data uji penting.

## Database lokal perangkat

Aplikasi Flutter memakai SQLite lokal. Saat pertama dibuka, katalog dibaca dari
`front-end/assets/seed/catalog.json` lalu disimpan ke SQLite. Perangkat yang
sudah memiliki katalog perlu mekanisme pembandingan versi di WP-2 agar memuat
ulang seed versi baru.

## Skema dan ERD

Dump skema MySQL, dokumentasi skema SQLite, dan ERD dibuat pada WP-2 setelah
skema diselaraskan dengan PRD 6. Berkas di folder `schema/` belum ada sampai
WP-2 dijalankan.
