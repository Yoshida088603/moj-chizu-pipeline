#Requires -Version 5.1
<#
.SYNOPSIS
  URL 一覧から ZIP を data/01-raw にダウンロード。進捗ログは data/00-list に出力。

.DESCRIPTION
  リストの各 URL のファイル名と data/01-raw を照合する。
  既に存在し、サイズが十分で ZIP 先頭シグネチャ（PK）が付いているものはスキップし、
  途中まで取得済みの分は続きから（curl -C -）で再開できる。
  0 バイトや ZIP でない残骸は削除してから取り直す。

.PARAMETER UrlListFile
.PARAMETER DstDir
.PARAMETER ListDir
.PARAMETER RetryCount
  curl.exe の --retry 回数
#>
param(
    [string]$UrlListFile = '',
    [string]$DstDir = '',
    [string]$ListDir = '',
    [int]$RetryCount = 5
)

. (Join-Path $PSScriptRoot 'MojZipTest.ps1')

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path $PSScriptRoot -Parent
if (-not $UrlListFile) { $UrlListFile = Join-Path $RepoRoot 'data\00-list\url-list-2025.txt' }
if (-not $DstDir) { $DstDir = Join-Path $RepoRoot 'data\01-raw' }
if (-not $ListDir) { $ListDir = Join-Path $RepoRoot 'data\00-list' }

if (-not (Test-Path -LiteralPath $UrlListFile -PathType Leaf)) {
    Write-Error "URL list not found: $UrlListFile"
}

$base = Split-Path -Leaf $UrlListFile
$listYear = 'unknown'
if ($base -match '^url-list-(\d{4})\.txt$') { $listYear = $Matches[1] }

New-Item -ItemType Directory -Force -Path $DstDir | Out-Null
New-Item -ItemType Directory -Force -Path $ListDir | Out-Null

$progressFile = Join-Path $ListDir "downloaded-$listYear.txt"
$failedFile = Join-Path $ListDir "failed-$listYear.txt"
$skippedFile = Join-Path $ListDir "skipped-$listYear.txt"
foreach ($f in @($progressFile, $failedFile, $skippedFile)) {
    [System.IO.File]::WriteAllText($f, [string]::Empty)
}

$lines = @(Get-Content -Path $UrlListFile | Where-Object { $_.Trim() -ne '' })

$expectedNames = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($line in $lines) {
    $u0 = $line.Trim()
    if (-not $u0) { continue }
    [void]$expectedNames.Add((Split-Path -Leaf $u0))
}

$alreadyComplete = 0
foreach ($name in $expectedNames) {
    $p = Join-Path $DstDir $name
    if (Test-MojRawZipFullyComplete -Path $p) { $alreadyComplete++ }
}

Write-Host "[INFO] List lines: $($lines.Count) (unique ZIP names: $($expectedNames.Count))"
Write-Host "[INFO] Already complete in 01-raw: $alreadyComplete / $($expectedNames.Count) (incomplete: curl -C - resume)"

$total = 0
$ok = 0
$skip = 0
$ng = 0

foreach ($url in $lines) {
    $u = $url.Trim()
    if (-not $u) { continue }
    $total++
    $filename = Split-Path -Leaf $u
    $outPath = Join-Path $DstDir $filename

    if (Test-MojRawZipFullyComplete -Path $outPath) {
        Add-Content -Path $skippedFile -Value $filename -Encoding UTF8
        $skip++
        continue
    }

    $downloadMsgDone = $false
    if (Test-Path -LiteralPath $outPath -PathType Leaf) {
        $badLen = (Get-Item -LiteralPath $outPath).Length
        if ($badLen -eq 0) {
            Write-Host "[WARN] 0 bytes: $filename -> delete and re-download"
            Remove-Item -LiteralPath $outPath -Force
        }
        elseif (-not (Test-MojZipLocalHeader -Path $outPath)) {
            Write-Host "[WARN] Not a ZIP header, removing: $filename ($($badLen) bytes)"
            Remove-Item -LiteralPath $outPath -Force
        }
        else {
            Write-Host "[INFO] ($total) Resume incomplete ZIP: $filename ($($badLen) bytes)"
            $downloadMsgDone = $true
        }
    }
    if (-not $downloadMsgDone) {
        Write-Host "[INFO] ($total) downloading $filename"
    }
    $curlArgs = @(
        '-fL', '-C', '-',
        '--retry', "$RetryCount",
        '--retry-delay', '5',
        '--connect-timeout', '30',
        '--max-time', '1800',
        $u, '-o', $outPath
    )
    & curl.exe @curlArgs
    if ($LASTEXITCODE -eq 0) {
        Add-Content -Path $progressFile -Value $filename -Encoding UTF8
        $ok++
    }
    else {
        Add-Content -Path $failedFile -Value $filename -Encoding UTF8
        $ng++
    }
}

Write-Host "[INFO] Done"
Write-Host "[INFO] total=$total downloaded=$ok skipped=$skip failed=$ng"
Write-Host "[INFO] list_dir: $ListDir"
Write-Host "[INFO] downloaded: $progressFile"
Write-Host "[INFO] failed    : $failedFile"
Write-Host "[INFO] skipped   : $skippedFile"
