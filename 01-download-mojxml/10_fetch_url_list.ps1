#Requires -Version 5.1
<#
.SYNOPSIS
  G空間情報センター API から対象年の ZIP の URL 一覧を取得し、data/00-list に保存する。

.PARAMETER Year
  年度（例: 2025）

.PARAMETER OutFile
  出力先。省略時は リポジトリ直下 data/00-list/url-list-{Year}.txt
#>
param(
    [string]$Year = '2025',
    [string]$OutFile = ''
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path $PSScriptRoot -Parent
if (-not $OutFile) {
    $OutFile = Join-Path $RepoRoot "data\00-list\url-list-$Year.txt"
}

$dir = Split-Path -Parent $OutFile
New-Item -ItemType Directory -Force -Path $dir | Out-Null

$apiUrl = "https://www.geospatial.jp/ckan/api/3/action/resource_search?query=name:-$Year.zip&limit=2100"
Write-Host "[INFO] Fetching URL list for year=$Year"

$headers = @{ 'User-Agent' = 'moj-chizu-pipeline' }
$json = Invoke-RestMethod -Uri $apiUrl -Headers $headers -Method Get

$pattern = "-$Year\.zip$"
$urls = $json.result.results |
    Where-Object { $_.name -match $pattern -and $_.url } |
    ForEach-Object { $_.url } |
    Sort-Object -Unique

$urls | Set-Content -Path $OutFile -Encoding UTF8
Write-Host "[INFO] URL count: $($urls.Count)"
Write-Host "[INFO] Output   : $OutFile"
