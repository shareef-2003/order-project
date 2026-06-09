<?php

namespace Database\Seeders;

use App\Models\Product;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class ProductSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {

        $product = Product::query()->create([
            'name' => 'laptop',
            'price' => 100,
            'quantity' => 100,
            'description' => 'HP laptop',
            'category_id' => 1,
            'store_id' => 1,
        ]);
        $product = Product::query()->create([
            'name' => 'gloves',
            'price' => 20,
            'quantity' => 200,
            'description' => 'clothes type',
            'category_id' => 2,
            'store_id' => 1,
        ]);
        $product = Product::query()->create([
            'name' => 'A55',
            'price' => 190,
            'quantity' => 200,
            'description' => 'new phone',
            'category_id' => 1,
            'store_id' => 2,
        ]);
        $product = Product::query()->create([
            'name' => 'S7',
            'price' => 120,
            'quantity' => 20,
            'description' => 'second phone',
            'category_id' => 1,
            'store_id' => 2,
        ]);
        $product = Product::query()->create([
            'name' => 'table',
            'price' => 100,
            'quantity' => 19,
            'description' => 'big table',
            'category_id' => 4,
            'store_id' => 3,
        ]);
        
    }
}
