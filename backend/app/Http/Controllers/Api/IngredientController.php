<?php

namespace App\Http\Controllers\Api;

use App\Http\Resources\IngredientResource;
use App\Models\Ingredient;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;

class IngredientController extends CatalogResourceController
{
    protected function modelClass(): string
    {
        return Ingredient::class;
    }

    protected function resourceClass(): string
    {
        return IngredientResource::class;
    }

    protected function rules(Request $request, ?Model $instance = null): array
    {
        return [
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'name' => ['required', 'string', 'max:100'],
            'icon' => ['nullable', 'string', 'max:20'],
            'default_storage' => ['required', 'in:fridge,freezer,pantry'],
            'shelf_life_fridge_days' => ['nullable', 'integer', 'between:1,3650', 'required_if:default_storage,fridge'],
            'shelf_life_freezer_days' => ['nullable', 'integer', 'between:1,3650', 'required_if:default_storage,freezer'],
            'shelf_life_pantry_days' => ['nullable', 'integer', 'between:1,3650', 'required_if:default_storage,pantry'],
            'standard_weight_kg' => ['nullable', 'numeric', 'gt:0'],
            'avg_price_per_kg_idr' => ['nullable', 'integer', 'min:0'],
            'emission_factor_kgco2e_per_kg' => ['nullable', 'numeric', 'min:0'],
            'source_note' => ['nullable', 'string', 'max:500'],
            'is_popular' => ['sometimes', 'boolean'],
        ];
    }
}
