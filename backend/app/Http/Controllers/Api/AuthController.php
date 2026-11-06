<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Models\User;
use App\Support\PhoneNumber;
use App\Support\UserData;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function register(RegisterRequest $request): JsonResponse
    {
        $user = User::query()->create($request->safe()->only(['name', 'email', 'phone', 'password']));

        return response()->json([
            'user' => UserData::for($user),
            'token' => $user->createToken('habisin-android')->plainTextToken,
        ], 201);
    }

    public function login(LoginRequest $request): JsonResponse
    {
        $identifier = trim((string) $request->input('identifier'));

        $user = str_contains($identifier, '@')
            ? User::query()->where('email', mb_strtolower($identifier))->first()
            : User::query()->where('phone', PhoneNumber::normalize($identifier))->first();

        if (! $user || ! Hash::check((string) $request->input('password'), $user->password)) {
            return response()->json(['message' => 'Email/No. telepon atau kata sandi salah.'], 401);
        }

        return response()->json([
            'user' => UserData::for($user),
            'token' => $user->createToken('habisin-android')->plainTextToken,
        ]);
    }

    public function logout(Request $request): Response
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->noContent();
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json(['user' => UserData::for($request->user())]);
    }
}
