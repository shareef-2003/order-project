<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        Category::query()->create([
          'category_name' => 'Electronics'
        ]);
        Category::query()->create([
          'category_name' => 'Clothes'
        ]);
        Category::query()->create([
          'category_name' => 'Games'
        ]);
        Category::query()->create([
          'category_name' => 'Furniture'
        ]);
    }
}
