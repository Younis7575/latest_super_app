<?php

use App\Models\Setting;
use App\Support\PageDrafts;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('contact_messages', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $t->string('name');
            $t->string('email')->nullable();
            $t->string('phone', 30)->nullable();
            $t->text('message');
            $t->string('source', 20)->default('website');
            $t->boolean('handled')->default(false)->index();
            $t->timestamps();
        });
        Schema::table('pages', fn (Blueprint $t) => $t->longText('draft')->nullable());

        // Only for pages nobody has written yet. A new site gets the same drafts from CoreSeeder.
        foreach (PageDrafts::all(Setting::get('app_name', 'Super App')) as $slug => $draft) {
            DB::table('pages')->where('slug', $slug)->where('body', PageDrafts::EMPTY)->update(['draft' => $draft]);
        }
        DB::table('pages')->where('slug', 'about')->update(['body' => DB::raw("replace(body, '<p>Write your own text in the admin panel under Pages.</p>', '')")]);
    }

    public function down(): void
    {
        Schema::table('pages', fn (Blueprint $t) => $t->dropColumn('draft'));
        Schema::dropIfExists('contact_messages');
    }
};
