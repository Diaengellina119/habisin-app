<?php

namespace App\Http\Controllers\Api;

use App\Http\Resources\RecipeIngredientResource;
use App\Models\RecipeIngredient;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;

class RecipeIngredientController extends CatalogResourceController
{
    protected function modelClass(): string
    {
        return RecipeIngredient::class;
    }

    protected function resourceClass(): string
    {
        return RecipeIngredientResource::class;
    }

    protected function rules(Request $request, ?Model $instance = null): array
    {
        return [
            'recipe_id' => ['required', 'integer', 'exists:recipes,id'],
            'ingredient_id' => ['nullable', 'integer', 'exists:ingredients,id'],
            'name' => ['required', 'string', 'max:100'],
            'quantity' => ['nullable', 'numeric', 'gt:0'],
            'unit' => ['nullable', 'string', 'max:20'],
            'sort_order' => ['sometimes', 'integer', 'min:0'],
        ];
    }
}
