<?php

namespace App\Models;

use App\Models\Concerns\BumpsCatalogVersion;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Article extends Model
{
    use BumpsCatalogVersion, HasFactory;

    protected $fillable = [
        'title', 'summary', 'body', 'image', 'source_name',
        'source_url', 'published_at', 'sort_order',
    ];

    protected function casts(): array
    {
        return [
            'published_at' => 'date:Y-m-d',
            'sort_order' => 'integer',
        ];
    }
}
