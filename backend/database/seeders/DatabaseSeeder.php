<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\File;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        File::ensureDirectoryExists(storage_path('app/public/demo'));
        File::copyDirectory(database_path('seeders/art'), storage_path('app/public/demo'));

        $this->call(CoreSeeder::class);

        if (! User::where('role', 'admin')->exists() && env('ADMIN_PASSWORD')) {
            User::create(['name' => 'Admin', 'email' => env('ADMIN_EMAIL', 'admin@superapp.test'), 'password' => env('ADMIN_PASSWORD'), 'role' => 'admin']);
        }
        if (config('demo.enabled')) {
            $this->call([DemoSeeder::class, MediaSeeder::class]);
            foreach (glob(__DIR__.'/Apps/*Seeder.php') as $file) {
                $this->call(__NAMESPACE__.'\\Apps\\'.basename($file, '.php'));
            }
        }
        $this->call(HubSeeder::class);
        if (! app()->runningUnitTests()) {
            $this->call([FillSeeder::class, RolesSeeder::class]);
        }
    }
}
