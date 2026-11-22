<?php

namespace App\Http\Controllers\Api;

use App\Http\Resources\RecipeIngredientResource;
use App\Models\RecipeIngredient;
use Closure;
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
        $ingredientId = $request->has('ingredient_id')
            ? $request->input('ingredient_id')
            : $instance?->ingredient_id;
        $quantity = $request->has('quantity')
            ? $request->input('quantity')
            : $instance?->quantity;

        $unitRules = ['nullable', 'string', 'max:20'];
        if ($ingredientId !== null && $quantity !== null) {
            $unitRules[] = 'in:gr';
        }

        $altRules = ['nullable', 'array'];
        if ($ingredientId === null) {
            $altRules[] = 'prohibited';
        }
        $altRules[] = function (string $attribute, mixed $value, Closure $fail) use ($ingredientId): void {
            if (! is_array($value) || $ingredientId === null) {
                return;
            }

            foreach ($value as $id) {
                if (is_numeric($id) && (int) $id === (int) $ingredientId) {
                    $fail('alt_ingredient_ids tidak boleh memuat id bahan utama baris ini.');
                    return;
                }
            }
        };

        return [
            'recipe_id' => ['required', 'integer', 'exists:recipes,id'],
            'ingredient_id' => ['nullable', 'integer', 'exists:ingredients,id'],
            'name' => ['required', 'string', 'max:100'],
            'quantity' => ['nullable', 'numeric', 'gt:0'],
            'unit' => $unitRules,
            'alt_ingredient_ids' => $altRules,
            'alt_ingredient_ids.*' => ['integer', 'exists:ingredients,id', 'distinct'],
            'sort_order' => ['sometimes', 'integer', 'min:0'],
        ];
    }
}
