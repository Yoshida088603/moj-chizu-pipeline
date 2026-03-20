#Requires -Version 5.1
<#
.SYNOPSIS
  mojxml-rs で ZIP/XML を GeoParquet に変換する。

.PARAMETER MojxmlPath
  省略時は PATH の mojxml-rs、なければ vendor/mojxml-rs/mojxml-rs.exe
#>
param(
    [string]$Year = '2025',
    [string]$Pref = '47',
    [string]$SrcDir = '',
    [string]$DstDir = '',
    [string]$TempDir = '',
    [string]$MojxmlPath = ''
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path $PSScriptRoot -Parent
if (-not $SrcDir) { $SrcDir = Join-Path $RepoRoot 'data\01-raw' }
if (-not $DstDir) { $DstDir = Join-Path $RepoRoot 'data\02-parquet' }

New-Item -ItemType Directory -Force -Path $DstDir | Out-Null

$mojxml = $MojxmlPath
if (-not $mojxml) {
    $cmd = Get-Command 'mojxml-rs' -ErrorAction SilentlyContinue
    if ($cmd) { $mojxml = $cmd.Source }
}
if (-not $mojxml) {
    $cmd = Get-Command 'mojxml-rs.exe' -ErrorAction SilentlyContinue
    if ($cmd) { $mojxml = $cmd.Source }
}
if (-not $mojxml) {
    $vendorExe = Join-Path $PSScriptRoot 'vendor\mojxml-rs\mojxml-rs.exe'
    if (Test-Path -LiteralPath $vendorExe) { $mojxml = $vendorExe }
}
if (-not $mojxml -or -not (Test-Path -LiteralPath $mojxml)) {
    Write-Error "mojxml-rs が見つかりません。先に実行: pwsh -File $(Join-Path $PSScriptRoot '35_install_mojxml_rs.ps1')"
}

$patterns = @(
    "$Pref*-$Year.zip",
    "$Pref*.zip",
    "$Pref*.xml"
)
$collected = @()
foreach ($pat in $patterns) {
    $collected += Get-ChildItem -LiteralPath $SrcDir -File -Filter $pat -ErrorAction SilentlyContinue
}
$inputList = $collected | Sort-Object FullName -Unique
if ($inputList.Count -eq 0) {
    Write-Error "入力ファイルがありません: SrcDir=$SrcDir Pref=$Pref Year=$Year"
}

$outFile = Join-Path $DstDir "moj-$Year-$Pref.parquet"
$exeArgs = @()
if ($TempDir) {
    New-Item -ItemType Directory -Force -Path $TempDir | Out-Null
    $exeArgs += '-t', $TempDir
}
$exeArgs += $outFile
$exeArgs += ($inputList | ForEach-Object { $_.FullName })

Write-Host "[INFO] Source files : $($inputList.Count)"
Write-Host "[INFO] Output file  : $outFile"
Write-Host "[INFO] Executable   : $mojxml"

& $mojxml @exeArgs
if (-not $?) {
    Write-Error 'mojxml-rs が失敗しました。'
}
Write-Host '[INFO] Conversion completed.'
