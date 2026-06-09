<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Store extends Model
{
    protected $fillable=[
        'name','user_id','location'
    ];

    public function user(){
        return $this->belongsTo(User::class);
    }
    public function product(){
        return $this->hasMany(Product::class);
    }
    public function order_product(){
        return $this->hasMany(Order_product::class);
    }
}
