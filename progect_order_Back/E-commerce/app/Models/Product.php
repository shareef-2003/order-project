<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Product extends Model
{
    protected $fillable = [
        'name',
        'price',
        'quantity',
        'description',
        'category_id',
        'store_id'
    ];
    
    //  protected $hidden = ['pivot'];

    public function store(){
        return $this->belongsTo(Store::class);
    }
    
    public function order(){
        return $this->belongsToMany(Order::class);
    }

    public function category(){
        return $this->belongsTo(Category::class);
    }
        
    public function user(){
        return $this->belongsToMany(User::class);
    }
    public function cart(){
        return $this->belongsToMany(Cart::class);
    }
}
