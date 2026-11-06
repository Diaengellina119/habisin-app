<?php

use App\Http\Controllers\Api\ArticleController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CatalogController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\IngredientController;
use App\Http\Controllers\Api\IngredientUnitController;
use App\Http\Controllers\Api\PantryBackupController;
use App\Http\Controllers\Api\PasswordController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\RecipeController;
use App\Http\Controllers\Api\RecipeIngredientController;
use Illuminate\Support\Facades\Route;

Route::get('/catalog/version', [CatalogController::class, 'version']);
Route::get('/catalog', [CatalogController::class, 'index']);

foreach ([
    'categories' => CategoryController::class,
    'ingredients' => IngredientController::class,
    'ingredient-units' => IngredientUnitController::class,
    'recipes' => RecipeController::class,
    'recipe-ingredients' => RecipeIngredientController::class,
    'articles' => ArticleController::class,
] as $path => $controller) {
    Route::apiResource($path, $controller)->only(['index', 'show']);

    Route::middleware('api.key')->group(function () use ($path, $controller): void {
        Route::apiResource($path, $controller)->only(['store', 'update', 'destroy']);
    });
}

Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:5,1');
Route::post('/forgot-password', [PasswordController::class, 'forgot'])->middleware('throttle:3,1');
Route::post('/reset-password', [PasswordController::class, 'reset'])->middleware('throttle:5,1');

Route::middleware('auth:sanctum')->group(function (): void {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    Route::put('/profile', [ProfileController::class, 'update']);
    Route::post('/profile/photo', [ProfileController::class, 'uploadPhoto']);
    Route::delete('/profile/photo', [ProfileController::class, 'deletePhoto']);
    Route::post('/change-password', [PasswordController::class, 'change']);
    Route::get('/pantry', [PantryBackupController::class, 'show']);
    Route::put('/pantry', [PantryBackupController::class, 'replace']);
});
