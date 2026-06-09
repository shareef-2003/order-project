<?php

namespace App\Http\Controllers;

use App\Models\Cart;
use App\Models\User;
use Illuminate\Http\Request;
// use Illuminate\Container\Attributes\Auth;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;

class AuthController extends Controller
{
    Public function register(Request $request){

        $request -> validate([
            'phone_number'=> 'required|unique:users|numeric',
            'password' => 'required|min:8',
            'profile_image' => 'image|mimes:jpg,jpeg,png|max:2048'
        ]);
        $image = $request->file('profile_image');
        $imageName = time() . '_' . $image->getClientOriginalName();
        $image->storeAs('public/profile_images', $imageName);
               
        $user = User::create([
            'phone_number'=> $request['phone_number'],
            'password' => $request['password'],
            'first_name' => $request['first_name'],
            'last_name' => $request['last_name'],
            'location' => $request['location'],
            'role'=> 3,
            'profile_image' => $imageName,
        ]);

        $cart = Cart::create([
            'user_id' =>  $user->id
        ]);

        $Token = $user->createToken("AccessToken")->plainTextToken;
        
        return response()->json([            
             'message' => 'User has been created successfully',
             'token' => $Token,
        ]);

    }

    Public function login(Request $request){

        $request -> validate([           
            'phone_number'=> 'required|numeric',
            'password' => 'required|min:8'
        ]);

        $user=User::where('phone_number',$request->phone_number)
        ->where('password',$request->password)->first();
        if($user == null){
            return response()->json([
                'message' => 'Your inputs are incorrect..Please try again',
            ]);
        }
        $token = $user->createToken('API Token of ')->plainTextToken;
        return response()->json([
            'message' => 'you has been logged in successfully',
            'user'=> $user,
            'token' => $token,
        ]);

    }

    public function logout(){

        Auth::user()->currentAccessToken()->delete();
         
        return response()->json([
            'message' => 'you have been logged out succesfuly and your token has been deleted'
        ]);
    }

    public function show_profile(){

        $user = Auth::user();
        $profile = User::query()->where('id',$user['id'])->first();
         
        return response()->json([
            'profile' => $profile
        ]);
    }


    public function edit_profile(Request $request){

        $user = Auth::user();
        

        $request -> validate([
            'profile_image' => 'image|mimes:jpg,jpeg,png|max:2048'
        ]);
        $image = $request->file('profile_image');
        $imageName = time() . '_' . $image->getClientOriginalName();
        $image->storeAs('public/profile_images', $imageName);
               
        $profile = User::query()->where('id',$user['id'])->update([
            'first_name' => $request['first_name'],
            'last_name' => $request['last_name'],
            'location' => $request['location'],
            'profile_image' => $imageName,
        ]);

        return response()->json([            
             'message' => 'done',
        ]);
    }

    public function getProfileImage()
    {
        $user = Auth::user();
    
        if (!$user->profile_image) {
            return response()->json(['message' => 'Profile image not found']);
        }
    
        $path = 'public/profile_images/' . $user->profile_image;
    
        if (!Storage::exists($path)) {
            return response()->json(['message' => 'Image file not found']);
        }
    
        return response()->stream(function () use ($path) {
            echo Storage::get($path);
        }, 200, [
            'Content-Type' => Storage::mimeType($path), 
            'Content-Disposition' => 'inline; filename="' . basename($path) . '"',
        ]);
    }
}
