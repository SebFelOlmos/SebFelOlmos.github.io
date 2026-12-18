# Copies everything in shared\ into en\, es\ and pt\.
# Safety: if a copy inside a language folder was edited after the shared original,
# it stops instead of overwriting, so a change made in the wrong place isn't lost.
# Use -Force to overwrite anyway.
param([switch]$Force)

$ErrorActionPreference = 'Stop'
$root   = Split-Path $PSScriptRoot -Parent
$shared = Join-Path $root 'shared'
$langs  = 'en', 'es', 'pt'

$files = Get-ChildItem $shared -Recurse -File
$conflicts = @()

foreach ($lang in $langs) {
    foreach ($f in $files) {
        $rel    = $f.FullName.Substring($shared.Length + 1)
        $target = Join-Path (Join-Path $root $lang) $rel
        if ((Test-Path $target) -and -not $Force) {
            $t = Get-Item $target
            if ($t.LastWriteTime -gt $f.LastWriteTime -and
                (Get-FileHash $t.FullName).Hash -ne (Get-FileHash $f.FullName).Hash) {
                $conflicts += "$lang\$rel"
            }
        }
    }
}

if ($conflicts.Count) {
    Write-Host ''
    Write-Host 'STOP: these copies were edited directly, but the original lives in shared\:' -ForegroundColor Red
    $conflicts | ForEach-Object { Write-Host "   $_" -ForegroundColor Red }
    Write-Host ''
    Write-Host 'Move your change into the matching file in shared\ and run again.'
    Write-Host '(Or run  powershell -File tools\sync.ps1 -Force  to throw those edits away.)'
    exit 1
}

foreach ($lang in $langs) {
    foreach ($f in $files) {
        $rel    = $f.FullName.Substring($shared.Length + 1)
        $target = Join-Path (Join-Path $root $lang) $rel
        New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
        Copy-Item $f.FullName $target -Force
        (Get-Item $target).LastWriteTime = $f.LastWriteTime
    }
}
Write-Host "Shared files copied into: $($langs -join ', ')  ($($files.Count) files each)" -ForegroundColor Green
