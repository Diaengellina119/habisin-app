<?php

namespace App\Models;

use App\Models\Concerns\BumpsCatalogVersion;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RecipeIngredient extends Model
{
    use BumpsCatalogVersion, HasFactory;

    protected $fillable = ['recipe_id', 'ingredient_id', 'name', 'quantity', 'unit', 'alt_ingredient_ids', 'sort_order'];

    protected function casts(): array
    {
        return [
            'recipe_id' => 'integer',
            'ingredient_id' => 'integer',
            'quantity' => 'float',
            'alt_ingredient_ids' => 'array',
            'sort_order' => 'integer',
        ];
    }

    public function recipe(): BelongsTo
    {
        return $this->belongsTo(Recipe::class);
    }

    public function ingredient(): BelongsTo
    {
        return $this->belongsTo(Ingredient::class);
    }
}
