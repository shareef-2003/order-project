<?php

namespace App\Http\Controllers;

use App\Models\Cart;
use App\Models\Cart_product;
use App\Models\Order;
use App\Models\Order_product;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

use function Laravel\Prompts\select;

class OrderController extends Controller
{
    Public function add_to_cart(Request $request){

        $user = Auth::user();
        $cart = Cart::query()->where('user_id',$user['id'])->first();

        $request -> validate([           
            'product_id'=> 'required',
            'quantity' => 'required'
        ]); 
        $add = Cart_product::create([
            'cart_id'=> $cart['id'],
            'product_id' => $request['product_id'],
            'quantity' => $request['quantity']
        ]);
        return response()->json([
            'message' => 'this product has been added to your cart',
        ]);
    }

    Public function delete_from_cart(int $productID){

        $user = Auth::user();
        $cart = Cart::query()->where('user_id',$user['id'])->first();
        $product = Cart_product::query()->where('cart_id',$cart['id'])
        ->where('product_id',$productID)->delete();

        return response()->json([
            'message' => 'this product has been deleted from your cart',
        ]);
    }


    Public function show_cart_content(){
        $user = Auth::user();
        $cart = Cart::query()->where('user_id',$user['id'])->first();
        $content = Cart_product::query()->where('cart_id',$cart['id'])->get();
        $count = Cart_product::query()->where('cart_id',$cart['id'])->count();
        $products = [];
        for ($i = 0; $i <= $count - 1; $i++) {
            $product = Product::where('id', $content[$i]->product_id)
            ->select('id','name','quantity','description','price')->first();
            $product['quantity'] = $content[$i]->quantity;
            $products[$i] = $product;
        }
        return response()->json([
            'Cart_content' => $products
        ]);

    }

    public function create_order(){
        $user = Auth::user();
        $cart = Cart::query()->where('user_id',$user['id'])->first();
        $order = Order::create([
            'user_id'=> $user['id'],
        ]);

        $content = Cart_product::query()->where('cart_id',$cart['id'])->get();
        $count = Cart_product::query()->where('cart_id',$cart['id'])->count();
        //$products = [];
        for ($i = 0; $i <= $count - 1; $i++) {
            $product = Product::where('id', $content[$i]->product_id)->first();
            $order_product = Order_product::create([
                'order_id'=> $order['id'],
                'product_id'=> $product['id'],
                'store_id'=> $product['store_id'],
                'quantity'=> $content[$i]->quantity,
            ]);
        }
        $content = Cart_product::query()->where('cart_id',$cart['id'])->delete();
        return response()->json([
            'message' => 'your order has been sent',
        ]);

    }

    public function get_orders(){
        $user = Auth::user();
        $orders = Order::query()->where('user_id',$user['id'])->latest()->get();
        $count = Order::query()->where('user_id',$user['id'])->count();

        for ($i = 0; $i <= $count - 1; $i++) {
            $count2 = Order_product::query()->where('order_id',$orders[$i]->id)->count();
            $content = Order_product::query()->where('order_id',$orders[$i]->id)->get();
            $products = [];
            for ($j = 0; $j <= $count2 - 1; $j++) {
                $product = Product::where('id', $content[$j]->product_id)->first();
                $product['quantity'] = $content[$j]->quantity;
                $products[$j] = $product;
            }
            $orders[$i]['products'] = $products;

        }
        return response()->json([
            'orders' => $orders
        ]);
    }

    public function delete_order(int $orderID){
        $order = Order::query()->where('id',$orderID)->first();
        if($order['status'] != 'pending'){
            return response()->json([
                'message' => 'this order already has been sent',
            ]);
        }
        $order->delete();
        return response()->json([
            'message' => 'your order has been deleted',
        ]);
        
    }

    public function edit_order(int $orderID,Request $request){
        $order = Order::query()->where('id',$orderID)->first();
        if($order['status'] != 'pending'){
            return response()->json([
                'message' => 'this order already has been sent',
            ]);
        }
        $request -> validate([           
            'product_id'=> 'required',
            'quantity' => 'required'
        ]); 
        $order = Order_product::query()->where('order_id',$orderID)->
        where('product_id',$request['product_id'])->first()->update([
            'quantity' => $request['quantity']
        ]);
        return response()->json([
            'message' => 'your order has been edited',
        ]);

    }


    public function confirm_order(int $orderID){
        $order = Order::query()->where('id',$orderID)->first();
        if($order['status'] != 'pending'){
            return response()->json([
                'message' => 'this order already has been confirmed',
            ]);
        }
        $order = Order::query()->where('id',$orderID)->update(['status' => 'sent']);
        $order_product = Order_product::where('order_id',$orderID)->get();
        $count = Order_product::where('order_id',$orderID)->count();
        for ($j = 0; $j <= $count - 1; $j++) {
            $product = Product::where('id', $order_product[$j]->product_id)->first();
            $quantity = Product::where('id', $order_product[$j]->product_id)
            ->update(['quantity' => $product->quantity - $order_product[$j]->quantity]);
        }

        return response()->json([
            'message' => 'your order has been confirmed and sent',
        ]);
        
    }


}
