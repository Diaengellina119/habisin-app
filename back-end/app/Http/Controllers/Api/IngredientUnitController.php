<?php

namespace App\Http\Controllers\Api;

use App\Http\Resources\IngredientUnitResource;
use App\Models\IngredientUnit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class IngredientUnitController extends CatalogResourceController
{
    protected function modelClass(): string
    {
        return IngredientUnit::class;
    }

    protected function resourceClass(): string
    {
        return IngredientUnitResource::class;
    }

    protected function rules(Request $request, ?Model $instance = null): array
    {
        $ingredientId = $request->input('ingredient_id', $instance?->ingredient_id);
        $unit = $request->input('unit', $instance?->unit);

        $unique = Rule::unique('ingredient_units')
            ->where(fn ($query) => $query->where('ingredient_id', $ingredientId)->where('unit', $unit))
            ->ignore($instance?->id);

        return [
            'ingredient_id' => ['required', 'integer', 'exists:ingredients,id'],
            'unit' => ['required', 'in:pcs,ikat,bungkus', $unique],
            'kg_per_unit' => ['nullable', 'numeric', 'gt:0'],
            'source_note' => ['nullable', 'string', 'max:500'],
        ];
    }
}
