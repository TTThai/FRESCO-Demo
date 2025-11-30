# FRESCO Demo - Enable Windows Features for Docker
# This script enables the required Windows features for Docker Desktop
# MUST BE RUN AS ADMINISTRATOR

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "FRESCO Demo - Windows Features Setup" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check if running as administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host ""
    Write-Host "To run as Administrator:" -ForegroundColor Yellow
    Write-Host "1. Right-click on PowerShell" -ForegroundColor Yellow
    Write-Host "2. Select 'Run as Administrator'" -ForegroundColor Yellow
    Write-Host "3. Navigate to this directory and run the script again" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Or run this command in an Administrator PowerShell:" -ForegroundColor Yellow
    Write-Host "  Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform" -ForegroundColor White
    Write-Host "  Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux" -ForegroundColor White
    Write-Host ""
    exit 1
}

Write-Host "✓ Running as Administrator" -ForegroundColor Green
Write-Host ""

# Check current status
Write-Host "Checking current feature status..." -ForegroundColor Yellow
$vmPlatform = Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
$wsl = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux

Write-Host ""
Write-Host "Current Status:" -ForegroundColor Cyan
Write-Host "  Virtual Machine Platform: $($vmPlatform.State)" -ForegroundColor $(if ($vmPlatform.State -eq "Enabled") { "Green" } else { "Yellow" })
Write-Host "  Windows Subsystem for Linux: $($wsl.State)" -ForegroundColor $(if ($wsl.State -eq "Enabled") { "Green" } else { "Yellow" })
Write-Host ""

# Enable Virtual Machine Platform
if ($vmPlatform.State -ne "Enabled") {
    Write-Host "Enabling Virtual Machine Platform..." -ForegroundColor Yellow
    Write-Host "This may take 1-2 minutes..." -ForegroundColor Yellow
    try {
        Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart
        Write-Host "✓ Virtual Machine Platform enabled successfully" -ForegroundColor Green
    } catch {
        Write-Host "✗ Error enabling Virtual Machine Platform: $_" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "✓ Virtual Machine Platform is already enabled" -ForegroundColor Green
}

Write-Host ""

# Enable WSL
if ($wsl.State -ne "Enabled") {
    Write-Host "Enabling Windows Subsystem for Linux..." -ForegroundColor Yellow
    Write-Host "This may take 1-2 minutes..." -ForegroundColor Yellow
    try {
        Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -NoRestart
        Write-Host "✓ Windows Subsystem for Linux enabled successfully" -ForegroundColor Green
    } catch {
        Write-Host "✗ Error enabling WSL: $_" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "✓ Windows Subsystem for Linux is already enabled" -ForegroundColor Green
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANT: You must restart your computer for changes to take effect!" -ForegroundColor Yellow
Write-Host ""
Write-Host "After restarting:" -ForegroundColor Cyan
Write-Host "1. Start Docker Desktop" -ForegroundColor White
Write-Host "2. Wait for it to fully start" -ForegroundColor White
Write-Host "3. Run the demo: cd demos\sum && docker-compose up --build" -ForegroundColor White
Write-Host ""
$restart = Read-Host "Would you like to restart now? (Y/N)"
if ($restart -eq "Y" -or $restart -eq "y") {
    Write-Host "Restarting in 10 seconds... Press Ctrl+C to cancel" -ForegroundColor Yellow
    Start-Sleep -Seconds 10
    Restart-Computer
} else {
    Write-Host "Please restart your computer manually when ready." -ForegroundColor Yellow
}


