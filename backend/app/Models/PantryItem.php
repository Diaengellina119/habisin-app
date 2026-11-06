<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PantryItem extends Model
{
    protected $fillable = [
        'user_id', 'ingredient_id', 'name', 'category_id', 'storage',
        'quantity', 'unit', 'quantity_kg', 'price_idr', 'co2e_kg',
        'bought_at', 'expires_at', 'status', 'status_changed_at',
        'saved_idr', 'saved_co2e_kg',
    ];

    protected function casts(): array
    {
        return [
            'bought_at' => 'date:Y-m-d',
            'expires_at' => 'date:Y-m-d',
            'quantity' => 'float',
            'quantity_kg' => 'float',
            'co2e_kg' => 'float',
            'saved_co2e_kg' => 'float',
            'price_idr' => 'integer',
            'saved_idr' => 'integer',
            'ingredient_id' => 'integer',
            'category_id' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
