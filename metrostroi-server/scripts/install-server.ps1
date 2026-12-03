[CmdletBinding()]
param(
    [string]$SteamCmdDir = "C:\SteamCMD",
    [string]$ServerDir = "C:\GModServer"
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

New-Item -ItemType Directory -Force -Path $SteamCmdDir, $ServerDir | Out-Null
$zip = Join-Path $SteamCmdDir "steamcmd.zip"
$steamCmd = Join-Path $SteamCmdDir "steamcmd.exe"

if (-not (Test-Path $steamCmd)) {
    Write-Host "Downloading SteamCMD..."
    Invoke-WebRequest -Uri "https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip" -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $SteamCmdDir -Force
}

Write-Host "Installing/updating Garry's Mod Dedicated Server (App ID 4020)..."
& $steamCmd +force_install_dir $ServerDir +login anonymous +app_update 4020 validate +quit

if ($LASTEXITCODE -ne 0) {
    throw "SteamCMD failed with exit code $LASTEXITCODE"
}

$cfgDir = Join-Path $ServerDir "garrysmod\cfg"
New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
$repoRoot = Split-Path -Parent $PSScriptRoot
Copy-Item -Path (Join-Path $repoRoot "config\server.cfg") -Destination (Join-Path $cfgDir "server.cfg") -Force

Write-Host "Server files installed to $ServerDir"
