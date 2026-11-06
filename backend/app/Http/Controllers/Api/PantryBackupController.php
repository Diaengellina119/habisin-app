<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\BackupRequest;
use App\Models\PantryItem;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PantryBackupController extends Controller
{
    /**
     * @var list<string>
     */
    private const COLUMNS = [
        'ingredient_id', 'name', 'category_id', 'storage', 'quantity', 'unit',
        'quantity_kg', 'price_idr', 'co2e_kg', 'bought_at', 'expires_at', 'status',
        'status_changed_at', 'saved_idr', 'saved_co2e_kg',
    ];

    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        $items = $user->pantryItems()
            ->orderBy('id')
            ->get(self::COLUMNS)
            ->map(fn (PantryItem $item): array => [
                'ingredient_id' => $item->ingredient_id,
                'name' => $item->name,
                'category_id' => $item->category_id,
                'storage' => $item->storage,
                'quantity' => $item->quantity,
                'unit' => $item->unit,
                'quantity_kg' => $item->quantity_kg,
                'price_idr' => $item->price_idr,
                'co2e_kg' => $item->co2e_kg,
                'bought_at' => $item->bought_at?->format('Y-m-d'),
                'expires_at' => $item->expires_at?->format('Y-m-d'),
                'status' => $item->status,
                'status_changed_at' => $item->status_changed_at,
                'saved_idr' => $item->saved_idr,
                'saved_co2e_kg' => $item->saved_co2e_kg,
            ]);

        return response()->json([
            'backed_up_at' => $user->pantry_backed_up_at?->toIso8601String(),
            'items' => $items,
        ]);
    }

    public function replace(BackupRequest $request): JsonResponse
    {
        $user = $request->user();
        $now = now();
        $rawItems = $request->validated('items');

        $rows = collect($rawItems)->map(function (array $item) use ($user, $now): array {
            $row = [];
            foreach (self::COLUMNS as $column) {
                $row[$column] = $item[$column] ?? null;
            }

            return $row + [
                'user_id' => $user->id,
                'created_at' => $now,
                'updated_at' => $now,
            ];
        })->all();

        DB::transaction(function () use ($user, $rows, $now): void {
            PantryItem::query()->where('user_id', $user->id)->delete();

            foreach (array_chunk($rows, 200) as $chunk) {
                PantryItem::query()->insert($chunk);
            }

            $user->forceFill(['pantry_backed_up_at' => $now])->save();
        });

        return response()->json([
            'count' => count($rows),
            'backed_up_at' => $now->toIso8601String(),
        ]);
    }
}
