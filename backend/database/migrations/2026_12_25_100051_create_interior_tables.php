<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('interior_items', function (Blueprint $t) {
            $t->id();
            $t->string('kind', 20)->index();
            $t->foreignId('parent_id')->nullable()->constrained('interior_items')->cascadeOnDelete();
            $t->string('name');
            // Heading inside a room, such as "Dining Tables".
            $t->string('section')->nullable();
            $t->text('description')->nullable();
            $t->text('specifications')->nullable();
            $t->decimal('price', 12, 2)->nullable();
            $t->string('photo')->nullable();
            $t->unsignedInteger('sort')->default(0);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('interior_items');
    }
};
