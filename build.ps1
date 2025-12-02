################################################################################
# RH850F1KMS-1 Build Script
# Target: RH850F1KMS-1
# Toolchain: Renesas CC-RH V2.07.00
# Description: PowerShell build script for RH850 project
################################################################################

# Build configuration
$ErrorActionPreference = "Stop"
$PROJECT_NAME = "rh850_app"
$BUILD_DIR = "build"
$OUTPUT_DIR = "output"

# Toolchain paths
$CCRH_ROOT = "C:\Program Files (x86)\Renesas Electronics\CS+\CC\CC-RH\V2.07.00"
$CC = "$CCRH_ROOT\bin\ccrh.exe"
$AS = "$CCRH_ROOT\bin\asrh.exe"
$LD = "$CCRH_ROOT\bin\rlink.exe"
$OBJCOPY = "$CCRH_ROOT\bin\rh850_objcopy.exe"

# Compiler flags
$CFLAGS = @(
    "-Xcpu=g3kh",
    "-Osize",
    "-g",
    "-c",
    "-lang=c99"
)

# Assembler flags
$ASFLAGS = @(
    "-Xcpu=g3kh",
    "-g"
)

# Source files
$C_SOURCES = @(
    "system_rh850f1kms1.c",
    "main.c"
)

$ASM_SOURCES = @(
    "startup_rh850f1kms1.asm"
)

# Linker flags
$LDFLAGS = @(
    "-output=$OUTPUT_DIR/$PROJECT_NAME.abs",
    "-map=$OUTPUT_DIR/$PROJECT_NAME.map",
    "-list=$OUTPUT_DIR/$PROJECT_NAME.lst"
)

# Linker directive file
$LINKER_SCRIPT = "linker_rh850f1kms1.sub"

################################################################################
# Functions
################################################################################

function Write-Status {
    param([string]$Message)
    Write-Host "[BUILD] $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Error-Custom {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Check-Toolchain {
    Write-Status "Checking toolchain..."

    if (-not (Test-Path $CC)) {
        Write-Error-Custom "Compiler not found: $CC"
        Write-Host "Please install Renesas CS+ or update CCRH_ROOT path" -ForegroundColor Yellow
        exit 1
    }

    if (-not (Test-Path $AS)) {
        Write-Error-Custom "Assembler not found: $AS"
        exit 1
    }

    if (-not (Test-Path $LD)) {
        Write-Error-Custom "Linker not found: $LD"
        exit 1
    }

    Write-Success "Toolchain found"
}

function Create-Directories {
    Write-Status "Creating build directories..."

    if (-not (Test-Path $BUILD_DIR)) {
        New-Item -ItemType Directory -Path $BUILD_DIR | Out-Null
    }

    if (-not (Test-Path $OUTPUT_DIR)) {
        New-Item -ItemType Directory -Path $OUTPUT_DIR | Out-Null
    }

    Write-Success "Directories created"
}

function Compile-C-Sources {
    Write-Status "Compiling C sources..."

    $objects = @()

    foreach ($src in $C_SOURCES) {
        if (-not (Test-Path $src)) {
            Write-Error-Custom "Source file not found: $src"
            exit 1
        }

        $obj_name = "$([System.IO.Path]::GetFileNameWithoutExtension($src)).obj"
        $obj = "$BUILD_DIR\$obj_name"
        $objects += $obj

        Write-Host "  Compiling: $src -> $obj"

        $args = $CFLAGS + @("-Xobj_path=$BUILD_DIR", $src)
        & $CC $args

        if ($LASTEXITCODE -ne 0) {
            Write-Error-Custom "Compilation failed: $src"
            exit 1
        }
    }

    Write-Success "C compilation completed"
    return $objects
}

function Assemble-Sources {
    Write-Status "Assembling sources..."

    $objects = @()

    foreach ($src in $ASM_SOURCES) {
        if (-not (Test-Path $src)) {
            Write-Error-Custom "Assembly file not found: $src"
            exit 1
        }

        $obj_name = "$([System.IO.Path]::GetFileNameWithoutExtension($src)).obj"
        $obj = "$BUILD_DIR\$obj_name"
        $objects += $obj

        Write-Host "  Assembling: $src -> $obj"

        $args = $ASFLAGS + @("-Xobj_path=$BUILD_DIR", $src)
        & $AS $args

        if ($LASTEXITCODE -ne 0) {
            Write-Error-Custom "Assembly failed: $src"
            exit 1
        }
    }

    Write-Success "Assembly completed"
    return $objects
}

function Link-Objects {
    param([array]$Objects)

    Write-Status "Linking objects..."

    if (-not (Test-Path $LINKER_SCRIPT)) {
        Write-Error-Custom "Linker script not found: $LINKER_SCRIPT"
        exit 1
    }

    # Pass directive file as subcommand
    $args = $LDFLAGS + @("-subcommand=$LINKER_SCRIPT") + $Objects
    Write-Host "Linker command: $LD $args" -ForegroundColor Yellow
    & $LD $args

    if ($LASTEXITCODE -ne 0) {
        Write-Error-Custom "Linking failed"
        exit 1
    }

    Write-Success "Linking completed"
}

function Generate-Hex {
    Write-Status "Generating HEX file..."

    $abs_file = "$OUTPUT_DIR\$PROJECT_NAME.abs"
    $hex_file = "$OUTPUT_DIR\$PROJECT_NAME.hex"

    # Method 1: Try rh850_objcopy (GNU-based)
    if (Test-Path $OBJCOPY) {
        & $OBJCOPY -O ihex $abs_file $hex_file
        if ($LASTEXITCODE -eq 0) {
            Write-Success "HEX file generated (objcopy): $hex_file"
            return
        }
    }

    # Method 2: Try rlink (Renesas Linker as Converter)
    # rlink input.abs -form=hexadecimal -output=output.hex
    if (Test-Path $LD) {
        Write-Host "  Using rlink for HEX conversion..."
        $args = @("$abs_file", "-form=hexadecimal", "-output=$hex_file")
        & $LD $args

        if ($LASTEXITCODE -eq 0) {
            Write-Success "HEX file generated (rlink): $hex_file"
            return
        }
    }

    Write-Host "[WARNING] HEX file generation failed." -ForegroundColor Yellow
}

function Show-Build-Info {
    Write-Status "Build information:"

    $abs_file = "$OUTPUT_DIR\$PROJECT_NAME.abs"
    $hex_file = "$OUTPUT_DIR\$PROJECT_NAME.hex"

    if (Test-Path $abs_file) {
        $size = (Get-Item $abs_file).Length
        Write-Host "  ABS file: $abs_file ($size bytes)"
    }

    if (Test-Path $hex_file) {
        $size = (Get-Item $hex_file).Length
        Write-Host "  HEX file: $hex_file ($size bytes)"
    }
}

function Clean-Build {
    Write-Status "Cleaning build artifacts..."

    if (Test-Path $BUILD_DIR) {
        Remove-Item -Recurse -Force $BUILD_DIR
    }

    if (Test-Path $OUTPUT_DIR) {
        Remove-Item -Recurse -Force $OUTPUT_DIR
    }

    Write-Success "Clean completed"
}

################################################################################
# Main Build Process
################################################################################

function Main {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host " RH850F1KMS-1 Build Script" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    # Handle command line arguments
    if ($args.Count -gt 0 -and $args[0] -eq "clean") {
        Clean-Build
        return
    }

    # Build process
    Check-Toolchain
    Create-Directories

    $c_objects = Compile-C-Sources
    $asm_objects = Assemble-Sources

    $all_objects = $c_objects + $asm_objects

    Link-Objects -Objects $all_objects
    Generate-Hex

    Write-Host ""
    Show-Build-Info
    Write-Host ""
    Write-Success "Build completed successfully!"
    Write-Host ""
}

# Run main
Main @args
