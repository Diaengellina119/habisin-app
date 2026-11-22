<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class CatalogAltIngredientsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        config(['habisin.api_key' => 'test-key']);

        $now = now();
        DB::table('categories')->insert([
            'id' => 1, 'name' => 'Sayur', 'sort_order' => 0,
            'created_at' => $now, 'updated_at' => $now,
        ]);
        foreach ([1 => 'Dada Ayam', 2 => 'Paha Ayam', 3 => 'Kangkung'] as $id => $name) {
            DB::table('ingredients')->insert([
                'id' => $id, 'category_id' => 1, 'name' => $name,
                'default_storage' => 'fridge', 'is_popular' => false,
                'created_at' => $now, 'updated_at' => $now,
            ]);
        }
        DB::table('recipes')->insert([
            'id' => 1, 'category_id' => 1, 'title' => 'Tumis Kangkung',
            'steps_text' => "Potong kangkung.\nTumis sebentar.",
            'created_at' => $now, 'updated_at' => $now,
        ]);
    }

    /** @return array<string, string> */
    private function apiHeaders(): array
    {
        return ['X-API-KEY' => 'test-key', 'Accept' => 'application/json'];
    }

    /** @param array<string, mixed> $overrides
     *  @return array<string, mixed>
     */
    private function payload(array $overrides = []): array
    {
        return array_merge([
            'recipe_id' => 1,
            'ingredient_id' => 1,
            'name' => 'Dada Ayam',
            'quantity' => 250,
            'unit' => 'gr',
            'alt_ingredient_ids' => [2],
            'sort_order' => 0,
        ], $overrides);
    }

    public function test_alt_ingredient_ids_diterima_dan_tampil_di_katalog(): void
    {
        $this->withHeaders($this->apiHeaders())
            ->postJson('/api/recipe-ingredients', $this->payload())
            ->assertCreated()
            ->assertJsonPath('data.alt_ingredient_ids', [2]);

        $this->assertSame('[2]', DB::table('recipe_ingredients')->value('alt_ingredient_ids'));
        $this->assertSame(
            [2],
            \App\Models\RecipeIngredient::query()->first()?->alt_ingredient_ids,
        );

        $this->getJson('/api/catalog')
            ->assertOk()
            ->assertJsonPath('recipe_ingredients.0.alt_ingredient_ids', [2]);
    }

    public function test_id_bahan_pengganti_tidak_ada_ditolak(): void
    {
        $this->withHeaders($this->apiHeaders())
            ->postJson('/api/recipe-ingredients', $this->payload(['alt_ingredient_ids' => [999]]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors('alt_ingredient_ids.0');
    }

    public function test_id_pengganti_duplikat_ditolak(): void
    {
        $this->withHeaders($this->apiHeaders())
            ->postJson('/api/recipe-ingredients', $this->payload(['alt_ingredient_ids' => [2, 2]]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors('alt_ingredient_ids.1');
    }

    public function test_id_pengganti_sama_dengan_bahan_utama_ditolak(): void
    {
        $this->withHeaders($this->apiHeaders())
            ->postJson('/api/recipe-ingredients', $this->payload(['alt_ingredient_ids' => [1]]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors('alt_ingredient_ids');
    }

    public function test_pengganti_tidak_boleh_terisi_bila_ingredient_id_null(): void
    {
        $this->withHeaders($this->apiHeaders())
            ->postJson('/api/recipe-ingredients', $this->payload([
                'ingredient_id' => null,
                'quantity' => null,
                'unit' => 'siung',
                'alt_ingredient_ids' => [2],
            ]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors('alt_ingredient_ids');
    }

    public function test_baris_kartu_bertakaran_wajib_satuan_gr(): void
    {
        $this->withHeaders($this->apiHeaders())
            ->postJson('/api/recipe-ingredients', $this->payload(['unit' => 'ml']))
            ->assertUnprocessable()
            ->assertJsonValidationErrors('unit');
    }
}
