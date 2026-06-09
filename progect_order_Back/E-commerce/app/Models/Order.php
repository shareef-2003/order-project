<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    protected $fillable = [
        'status',
        'user_id',
    ];
    
    public function user(){
        return $this->belongsTo(User::class);
    }
    
    public function product(){
        return $this->belongsToMany(Product::class);
    }
    public function notification(){
        return $this->hasMany(Notification::class);
    }
}
