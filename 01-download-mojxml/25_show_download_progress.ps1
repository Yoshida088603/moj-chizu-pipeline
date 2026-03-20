#Requires -Version 5.1
<#
.SYNOPSIS
  ダウンロード進捗を「ファイル数」だけ表示する（01-raw を開いて中身は読まない）。

.DESCRIPTION
  url-list の件数と、01-raw 内の *.zip 件数、リストのファイル名がディスク上に
  存在しサイズ>0 である件数だけを数える。ZIP の完全性チェックは行わない。
  バックグラウンドで curl が動いていても、読み取り中心で競合しにくい。

.PARAMETER VerifyZip
  指定時のみ MojZipTest.ps1 を読み込み、完全ZIP / 未完了 を判定する（全ファイルを読むため重い。ダウンロード停止中推奨）。
#>
param(
    [string]$Year = '',
    [string]$UrlListFile = '',
    [string]$DstDir = '',
    [switch]$VerifyZip
)

$ErrorActionPreference = 'Stop'
if ($VerifyZip) {
    . (Join-Path $PSScriptRoot 'MojZipTest.ps1')
}

$RepoRoot = Split-Path $PSScriptRoot -Parent
if (-not $UrlListFile) {
    $y = if ($Year) { $Year } else { '2025' }
    $UrlListFile = Join-Path $RepoRoot "data\00-list\url-list-$y.txt"
}
if (-not $DstDir) { $DstDir = Join-Path $RepoRoot 'data\01-raw' }

if (-not (Test-Path -LiteralPath $UrlListFile -PathType Leaf)) {
    Write-Error "URL list not found: $UrlListFile"
}

$base = Split-Path -Leaf $UrlListFile
if ($base -match '^url-list-(\d{4})\.txt$') { $Year = $Matches[1] }

$lines = @(Get-Content -LiteralPath $UrlListFile -Encoding UTF8 | Where-Object { $_.Trim() -ne '' })
$expectedNames = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($line in $lines) {
    $u = $line.Trim()
    if (-not $u) { continue }
    [void]$expectedNames.Add((Split-Path -Leaf $u))
}

$expected = $expectedNames.Count
$listLines = $lines.Count

$zipFiles = @(Get-ChildItem -LiteralPath $DstDir -File -Filter '*.zip' -ErrorAction SilentlyContinue)
$zipCountInFolder = $zipFiles.Count

$presentNonZero = 0
foreach ($name in $expectedNames) {
    $p = Join-Path $DstDir $name
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { continue }
    if ((Get-Item -LiteralPath $p).Length -gt 0) { $presentNonZero++ }
}

$extraInRaw = 0
foreach ($f in $zipFiles) {
    if (-not $expectedNames.Contains($f.Name)) { $extraInRaw++ }
}

Write-Host '--- Download progress (file counts only; no ZIP content read) ---'
Write-Host "[INFO] url-list : $UrlListFile"
Write-Host "[INFO] 01-raw   : $DstDir"
if ($Year) { Write-Host "[INFO] year     : $Year" }
Write-Host ''
Write-Host "List non-empty lines        : $listLines"
Write-Host "List unique ZIP names       : $expected"
Write-Host "*.zip files in 01-raw       : $zipCountInFolder"
Write-Host "List names present (>0 B)   : $presentNonZero"
Write-Host "ZIPs in folder not in list  : $extraInRaw"
Write-Host ''
Write-Host "Rough remaining (by name)   : $($expected - $presentNonZero)  (not yet present or 0 bytes)"

if ($VerifyZip) {
    $complete = 0
    $incomplete = 0
    $missing = 0
    $bad = 0
    foreach ($name in @($expectedNames | Sort-Object)) {
        $p = Join-Path $DstDir $name
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { $missing++; continue }
        $len = (Get-Item -LiteralPath $p).Length
        if ($len -eq 0) { $missing++; continue }
        if (Test-MojRawZipFullyComplete -Path $p) { $complete++ }
        elseif (Test-MojZipLocalHeader -Path $p) { $incomplete++ }
        else { $bad++ }
    }
    $pct = if ($expected -gt 0) { [math]::Round(100.0 * $complete / $expected, 1) } else { 0 }
    Write-Host ''
    Write-Host '--- VerifyZip (reads each file; heavy) ---'
    Write-Host "Fully complete ZIP    : $complete  ($pct %)"
    Write-Host "Incomplete (PK only): $incomplete"
    Write-Host "Missing / empty       : $missing"
    Write-Host "Not ZIP header        : $bad"
}
