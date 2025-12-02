################################################################################
# RH850 Flash Script using Renesas Flash Programmer CLI
################################################################################

$RFP_CLI_PATH = "C:\Program Files (x86)\Renesas Electronics\Programming Tools\Renesas Flash Programmer V3.19\rfp-cli.exe"
$HEX_FILE = "$PSScriptRoot\output\rh850_app.hex"
$DEVICE = "RH850"
$TOOL = "E2"

# Search for RFP CLI if specific version not found
if (-not (Test-Path $RFP_CLI_PATH)) {
	Write-Host "Searching for rfp-cli.exe..." -ForegroundColor Cyan
	$found = Get-ChildItem "C:\Program Files (x86)\Renesas Electronics\Programming Tools" -Recurse -Filter "rfp-cli.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
	if ($found) {
		$RFP_CLI_PATH = $found
		Write-Host "Found RFP CLI: $RFP_CLI_PATH" -ForegroundColor Green
	}
 else {
		Write-Host "[ERROR] Renesas Flash Programmer CLI (rfp-cli.exe) not found." -ForegroundColor Red
		exit 1
	}
}

if (-not (Test-Path $HEX_FILE)) {
	Write-Host "[ERROR] HEX file not found: $HEX_FILE" -ForegroundColor Red
	Write-Host "Please run .\build.ps1 first." -ForegroundColor Yellow
	exit 1
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Flashing RH850F1KMS-1" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Device: $DEVICE"
Write-Host "Tool:   $TOOL"
Write-Host "File:   $HEX_FILE"
Write-Host ""

# Construct command
# Syntax: rfp-cli -device <device> -tool <tool> <file> [options]
# -auto: Erase, Program, Verify
# -tool: e2 (lowercase based on -lt output)
# Device: Try specific first, or generic RH850 if needed.
# Note: CLI usually takes file as positional arg.

$TOOL_ID = "e2" # From -lt output

# Add power supply option (5.0V) and Main Clock (20MHz) and Run after flash
# Add -nocheck-range to ignore RAM sections in HEX file
$command = "& `"$RFP_CLI_PATH`" -device `"$DEVICE`" -tool $TOOL_ID -vo 5.0 -osc 20.0 `"$HEX_FILE`" -auto -run -nocheck-range"

Write-Host "Executing: $command" -ForegroundColor DarkGray
Invoke-Expression $command

if ($LASTEXITCODE -eq 0) {
	Write-Host ""
	Write-Host "[SUCCESS] Flashing completed successfully!" -ForegroundColor Green
}
else {
	Write-Host ""
	Write-Host "[ERROR] Flashing failed with exit code $LASTEXITCODE" -ForegroundColor Red
}
