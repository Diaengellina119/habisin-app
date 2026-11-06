<?php

namespace App\Models;

use App\Models\Concerns\BumpsCatalogVersion;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Ingredient extends Model
{
    use BumpsCatalogVersion, HasFactory;

    protected $fillable = [
        'category_id', 'name', 'icon', 'default_storage',
        'shelf_life_fridge_days', 'shelf_life_freezer_days', 'shelf_life_pantry_days',
        'standard_weight_kg', 'avg_price_per_kg_idr', 'emission_factor_kgco2e_per_kg',
        'source_note', 'is_popular',
    ];

    protected function casts(): array
    {
        return [
            'category_id' => 'integer',
            'shelf_life_fridge_days' => 'integer',
            'shelf_life_freezer_days' => 'integer',
            'shelf_life_pantry_days' => 'integer',
            'standard_weight_kg' => 'float',
            'avg_price_per_kg_idr' => 'integer',
            'emission_factor_kgco2e_per_kg' => 'float',
            'is_popular' => 'boolean',
        ];
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function units(): HasMany
    {
        return $this->hasMany(IngredientUnit::class);
    }

    public function recipeIngredients(): HasMany
    {
        return $this->hasMany(RecipeIngredient::class);
    }
}
