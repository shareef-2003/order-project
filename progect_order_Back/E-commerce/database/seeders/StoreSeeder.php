<?php

namespace Database\Seeders;

use App\Models\Store;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class StoreSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $user1 = User::query()->create([
            'phone_number'=> 'none',
            'password' => 'none',
            'first_name' => 'none',
            'last_name' => 'none',
            'location' => 'syria',
            'role'=> 2,
            'profile_image' => 'none',
        ]);
    
        $store = Store::query()->create([
            'user_id' => $user1['id'],
            'name' => 'semon_store',
            'location' => 'syria'
        ]);
        $user2 = User::query()->create([
            'phone_number'=> 'none',
            'password' => 'none',
            'first_name' => 'none',
            'last_name' => 'none',
            'location' => 'lebanon',
            'role'=> 2,
            'profile_image' => 'none',
        ]);
    
        $store = Store::query()->create([
            'user_id' => $user2['id'],
            'name' => 'bshara_store',
            'location' => 'lebanon'
        ]);
        $user3 = User::query()->create([
            'phone_number'=> 'none',
            'password' => 'none',
            'first_name' => 'none',
            'last_name' => 'none',
            'location' => 'syria',
            'role'=> 2,
            'profile_image' => 'none',
        ]);
    
        $store = Store::query()->create([
            'user_id' => $user3['id'],
            'name' => 'sharief_store',
            'location' => 'syria'
        ]);
        
    }
}
