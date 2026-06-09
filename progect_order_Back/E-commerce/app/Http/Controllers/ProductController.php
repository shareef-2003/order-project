<?php

namespace App\Http\Controllers;

use App\Models\Category;
use App\Models\Favourite;
use App\Models\Product;
use App\Models\Store;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class ProductController extends Controller
{
    Public function get_all_stores(){
        $stores = Store::get();
        return response()->json([            
            'stores' => $stores
       ]);
    }

    Public function get_all_products(){
        $products = Product::latest()->get();
        return response()->json([            
            'products' => $products
       ]);
    }

    Public function get_products(int $storeID){
        $products = Product::where('store_id',$storeID)->latest()->get();
        return response()->json([            
            'products' => $products
       ]);
    }

    Public function show_product_details(int $productID){
        $product = Product::where('id',$productID)->first();
        $category = Category::where('id',$product['category_id'])->select('category_name')->first();
        return response()->json([            
            'product' => $product,
            'category' => $category
       ]);
    }

    Public function search(Request $request){
        $stores = Store::where('name',$request->name)->latest()->get();
        $products = Product::where('name',$request->name)->latest()->get();
        return response()->json([  
            'stores' => $stores,
            'products' => $products
       ]);
    }

    Public function add_to_favourite(int $productID){
        $user = Auth::user();
        $favourite = Favourite::query()->create([
            'product_id' => $productID,
            'user_id' => $user['id'],
        ]);
        return response()->json([
            'massage' => 'you have added this product to your favourite list successffully'
        ]);

    }

    Public function show_favourite(){
        $user = Auth::user();
        $favourites = Favourite::where('user_id', $user['id'])->get();
        $count = Favourite::where('user_id', $user['id'])->count();
        $products = [];
        for ($i = 0; $i <= $count - 1; $i++) {
            $product = Product::where('id', $favourites[$i]->product_id)->first();
            $products[$i] = $product;
        }

        return response()->json([
            'products' => $products
        ]);
    }


    Public function delete_from_favourite(int $productID){
        $user = Auth::user();
        $favourites = Favourite::where('user_id', $user['id'])
        ->where('product_id', $productID)->delete();
        return response()->json([
            'massage' => 'this product has been deleted from your favourite list'
        ]);

    }
   
    

}
