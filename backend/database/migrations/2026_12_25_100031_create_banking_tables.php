<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('banking_requests', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->string('type', 20); // deposit, withdrawal
            $t->string('payment_method', 100);
            $t->string('account')->nullable(); // where a withdrawal is paid to, or the deposit receipt number
            $t->decimal('amount', 14, 2);
            $t->string('status', 20)->default('pending'); // pending, approved, rejected
            $t->string('note')->nullable();
            $t->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();
            $t->timestamp('reviewed_at')->nullable();
            $t->timestamps();
            $t->index(['user_id', 'type']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('banking_requests');
    }
};
