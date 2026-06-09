<?php

namespace App\Http\Controllers;

use App\Models\Category;
use App\Models\Product;
use App\Models\Store;
use App\Models\User;
use Illuminate\Http\Request;

class AdminController extends Controller
{
    public function add_store(Request $request){

    $request->validate([
        'name' => 'required',
        'location' => 'required',
    ]);
    $user = User::query()->create([
        'phone_number'=> 'none',
        'password' => 'none',
        'first_name' => 'none',
        'last_name' => 'none',
        'location' => $request['location'],
        'role'=> 2,
        'profile_image' => 'none',
    ]);

    $store = Store::query()->create([
        'user_id' => $user['id'],
        'name' => $request['name'],
        'location' => $request['location']
    ]);

    return response()->json([
        'massage' => 'new store has been created successfully'
    ]);
    }

    public function add_product(Request $request){

        $request->validate([
            'name' => 'required',
            'price' => 'required',
            'quantity' => 'required',
            'description' => 'required',
            'category' => 'required',
            'store_id' => 'required',
        ]);
        $category = Category::where('category_name',$request->category)->first();
    
        $product = Product::query()->create([
            'name' => $request['name'],
            'price' => $request['price'],
            'quantity' => $request['quantity'],
            'description' => $request['description'],
            'category_id' => $category['id'],
            'store_id' => $request['store_id'],
        ]);
    
        return response()->json([
            'massage' => 'new product has been created successfully'
        ]);
    }

}
