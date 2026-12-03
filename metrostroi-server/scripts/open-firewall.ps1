# Run PowerShell as Administrator.
New-NetFirewallRule `
    -DisplayName "Garry's Mod Dedicated Server UDP 27015" `
    -Direction Inbound `
    -Protocol UDP `
    -LocalPort 27015 `
    -Action Allow `
    -Profile Any `
    -ErrorAction SilentlyContinue | Out-Null

Write-Host "Windows Firewall rule added for UDP 27015."
Write-Warning "Also allow UDP 27015 in your VPS provider's network firewall/security group."
