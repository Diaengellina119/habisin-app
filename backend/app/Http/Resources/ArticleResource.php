<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ArticleResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'summary' => $this->summary,
            'body' => $this->body,
            'image' => $this->image,
            'source_name' => $this->source_name,
            'source_url' => $this->source_url,
            'published_at' => $this->published_at?->format('Y-m-d'),
            'sort_order' => $this->sort_order,
        ];
    }
}
