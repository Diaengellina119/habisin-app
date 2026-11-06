<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Validator;

class BackupRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'items' => ['required', 'array', 'min:1', 'max:2000'],
            'items.*.ingredient_id' => ['nullable', 'integer'],
            'items.*.name' => ['required', 'string', 'max:150', 'not_regex:/^\s*$/'],
            'items.*.category_id' => ['required', 'integer'],
            'items.*.storage' => ['required', 'in:fridge,freezer,pantry'],
            'items.*.quantity' => ['required', 'numeric', 'gt:0', 'max:9999.999'],
            'items.*.unit' => ['required', 'in:kg,gram,ons,pcs,ikat,bungkus'],
            'items.*.quantity_kg' => ['nullable', 'numeric', 'gt:0'],
            'items.*.price_idr' => ['nullable', 'integer', 'min:0'],
            'items.*.co2e_kg' => ['nullable', 'numeric', 'min:0'],
            'items.*.bought_at' => ['required', 'date_format:Y-m-d'],
            'items.*.expires_at' => ['required', 'date_format:Y-m-d', 'after_or_equal:items.*.bought_at'],
            'items.*.status' => ['required', 'in:active,cooked,wasted'],
            'items.*.status_changed_at' => ['nullable', 'string', 'max:40'],
            'items.*.saved_idr' => ['nullable', 'integer', 'min:0'],
            'items.*.saved_co2e_kg' => ['nullable', 'numeric', 'min:0'],
        ];
    }

    public function after(): array
    {
        return [
            function (Validator $validator): void {
                $items = $this->input('items');

                if (! is_array($items)) {
                    return;
                }

                foreach ($items as $index => $item) {
                    if (! is_array($item)) {
                        continue;
                    }

                    $boughtAt = $item['bought_at'] ?? null;
                    $expiresAt = $item['expires_at'] ?? null;

                    if (is_string($boughtAt) && is_string($expiresAt) && $expiresAt < $boughtAt) {
                        $validator->errors()->add(
                            "items.{$index}.expires_at",
                            'Tanggal kedaluwarsa tidak boleh sebelum tanggal beli.'
                        );
                    }
                }
            },
        ];
    }
}
