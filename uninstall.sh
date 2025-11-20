#!/usr/bin/env bash

# ========================
# FastClaude Uninstaller
# ========================

set -e

echo ""
echo "========================================"
echo "  FastClaude Uninstaller"
echo "========================================"
echo ""

INSTALL_DIR="$HOME/.fastclaude"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fastclaude"

echo -e "\033[33mThis will remove:\033[0m"
echo -e "  1. Installation directory: \033[90m$INSTALL_DIR\033[0m"
echo -e "  2. Configuration from shell profile"
echo ""
echo -e "\033[36mNote: Your project configurations in $CONFIG_DIR will be preserved\033[0m"
echo ""

read -p "Continue with uninstallation? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Uninstallation cancelled"
    exit 0
fi

echo ""
echo -e "\033[33m[1/2] Removing installation directory...\033[0m"

if [[ -d "$INSTALL_DIR" ]]; then
    rm -rf "$INSTALL_DIR"
    echo -e "      \033[32mRemoved: $INSTALL_DIR\033[0m"
else
    echo -e "      \033[90mDirectory not found (already removed)\033[0m"
fi

echo ""
echo -e "\033[33m[2/2] Cleaning shell profiles...\033[0m"

# Clean bashrc
if [[ -f "$HOME/.bashrc" ]]; then
    if [[ "$(uname)" == "Darwin" ]]; then
        sed -i '' '/fastclaude/d' "$HOME/.bashrc"
        sed -i '' '/FastClaude/d' "$HOME/.bashrc"
    else
        sed -i '/fastclaude/d' "$HOME/.bashrc"
        sed -i '/FastClaude/d' "$HOME/.bashrc"
    fi
    echo -e "      \033[32mCleaned: ~/.bashrc\033[0m"
fi

# Clean bash_profile
if [[ -f "$HOME/.bash_profile" ]]; then
    if [[ "$(uname)" == "Darwin" ]]; then
        sed -i '' '/fastclaude/d' "$HOME/.bash_profile"
        sed -i '' '/FastClaude/d' "$HOME/.bash_profile"
    else
        sed -i '/fastclaude/d' "$HOME/.bash_profile"
        sed -i '/FastClaude/d' "$HOME/.bash_profile"
    fi
    echo -e "      \033[32mCleaned: ~/.bash_profile\033[0m"
fi

# Clean zshrc
if [[ -f "$HOME/.zshrc" ]]; then
    if [[ "$(uname)" == "Darwin" ]]; then
        sed -i '' '/fastclaude/d' "$HOME/.zshrc"
        sed -i '' '/FastClaude/d' "$HOME/.zshrc"
    else
        sed -i '/fastclaude/d' "$HOME/.zshrc"
        sed -i '/FastClaude/d' "$HOME/.zshrc"
    fi
    echo -e "      \033[32mCleaned: ~/.zshrc\033[0m"
fi

echo ""
echo -e "\033[32m========================================"
echo "  Uninstallation Complete!"
echo "========================================\033[0m"
echo ""
echo -e "\033[36mYour project configurations are still saved in:\033[0m"
echo -e "  \033[90m$CONFIG_DIR/projects.json\033[0m"
echo ""
echo -e "\033[33mTo completely remove all data, run:\033[0m"
echo -e "  \033[90mrm -rf $CONFIG_DIR\033[0m"
echo ""
