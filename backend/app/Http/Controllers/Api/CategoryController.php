<?php

namespace App\Http\Controllers\Api;

use App\Models\Category;
use App\Http\Resources\CategoryResource;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;

class CategoryController extends CatalogResourceController
{
    protected function modelClass(): string
    {
        return Category::class;
    }

    protected function resourceClass(): string
    {
        return CategoryResource::class;
    }

    protected function rules(Request $request, ?Model $instance = null): array
    {
        return [
            'name' => ['required', 'string', 'max:100'],
            'icon' => ['nullable', 'string', 'max:20'],
            'sort_order' => ['sometimes', 'integer', 'min:0'],
        ];
    }
}
