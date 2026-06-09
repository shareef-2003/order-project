<?php

namespace Database\Seeders;

use App\Models\Role;
use App\Models\User;
// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {

          $this->call([
            CategorySeeder::class
          ]);

          User::query()->create([
            'role' => 1,
            'phone_number' => '09999',
            'first_name' => 'admin',
            'last_name' => 'none',
            'location' => 'none',
            'password' => '12345678',
            'profile_image' => 'none',
          ]);
          $this->call([
            StoreSeeder::class
          ]);
          $this->call([
            ProductSeeder::class
          ]);
    }
}
