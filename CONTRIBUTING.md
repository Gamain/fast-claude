# Contributing to FastClaude

First off, thank you for considering contributing to FastClaude! 🎉

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the existing issues to avoid duplicates.

When creating a bug report, please include:

- **Clear title** describing the issue
- **Steps to reproduce** the behavior
- **Expected behavior** vs **actual behavior**
- **Environment details**:
  - OS (Windows/Linux/macOS version)
  - Shell (PowerShell/Bash/Zsh version)
  - FastClaude version

### Suggesting Features

Feature suggestions are welcome! Please:

- Check if the feature has already been suggested
- Provide a clear description of the feature
- Explain why this feature would be useful
- Consider how it fits with existing functionality

### Pull Requests

1. **Fork the repo** and create your branch from `main`
2. **Make your changes** following the coding style
3. **Test your changes** on your platform
4. **Update documentation** if needed
5. **Submit a pull request**

## Development Setup

### Windows (PowerShell)

```powershell
# Clone the repo
git clone https://github.com/YOUR_USERNAME/fast-claude.git
cd fast-claude

# Test changes by sourcing the script
. .\fastclaude.ps1

# Test commands
fcl --list
```

### Linux/macOS (Bash/Zsh)

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/fast-claude.git
cd fast-claude

# Make scripts executable
chmod +x *.sh

# Test changes
source ./fastclaude.sh

# Test commands
fcl --list
```

## Coding Guidelines

### PowerShell (fastclaude.ps1)

- Use `PascalCase` for function names
- Use `$camelCase` for variables
- Add help comments for public functions
- Use `Write-Host` with `-ForegroundColor` for colored output
- Test on PowerShell 5.1+

### Bash (fastclaude.sh)

- Use `snake_case` for function names
- Use `UPPER_CASE` for constants
- Add function descriptions in comments
- Use ANSI escape codes for colors (e.g., `\033[32m`)
- Test on Bash 4.0+ and Zsh 5.0+
- Support both with-jq and without-jq scenarios

### General Guidelines

- Keep functions focused and single-purpose
- Add error handling for edge cases
- Maintain backward compatibility
- Update documentation for user-facing changes
- Use English for code comments and messages

## File Structure

```
fast-claude/
├── fastclaude.ps1           # Windows main script
├── fastclaude.sh            # Linux/macOS main script
├── install.ps1              # Windows installer
├── install.sh               # Linux/macOS installer
├── uninstall.ps1            # Windows uninstaller
├── uninstall.sh             # Linux/macOS uninstaller
├── README.md                # Project homepage
├── INSTALL.md               # Installation guide
├── CONTRIBUTING.md          # This file
├── LICENSE                  # MIT License
└── ...
```

## Testing Checklist

Before submitting a PR, please test:

### Core Functionality
- [ ] `fcl --list` works correctly
- [ ] `fcl add <name> <path>` adds project
- [ ] `fcl remove <name>` removes project
- [ ] `fcl <project>` switches and launches Claude
- [ ] `fcl <project> --yolo` works with YOLO mode
- [ ] Tab completion works for project names
- [ ] Tab completion works for subcommands

### Edge Cases
- [ ] Empty config file handling
- [ ] Invalid JSON handling
- [ ] Non-existent path warnings
- [ ] Duplicate project name handling
- [ ] Project name with special characters

### Cross-Platform (if applicable)
- [ ] Windows PowerShell 5.1+
- [ ] Bash 4.0+
- [ ] Zsh 5.0+
- [ ] With and without `jq` (Linux/macOS)

## Commit Messages

Use clear, descriptive commit messages:

```
feat: add --recent flag to show recently used projects
fix: handle spaces in project paths on Windows
docs: update installation guide for macOS
refactor: simplify JSON parsing in bash script
```

Prefixes:
- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `refactor:` - Code refactoring
- `test:` - Adding tests
- `chore:` - Maintenance tasks

## Questions?

Feel free to open an issue with the "question" label if you have any questions about contributing.

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for helping make FastClaude better! 🚀
