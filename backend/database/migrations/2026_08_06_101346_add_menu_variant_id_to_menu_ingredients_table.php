<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // MySQL needs a standalone index on menu_id before the composite unique
        // index (which currently backs the menu_id FK) can be dropped.
        Schema::table('menu_ingredients', function (Blueprint $table) {
            $table->index('menu_id');
        });

        Schema::table('menu_ingredients', function (Blueprint $table) {
            $table->dropUnique(['menu_id', 'ingredient_id']);
        });

        Schema::table('menu_ingredients', function (Blueprint $table) {
            $table->foreignId('menu_variant_id')->nullable()->after('ingredient_id')
                ->constrained('menu_variants')->cascadeOnDelete();
            $table->unique(['menu_id', 'ingredient_id', 'menu_variant_id']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('menu_ingredients', function (Blueprint $table) {
            $table->dropUnique(['menu_id', 'ingredient_id', 'menu_variant_id']);
            $table->dropConstrainedForeignId('menu_variant_id');
        });

        Schema::table('menu_ingredients', function (Blueprint $table) {
            $table->unique(['menu_id', 'ingredient_id']);
            $table->dropIndex(['menu_id']);
        });
    }
};
