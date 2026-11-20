$ErrorActionPreference = 'Stop'

$frontEnd = Split-Path -Parent $PSScriptRoot
$repoRoot = Split-Path -Parent $frontEnd
$seedPath = Join-Path $repoRoot 'database/seed/catalog.seed.json'
$imagesRoot = Join-Path $frontEnd 'assets/images'
$maxKb = 150

if (-not (Test-Path -LiteralPath $seedPath -PathType Leaf)) {
  throw "Seed tidak ditemukan: $seedPath"
}
if (-not (Test-Path -LiteralPath $imagesRoot -PathType Container)) {
  throw "Folder gambar tidak ditemukan: $imagesRoot"
}

$seed = Get-Content -LiteralPath $seedPath -Raw -Encoding UTF8 | ConvertFrom-Json

$referenced = [System.Collections.Generic.List[string]]::new()
$referenced.Add('logo.png')
foreach ($category in $seed.categories) {
  $referenced.Add('categories/' + [string]$category.id + '.png')
}
foreach ($recipe in $seed.recipes) {
  $image = [string]$recipe.image
  if (-not [string]::IsNullOrWhiteSpace($image)) {
    $referenced.Add('recipes/' + $image)
  }
}
foreach ($article in $seed.articles) {
  $image = [string]$article.image
  if (-not [string]::IsNullOrWhiteSpace($image)) {
    $referenced.Add('articles/' + $image)
  }
}
$referenced = @($referenced | Sort-Object -Unique)

Write-Host "Berkas yang dirujuk seed: $($referenced.Count)"
foreach ($item in $referenced) {
  Write-Host "  $item"
}

$missing = @(
  foreach ($item in $referenced) {
    $path = Join-Path $imagesRoot ($item.Replace('/', [IO.Path]::DirectorySeparatorChar))
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { $item }
  }
)

Write-Host ''
if ($missing.Count -eq 0) {
  Write-Host 'BELUM ADA: tidak ada.'
}
else {
  Write-Host "BELUM ADA di assets/images ($($missing.Count) berkas):"
  foreach ($item in $missing) {
    Write-Host "  $item"
  }
}

$large = @(
  Get-ChildItem -LiteralPath $imagesRoot -File -Recurse | ForEach-Object {
    $kb = $_.Length / 1KB
    if ($kb -gt $maxKb) {
      $relative = $_.FullName.Substring($imagesRoot.Length + 1).Replace('\', '/')
      [pscustomobject]@{ File = $relative; KB = [math]::Round($kb, 1) }
    }
  } | Sort-Object -Property KB -Descending
)

Write-Host ''
if ($large.Count -eq 0) {
  Write-Host "Ukuran di atas $maxKb KB: tidak ada."
}
else {
  Write-Host "Ukuran di atas $maxKb KB ($($large.Count) berkas):"
  foreach ($item in $large) {
    Write-Host ('  {0,8:N1} KB  {1}' -f $item.KB, $item.File)
  }
}
