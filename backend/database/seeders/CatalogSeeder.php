<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use RuntimeException;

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

        DB::transaction(function () use ($catalog, $now): void {
            DB::table('recipe_ingredients')->delete();
            DB::table('recipes')->delete();
            DB::table('ingredient_units')->delete();
            DB::table('ingredients')->delete();
            DB::table('articles')->delete();
            DB::table('categories')->delete();
            DB::table('catalog_meta')->delete();

            $withTimestamps = static fn (array $rows): array => array_map(
                static fn (array $row): array => $row + ['created_at' => $now, 'updated_at' => $now],
                $rows,
            );

            foreach ([
                'categories',
                'ingredients',
                'ingredient_units',
                'recipes',
                'recipe_ingredients',
                'articles',
            ] as $table) {
                $rows = $catalog[$table] ?? [];

                foreach (array_chunk($withTimestamps($rows), 200) as $chunk) {
                    DB::table($table)->insert($chunk);
                }
            }

            DB::table('catalog_meta')->insert([
                'id' => 1,
                'version' => (int) ($catalog['version'] ?? 1),
            ]);
        });
    }
}
