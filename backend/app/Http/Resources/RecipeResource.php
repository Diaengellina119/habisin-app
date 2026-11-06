<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RecipeResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'category_id' => $this->category_id,
            'title' => $this->title,
            'summary' => $this->summary,
            'image' => $this->image,
            'steps_text' => $this->steps_text,
            'cook_time_minutes' => $this->cook_time_minutes,
            'source_note' => $this->source_note,
        ];
    }
}
