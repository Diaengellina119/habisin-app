<?php

namespace App\Models;

use App\Models\Concerns\BumpsCatalogVersion;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class IngredientUnit extends Model
{
    use BumpsCatalogVersion, HasFactory;

    protected $fillable = ['ingredient_id', 'unit', 'kg_per_unit', 'source_note'];

    protected function casts(): array
    {
        return [
            'ingredient_id' => 'integer',
            'kg_per_unit' => 'float',
        ];
    }

    public function ingredient(): BelongsTo
    {
        return $this->belongsTo(Ingredient::class);
    }
}
