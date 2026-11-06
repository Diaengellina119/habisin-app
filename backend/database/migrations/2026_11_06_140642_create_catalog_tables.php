<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('categories', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('icon')->nullable();
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
        });

        Schema::create('ingredients', function (Blueprint $table) {
            $table->id();
            $table->foreignId('category_id')->constrained()->cascadeOnDelete();
            $table->string('name');
            $table->string('icon')->nullable();
            $table->enum('default_storage', ['fridge', 'freezer', 'pantry'])->default('fridge');
            $table->unsignedSmallInteger('shelf_life_fridge_days')->nullable();
            $table->unsignedSmallInteger('shelf_life_freezer_days')->nullable();
            $table->unsignedSmallInteger('shelf_life_pantry_days')->nullable();
            $table->decimal('standard_weight_kg', 6, 3)->nullable();
            $table->unsignedInteger('avg_price_per_kg_idr')->nullable();
            $table->decimal('emission_factor_kgco2e_per_kg', 8, 3)->nullable();
            $table->string('source_note', 500)->nullable();
            $table->boolean('is_popular')->default(false);
            $table->timestamps();
        });

        Schema::create('ingredient_units', function (Blueprint $table) {
            $table->id();
            $table->foreignId('ingredient_id')->constrained()->cascadeOnDelete();
            $table->enum('unit', ['pcs', 'ikat', 'bungkus']);
            $table->decimal('kg_per_unit', 6, 3)->nullable();
            $table->string('source_note', 500)->nullable();
            $table->unique(['ingredient_id', 'unit']);
            $table->timestamps();
        });

        Schema::create('recipes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('category_id')->constrained()->cascadeOnDelete();
            $table->string('title');
            $table->string('summary', 300)->nullable();
            $table->string('image', 100)->nullable();
            $table->text('steps_text');
            $table->unsignedSmallInteger('cook_time_minutes')->nullable();
            $table->string('source_note', 300)->nullable();
            $table->timestamps();
        });

        Schema::create('recipe_ingredients', function (Blueprint $table) {
            $table->id();
            $table->foreignId('recipe_id')->constrained()->cascadeOnDelete();
            $table->foreignId('ingredient_id')->nullable()->constrained()->nullOnDelete();
            $table->string('name', 100);
            $table->decimal('quantity', 8, 2)->nullable();
            $table->string('unit', 20)->nullable();
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
        });

        Schema::create('articles', function (Blueprint $table) {
            $table->id();
            $table->string('title', 150);
            $table->string('summary', 300);
            $table->text('body');
            $table->string('image', 100)->nullable();
            $table->string('source_name', 150);
            $table->string('source_url', 500)->nullable();
            $table->date('published_at');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
        });

        Schema::create('catalog_meta', function (Blueprint $table) {
            $table->unsignedTinyInteger('id')->primary();
            $table->unsignedInteger('version')->default(1);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('catalog_meta');
        Schema::dropIfExists('articles');
        Schema::dropIfExists('recipe_ingredients');
        Schema::dropIfExists('recipes');
        Schema::dropIfExists('ingredient_units');
        Schema::dropIfExists('ingredients');
        Schema::dropIfExists('categories');
    }
};
