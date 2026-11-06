<?php

namespace App\Http\Controllers\Api;

use App\Http\Resources\RecipeResource;
use App\Models\Recipe;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;

class RecipeController extends CatalogResourceController
{
    protected function modelClass(): string
    {
        return Recipe::class;
    }

    protected function resourceClass(): string
    {
        return RecipeResource::class;
    }

    protected function rules(Request $request, ?Model $instance = null): array
    {
        return [
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'title' => ['required', 'string', 'max:150'],
            'summary' => ['nullable', 'string', 'max:300'],
            'image' => ['nullable', 'string', 'max:100'],
            'steps_text' => ['required', 'string'],
            'cook_time_minutes' => ['nullable', 'integer', 'gt:0'],
            'source_note' => ['nullable', 'string', 'max:300'],
        ];
    }
}
