# ERD MySQL Habisin

Sumber: migrasi Laravel di `back-end/database/migrations/` dan dump
`database/schema/mysql_schema.sql`. Diagram ini mencakup seluruh tabel MySQL,
termasuk tabel sistem Laravel.

```mermaid
erDiagram
    users ||--o{ pantry_items : "memiliki"
    users ||--o{ personal_access_tokens : "tokenable"
    categories ||--o{ ingredients : "berisi"
    categories ||--o{ recipes : "berisi"
    ingredients ||--o{ ingredient_units : "mempunyai"
    ingredients |o--o{ recipe_ingredients : "bahan utama opsional"
    recipes ||--o{ recipe_ingredients : "mempunyai"

    users {
        bigint id PK
        string name
        string email UK
        string phone UK
        string password
        string photo_path
        timestamp pantry_backed_up_at
    }

    categories {
        bigint id PK
        string name
        string icon
        smallint sort_order
    }

    ingredients {
        bigint id PK
        bigint category_id FK
        string name
        string icon
        enum default_storage
        smallint shelf_life_fridge_days
        smallint shelf_life_freezer_days
        smallint shelf_life_pantry_days
        decimal standard_weight_kg
        int avg_price_per_kg_idr
        decimal emission_factor_kgco2e_per_kg
        string source_note
        boolean is_popular
    }

    ingredient_units {
        bigint id PK
        bigint ingredient_id FK
        enum unit
        decimal kg_per_unit
        string source_note
    }

    recipes {
        bigint id PK
        bigint category_id FK
        string title
        string summary
        string image
        text steps_text
        smallint cook_time_minutes
        string source_note
    }

    recipe_ingredients {
        bigint id PK
        bigint recipe_id FK
        bigint ingredient_id FK
        string name
        decimal quantity
        string unit
        json alt_ingredient_ids
        smallint sort_order
    }

    articles {
        bigint id PK
        string title
        string summary
        text body
        string image
        string source_name
        string source_url
        date published_at
        smallint sort_order
    }

    catalog_meta {
        tinyint id PK
        int version
    }

    pantry_items {
        bigint id PK
        bigint user_id FK
        bigint ingredient_id
        string name
        bigint category_id
        enum storage
        decimal quantity
        enum unit
        decimal quantity_kg
        int price_idr
        decimal co2e_kg
        date bought_at
        date expires_at
        enum status
        string status_changed_at
        int saved_idr
        decimal saved_co2e_kg
    }

    password_reset_codes {
        bigint id PK
        string email
        string code_hash
        tinyint attempts
        timestamp expires_at
    }

    personal_access_tokens {
        bigint id PK
        string tokenable_type
        bigint tokenable_id
        string name
        string token UK
        text abilities
        timestamp last_used_at
        timestamp expires_at
    }

    cache {
        string key PK
        text value
        int expiration
    }

    cache_locks {
        string key PK
        string owner
        int expiration
    }

    jobs {
        bigint id PK
        string queue
        text payload
        tinyint attempts
        int reserve_time
        int available_at
        int created_at
    }

    job_batches {
        string id PK
        string name
        int total_jobs
        int pending_jobs
        int failed_jobs
        text failed_job_ids
        text options
        int cancelled_at
        int created_at
        int finished_at
    }

    failed_jobs {
        bigint id PK
        string uuid UK
        text connection
        text queue
        text payload
        text exception
        timestamp failed_at
    }

    migrations {
        int id PK
        string migration
        int batch
    }
```

Catatan:
- `pantry_items.ingredient_id`, `category_id`, dan `user_id` di MySQL memakai
  foreign key; di SQLite kolom yang sama disimpan sebagai INTEGER tanpa FK
  (PRD 6.3).
- `personal_access_tokens` memakai polymorphic `tokenable_type`/`tokenable_id`,
  sehingga tidak ada foreign key ke `users`.
- `password_reset_codes` dihubungkan ke `users` lewat `email`, bukan foreign key.
