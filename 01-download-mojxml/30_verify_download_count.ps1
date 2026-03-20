#Requires -Version 5.1
<#
.SYNOPSIS
  ZIP 件数を期待値と比較し、不足一覧を data/00-list に出力する。
#>
param(
    [string]$Year = '2025',
    [int]$Expected = 2006,
    [string]$SrcDir = '',
    [string]$UrlListFile = '',
    [string]$ListDir = ''
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path $PSScriptRoot -Parent
if (-not $SrcDir) { $SrcDir = Join-Path $RepoRoot 'data\01-raw' }
if (-not $UrlListFile) { $UrlListFile = Join-Path $RepoRoot "data\00-list\url-list-$Year.txt" }
if (-not $ListDir) { $ListDir = Join-Path $RepoRoot 'data\00-list' }

New-Item -ItemType Directory -Force -Path $ListDir | Out-Null
$missingFile = Join-Path $ListDir "missing-$Year.txt"

$actual = (Get-ChildItem -LiteralPath $SrcDir -File -Filter "*$Year*.zip" -ErrorAction SilentlyContinue).Count
$diff = $Expected - $actual

Write-Host "[INFO] year=$Year expected=$Expected actual=$actual"
if ($diff -eq 0) { Write-Host '[OK] Download count matched.' }
elseif ($diff -gt 0) { Write-Host "[WARN] Missing $diff files." }
else { Write-Host "[WARN] Actual count exceeds expected by $(-$diff)." }

if (Test-Path -LiteralPath $UrlListFile -PathType Leaf) {
    $existing = @{}
    Get-ChildItem -LiteralPath $SrcDir -File -Filter '*.zip' -ErrorAction SilentlyContinue |
        ForEach-Object { $existing[$_.Name] = $true }

    $missing = [System.Collections.Generic.List[string]]::new()
    Get-Content -Path $UrlListFile | ForEach-Object {
        $line = $_.Trim()
        if (-not $line) { return }
        $name = Split-Path -Leaf $line
        if (-not $existing.ContainsKey($name)) { $missing.Add($name) }
    }
    $missing | Set-Content -Path $missingFile -Encoding UTF8
    Write-Host "[INFO] Missing list: $missingFile ($($missing.Count) files)"
}
