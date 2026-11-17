<?php

namespace App\Models\Concerns;

use Illuminate\Support\Facades\DB;

trait BumpsCatalogVersion
{
    protected static function bootBumpsCatalogVersion(): void
    {
        $bump = function (): void {
            $updated = DB::table('catalog_meta')->where('id', 1)->increment('version');

            if ($updated === 0) {
                DB::table('catalog_meta')->insert(['id' => 1, 'version' => 2]);
            }
        };

        static::saved($bump);
        static::deleted($bump);
    }
}
