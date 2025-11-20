# ========================
# FastClaude Installer
# One-click installation script
# ========================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  FastClaude Installer" -ForegroundColor Cyan
Write-Host "  Multi-repo quick launcher for Claude Code" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get script directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceScript = Join-Path $ScriptDir "fastclaude.ps1"

# Check if source script exists
if (!(Test-Path $SourceScript)) {
    Write-Host "[ERROR] Cannot find fastclaude.ps1 in the same directory" -ForegroundColor Red
    Write-Host "Please make sure install.ps1 and fastclaude.ps1 are in the same folder" -ForegroundColor Yellow
    pause
    exit 1
}

# Installation target directory
$InstallDir = "$env:USERPROFILE\.fastclaude"
$TargetScript = Join-Path $InstallDir "fastclaude.ps1"

Write-Host "[1/4] Checking installation directory..." -ForegroundColor Yellow

# Create installation directory if not exists
if (!(Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    Write-Host "      Created: $InstallDir" -ForegroundColor Green
} else {
    Write-Host "      Directory exists: $InstallDir" -ForegroundColor Green
}

Write-Host ""
Write-Host "[2/4] Copying fastclaude.ps1..." -ForegroundColor Yellow

# Copy script to installation directory
Copy-Item $SourceScript $TargetScript -Force
Write-Host "      Copied to: $TargetScript" -ForegroundColor Green

Write-Host ""
Write-Host "[3/4] Configuring PowerShell Profile..." -ForegroundColor Yellow

# Check if Profile exists
if (!(Test-Path $PROFILE)) {
    Write-Host "      Profile not found, creating..." -ForegroundColor Yellow
    New-Item -Path $PROFILE -Type File -Force | Out-Null
    Write-Host "      Created: $PROFILE" -ForegroundColor Green
}

# Check if already installed
$ProfileContent = Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue
$LoadLine = '. "$env:USERPROFILE\.fastclaude\fastclaude.ps1"'

if ($ProfileContent -and $ProfileContent -match [regex]::Escape('fastclaude.ps1')) {
    Write-Host "      FastClaude is already configured in Profile" -ForegroundColor Yellow
    Write-Host "      Updating configuration..." -ForegroundColor Yellow

    # Remove old configurations
    $lines = Get-Content $PROFILE
    $newLines = $lines | Where-Object {
        $_ -notmatch 'fastclaude' -and
        $_ -notmatch 'FastClaude' -and
        $_ -notmatch '多仓库快速启动'
    }

    # Add new configuration
    $newLines += ""
    $newLines += "# FastClaude - Multi-repo quick launcher for Claude Code"
    $newLines += $LoadLine

    $newLines | Set-Content $PROFILE -Encoding UTF8
    Write-Host "      Updated Profile configuration" -ForegroundColor Green
} else {
    # Add to Profile
    Add-Content $PROFILE -Value "" -Encoding UTF8
    Add-Content $PROFILE -Value "# FastClaude - Multi-repo quick launcher for Claude Code" -Encoding UTF8
    Add-Content $PROFILE -Value $LoadLine -Encoding UTF8
    Write-Host "      Added to Profile: $PROFILE" -ForegroundColor Green
}

Write-Host ""
Write-Host "[4/4] Checking PowerShell execution policy..." -ForegroundColor Yellow

$ExecutionPolicy = Get-ExecutionPolicy -Scope CurrentUser
if ($ExecutionPolicy -eq 'Restricted' -or $ExecutionPolicy -eq 'Undefined') {
    Write-Host "      Current policy: $ExecutionPolicy" -ForegroundColor Yellow
    Write-Host "      Setting execution policy to RemoteSigned..." -ForegroundColor Yellow

    try {
        Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
        Write-Host "      Execution policy updated successfully" -ForegroundColor Green
    } catch {
        Write-Host "      [WARNING] Failed to set execution policy automatically" -ForegroundColor Yellow
        Write-Host "      Please run this command manually:" -ForegroundColor Yellow
        Write-Host "      Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor Cyan
    }
} else {
    Write-Host "      Execution policy is already set: $ExecutionPolicy" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Installation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Close this PowerShell window and open a new one" -ForegroundColor Yellow
Write-Host "   (or run: . `$PROFILE)" -ForegroundColor Gray
Write-Host ""
Write-Host "2. You should see:" -ForegroundColor Yellow
Write-Host "   [OK] FastClaude loaded successfully" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Try these commands:" -ForegroundColor Yellow
Write-Host "   fcl --list              # List all projects" -ForegroundColor Gray
Write-Host "   fcl add my-app PATH     # Add a project" -ForegroundColor Gray
Write-Host "   fcl my-app              # Launch project" -ForegroundColor Gray
Write-Host "   fcl my-app --yolo       # Launch with YOLO mode" -ForegroundColor Gray
Write-Host ""
Write-Host "For more help, see FASTCLAUDE_README.md" -ForegroundColor Cyan
Write-Host ""

pause
