<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\ChangePasswordRequest;
use App\Http\Requests\ForgotRequest;
use App\Http\Requests\ResetRequest;
use App\Mail\ResetCodeMail;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;

class PasswordController extends Controller
{
    public function forgot(ForgotRequest $request): JsonResponse
    {
        $user = User::query()->where('email', $request->input('email'))->first();

        if ($user) {
            $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

            DB::table('password_reset_codes')->where('email', $user->email)->delete();
            DB::table('password_reset_codes')->insert([
                'email' => $user->email,
                'code_hash' => Hash::make($code),
                'attempts' => 0,
                'expires_at' => now()->addMinutes(15),
                'created_at' => now(),
            ]);

            Mail::to($user->email)->send(new ResetCodeMail($code));
        }

        return response()->json(['message' => 'Jika email terdaftar, kode telah dikirim.']);
    }

    public function reset(ResetRequest $request): Response|JsonResponse
    {
        $row = DB::table('password_reset_codes')
            ->where('email', $request->input('email'))
            ->first();

        $valid = $row
            && $row->attempts < 5
            && now()->lessThan($row->expires_at)
            && Hash::check((string) $request->input('code'), $row->code_hash);

        if (! $valid) {
            if ($row) {
                DB::table('password_reset_codes')->where('id', $row->id)->increment('attempts');
            }

            return response()->json([
                'message' => 'Kode salah atau sudah kedaluwarsa.',
                'errors' => ['code' => ['Kode salah atau sudah kedaluwarsa.']],
            ], 422);
        }

        $user = User::query()->where('email', $row->email)->firstOrFail();
        $user->forceFill(['password' => $request->input('password')])->save();
        $user->tokens()->delete();
        DB::table('password_reset_codes')->where('id', $row->id)->delete();

        return response()->noContent();
    }

    public function change(ChangePasswordRequest $request): Response|JsonResponse
    {
        $user = $request->user();

        if (! Hash::check((string) $request->input('current_password'), $user->password)) {
            return response()->json([
                'message' => 'Kata sandi saat ini salah.',
                'errors' => ['current_password' => ['Kata sandi saat ini salah.']],
            ], 422);
        }

        $user->forceFill(['password' => $request->input('password')])->save();
        $user->tokens()->where('id', '!=', $user->currentAccessToken()?->id)->delete();

        return response()->noContent();
    }
}
