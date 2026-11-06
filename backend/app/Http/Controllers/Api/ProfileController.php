<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\PhotoRequest;
use App\Http\Requests\ProfileRequest;
use App\Support\UserData;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ProfileController extends Controller
{
    public function update(ProfileRequest $request): JsonResponse
    {
        $request->user()->update($request->validated());

        return response()->json(['user' => UserData::for($request->user()->fresh())]);
    }

    public function uploadPhoto(PhotoRequest $request): JsonResponse
    {
        $user = $request->user();
        $path = $request->file('photo')->store('profile-photos', 'public');

        if ($user->photo_path) {
            Storage::disk('public')->delete($user->photo_path);
        }

        $user->forceFill(['photo_path' => $path])->save();

        return response()->json(['user' => UserData::for($user->fresh())]);
    }

    public function deletePhoto(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->photo_path) {
            Storage::disk('public')->delete($user->photo_path);
            $user->forceFill(['photo_path' => null])->save();
        }

        return response()->json(['user' => UserData::for($user->fresh())]);
    }
}
