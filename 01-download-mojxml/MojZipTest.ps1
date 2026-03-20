# Shared ZIP checks (dot-source from 20 / 25; no #Requires here).

function Test-MojZipLocalHeader {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $len = (Get-Item -LiteralPath $Path).Length
    if ($len -lt 4) { return $false }
    $fs = $null
    try {
        $fs = [System.IO.File]::OpenRead($Path)
        $buf = New-Object byte[] 4
        $read = $fs.Read($buf, 0, 4)
        if ($read -lt 2) { return $false }
        return ($buf[0] -eq 0x50 -and $buf[1] -eq 0x4B)
    }
    catch {
        return $false
    }
    finally {
        if ($null -ne $fs) { $fs.Dispose() }
    }
}

function Test-MojZipHasEocd {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $len = [long](Get-Item -LiteralPath $Path).Length
    if ($len -lt 22) { return $false }
    $tailCap = [long]70000
    $tailSize = [Math]::Min($len, $tailCap)
    $fs = $null
    try {
        $fs = [System.IO.File]::OpenRead($Path)
        $fs.Position = $len - $tailSize
        $tail = New-Object byte[] $tailSize
        [void]$fs.Read($tail, 0, [int]$tailSize)
        $lim = [int]$tailSize - 4
        for ($i = 0; $i -le $lim; $i++) {
            if ($tail[$i] -eq 0x50 -and $tail[$i + 1] -eq 0x4B -and $tail[$i + 2] -eq 0x05 -and $tail[$i + 3] -eq 0x06) {
                return $true
            }
        }
        return $false
    }
    catch {
        return $false
    }
    finally {
        if ($null -ne $fs) { $fs.Dispose() }
    }
}

function Test-MojRawZipFullyComplete {
    param([string]$Path)
    return ((Test-MojZipLocalHeader -Path $Path) -and (Test-MojZipHasEocd -Path $Path))
}
