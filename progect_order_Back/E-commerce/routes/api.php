<?php

use App\Http\Controllers\AdminController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\ProductController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;


Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

Route::post('/CreateUser',[AuthController::class,'register']);
Route::post('/Login',[AuthController::class,'login']);

Route::middleware('auth:sanctum')->group(function (){

    Route::get('/Logout',[AuthController::class,'logout']);
    Route::get('/showProfile',[AuthController::class,'show_profile']);
    Route::get('/showProfileImage',[AuthController::class,'getProfileImage']);
    Route::post('/editProfile',[AuthController::class,'edit_profile']);
    Route::get('/getAllStores',[ProductController::class,'get_all_stores']);
    Route::get('/getProducts/{storeID}',[ProductController::class,'get_products']); 
    Route::get('/showProductDetails/{productID}',[ProductController::class,'show_product_details']);   
    Route::post('/search',[ProductController::class,'search']);
    Route::get('/getAllProducts',[ProductController::class,'get_all_products']);

    //order:
    Route::post('/addToCart',[OrderController::class,'add_to_cart']);
    Route::get('/deleteFromCart/{productID}',[OrderController::class,'delete_from_cart']);
    Route::get('/showCartContent',[OrderController::class,'show_cart_content']);
    Route::get('/createOrder',[OrderController::class,'create_order']);
    Route::get('/getOrders',[OrderController::class,'get_orders']);
    Route::get('/deleteOrders/{orderID}',[OrderController::class,'delete_order']);
    Route::post('/editOrders/{orderID}',[OrderController::class,'edit_order']);
    Route::get('/confirmOrder/{orderID}',[OrderController::class,'confirm_order']);
    
    Route::get('/addToFavourite/{productID}',[ProductController::class,'add_to_favourite']); 
    Route::get('/showFavourite',[ProductController::class,'show_favourite']);  
    Route::get('/deleteFromFavourite/{productID}',[ProductController::class,'delete_from_favourite']);  

    //Admin
    Route::post('/addStore',[AdminController::class,'add_store']);
    Route::post('/addProduct',[AdminController::class,'add_product']);


});

