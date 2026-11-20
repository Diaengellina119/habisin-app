<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ArticleResource;
use App\Http\Resources\CategoryResource;
use App\Http\Resources\IngredientResource;
use App\Http\Resources\IngredientUnitResource;
use App\Http\Resources\RecipeIngredientResource;
use App\Http\Resources\RecipeResource;
use App\Models\Article;
use App\Models\Category;
use App\Models\Ingredient;
use App\Models\IngredientUnit;
use App\Models\Recipe;
use App\Models\RecipeIngredient;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class CatalogController extends Controller
{
    public function version(): JsonResponse
    {
        return response()->json(['version' => $this->catalogVersion()]);
    }

    public function index(): JsonResponse
    {
        return response()->json([
            'version' => $this->catalogVersion(),
            'categories' => CategoryResource::collection(
                Category::query()->orderBy('id')->get()
            )->resolve(),
            'ingredients' => IngredientResource::collection(
                Ingredient::query()->orderBy('id')->get()
            )->resolve(),
            'ingredient_units' => IngredientUnitResource::collection(
                IngredientUnit::query()->orderBy('id')->get()
            )->resolve(),
            'recipes' => RecipeResource::collection(
                Recipe::query()->orderBy('id')->get()
            )->resolve(),
            'recipe_ingredients' => RecipeIngredientResource::collection(
                RecipeIngredient::query()->orderBy('sort_order')->orderBy('id')->get()
            )->resolve(),
            'articles' => ArticleResource::collection(
                Article::query()->orderBy('sort_order')->orderBy('id')->get()
            )->resolve(),
        ]);
    }

    private function catalogVersion(): int
    {
        return (int) (DB::table('catalog_meta')->where('id', 1)->value('version') ?? 1);
    }
}
