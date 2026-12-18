# Checks the built site in docs\ before you push it.
#   ERROR   = something is broken (missing page, broken link or image). The build fails.
#   WARNING = worth a look (e.g. one language much shorter than the others). The build still passes.
$ErrorActionPreference = 'Stop'
$root  = Split-Path $PSScriptRoot -Parent
$docs  = Join-Path $root 'docs'
$langs = 'en', 'es', 'pt'
$errors = [System.Collections.Generic.List[string]]::new()
$warns  = [System.Collections.Generic.List[string]]::new()

function Rel($p) { $p.Substring($docs.Length + 1).Replace('\', '/') }

# 1. Main pages exist ---------------------------------------------------------
foreach ($p in @('index.html') + ($langs | ForEach-Object { "$_/index.html" })) {
    if (-not (Test-Path (Join-Path $docs $p))) { $errors.Add("Missing page: docs/$p") }
}

# 2. Every language has the same pages -----------------------------------------
$pages = @{}
foreach ($l in $langs) {
    $dir = Join-Path $docs $l
    if (-not (Test-Path $dir)) { continue }
    $pages[$l] = Get-ChildItem $dir -Recurse -Filter *.html |
        Where-Object { $_.FullName -notmatch '\\site_libs\\' } |
        ForEach-Object { $_.FullName.Substring($dir.Length + 1).Replace('\', '/') }
}
$all = $pages.Values | ForEach-Object { $_ } | Sort-Object -Unique
foreach ($page in $all) {
    $missing = $langs | Where-Object { $pages[$_] -notcontains $page }
    if ($missing) { $errors.Add("Page $page exists in some languages but is missing in: $($missing -join ', ')") }
}

# 3. Links, images and leftovers inside every page ------------------------------
$htmlFiles = Get-ChildItem $docs -Recurse -Filter *.html | Where-Object { $_.FullName -notmatch '\\site_libs\\' }
$linkRx = [regex]'(?i)\b(?:href|src)\s*=\s*"([^"]*)"'
foreach ($f in $htmlFiles) {
    $html = [IO.File]::ReadAllText($f.FullName)
    $name = Rel $f.FullName

    if ($html -match '\{\{<') { $errors.Add("${name}: a {{< shortcode >}} was not processed (typo in an icon or shortcode?)") }
    if ($html -match '(?s)<pre[^>]*>\s*<code[^>]*>[^<]*&lt;/?(a|div|p|li|ul|span|details)\b') {
        $errors.Add("${name}: HTML is shown as code on the page (indented HTML in a page or listing template?)")
    }

    foreach ($m in $linkRx.Matches($html)) {
        $url = [Net.WebUtility]::HtmlDecode($m.Groups[1].Value).Trim()
        if ($url -eq '' -or $url.StartsWith('#')) { continue }
        if ($url -match '^(?i)(mailto:|tel:|javascript:|data:)') { continue }
        if ($url -match '^(?i)https?://') { continue }
        if ($url -match '://|^(?i)h+t+p+s?:') { $errors.Add("${name}: malformed web address: $url"); continue }
        if ($url.StartsWith('//')) { continue }

        $path = ($url -split '[?#]')[0]
        if ($path -eq '') { continue }
        $path = [Uri]::UnescapeDataString($path)
        $target = if ($path.StartsWith('/')) { Join-Path $docs $path.TrimStart('/') }
                  else { Join-Path $f.DirectoryName $path }
        if ($path.EndsWith('/') -or (Test-Path $target -PathType Container)) { $target = Join-Path $target 'index.html' }
        if (-not (Test-Path $target)) { $errors.Add("${name}: broken link or image: $url") }
    }
}

# 4. Translations roughly in step (text length per page) ------------------------
foreach ($page in $all) {
    $len = @{}
    foreach ($l in $langs) {
        $p = Join-Path (Join-Path $docs $l) $page
        if (Test-Path $p) {
            $txt = [IO.File]::ReadAllText($p)
            if ($txt -match '(?s)<main[^>]*>(.*)</main>') { $txt = $Matches[1] }
            $len[$l] = ([regex]::Replace($txt, '<[^>]+>', ' ') -replace '\s+', ' ').Length
        }
    }
    if ($len.Count -lt 2) { continue }
    $max = ($len.Values | Measure-Object -Maximum).Maximum
    foreach ($l in $len.Keys) {
        if ($max -gt 400 -and $len[$l] -lt 0.6 * $max) {
            $warns.Add("${l}/${page} has much less text than the other languages (translation missing or behind?)")
        }
    }
}

# Report -------------------------------------------------------------------------
Write-Host ''
Write-Host "Checked $($htmlFiles.Count) pages in docs\ ($($all.Count) per language)."
foreach ($w in $warns)  { Write-Host "  WARNING  $w" -ForegroundColor Yellow }
foreach ($e in $errors) { Write-Host "  ERROR    $e" -ForegroundColor Red }
if ($errors.Count) {
    Write-Host "$($errors.Count) error(s), $($warns.Count) warning(s)." -ForegroundColor Red
    exit 1
}
Write-Host "No errors. $($warns.Count) warning(s)." -ForegroundColor Green
exit 0
