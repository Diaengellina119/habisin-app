-- MySQL dump 10.13  Distrib 8.4.3, for Win64 (x86_64)
--
-- Host: localhost    Database: habisin
-- ------------------------------------------------------
-- Server version	8.4.3

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `articles`
--

DROP TABLE IF EXISTS `articles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `articles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `summary` varchar(300) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `image` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `source_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `source_url` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `published_at` date NOT NULL,
  `sort_order` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `articles`
--

LOCK TABLES `articles` WRITE;
/*!40000 ALTER TABLE `articles` DISABLE KEYS */;
INSERT INTO `articles` VALUES (1,'Seperlima makanan dunia berakhir di tempat sampah','Laporan UNEP 2024: pada 2022 dunia membuang sekitar 1,05 miliar ton makanan, dan rumah tangga menyumbang bagian terbesar.','Pada 2022, dunia membuang sekitar 1,05 miliar ton makanan di tingkat ritel, jasa boga, dan rumah tangga. Jumlah itu setara 132 kg per orang dan hampir seperlima dari seluruh makanan yang tersedia bagi konsumen, menurut Food Waste Index Report 2024 dari UNEP. Angka ini mencakup juga bagian yang tidak bisa dimakan, seperti kulit dan tulang.\n\nRumah tangga menyumbang bagian terbesar, sekitar 631 juta ton atau 60 persen. Jasa boga menyumbang 290 juta ton dan ritel 131 juta ton. Laporan itu memperkirakan rumah tangga di seluruh dunia membuang lebih dari satu miliar porsi makanan setiap hari.\n\nUNEP juga menekankan bahwa ini bukan masalah negara kaya saja. Tingkat sampah makanan rumah tangga di negara berpendapatan tinggi, menengah atas, dan menengah bawah ternyata mirip.\n\nArtinya kebiasaan di dapur ikut menentukan. Mencatat bahan yang baru dibeli dan memasaknya sebelum kedaluwarsa adalah langkah kecil yang langsung berdampak di rumah sendiri.','artikel-1.jpg','UNEP, Food Waste Index Report 2024 (siaran pers)','https://www.unep.org/index.php/news-and-stories/press-release/world-squanders-over-1-billion-meals-day-un-report','2026-11-12',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(2,'Berapa banyak makanan yang terbuang di Indonesia?','Kajian Bappenas 2021 memperkirakan Indonesia menghasilkan 23–48 juta ton food loss and waste per tahun dengan kerugian ratusan triliun rupiah.','Kajian Kementerian PPN/Bappenas bersama mitranya (2021) memperkirakan Indonesia menghasilkan 23–48 juta ton food loss and waste per tahun pada periode 2000–2019, setara 115–184 kg per orang per tahun. Angka ini mencakup seluruh rantai pasok, dari produksi sampai konsumsi, bukan hanya dapur rumah tangga.\n\nKajian itu membedakan dua hal. Food loss atau susut pangan terjadi dari tahap produksi sampai pemrosesan dan pengemasan. Food waste terjadi pada tahap distribusi, pemasaran, dan sisa konsumsi. Menurut Bappenas, sekitar 80 persen sisa konsumsi berasal dari rumah tangga.\n\nKerugian ekonominya diperkirakan Rp213–551 triliun per tahun, sekitar 4–5 persen PDB. Dampak pemanasan globalnya mencapai sekitar 1.702,9 juta ton CO₂e selama 20 tahun, setara rata-rata 7,29 persen emisi gas rumah kaca Indonesia.\n\nBappenas juga mencatat adanya anggapan di sebagian masyarakat bahwa membeli dan menyiapkan makanan lebih banyak itu lebih baik. Kebiasaan ini membuat bahan dan masakan mudah tersisa.','artikel-2.jpg','Kementerian PPN/Bappenas, Kajian Food Loss and Waste di Indonesia (2021)','https://lcdi-indonesia.id/wp-content/uploads/2021/06/Report-Kajian-FLW-FINAL-4.pdf','2026-11-12',2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(3,'Kenapa makanan terbuang ikut memanaskan bumi','Makanan yang terbuang membawa jejak karbon dari seluruh proses produksinya. Pelajari apa itu CO₂e dan bagaimana Habisin memperkirakannya.','Setiap makanan membutuhkan energi, air, pupuk, dan transportasi sebelum sampai di dapur. Ketika makanan itu terbuang, emisi yang sudah dihasilkan sepanjang proses tersebut ikut terbuang, dan makanan yang membusuk di tempat sampah menambah emisi lagi.\n\nUNEP memperkirakan sekitar 8–10 persen emisi gas rumah kaca global berkaitan dengan makanan yang hilang dan terbuang. Di Indonesia, kajian Bappenas menaksir sekitar 7,29 persen rata-rata emisi gas rumah kaca nasional selama 2000–2019 berasal dari food loss and waste.\n\nEmisi dinyatakan dalam CO₂e (karbon dioksida ekuivalen), satuan yang menyamakan berbagai gas rumah kaca ke dalam satu ukuran. Di Habisin, estimasi karbon sebuah bahan dihitung dari berat bahan dikalikan faktor emisi per kilogram bahan itu.\n\nHasilnya hanya perkiraan, karena faktor emisi berbeda menurut sumber data, cara produksi, dan asal bahan. Baca angkanya sebagai gambaran besarnya dampak, bukan hitungan yang presisi.','artikel-3.jpg','UNEP, Food Waste Index Report 2024; Kementerian PPN/Bappenas (2021)','https://www.unep.org/index.php/news-and-stories/press-release/world-squanders-over-1-billion-meals-day-un-report','2026-11-12',3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(4,'Menyimpan bahan di kulkas dengan benar','Panduan keamanan pangan USDA: suhu kulkas dan freezer, batas 2 jam di luar kulkas, dan lama simpan ayam, ikan, serta daging.','Penyimpanan yang tepat memperlambat bahan rusak. Pedoman keamanan pangan USDA (lembaga pertanian Amerika Serikat) menyarankan kulkas bersuhu 4 °C (40 °F) atau lebih dingin dan freezer -18 °C (0 °F) atau lebih dingin, serta memeriksa suhunya dengan termometer khusus kulkas.\n\nBahan yang mudah rusak, seperti daging, ayam, ikan, dan masakan matang, sebaiknya masuk kulkas dalam 2 jam. Bila suhu udara di atas 32 °C, batasnya hanya 1 jam. Ini relevan di iklim tropis, jadi jangan menaruh belanjaan terlalu lama di atas meja dapur atau di motor.\n\nMenurut USDA, ayam, ikan, dan daging giling segar sebaiknya dimasak atau dibekukan dalam 2 hari. Daging sapi, domba, atau babi potongan lain dalam 3–5 hari.\n\nPedoman ini berasal dari Amerika Serikat dan disusun untuk keamanan dan kualitas secara umum. Di dapur tropis dengan kulkas yang sering dibuka, daya tahan bahan bisa lebih pendek. Tanggal kedaluwarsa di Habisin adalah perkiraan, bukan jaminan, jadi tetap periksa bau, warna, dan tekstur sebelum memasak.','artikel-4.jpg','USDA FSIS, Basics for Safe Food Handling','https://www.govinfo.gov/content/pkg/GOVPUB-A110-PURL-gpo26772/pdf/GOVPUB-A110-PURL-gpo26772.pdf','2026-11-12',4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(5,'Menyelamatkan sisa masakan dengan aman','Cara mendinginkan, menyimpan, dan memanaskan kembali sisa masakan menurut USDA, plus ide mengolah sayur dan buah sisa.','Sisa masakan bisa terselamatkan bila ditangani dengan benar. Menurut USDA, pendinginan yang kurang cepat adalah salah satu penyebab keracunan makanan yang paling sering, karena bakteri bisa berkembang lagi pada makanan yang sudah matang.\n\nTaruh sisa masakan di wadah yang dangkal supaya cepat dingin, lalu masukkan ke kulkas dalam 2 jam (1 jam bila suhu di atas 32 °C). Sebagian besar sisa masakan matang aman disimpan 3–4 hari di kulkas. Bila tidak habis dalam waktu itu, bekukan.\n\nSaat dimakan lagi, panaskan sampai benar-benar panas dan mengepul, dengan suhu bagian dalam 74 °C (165 °F). Sisa masakan beku yang sudah dipanaskan sampai suhu aman itu boleh dibekukan kembali.\n\nDi Habisin, sayur sisa bisa menjadi capcay atau telur dadar sayur, dan buah yang mulai lembek cocok untuk smoothie atau salad buah. Buka tab Resep untuk ide lainnya.','artikel-5.jpg','USDA FSIS, Leftovers and Food Safety','https://webarchive.library.unt.edu/web/20120915114427/http:/www.fsis.usda.gov/PDF/Leftovers_and_Food_Safety.pdf','2026-11-12',5,'2026-11-19 06:18:14','2026-11-19 06:18:14');
/*!40000 ALTER TABLE `articles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache`
--

DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache`
--

LOCK TABLES `cache` WRITE;
/*!40000 ALTER TABLE `cache` DISABLE KEYS */;
INSERT INTO `cache` VALUES ('habisin-cache-5c785c036466adea360111aa28563bfd556b5fba','i:1;',1794886349),('habisin-cache-5c785c036466adea360111aa28563bfd556b5fba:timer','i:1794886349;',1794886349);
/*!40000 ALTER TABLE `cache` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache_locks`
--

LOCK TABLES `cache_locks` WRITE;
/*!40000 ALTER TABLE `cache_locks` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache_locks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `catalog_meta`
--

DROP TABLE IF EXISTS `catalog_meta`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `catalog_meta` (
  `id` tinyint unsigned NOT NULL,
  `version` int unsigned NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `catalog_meta`
--

LOCK TABLES `catalog_meta` WRITE;
/*!40000 ALTER TABLE `catalog_meta` DISABLE KEYS */;
INSERT INTO `catalog_meta` VALUES (1,2);
/*!40000 ALTER TABLE `catalog_meta` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sort_order` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'Sayur','🥬',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(2,'Daging dan Ayam','🍗',2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(3,'Ikan dan Seafood','🐟',3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(4,'Telur, Tahu dan Tempe','🥚',4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(5,'Buah','🍌',5,'2026-11-19 06:18:14','2026-11-19 06:18:14');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `failed_jobs`
--

LOCK TABLES `failed_jobs` WRITE;
/*!40000 ALTER TABLE `failed_jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `failed_jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ingredient_units`
--

DROP TABLE IF EXISTS `ingredient_units`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ingredient_units` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ingredient_id` bigint unsigned NOT NULL,
  `unit` enum('pcs','ikat','bungkus') COLLATE utf8mb4_unicode_ci NOT NULL,
  `kg_per_unit` decimal(6,3) DEFAULT NULL,
  `source_note` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ingredient_units_ingredient_id_unit_unique` (`ingredient_id`,`unit`),
  CONSTRAINT `ingredient_units_ingredient_id_foreign` FOREIGN KEY (`ingredient_id`) REFERENCES `ingredients` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ingredient_units`
--

LOCK TABLES `ingredient_units` WRITE;
/*!40000 ALTER TABLE `ingredient_units` DISABLE KEYS */;
INSERT INTO `ingredient_units` VALUES (1,1,'ikat',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(2,2,'ikat',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(3,3,'ikat',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(4,4,'pcs',0.100,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(5,5,'pcs',0.100,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(6,6,'bungkus',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(7,7,'bungkus',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(8,8,'pcs',1.000,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(9,9,'bungkus',0.200,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(10,10,'pcs',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(11,11,'pcs',0.200,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(12,12,'bungkus',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(13,13,'bungkus',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(14,14,'pcs',0.100,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(15,15,'pcs',0.300,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(16,16,'bungkus',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(17,17,'pcs',0.045,'[U] URT 1 ekor kecil 45 g','2026-11-19 06:18:14','2026-11-19 06:18:14'),(18,18,'pcs',0.060,'[U] URT 1 butir 55–60 g','2026-11-19 06:18:14','2026-11-19 06:18:14'),(19,19,'pcs',0.100,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(20,20,'pcs',0.250,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(21,21,'pcs',0.100,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(22,22,'pcs',0.150,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(23,23,'pcs',0.150,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(24,24,'pcs',1.000,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14'),(25,25,'pcs',0.300,'[E] ESTIMASI_AWAL, ganti dengan rata-rata timbangan sampel','2026-11-19 06:18:14','2026-11-19 06:18:14');
/*!40000 ALTER TABLE `ingredient_units` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ingredients`
--

DROP TABLE IF EXISTS `ingredients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ingredients` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `category_id` bigint unsigned NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `default_storage` enum('fridge','freezer','pantry') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'fridge',
  `shelf_life_fridge_days` smallint unsigned DEFAULT NULL,
  `shelf_life_freezer_days` smallint unsigned DEFAULT NULL,
  `shelf_life_pantry_days` smallint unsigned DEFAULT NULL,
  `standard_weight_kg` decimal(6,3) DEFAULT NULL,
  `avg_price_per_kg_idr` int unsigned DEFAULT NULL,
  `emission_factor_kgco2e_per_kg` decimal(8,3) DEFAULT NULL,
  `source_note` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_popular` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ingredients_category_id_foreign` (`category_id`),
  CONSTRAINT `ingredients_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ingredients`
--

LOCK TABLES `ingredients` WRITE;
/*!40000 ALTER TABLE `ingredients` DISABLE KEYS */;
INSERT INTO `ingredients` VALUES (1,1,'Bayam','🥬','fridge',2,240,1,NULL,NULL,0.530,'Kulkas [B] 1–2 hari. Ruang [E]. Freezer [N]. CO2e [P] Other Vegetables 0.53. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(2,1,'Kangkung','🥬','fridge',2,240,1,NULL,NULL,0.530,'Kulkas [B] 1–2 hari, analog sayuran hijau. Ruang [E]. Freezer [N]. CO2e [P] Other Vegetables 0.53. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(3,1,'Sawi Hijau','🥬','fridge',2,240,1,NULL,NULL,0.530,'Kulkas [B] 2–3 hari, analog bok choy. Ruang [E]. Freezer [N]. CO2e [P] Other Vegetables 0.53. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(4,1,'Wortel','🥕','fridge',14,240,5,NULL,NULL,0.430,'Kulkas [B] 2–3 minggu. Ruang [E]. Freezer [N]. CO2e [P] Root Vegetables 0.43. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(5,1,'Tomat','🍅','fridge',2,240,4,NULL,NULL,2.090,'Kulkas [B] 2–3 hari. Ruang [E]. Freezer [N]. CO2e [P] Tomatoes 2.09. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(6,1,'Cabai Merah','🌶️','fridge',7,240,4,NULL,NULL,0.530,'Kulkas [D]. Ruang [E]. Freezer [N]. CO2e [P] Other Vegetables 0.53 (analog). Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(7,1,'Buncis','🌿','fridge',7,240,2,NULL,NULL,0.530,'Kulkas [B] 1 minggu. Ruang [E]. Freezer [N]. CO2e [P] Other Vegetables 0.53 (analog). Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(8,1,'Kol','🥬','fridge',7,240,3,NULL,NULL,0.510,'Kulkas [B] 1–2 minggu. Ruang [E]. Freezer [N]. CO2e [P] Brassicas 0.51. Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(9,1,'Jamur Tiram','🍄','fridge',2,240,1,NULL,NULL,0.530,'Kulkas [B] 2–3 hari. Ruang [E]. Freezer [N]. CO2e [P] Other Vegetables 0.53 (analog). Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(10,2,'Dada Ayam','🍗','fridge',2,180,0,NULL,NULL,9.870,'Kulkas [A] 2 hari. Ruang [F]. Freezer [N]. CO2e [P] Poultry Meat 9.87. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(11,2,'Paha Ayam','🍗','fridge',2,180,0,NULL,NULL,9.870,'Kulkas [A] 2 hari. Ruang [F]. Freezer [N]. CO2e [P] Poultry Meat 9.87. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(12,2,'Daging Sapi','🥩','fridge',3,365,0,NULL,NULL,99.480,'Kulkas [A] 3–5 hari, dipakai 3. Ruang [F]. Freezer [A]. CO2e [P] Beef (beef herd) 99.48. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(13,2,'Daging Giling','🥩','fridge',2,90,0,NULL,NULL,99.480,'Kulkas [A] 2 hari. Ruang [F]. Freezer [N]. CO2e [P] Beef (beef herd) 99.48. Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(14,3,'Ikan Kembung','🐟','fridge',2,90,0,NULL,NULL,13.630,'Kulkas [A] 2 hari. Ruang [F]. Freezer [N]. CO2e [P] Fish (farmed) 13.63 (analog). Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(15,3,'Ikan Nila','🐟','fridge',2,90,0,NULL,NULL,13.630,'Kulkas [A] 2 hari, analog ikan tanpa lemak. Ruang [F]. Freezer [N]. CO2e [P] Fish (farmed) 13.63. Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(16,3,'Udang','🦐','fridge',2,270,0,NULL,NULL,26.870,'Kulkas [A] 2 hari. Ruang [F]. Freezer [A]. CO2e [P] Prawns (farmed) 26.87. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(17,3,'Cumi','🦑','fridge',2,90,0,NULL,NULL,8.180,'Kulkas [D]. Ruang [F]. Freezer [E]. CO2e [G] Squid (wild) 8.18. Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(18,4,'Telur Ayam','🥚','fridge',21,0,7,NULL,NULL,4.670,'Kulkas [A] 4–5 minggu, dipakai 21. Ruang [E]. Freezer [E] tidak dibekukan. CO2e [P] Eggs 4.67. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(19,4,'Tahu Putih','⬜','fridge',4,90,1,NULL,NULL,3.160,'Kulkas [D]. Ruang [E]. Freezer [E]. CO2e [P] Tofu 3.16. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(20,4,'Tempe','🟫','fridge',3,90,2,NULL,NULL,3.160,'Kulkas [D]. Ruang [E]. Freezer [E]. CO2e [P] Tofu 3.16 (analog). Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(21,5,'Pisang','🍌','pantry',5,240,2,NULL,NULL,0.860,'Kulkas [E]. Ruang [B] 2–4 hari. Freezer [N]. CO2e [P] Bananas 0.86. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(22,5,'Jeruk','🍊','fridge',7,120,7,NULL,NULL,0.390,'Kulkas [B] 1–2 minggu. Ruang [E]. Freezer [C]. CO2e [P] Citrus Fruit 0.39. Kode di database/SUMBER_DATA.md',1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(23,5,'Apel','🍎','fridge',21,240,7,NULL,NULL,0.430,'Kulkas [B] 3 minggu. Ruang [E]. Freezer [N]. CO2e [P] Apples 0.43. Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(24,5,'Pepaya','🍈','fridge',4,240,3,NULL,NULL,1.050,'Kulkas [D]. Ruang [E]. Freezer [N]. CO2e [P] Other Fruit 1.05. Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(25,5,'Mangga','🥭','fridge',5,240,3,NULL,NULL,1.050,'Kulkas [D]. Ruang [E]. Freezer [N]. CO2e [P] Other Fruit 1.05. Kode di database/SUMBER_DATA.md',0,'2026-11-19 06:18:14','2026-11-19 06:18:14');
/*!40000 ALTER TABLE `ingredients` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `job_batches`
--

DROP TABLE IF EXISTS `job_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `job_batches`
--

LOCK TABLES `job_batches` WRITE;
/*!40000 ALTER TABLE `job_batches` DISABLE KEYS */;
/*!40000 ALTER TABLE `job_batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'0001_01_01_000000_create_users_table',1),(2,'0001_01_01_000001_create_cache_table',1),(3,'0001_01_01_000002_create_jobs_table',1),(4,'2026_11_06_140300_create_personal_access_tokens_table',1),(5,'2026_11_06_140642_create_catalog_tables',1),(6,'2026_11_06_140643_create_password_reset_codes_table',1),(7,'2026_11_06_140644_create_pantry_items_table',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pantry_items`
--

DROP TABLE IF EXISTS `pantry_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pantry_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `ingredient_id` bigint unsigned DEFAULT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` bigint unsigned NOT NULL,
  `storage` enum('fridge','freezer','pantry') COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` decimal(8,3) NOT NULL,
  `unit` enum('kg','gram','ons','pcs','ikat','bungkus') COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity_kg` decimal(8,3) DEFAULT NULL,
  `price_idr` int unsigned DEFAULT NULL,
  `co2e_kg` decimal(10,3) DEFAULT NULL,
  `bought_at` date NOT NULL,
  `expires_at` date NOT NULL,
  `status` enum('active','cooked','wasted') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `status_changed_at` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `saved_idr` int unsigned DEFAULT NULL,
  `saved_co2e_kg` decimal(10,3) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `pantry_items_user_id_status_index` (`user_id`,`status`),
  CONSTRAINT `pantry_items_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pantry_items`
--

LOCK TABLES `pantry_items` WRITE;
/*!40000 ALTER TABLE `pantry_items` DISABLE KEYS */;
INSERT INTO `pantry_items` VALUES (1,1,NULL,'Bayam',1,'fridge',2.000,'ikat',NULL,NULL,NULL,'2026-11-18','2026-11-21','active',NULL,NULL,NULL,'2026-11-06 07:10:52','2026-11-06 07:10:52'),(2,2,1,'Tomat Verifikasi',1,'fridge',2.000,'pcs',0.300,12000,0.600,'2026-11-06','2026-11-12','active',NULL,NULL,NULL,'2026-11-07 01:30:22','2026-11-07 01:30:22'),(3,3,2,'Kangkung',1,'fridge',2.000,'ikat',NULL,8000,NULL,'2026-11-17','2026-11-19','wasted','2026-11-20T11:16:03',NULL,NULL,'2026-11-20 04:17:38','2026-11-20 04:17:38'),(4,3,11,'Paha Ayam',2,'pantry',250.000,'gram',0.250,NULL,2.468,'2026-11-19','2026-11-19','cooked','2026-11-20T11:16:54',0,2.468,'2026-11-20 04:17:38','2026-11-20 04:17:38');
/*!40000 ALTER TABLE `pantry_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_codes`
--

DROP TABLE IF EXISTS `password_reset_codes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_codes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` tinyint unsigned NOT NULL DEFAULT '0',
  `expires_at` timestamp NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `password_reset_codes_email_index` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_codes`
--

LOCK TABLES `password_reset_codes` WRITE;
/*!40000 ALTER TABLE `password_reset_codes` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_codes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_access_tokens`
--

LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
INSERT INTO `personal_access_tokens` VALUES (1,'App\\Models\\User',1,'habisin-android','149047cd40da9978713c9a67d10346c8739f376ee299f978e76e0cf89426dfd1','[\"*\"]','2026-11-06 07:10:53',NULL,'2026-11-06 07:10:48','2026-11-06 07:10:53'),(2,'App\\Models\\User',1,'habisin-android','6a9c3481c1c18ee621cd4dfebef3273cf9dc889f843b0777640626d7af6f1947','[\"*\"]',NULL,NULL,'2026-11-06 07:10:50','2026-11-06 07:10:50'),(7,'App\\Models\\User',2,'habisin-android','d9ed144a1608375b671e5c9d17de001cd8d8bf99de9fb25d34f38110b78cfebc','[\"*\"]','2026-11-07 01:34:47',NULL,'2026-11-07 01:34:47','2026-11-07 01:34:47'),(8,'App\\Models\\User',3,'habisin-android','a1646774a5b67b765c3b558e514467c794cdccff4d36d7ce82120c4acbe04e1c','[\"*\"]',NULL,NULL,'2026-11-07 07:48:48','2026-11-07 07:48:48'),(9,'App\\Models\\User',4,'habisin-android','2ca5b2820db735bd2a9ff33a3a05d294887486bb36289416210f6e8884c310e2','[\"*\"]',NULL,NULL,'2026-11-07 07:49:22','2026-11-07 07:49:22'),(10,'App\\Models\\User',3,'habisin-android','0aec55629a1b4efb73fe8942cf1e211e27e92b54caef6c38b219b09be614e4f1','[\"*\"]','2026-11-20 04:17:39',NULL,'2026-11-17 03:31:30','2026-11-20 04:17:39');
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recipe_ingredients`
--

DROP TABLE IF EXISTS `recipe_ingredients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recipe_ingredients` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `recipe_id` bigint unsigned NOT NULL,
  `ingredient_id` bigint unsigned DEFAULT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` decimal(8,2) DEFAULT NULL,
  `unit` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sort_order` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `recipe_ingredients_recipe_id_foreign` (`recipe_id`),
  KEY `recipe_ingredients_ingredient_id_foreign` (`ingredient_id`),
  CONSTRAINT `recipe_ingredients_ingredient_id_foreign` FOREIGN KEY (`ingredient_id`) REFERENCES `ingredients` (`id`) ON DELETE SET NULL,
  CONSTRAINT `recipe_ingredients_recipe_id_foreign` FOREIGN KEY (`recipe_id`) REFERENCES `recipes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=70 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recipe_ingredients`
--

LOCK TABLES `recipe_ingredients` WRITE;
/*!40000 ALTER TABLE `recipe_ingredients` DISABLE KEYS */;
INSERT INTO `recipe_ingredients` VALUES (1,1,2,'Kangkung',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(2,1,NULL,'Bawang putih',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(3,1,NULL,'Cabai (opsional)',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(4,1,NULL,'Garam',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(5,1,NULL,'Minyak',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(6,2,1,'Bayam',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(7,2,NULL,'Bawang putih',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(8,2,NULL,'Bawang merah',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(9,2,NULL,'Garam',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(10,2,NULL,'Air',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(11,3,4,'Wortel',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(12,3,8,'Kol',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(13,3,NULL,'Sawi hijau atau buncis (pilih yang ada)',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(14,3,NULL,'Bawang putih',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(15,3,NULL,'Garam',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(16,3,NULL,'Air',NULL,NULL,6,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(17,4,10,'Dada ayam (boleh paha ayam)',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(18,4,NULL,'Bawang putih',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(19,4,NULL,'Bawang merah',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(20,4,NULL,'Kecap manis',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(21,4,NULL,'Garam',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(22,4,NULL,'Minyak',NULL,NULL,6,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(23,5,13,'Daging giling',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(24,5,7,'Buncis',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(25,5,NULL,'Bawang putih',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(26,5,NULL,'Bawang merah',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(27,5,NULL,'Kecap',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(28,5,NULL,'Garam',NULL,NULL,6,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(29,6,14,'Ikan kembung (boleh nila)',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(30,6,NULL,'Kunyit bubuk',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(31,6,NULL,'Bawang putih',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(32,6,NULL,'Garam',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(33,6,NULL,'Minyak',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(34,7,16,'Udang',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(35,7,5,'Tomat',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(36,7,NULL,'Bawang putih',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(37,7,NULL,'Bawang merah',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(38,7,NULL,'Cabai (opsional)',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(39,7,NULL,'Garam',NULL,NULL,6,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(40,7,NULL,'Gula',NULL,NULL,7,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(41,8,18,'Telur ayam',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(42,8,4,'Wortel',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(43,8,NULL,'Sawi atau kol',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(44,8,NULL,'Daun bawang (opsional)',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(45,8,NULL,'Garam',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(46,8,NULL,'Minyak',NULL,NULL,6,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(47,9,20,'Tempe',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(48,9,NULL,'Bawang putih',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(49,9,NULL,'Bawang merah',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(50,9,NULL,'Cabai (opsional)',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(51,9,NULL,'Kecap manis',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(52,9,NULL,'Garam',NULL,NULL,6,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(53,10,19,'Tahu putih',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(54,10,6,'Cabai merah',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(55,10,NULL,'Bawang putih',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(56,10,NULL,'Bawang merah',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(57,10,NULL,'Garam',NULL,NULL,5,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(58,10,NULL,'Minyak',NULL,NULL,6,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(59,11,21,'Pisang',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(60,11,NULL,'Susu atau air',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(61,11,NULL,'Es batu (opsional)',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(62,11,NULL,'Madu atau gula (opsional)',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(63,12,23,'Apel',NULL,NULL,1,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(64,12,22,'Jeruk',NULL,NULL,2,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(65,12,NULL,'Pepaya atau mangga (pilih yang ada)',NULL,NULL,3,'2026-11-19 06:18:14','2026-11-19 06:18:14'),(66,12,NULL,'Yoghurt atau susu kental manis (opsional)',NULL,NULL,4,'2026-11-19 06:18:14','2026-11-19 06:18:14');
/*!40000 ALTER TABLE `recipe_ingredients` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recipes`
--

DROP TABLE IF EXISTS `recipes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recipes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `category_id` bigint unsigned NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `summary` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `image` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `steps_text` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `cook_time_minutes` smallint unsigned DEFAULT NULL,
  `source_note` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `recipes_category_id_foreign` (`category_id`),
  CONSTRAINT `recipes_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recipes`
--

LOCK TABLES `recipes` WRITE;
/*!40000 ALTER TABLE `recipes` DISABLE KEYS */;
INSERT INTO `recipes` VALUES (1,1,'Tumis Kangkung Bawang Putih','Tumisan cepat untuk kangkung yang mulai layu.','tumis-kangkung-bawang-putih.jpg','Siangi kangkung, cuci, potong.\nTumis bawang putih dan cabai hingga harum.\nMasukkan kangkung, beri garam, aduk cepat 2–3 menit.\nAngkat saat masih hijau.',10,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(2,1,'Sayur Bening Bayam','Sup bening ringan dari bayam.','sayur-bening-bayam.jpg','Rebus air dengan irisan bawang putih dan bawang merah.\nMasukkan bayam, beri garam.\nMasak sebentar hingga layu, lalu angkat.',10,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(3,1,'Capcay Sederhana','Menghabiskan aneka sayur sisa dalam satu masakan.','capcay-sederhana.jpg','Iris semua sayur.\nTumis bawang putih hingga harum.\nMasukkan wortel dan buncis, lalu kol dan sawi.\nTambahkan sedikit air dan garam, masak hingga sayur matang namun tetap renyah.',20,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(4,2,'Ayam Tumis Kecap','Ayam dengan bumbu kecap manis.','ayam-tumis-kecap.jpg','Potong ayam kecil-kecil.\nTumis bawang hingga harum, masukkan ayam.\nAduk hingga berubah warna, tambahkan kecap dan sedikit air.\nMasak hingga ayam matang dan bumbu meresap.',25,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(5,2,'Tumis Daging Giling Buncis','Tumisan praktis dengan daging giling.','tumis-daging-giling-buncis.jpg','Tumis bawang hingga harum.\nMasukkan daging giling, aduk hingga matang.\nTambahkan buncis iris, kecap, dan garam.\nMasak hingga buncis empuk.',20,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(6,3,'Ikan Goreng Bumbu Kunyit','Ikan goreng dengan bumbu kunyit sederhana.','ikan-goreng-bumbu-kunyit.jpg','Bersihkan ikan, lumuri campuran kunyit, bawang putih halus, dan garam.\nDiamkan 10 menit.\nGoreng hingga kedua sisi kecokelatan.',25,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(7,3,'Tumis Udang Saus Tomat','Udang dengan saus tomat segar.','tumis-udang-saus-tomat.jpg','Tumis bawang dan cabai hingga harum.\nMasukkan tomat cincang, masak hingga lunak.\nMasukkan udang, beri garam dan sedikit gula.\nMasak hingga udang berubah warna.',20,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(8,4,'Telur Dadar Sayur','Dadar yang menghabiskan sayur sisa.','telur-dadar-sayur.jpg','Iris halus sayur.\nKocok telur dengan sayur dan garam.\nGoreng di wajan dengan sedikit minyak hingga matang kedua sisi.',15,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(9,4,'Tempe Orek Kecap','Tempe manis gurih tahan beberapa hari.','tempe-orek-kecap.jpg','Potong tempe tipis atau dadu kecil.\nGoreng setengah matang, tiriskan.\nTumis bumbu, masukkan tempe dan kecap.\nAduk hingga bumbu meresap.',20,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(10,4,'Tumis Tahu Cabai','Tahu dengan bumbu pedas sederhana.','tumis-tahu-cabai.jpg','Potong tahu dadu, goreng sebentar.\nTumis bumbu halus hingga harum.\nMasukkan tahu, beri garam, aduk hingga rata.',15,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(11,5,'Smoothie Pisang','Minuman cepat untuk pisang yang terlalu matang.','smoothie-pisang.jpg','Kupas pisang dan potong.\nBlender dengan susu atau air dan es batu.\nTambahkan pemanis bila perlu, sajikan.',5,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14'),(12,5,'Salad Buah Sederhana','Menghabiskan aneka buah sebelum layu.','salad-buah-sederhana.jpg','Kupas dan potong buah.\nCampur dalam wadah.\nTambahkan yoghurt atau pemanis bila suka, dinginkan sebelum disajikan.',10,'Resep umum yang disusun sendiri, bukan salinan satu sumber. Jumlah bahan belum diisi.','2026-11-19 06:18:14','2026-11-19 06:18:14');
/*!40000 ALTER TABLE `recipes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `photo_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pantry_backed_up_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  UNIQUE KEY `users_phone_unique` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'Ibu Sari','sari@mail.com','+62812345678','$2y$12$79u5owrkvvvfp1wRz/7vP.GTgeQpFpJa7Bq07Cj.RPF9K4yMzsYSC',NULL,'2026-11-06 07:10:52','2026-11-06 07:10:48','2026-11-06 07:10:52'),(2,'Verifikasi Diperbarui','verify1794014964@habisin.test','+62812394014964','$2y$12$S8hz.WB6zB6ZU6Ap3OIN7OiYBNOXRJ.muGZPqlrw1BLxvHRqXoonq',NULL,'2026-11-07 01:30:22','2026-11-07 01:30:09','2026-11-07 01:34:48'),(3,'Anonim','anonymous@gmail.com','+6285748624689','$2y$12$QOEqHZANsB0lb2RJwpfTbuPgeaLV51KB.dJ9cwacqRlrbT187vz0.',NULL,'2026-11-20 04:17:38','2026-11-07 07:48:48','2026-11-20 04:17:38'),(4,'Anonim','akunpercobaan@gmail.com','+6281990927914','$2y$12$6rD6kZ.6hImSpGfUtwh.TeTIxC1ON5nttACQWYECVf60MuJdxidn.',NULL,NULL,'2026-11-07 07:49:22','2026-11-07 07:49:22');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'habisin'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-22 19:34:48
