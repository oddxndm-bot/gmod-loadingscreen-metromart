$ErrorActionPreference = "Continue"
$processes = Get-Process -Name "srcds" -ErrorAction SilentlyContinue
if ($processes) {
    $processes | Stop-Process
    Write-Host "GMod server process stopped."
} else {
    Write-Host "No srcds process is running."
}
