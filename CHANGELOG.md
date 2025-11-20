# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-11-19

### Added

- **Core Features**
  - `fcl <project-name>` - Switch to project directory and launch Claude Code
  - `fcl --list` / `fcl -l` - List all configured projects with path validation
  - `fcl add <name> <path>` - Add new project to configuration
  - `fcl remove <name>` - Remove project from configuration
  - `fcl <project> --yolo` / `-y` - Launch with `--dangerously-skip-permissions` flag

- **Tab Completion**
  - Project name completion with fuzzy matching
  - Subcommand completion (add, remove, --list)
  - Path completion for `add` command
  - Support for PowerShell, Bash, and Zsh

- **Cross-Platform Support**
  - Windows: PowerShell 5.1+ script (`fastclaude.ps1`)
  - Linux/macOS: Bash/Zsh script (`fastclaude.sh`)
  - One-click installers for all platforms

- **User Experience**
  - Colored terminal output
  - Path existence validation
  - Duplicate project name detection
  - Friendly error messages and hints

- **Documentation**
  - README.md - Project homepage
  - INSTALL.md - Detailed installation guide
  - FASTCLAUDE_README.md - Complete user manual
  - PLATFORM_GUIDE.md - Cross-platform usage guide
  - CONTRIBUTING.md - Contribution guidelines

### Configuration

- **Windows**: `%APPDATA%\fastclaude\projects.json`
- **Linux/macOS**: `~/.config/fastclaude/projects.json`

---

## [Unreleased]

### Planned Features

- `fcl --recent` - Show recently used projects
- `fcl add <name> --cmd <command>` - Custom startup command
- Project groups/tags support
- Homebrew formula for macOS
- Scoop manifest for Windows
- Fish shell support

---

## Version History

- **1.0.0** (2024-11-19) - Initial release with full cross-platform support

---

## How to Update

### Windows
```powershell
# Re-run the installer
.\install.ps1
```

### Linux/macOS
```bash
# Re-run the installer
./install.sh
```

Your project configurations will be preserved during updates.
