# ========================
# FastClaude Uninstaller
# ========================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  FastClaude Uninstaller" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$InstallDir = "$env:USERPROFILE\.fastclaude"

Write-Host "This will remove:" -ForegroundColor Yellow
Write-Host "  1. Installation directory: $InstallDir" -ForegroundColor Gray
Write-Host "  2. Configuration from PowerShell Profile" -ForegroundColor Gray
Write-Host ""
Write-Host "Note: Your project configurations in %APPDATA%\fastclaude will be preserved" -ForegroundColor Cyan
Write-Host ""

$confirm = Read-Host "Continue with uninstallation? (y/N)"

if ($confirm -ne 'y' -and $confirm -ne 'Y') {
    Write-Host "Uninstallation cancelled" -ForegroundColor Gray
    pause
    exit 0
}

Write-Host ""
Write-Host "[1/2] Removing installation directory..." -ForegroundColor Yellow

if (Test-Path $InstallDir) {
    Remove-Item $InstallDir -Recurse -Force
    Write-Host "      Removed: $InstallDir" -ForegroundColor Green
} else {
    Write-Host "      Directory not found (already removed)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "[2/2] Cleaning PowerShell Profile..." -ForegroundColor Yellow

if (Test-Path $PROFILE) {
    $lines = Get-Content $PROFILE
    $newLines = $lines | Where-Object {
        $_ -notmatch 'fastclaude' -and
        $_ -notmatch 'FastClaude' -and
        $_ -notmatch '多仓库快速启动'
    }

    # Remove empty lines at the end
    while ($newLines.Count -gt 0 -and [string]::IsNullOrWhiteSpace($newLines[-1])) {
        $newLines = $newLines[0..($newLines.Count - 2)]
    }

    $newLines | Set-Content $PROFILE -Encoding UTF8
    Write-Host "      Cleaned Profile: $PROFILE" -ForegroundColor Green
} else {
    Write-Host "      Profile not found (nothing to clean)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Uninstallation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Your project configurations are still saved in:" -ForegroundColor Cyan
Write-Host "  $env:APPDATA\fastclaude\projects.json" -ForegroundColor Gray
Write-Host ""
Write-Host "To completely remove all data, delete that folder manually." -ForegroundColor Yellow
Write-Host ""

pause
