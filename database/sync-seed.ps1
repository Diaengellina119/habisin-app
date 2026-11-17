# Menyalin seed katalog ke back-end dan front-end.
# Jalankan dari mana saja: .\database\sync-seed.ps1
# Sumber tunggal: database/seed/catalog.seed.json

$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'seed\catalog.seed.json'
$root = Split-Path -Parent $PSScriptRoot

$targets = @(
    (Join-Path $root 'back-end\database\seeders\catalog.json'),
    (Join-Path $root 'front-end\assets\seed\catalog.json')
)

if (-not (Test-Path -LiteralPath $source)) {
    throw "Berkas seed tidak ditemukan: $source"
}

try {
    $catalog = Get-Content -LiteralPath $source -Raw | ConvertFrom-Json
} catch {
    throw "Seed bukan JSON yang valid: $($_.Exception.Message)"
}

if ($null -eq $catalog.version) {
    throw "Seed tidak memiliki field 'version'."
}

foreach ($target in $targets) {
    $directory = Split-Path -Parent $target
    if (-not (Test-Path -LiteralPath $directory)) {
        New-Item -ItemType Directory -Path $directory -Force | Out-Null
    }
    Copy-Item -LiteralPath $source -Destination $target -Force
    Write-Host "Disalin: $target"
}

$categoryCount = @($catalog.categories).Count
$ingredientCount = @($catalog.ingredients).Count
$unitCount = @($catalog.ingredient_units).Count
$recipeCount = @($catalog.recipes).Count
$recipeIngredientCount = @($catalog.recipe_ingredients).Count
$articleCount = @($catalog.articles).Count

Write-Host "Seed versi $($catalog.version) disalin ke $($targets.Count) tujuan."
Write-Host "Isi: $categoryCount kategori, $ingredientCount bahan, $unitCount satuan, $recipeCount resep, $recipeIngredientCount baris resep, $articleCount artikel."
