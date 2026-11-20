# Sumber dan kode data katalog Habisin

Dipakai di kolom `source_note` seed (`catalog.seed.json`, versi 2). Taruh berkas ini di `database/SUMBER_DATA.md`.

| Kode | Arti | Status |
|---|---|---|
| [A] | Asiah, N., Cempaka, L., David, W. (2018). *Panduan Praktis Pendugaan Umur Simpan Produk Pangan*. Penerbitan Universitas Bakrie, hlm. 108 dan 110 (tabel dari Second Harvest Food Bank, 2014; kulkas 4 °C, freezer −18 °C) | Bersumber. Freezer = patokan kualitas, batas bawah rentang |
| [B] | Bobroff, B., & Hillan, K. (2013). *Healthy Eating: Food Storage Guide*. UF/IFAS Extension FCS8695, Tabel 1 (berdasar FMI Food Keeper 2013 dan FDA) | Bersumber. Batas bawah rentang, minimal 2 hari |
| [N] | National Center for Home Food Preservation, Univ. of Georgia. *How long can I store frozen foods?* (Bulletin 989, rev. Andress & Harrison, 2005). Penyimpanan di −18 °C: buah dan sayur 8–12 bulan, unggas 6–9 bulan, ikan 3–6 bulan, daging giling 3–4 bulan | Bersumber. Batas bawah rentang (240, 180, 90, 90 hari). Patokan kualitas, bukan batas keamanan |
| [C] | Colorado State University Extension, *Freezing Fruits*: buah jeruk dan sarinya 4–6 bulan di −18 °C | Bersumber. Batas bawah (120 hari) |
| [F] | USDA FSIS, pedoman keamanan pangan: makanan mudah rusak masuk kulkas dalam 2 jam (1 jam bila suhu di atas 32 °C). Diterjemahkan menjadi 0 hari di suhu ruang untuk daging, ayam, ikan, udang, dan cumi | Bersumber (aturan, bukan tabel umur simpan) |
| [P] | Poore, J., & Nemecek, T. (2018). Reducing food's environmental impacts through producers and consumers. *Science*, 360(6392), 987–992. Nilai dari Our World in Data, "Greenhouse gas emissions per kilogram of food product", rata-rata global tahun 2010, kg CO₂e per kg produk, batas sampai toko | Bersumber. "(analog)" = bahan tidak ada di sumber, diacu ke kategori terdekat |
| [G] | Gephart, J. A. dkk. (2021). Environmental performance of blue foods. *Nature*. https://www.nature.com/articles/s41586-021-03889-2. Nilai dari Our World in Data, "Greenhouse gas emissions per kilogram of seafood", kg CO₂e per kg bagian yang dapat dimakan, batas sampai ikan didaratkan atau keluar kolam | Bersumber. Hanya dipakai untuk cumi (Squid, wild = 8,18) |
| [U] | Daftar Ukuran Rumah Tangga (URT) dari Daftar Bahan Makanan Penukar (Kemenkes), dikutip lewat bab tinjauan pustaka di repositori Poltekkes | Sumber sekunder, nilainya berbeda antar dokumen |
| [D] | Perkiraan awal dari sesi pertama, belum bersumber | **Belum terverifikasi** |
| [E] | ESTIMASI_AWAL: perkiraan umum oleh asisten atas persetujuan pemilik produk agar aplikasi selalu menampilkan estimasi | **Belum terverifikasi.** Ganti bertahap dengan sumber atau timbangan sampel |

## Yang masih berstatus [D] atau [E]
- **Berat per satuan** (ikat, bungkus, pcs): semuanya [E], kecuali telur dan cumi [U]. Rencana: timbang 3–5 sampel tiap satuan, ambil rata-rata, simpan sebagai data primer.
- **Umur simpan suhu ruang:** [E] untuk semua sayur, buah, telur, tahu, tempe. Pisang [B].
- **Umur simpan kulkas:** [D] untuk cabai, tahu, tempe, pepaya, mangga, cumi. [E] untuk pisang.
- **Freezer:** [E] untuk cumi, tahu, tempe. Telur tidak dibekukan (0 hari).
- **Manual (bahan Lainnya):** konstanta `kManualShelfLifeDays` (2, 5, 90 hari), [E].

## Catatan untuk laporan
- Faktor emisi 0,53 kg CO₂e/kg untuk sayuran lain (kangkung, bayam, sawi) berasal dari kategori "Other Vegetables" pada Poore dan Nemecek (2018). Rujukan di catatan awal (FAO dan Crippa dkk., 2021) tidak dipakai karena angkanya tidak ditemukan di sana.
- Faktor emisi berasal dari dua sumber dengan **batas hitung berbeda**: [P] sampai toko, [G] sampai ikan didaratkan. Karena hanya cumi yang memakai [G], angka cumi tidak persis sebanding dengan bahan lain. Sebut ini sebagai keterbatasan.
- Faktor emisi adalah rata-rata global, bukan data khusus Indonesia. Ikan kembung dan nila memakai kategori umum "Fish (farmed)" dari [P] (kembung ditandai analog). Daging sapi memakai "Beef (beef herd)" 99,48. Kategori "Beef (dairy herd)" 33,3 tersedia sebagai pembanding.
- Untuk freezer daging, sumber [A] (sekitar 1 tahun) dan [N] (3–9 bulan) bertentangan. Ayam, ikan, dan daging giling memakai [N] yang lebih konservatif. Daging sapi dan udang tetap memakai [A] karena [N] tidak memuatnya.
