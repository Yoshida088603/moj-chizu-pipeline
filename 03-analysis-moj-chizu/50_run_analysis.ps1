#Requires -Version 5.1
<#
.SYNOPSIS
  data/02-parquet 内の Parquet を列挙し、data/03-work にサマリと CSV を出力する。
#>
param(
    [string]$Year = '2025',
    [string]$SrcDir = '',
    [string]$OutDir = ''
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path $PSScriptRoot -Parent
if (-not $SrcDir) { $SrcDir = Join-Path $RepoRoot 'data\02-parquet' }
if (-not $OutDir) { $OutDir = Join-Path $RepoRoot 'data\03-work' }

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$runDir = Join-Path $OutDir "$Year\run-$timestamp"
New-Item -ItemType Directory -Force -Path $runDir | Out-Null

$summaryMd = Join-Path $runDir 'summary.md'
$fileListCsv = Join-Path $runDir 'parquet-files.csv'

$files = Get-ChildItem -LiteralPath $SrcDir -Recurse -File -Filter '*.parquet' -ErrorAction SilentlyContinue
if (-not $files) {
    Write-Error "Parquet が見つかりません: $SrcDir"
}

$unique = $files | Sort-Object FullName -Unique
$totalBytes = ($unique | Measure-Object -Property Length -Sum).Sum
if ($null -eq $totalBytes) { $totalBytes = 0 }
$totalGib = [math]::Round($totalBytes / 1GB, 3)

$lines = @('path,size_bytes')
foreach ($f in $unique) {
    $escaped = '"' + ($f.FullName -replace '"', '""') + '"'
    $lines += "$escaped,$($f.Length)"
}
$lines | Set-Content -Path $fileListCsv -Encoding UTF8

@"
# Analysis summary ($Year)

- created_at: $timestamp
- parquet_files: $($unique.Count)
- total_size_bytes: $totalBytes
- total_size_gib: $totalGib

## Outputs

- ``parquet-files.csv``: parquet ファイル一覧とサイズ
"@ | Set-Content -Path $summaryMd -Encoding UTF8

Write-Host '[INFO] Analysis outputs generated.'
Write-Host "[INFO] Summary : $summaryMd"
Write-Host "[INFO] FileList: $fileListCsv"
