# ========================
# FastClaude for PowerShell
# Multi-repo quick launcher for Claude Code
# ========================

$script:ConfigPath = "$env:APPDATA\fastclaude\projects.json"

# ====================
# Helper Functions
# ====================

function Initialize-ConfigFile {
    $configDir = Split-Path -Parent $script:ConfigPath
    if (!(Test-Path $configDir)) {
        New-Item -ItemType Directory -Path $configDir -Force | Out-Null
    }

    if (!(Test-Path $script:ConfigPath)) {
        $defaultConfig = @{
            projects = @()
        }
        $defaultConfig | ConvertTo-Json -Depth 10 | Set-Content $script:ConfigPath -Encoding UTF8
        Write-Host "[OK] Created config file: $script:ConfigPath" -ForegroundColor Green
    }
}

function Get-FastClaudeConfig {
    if (!(Test-Path $script:ConfigPath)) {
        return $null
    }

    try {
        $data = Get-Content $script:ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
        return $data
    } catch {
        Write-Warning "[WARNING] Config file format error: $script:ConfigPath"
        Write-Warning "Error details: $($_.Exception.Message)"
        return $null
    }
}

function Save-FastClaudeConfig {
    param(
        [Parameter(Mandatory=$true)]
        $Config
    )

    try {
        $Config | ConvertTo-Json -Depth 10 | Set-Content $script:ConfigPath -Encoding UTF8
        return $true
    } catch {
        Write-Error "Failed to save config: $($_.Exception.Message)"
        return $false
    }
}

function Get-FastClaudeProjects {
    $config = Get-FastClaudeConfig
    if ($null -eq $config -or $null -eq $config.projects) {
        return @()
    }

    return $config.projects | ForEach-Object { $_.name }
}

# ====================
# Main Command
# ====================

function fastclaude {
    param(
        [Parameter(Position=0)]
        [string]$ProjectName,

        [Parameter(Position=1)]
        [string]$Arg1,

        [Parameter(Position=2)]
        [string]$Arg2,

        [switch]$List,

        [Alias('y')]
        [switch]$Yolo
    )

    $showList = $List

    # --list command
    if ($showList -or $ProjectName -eq '--list' -or $ProjectName -eq '-l') {
        Show-ProjectList
        return
    }

    # add command
    if ($ProjectName -eq 'add') {
        if ([string]::IsNullOrWhiteSpace($Arg1)) {
            Write-Host "[ERROR] Usage: fcl add PROJECT_NAME PROJECT_PATH" -ForegroundColor Red
            Write-Host "Example: fcl add my-app D:\work\my-app" -ForegroundColor Yellow
            return
        }

        $name = $Arg1
        $path = if ([string]::IsNullOrWhiteSpace($Arg2)) { (Get-Location).Path } else { $Arg2 }

        Add-Project -Name $name -Path $path
        return
    }

    # remove command
    if ($ProjectName -eq 'remove') {
        if ([string]::IsNullOrWhiteSpace($Arg1)) {
            Write-Host "[ERROR] Usage: fcl remove PROJECT_NAME" -ForegroundColor Red
            Write-Host "Example: fcl remove my-app" -ForegroundColor Yellow
            return
        }

        Remove-Project -Name $Arg1
        return
    }

    # main: switch to project and launch Claude Code
    if ([string]::IsNullOrWhiteSpace($ProjectName)) {
        Show-Usage
        return
    }

    Switch-ToProject -Name $ProjectName -Yolo:$Yolo
}

# ====================
# Implementation Functions
# ====================

function Show-Usage {
    Write-Host ""
    Write-Host "FastClaude - Multi-repo quick launcher for Claude Code" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Usage:" -ForegroundColor Yellow
    Write-Host "  fcl PROJECT_NAME             Switch to project and launch Claude Code"
    Write-Host "  fcl PROJECT_NAME --yolo      Launch with --dangerously-skip-permissions"
    Write-Host "  fcl --list, fcl -l           List all configured projects"
    Write-Host "  fcl add NAME PATH            Add new project (PATH optional, defaults to current dir)"
    Write-Host "  fcl remove NAME              Remove project from config"
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor Yellow
    Write-Host "  fcl user-service             # Launch user-service project"
    Write-Host "  fcl user-service --yolo      # Launch with YOLO mode (skip permissions)"
    Write-Host "  fcl user-service -y          # Same as above (short form)"
    Write-Host "  fcl add my-app D:\work\my-app  # Add project"
    Write-Host "  fcl remove my-app            # Remove project"
    Write-Host ""
}

function Show-ProjectList {
    Initialize-ConfigFile

    $config = Get-FastClaudeConfig
    if ($null -eq $config) {
        Write-Host "[ERROR] Cannot read config file" -ForegroundColor Red
        return
    }

    if ($null -eq $config.projects -or $config.projects.Count -eq 0) {
        Write-Host "[INFO] No projects configured yet" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Add a project using:" -ForegroundColor Cyan
        Write-Host "  fcl add PROJECT_NAME PROJECT_PATH"
        Write-Host ""
        Write-Host "Example:"
        Write-Host "  fcl add my-app D:\work\my-app"
        return
    }

    Write-Host ""
    Write-Host "Configured Projects:" -ForegroundColor Cyan
    Write-Host ""

    foreach ($project in $config.projects) {
        $exists = Test-Path $project.path
        $status = if ($exists) { "[OK]" } else { "[NOT FOUND]" }
        $statusColor = if ($exists) { "Green" } else { "Red" }

        Write-Host "  " -NoNewline
        Write-Host $status -ForegroundColor $statusColor -NoNewline
        Write-Host " $($project.name.PadRight(25))" -NoNewline
        Write-Host " -> " -ForegroundColor DarkGray -NoNewline
        Write-Host $project.path -ForegroundColor Gray
    }

    Write-Host ""
}

function Add-Project {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Name,

        [Parameter(Mandatory=$true)]
        [string]$Path
    )

    # Validate project name
    if ($Name -match '\s') {
        Write-Host "[ERROR] Project name cannot contain spaces" -ForegroundColor Red
        return
    }

    # Normalize path
    $Path = $Path.Trim()
    if (!(Test-Path $Path)) {
        Write-Host "[WARNING] Path does not exist: $Path" -ForegroundColor Yellow
        $confirm = Read-Host "Add this project anyway? (y/N)"
        if ($confirm -ne 'y' -and $confirm -ne 'Y') {
            Write-Host "Cancelled" -ForegroundColor Gray
            return
        }
    }

    # Convert to absolute path
    try {
        $Path = (Resolve-Path $Path -ErrorAction Stop).Path
    } catch {
        $Path = [System.IO.Path]::GetFullPath($Path)
    }

    Initialize-ConfigFile

    $config = Get-FastClaudeConfig
    if ($null -eq $config) {
        Write-Host "[ERROR] Cannot read config file" -ForegroundColor Red
        return
    }

    # Check if project name already exists
    $existing = $config.projects | Where-Object { $_.name -eq $Name }
    if ($existing) {
        Write-Host "[ERROR] Project already exists: $Name" -ForegroundColor Red
        Write-Host "   Current path: $($existing.path)" -ForegroundColor Gray
        Write-Host ""
        $confirm = Read-Host "Update to new path? (y/N)"
        if ($confirm -ne 'y' -and $confirm -ne 'Y') {
            Write-Host "Cancelled" -ForegroundColor Gray
            return
        }

        # Update existing project
        $existing.path = $Path
        if (Save-FastClaudeConfig -Config $config) {
            Write-Host "[OK] Updated project: $Name -> $Path" -ForegroundColor Green
        }
        return
    }

    # Add new project
    $newProject = [PSCustomObject]@{
        name = $Name
        path = $Path
    }

    $config.projects += $newProject

    if (Save-FastClaudeConfig -Config $config) {
        Write-Host "[OK] Added project: $Name -> $Path" -ForegroundColor Green
    }
}

function Remove-Project {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Name
    )

    Initialize-ConfigFile

    $config = Get-FastClaudeConfig
    if ($null -eq $config) {
        Write-Host "[ERROR] Cannot read config file" -ForegroundColor Red
        return
    }

    $existing = $config.projects | Where-Object { $_.name -eq $Name }
    if (!$existing) {
        Write-Host "[ERROR] Project not found: $Name" -ForegroundColor Red
        Write-Host ""
        Write-Host "Use 'fcl --list' to see all projects" -ForegroundColor Yellow
        return
    }

    Write-Host "About to remove project:" -ForegroundColor Yellow
    Write-Host "  Name: $Name"
    Write-Host "  Path: $($existing.path)"
    Write-Host ""
    $confirm = Read-Host "Confirm deletion? (y/N)"

    if ($confirm -ne 'y' -and $confirm -ne 'Y') {
        Write-Host "Cancelled" -ForegroundColor Gray
        return
    }

    $config.projects = $config.projects | Where-Object { $_.name -ne $Name }

    if (Save-FastClaudeConfig -Config $config) {
        Write-Host "[OK] Removed project: $Name" -ForegroundColor Green
    }
}

function Switch-ToProject {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Name,

        [switch]$Yolo
    )

    $config = Get-FastClaudeConfig
    if ($null -eq $config) {
        Write-Host "[ERROR] Config file not found or invalid format" -ForegroundColor Red
        Write-Host "Use 'fcl add NAME PATH' to add a project" -ForegroundColor Yellow
        return
    }

    $project = $config.projects | Where-Object { $_.name -eq $Name }
    if (!$project) {
        Write-Host "[ERROR] Project not found: $Name" -ForegroundColor Red
        Write-Host ""
        Write-Host "Available projects:" -ForegroundColor Yellow
        foreach ($p in $config.projects) {
            Write-Host "  - $($p.name)" -ForegroundColor Cyan
        }
        Write-Host ""
        Write-Host "Or use 'fcl --list' for detailed view" -ForegroundColor Gray
        return
    }

    if (!(Test-Path $project.path)) {
        Write-Host "[ERROR] Project path does not exist: $($project.path)" -ForegroundColor Red
        Write-Host ""
        Write-Host "Hint: Update the path using these commands" -ForegroundColor Yellow
        Write-Host "  fcl remove $Name"
        Write-Host "  fcl add $Name NEW_PATH"
        return
    }

    Write-Host "Launching project: $Name" -ForegroundColor Cyan
    Write-Host "Directory: $($project.path)" -ForegroundColor Gray

    if ($Yolo) {
        Write-Host "Mode: YOLO (skipping permissions)" -ForegroundColor Yellow
    }

    Write-Host ""

    Set-Location $project.path

    # Check if claude command exists
    $claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
    if (!$claudeCmd) {
        Write-Host "[WARNING] 'claude' command not found" -ForegroundColor Yellow
        Write-Host "Please ensure Claude Code is properly installed" -ForegroundColor Yellow
        return
    }

    # Launch with or without YOLO mode
    if ($Yolo) {
        & claude --dangerously-skip-permissions code
    } else {
        & claude code
    }
}

# ====================
# Create Alias
# ====================

Set-Alias -Name fcl -Value fastclaude

# ====================
# Tab Completion
# ====================

$script:FastClaudeCompleter = {
    param($wordToComplete, $commandAst, $cursorPosition)

    # Parse arguments
    $args = @()
    if ($commandAst -is [System.Management.Automation.Language.CommandAst]) {
        foreach ($elem in $commandAst.CommandElements | Select-Object -Skip 1) {
            if ($elem -is [System.Management.Automation.Language.StringConstantExpressionAst]) {
                $args += $elem.Value
            }
        }
    }

    $position = $args.Count

    # First argument completion
    if ($position -eq 0 -or ($position -eq 1 -and $wordToComplete)) {
        # Subcommand completion
        $subCommands = @('add', 'remove', '--list', '-l')
        $subCommandMatches = $subCommands | Where-Object { $_ -like "*$wordToComplete*" } | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
        }

        # Project name completion
        $projects = Get-FastClaudeProjects
        $projectMatches = $projects | Where-Object { $_ -like "*$wordToComplete*" } | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', "Project: $_")
        }

        # Return combined results
        $subCommandMatches + $projectMatches
        return
    }

    # Path completion for 'add' command
    if ($args.Count -ge 1 -and $args[0] -eq 'add') {
        if ($position -eq 2) {
            $paths = Get-ChildItem -Path . -Directory -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -like "*$wordToComplete*" } |
                ForEach-Object {
                    [System.Management.Automation.CompletionResult]::new(
                        $_.FullName,
                        $_.Name,
                        'ParameterValue',
                        $_.FullName
                    )
                }
            return $paths
        }
    }

    # Project name completion for 'remove' command
    if ($args.Count -ge 1 -and $args[0] -eq 'remove') {
        if ($position -eq 1 -or ($position -eq 2 -and $wordToComplete)) {
            $projects = Get-FastClaudeProjects
            $projects | Where-Object { $_ -like "*$wordToComplete*" } | ForEach-Object {
                [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', "Remove: $_")
            }
            return
        }
    }
}

Register-ArgumentCompleter -CommandName 'fastclaude', 'fcl' -ScriptBlock $script:FastClaudeCompleter

# ====================
# Initialization Message
# ====================

Write-Host "[OK] FastClaude loaded successfully" -ForegroundColor Green
Write-Host "     Use 'fcl --list' to view all projects" -ForegroundColor Gray
Write-Host "     Use 'fcl PROJECT_NAME' to launch" -ForegroundColor Gray
