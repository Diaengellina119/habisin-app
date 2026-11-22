$ErrorActionPreference = 'Stop'

$frontEnd = Split-Path -Parent $PSScriptRoot
$libRoot = Join-Path $frontEnd 'lib'

if (-not (Test-Path -LiteralPath $libRoot -PathType Container)) {
  throw "Folder lib tidak ditemukan: $libRoot"
}

# Pola yang dilarang di widget (design.md bagian 11 / WP-4).
# Pencocokan case-sensitive supaya properti 'borderRadius:' tidak ikut terdeteksi.
$patterns = @(
  @{ Name = 'Color(0x';          Regex = 'Color\s*\(\s*0x' },
  @{ Name = 'fontSize:';         Regex = 'fontSize\s*:' },
  @{ Name = 'GoogleFonts';       Regex = 'GoogleFonts' },
  @{ Name = 'BorderRadius angka'; Regex = 'BorderRadius[^\r\n]*\d' }
)

# Token didefinisikan di sini, jadi boleh memakai nilai literal.
$excluded = @('core/theme/', 'shared/widgets/')

$findings = [System.Collections.Generic.List[string]]::new()

$files = Get-ChildItem -LiteralPath $libRoot -File -Recurse -Filter *.dart
foreach ($file in $files) {
  $relative = $file.FullName.Substring($libRoot.Length + 1).Replace('\', '/')

  $skip = $false
  foreach ($prefix in $excluded) {
    if ($relative.StartsWith($prefix)) {
      $skip = $true
      break
    }
  }
  if ($skip) { continue }

  $lineNo = 0
  foreach ($line in (Get-Content -LiteralPath $file.FullName -Encoding UTF8)) {
    $lineNo++
    foreach ($pattern in $patterns) {
      if ($line -cmatch $pattern.Regex) {
        $findings.Add(
          ('{0}:{1} [{2}] {3}' -f $relative, $lineNo, $pattern.Name, $line.Trim())
        )
      }
    }
  }
}

if ($findings.Count -eq 0) {
  Write-Host 'Tidak ada pelanggaran token.'
  exit 0
}

Write-Host "Pelanggaran token ($($findings.Count) temuan):"
foreach ($finding in $findings) {
  Write-Host "  $finding"
}
exit 1
