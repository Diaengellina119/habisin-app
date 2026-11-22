-- Skema SQLite lokal Habisin (PRD v2.2 bagian 6.3).
-- Berkas ini adalah dokumentasi; skema aktual dibuat di
-- front-end/lib/data/local/app_database.dart (schema version 2).
-- Tanggal disimpan sebagai teks 'yyyy-MM-dd'; status_changed_at sebagai
-- 'yyyy-MM-ddTHH:mm:ss' tanpa offset.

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
  ingredient_id INTEGER,
  name TEXT NOT NULL,
  quantity REAL,
  unit TEXT,
  alt_ingredient_ids TEXT,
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
  published_at TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE pantry_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  ingredient_id INTEGER,
  name TEXT NOT NULL,
  category_id INTEGER NOT NULL,
  storage TEXT NOT NULL CHECK (storage IN ('fridge','freezer','pantry')),
  quantity REAL NOT NULL,
  unit TEXT NOT NULL CHECK (unit IN ('kg','gram','ons','pcs','ikat','bungkus')),
  quantity_kg REAL,
  price_idr INTEGER,
  co2e_kg REAL,
  bought_at TEXT NOT NULL,
  expires_at TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','cooked','wasted')),
  status_changed_at TEXT,
  saved_idr INTEGER,
  saved_co2e_kg REAL
);
CREATE INDEX idx_pantry_user_status_expires
  ON pantry_items (user_id, status, expires_at);

CREATE TABLE notification_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('welcome','expiry')),
  pantry_item_id INTEGER,
  slot INTEGER,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  created_at TEXT NOT NULL,
  read_at TEXT,
  UNIQUE (user_id, pantry_item_id, slot)
);
CREATE INDEX idx_notif_user_created
  ON notification_log (user_id, created_at DESC);

CREATE TABLE shopping_templates (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL
);

CREATE TABLE template_items (
  template_id INTEGER NOT NULL,
  ingredient_id INTEGER NOT NULL,
  PRIMARY KEY (template_id, ingredient_id)
);

CREATE TABLE app_meta (key TEXT PRIMARY KEY, value TEXT);
-- Kunci app_meta:
--   catalog_version        versi katalog dari server (dikelola sinkronisasi)
--   bundled_seed_version   versi seed bawaan yang terakhir dimuat
--   last_sync_at, api_base_url, onboarding_done
--   current_user_id, current_user_name, current_user_phone, current_user_email
--   last_backup_at, notif_enabled, notif_explained, session_expired
--   photo_path_{user_id}
-- Token sesi disimpan di flutter_secure_storage, bukan di app_meta.
