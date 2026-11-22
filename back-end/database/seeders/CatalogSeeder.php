<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use RuntimeException;
use Throwable;

class CatalogSeeder extends Seeder
{
    public function run(): void
    {
        $path = database_path('seeders/catalog.json');

        if (! is_file($path)) {
            throw new RuntimeException("Berkas katalog tidak ditemukan: {$path}");
        }

        $catalog = json_decode((string) file_get_contents($path), true, flags: JSON_THROW_ON_ERROR);
        $now = now();

        try {
            DB::transaction(function () use ($catalog, $now): void {
                $withTimestamps = static fn (array $rows): array => array_map(
                    static fn (array $row): array => $row + ['created_at' => $now, 'updated_at' => $now],
                    $rows,
                );

                // Upsert berdasarkan id: baris katalog lama dipertahankan bila datanya masih sama.
                foreach (['categories', 'ingredients', 'ingredient_units', 'recipes', 'articles'] as $table) {
                    $rows = $withTimestamps($catalog[$table] ?? []);

                    foreach (array_chunk($rows, 200) as $chunk) {
                        $update = array_values(array_diff(array_keys($chunk[0]), ['id', 'created_at']));
                        DB::table($table)->upsert($chunk, ['id'], $update);
                    }
                }

                // Hanya tabel ini yang dikosongkan; tidak ada tabel lain yang mereferensikannya.
                DB::table('recipe_ingredients')->delete();
                $rows = array_map(
                    static fn (array $row): array => [
                        ...$row,
                        'alt_ingredient_ids' => isset($row['alt_ingredient_ids'])
                            ? json_encode($row['alt_ingredient_ids'], JSON_THROW_ON_ERROR)
                            : null,
                    ],
                    $withTimestamps($catalog['recipe_ingredients'] ?? []),
                );

                foreach (array_chunk($rows, 200) as $chunk) {
                    $update = array_values(array_diff(array_keys($chunk[0]), ['id', 'created_at']));
                    DB::table('recipe_ingredients')->upsert($chunk, ['id'], $update);
                }

                DB::table('catalog_meta')->upsert([
                    ['id' => 1, 'version' => (int) ($catalog['version'] ?? 1)],
                ], ['id'], ['version']);
            });
        } catch (Throwable $exception) {
            Log::error('CatalogSeeder gagal; katalog lama dipertahankan.', [
                'message' => $exception->getMessage(),
            ]);

            throw $exception;
        }
    }
}
