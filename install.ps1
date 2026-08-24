# Adds the OBSBOT Camera dock to OBS Studio's Custom Browser Docks.
# Run with OBS CLOSED (OBS rewrites its config on exit and would discard this).
$ErrorActionPreference = "Stop"

$DockTitle = "OBSBOT Camera"
$DockUrl = "http://127.0.0.1:8765/obs-dock"

if (Get-Process obs64 -ErrorAction SilentlyContinue) {
    Write-Host "OBS Studio is running. Close OBS first, then re-run this script." -ForegroundColor Yellow
    exit 1
}

$obsDir = Join-Path $env:APPDATA "obs-studio"
if (-not (Test-Path $obsDir)) {
    Write-Host "OBS Studio config not found ($obsDir). Is OBS installed?" -ForegroundColor Red
    exit 1
}

# OBS 30+ stores browser docks in user.ini; older versions in global.ini.
$iniPath = Join-Path $obsDir "user.ini"
if (-not (Test-Path $iniPath)) { $iniPath = Join-Path $obsDir "global.ini" }
if (-not (Test-Path $iniPath)) {
    Write-Host "No user.ini/global.ini found in $obsDir." -ForegroundColor Red
    exit 1
}

$lines = Get-Content $iniPath
$docksLineIdx = -1
$basicWindowIdx = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq "[BasicWindow]") { $basicWindowIdx = $i }
    if ($lines[$i] -like "ExtraBrowserDocks=*") { $docksLineIdx = $i }
}

$docks = @()
if ($docksLineIdx -ge 0) {
    $json = $lines[$docksLineIdx].Substring("ExtraBrowserDocks=".Length)
    # PS 5.1: enumerate explicitly — @($json | ConvertFrom-Json) nests an
    # empty JSON array as a junk element instead of yielding an empty list.
    try {
        $parsed = ConvertFrom-Json $json
        foreach ($d in $parsed) { $docks += $d }
    } catch { $docks = @() }
}
if ($docks | Where-Object { $_.url -eq $DockUrl }) {
    Write-Host "Dock already installed. Nothing to do." -ForegroundColor Green
    exit 0
}

$docks += [pscustomobject]@{
    title = $DockTitle
    url   = $DockUrl
    uuid  = [guid]::NewGuid().ToString()
}
$newLine = "ExtraBrowserDocks=" + (ConvertTo-Json $docks -Compress -Depth 4)
# ConvertTo-Json on a single element drops the array wrapper; restore it.
if (-not $newLine.Substring("ExtraBrowserDocks=".Length).StartsWith("[")) {
    $newLine = "ExtraBrowserDocks=[" +
        $newLine.Substring("ExtraBrowserDocks=".Length) + "]"
}

Copy-Item $iniPath "$iniPath.bak" -Force
if ($docksLineIdx -ge 0) {
    $lines[$docksLineIdx] = $newLine
} elseif ($basicWindowIdx -ge 0) {
    $lines = $lines[0..$basicWindowIdx] + $newLine +
        $lines[($basicWindowIdx + 1)..($lines.Count - 1)]
} else {
    $lines = $lines + "[BasicWindow]" + $newLine
}
Set-Content -Path $iniPath -Value $lines -Encoding utf8
Write-Host "Installed '$DockTitle' dock -> $iniPath (backup: $iniPath.bak)" -ForegroundColor Green
Write-Host "Start OBS and look under Docks. The OBSBOT Controller app must be running for the dock to connect."
