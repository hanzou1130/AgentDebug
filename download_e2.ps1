################################################################################
# RH850 E2 Emulator Download Script
# Description: Download program to RH850 via E2 emulator using CS+ debugger
################################################################################

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " RH850 E2 Emulator Download" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Files
$ABS_FILE = "$PSScriptRoot\output\rh850_app.abs"
$HEX_FILE = "$PSScriptRoot\output\rh850_app.hex"

# Check files
if (-not (Test-Path $ABS_FILE)) {
	Write-Host "[ERROR] ABS file not found: $ABS_FILE" -ForegroundColor Red
	Write-Host "Please run .\build.ps1 first" -ForegroundColor Yellow
	exit 1
}

Write-Host "[INFO] Debug file (ABS): $ABS_FILE" -ForegroundColor Green
if (Test-Path $HEX_FILE) {
	Write-Host "[INFO] Flash file (HEX): $HEX_FILE" -ForegroundColor Green
}
else {
	Write-Host "[WARNING] HEX file not found. Only debugging is possible." -ForegroundColor Yellow
}
Write-Host ""

# CS+ debugger path
$CSPLUS_PATH = "C:\Program Files (x86)\Renesas Electronics\CS+\CC"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Download & Debug Options" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Option 1: Debug with CS+ (Recommended)" -ForegroundColor Yellow
Write-Host "  1. Launch CS+ IDE"
Write-Host "  2. Open your RH850 project"
Write-Host "  3. Select 'E2 Emulator' as the debug tool"
Write-Host "  4. Download Module: Select '$ABS_FILE'"
Write-Host "  5. Connect E2 Emulator to PC and Target"
Write-Host "  6. Power ON the target"
Write-Host "  7. Click 'Download' (or press F5)"
Write-Host ""

Write-Host "Option 2: Flash with Renesas Flash Programmer" -ForegroundColor Yellow
Write-Host "  1. Launch Renesas Flash Programmer"
Write-Host "  2. Create new workspace for RH850F1KMS-1"
Write-Host "  3. Connect E2 Emulator"
Write-Host "  4. Select file: '$HEX_FILE'"
Write-Host "  5. Click 'Start' to flash"
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Debug Connection Check" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "[CHECK] Please verify:" -ForegroundColor Yellow
Write-Host "  ✓ E2 emulator is connected to PC (USB)"
Write-Host "  ✓ E2 emulator is connected to target board"
Write-Host "  ✓ Target board power is ON"
Write-Host "  ✓ Target device is RH850F1KMS-1"
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Ready for Download" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "[SUCCESS] Files are ready for download" -ForegroundColor Green
Write-Host ""
Write-Host "Launching CS+..." -ForegroundColor Yellow
# $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
Start-Sleep -Seconds 2

# Try to launch CS+
if (Test-Path "$CSPLUS_PATH\CubeSuite+.exe") {
	Write-Host "[INFO] Launching CS+..." -ForegroundColor Cyan
	Start-Process "$CSPLUS_PATH\CubeSuite+.exe" -ArgumentList "$PSScriptRoot\rh850_app.mtpj"
}
else {
	Write-Host "[WARNING] CS+ executable not found at default path" -ForegroundColor Yellow
	Write-Host "Please launch CS+ manually" -ForegroundColor Yellow
}
