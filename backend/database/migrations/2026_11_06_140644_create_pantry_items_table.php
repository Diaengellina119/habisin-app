<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pantry_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->unsignedBigInteger('ingredient_id')->nullable();
            $table->string('name', 150);
            $table->unsignedBigInteger('category_id');
            $table->enum('storage', ['fridge', 'freezer', 'pantry']);
            $table->decimal('quantity', 8, 3);
            $table->enum('unit', ['kg', 'gram', 'ons', 'pcs', 'ikat', 'bungkus']);
            $table->decimal('quantity_kg', 8, 3)->nullable();
            $table->unsignedInteger('price_idr')->nullable();
            $table->decimal('co2e_kg', 10, 3)->nullable();
            $table->date('bought_at');
            $table->date('expires_at');
            $table->enum('status', ['active', 'cooked', 'wasted'])->default('active');
            $table->string('status_changed_at', 40)->nullable();
            $table->unsignedInteger('saved_idr')->nullable();
            $table->decimal('saved_co2e_kg', 10, 3)->nullable();
            $table->timestamps();
            $table->index(['user_id', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pantry_items');
    }
};
