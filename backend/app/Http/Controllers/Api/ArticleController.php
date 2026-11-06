<?php

namespace App\Http\Controllers\Api;

use App\Http\Resources\ArticleResource;
use App\Models\Article;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;

class ArticleController extends CatalogResourceController
{
    protected function modelClass(): string
    {
        return Article::class;
    }

    protected function resourceClass(): string
    {
        return ArticleResource::class;
    }

    protected function rules(Request $request, ?Model $instance = null): array
    {
        return [
            'title' => ['required', 'string', 'max:150'],
            'summary' => ['required', 'string', 'max:300'],
            'body' => ['required', 'string'],
            'image' => ['nullable', 'string', 'max:100'],
            'source_name' => ['required', 'string', 'max:150'],
            'source_url' => ['nullable', 'url', 'max:500'],
            'published_at' => ['required', 'date_format:Y-m-d'],
            'sort_order' => ['sometimes', 'integer', 'min:0'],
        ];
    }
}
