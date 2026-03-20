#Requires -Version 5.1
<#
.SYNOPSIS
  Download mojxml-rs (Windows x64) from GitHub Releases into vendor/mojxml-rs/

.NOTES
  Windows 11 + PowerShell 前提。WSL不要。
#>
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$destDir = Join-Path $root 'vendor\mojxml-rs'
$api = 'https://api.github.com/repos/KotobaMedia/mojxml-rs/releases/latest'
$headers = @{ 'User-Agent' = 'moj-chizu-pipeline' }

Write-Host '[INFO] Fetching latest mojxml-rs release...'
$rel = Invoke-RestMethod -Uri $api -Headers $headers
$asset = $rel.assets | Where-Object { $_.name -eq 'mojxml-rs-x86_64-pc-windows-msvc.zip' }
if (-not $asset) {
  throw 'Windows asset mojxml-rs-x86_64-pc-windows-msvc.zip not found in latest release.'
}

New-Item -ItemType Directory -Force -Path $destDir | Out-Null
$zip = Join-Path $env:TEMP $asset.name
Write-Host "[INFO] Downloading $($asset.browser_download_url)"
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -UseBasicParsing
Expand-Archive -Path $zip -DestinationPath $destDir -Force
Remove-Item $zip -Force

$exe = Join-Path $destDir 'mojxml-rs.exe'
if (-not (Test-Path $exe)) {
  throw "mojxml-rs.exe not found after extract under $destDir"
}
Write-Host "[OK] Installed: $exe"
Write-Host "[INFO] Version tag: $($rel.tag_name)"
