<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class IngredientResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'category_id' => $this->category_id,
            'name' => $this->name,
            'icon' => $this->icon,
            'default_storage' => $this->default_storage,
            'shelf_life_fridge_days' => $this->shelf_life_fridge_days,
            'shelf_life_freezer_days' => $this->shelf_life_freezer_days,
            'shelf_life_pantry_days' => $this->shelf_life_pantry_days,
            'standard_weight_kg' => $this->standard_weight_kg,
            'avg_price_per_kg_idr' => $this->avg_price_per_kg_idr,
            'emission_factor_kgco2e_per_kg' => $this->emission_factor_kgco2e_per_kg,
            'source_note' => $this->source_note,
            'is_popular' => $this->is_popular,
        ];
    }
}
