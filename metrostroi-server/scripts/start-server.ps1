[CmdletBinding()]
param(
    [string]$ServerDir = "C:\GModServer",
    [string]$Map = "gm_construct",
    [int]$MaxPlayers = 20,
    [int]$Port = 27015,
    [string]$WorkshopCollection = "YOUR_WORKSHOP_COLLECTION_ID"
)

$ErrorActionPreference = "Stop"
$srcds = Join-Path $ServerDir "srcds.exe"

if (-not (Test-Path $srcds)) {
    throw "srcds.exe not found. Run scripts\install-server.ps1 first."
}

if ($WorkshopCollection -eq "YOUR_WORKSHOP_COLLECTION_ID") {
    Write-Warning "Workshop collection ID is still a placeholder. Edit this script before production use."
}

$serverArgs = @(
    "-console",
    "-game", "garrysmod",
    "-port", "$Port",
    "+maxplayers", "$MaxPlayers",
    "+gamemode", "sandbox",
    "+map", $Map
)

if ($WorkshopCollection -match '^\d+$') {
    $serverArgs += @("+host_workshop_collection", $WorkshopCollection)
}

$gslt = $env:GSLT
if (-not [string]::IsNullOrWhiteSpace($gslt)) {
    $serverArgs += @("+sv_setsteamaccount", $gslt)
} else {
    Write-Warning "GSLT environment variable is not set. Server may not appear publicly in the server browser."
}

Write-Host "Starting GMod: map=$Map players=$MaxPlayers port=$Port"
Start-Process -FilePath $srcds -ArgumentList $serverArgs -WorkingDirectory $ServerDir
Write-Host "Server process launched. Check the server console/logs."
