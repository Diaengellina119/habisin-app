<?php

namespace App\Support;

use App\Models\User;

class UserData
{
    /**
     * @return array{id: int, name: string, email: string, phone: string, photo_url: string|null}
     */
    public static function for(User $user): array
    {
        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'phone' => $user->phone,
            'photo_url' => $user->photo_path
                ? url('storage/'.$user->photo_path)
                : null,
        ];
    }
}
