<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasColumn('recipe_ingredients', 'alt_ingredient_ids')) {
            Schema::table('recipe_ingredients', function (Blueprint $table): void {
                $table->json('alt_ingredient_ids')->nullable()->after('unit');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('recipe_ingredients', 'alt_ingredient_ids')) {
            Schema::table('recipe_ingredients', function (Blueprint $table): void {
                $table->dropColumn('alt_ingredient_ids');
            });
        }
    }
};
