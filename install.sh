#!/usr/bin/env bash

# ========================
# FastClaude Installer
# One-click installation script for Linux/macOS
# ========================

set -e

echo ""
echo "========================================"
echo "  FastClaude Installer"
echo "  Multi-repo quick launcher for Claude Code"
echo "========================================"
echo ""

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_SCRIPT="$SCRIPT_DIR/fastclaude.sh"

# Check if source script exists
if [[ ! -f "$SOURCE_SCRIPT" ]]; then
    echo -e "\033[31m[ERROR]\033[0m Cannot find fastclaude.sh in the same directory"
    echo "Please make sure install.sh and fastclaude.sh are in the same folder"
    exit 1
fi

# Installation target directory
INSTALL_DIR="$HOME/.fastclaude"
TARGET_SCRIPT="$INSTALL_DIR/fastclaude.sh"

echo -e "\033[33m[1/5] Checking installation directory...\033[0m"

# Create installation directory if not exists
if [[ ! -d "$INSTALL_DIR" ]]; then
    mkdir -p "$INSTALL_DIR"
    echo -e "      \033[32mCreated: $INSTALL_DIR\033[0m"
else
    echo -e "      \033[32mDirectory exists: $INSTALL_DIR\033[0m"
fi

echo ""
echo -e "\033[33m[2/5] Copying fastclaude.sh...\033[0m"

# Copy script to installation directory
cp "$SOURCE_SCRIPT" "$TARGET_SCRIPT"
chmod +x "$TARGET_SCRIPT"
echo -e "      \033[32mCopied to: $TARGET_SCRIPT\033[0m"

echo ""
echo -e "\033[33m[3/5] Detecting shell...\033[0m"

# Detect shell
SHELL_TYPE=""
PROFILE_FILE=""

if [[ -n "$BASH_VERSION" ]]; then
    SHELL_TYPE="bash"
    if [[ -f "$HOME/.bashrc" ]]; then
        PROFILE_FILE="$HOME/.bashrc"
    else
        PROFILE_FILE="$HOME/.bash_profile"
    fi
elif [[ -n "$ZSH_VERSION" ]]; then
    SHELL_TYPE="zsh"
    PROFILE_FILE="$HOME/.zshrc"
else
    # Fallback: check $SHELL
    case "$SHELL" in
        */bash)
            SHELL_TYPE="bash"
            PROFILE_FILE="${HOME}/.bashrc"
            ;;
        */zsh)
            SHELL_TYPE="zsh"
            PROFILE_FILE="${HOME}/.zshrc"
            ;;
        *)
            SHELL_TYPE="unknown"
            echo -e "      \033[33m[WARNING] Cannot detect shell type\033[0m"
            echo "      Please manually add the following line to your shell profile:"
            echo "      source \"$TARGET_SCRIPT\""
            ;;
    esac
fi

echo -e "      \033[32mDetected shell: $SHELL_TYPE\033[0m"
echo -e "      \033[32mProfile file: $PROFILE_FILE\033[0m"

echo ""
echo -e "\033[33m[4/5] Configuring shell profile...\033[0m"

if [[ -n "$PROFILE_FILE" && "$SHELL_TYPE" != "unknown" ]]; then
    # Create profile file if not exists
    if [[ ! -f "$PROFILE_FILE" ]]; then
        touch "$PROFILE_FILE"
        echo -e "      \033[32mCreated: $PROFILE_FILE\033[0m"
    fi

    # Check if already installed
    if grep -q "fastclaude.sh" "$PROFILE_FILE" 2>/dev/null; then
        echo -e "      \033[33mFastClaude is already configured in profile\033[0m"
        echo -e "      \033[33mUpdating configuration...\033[0m"

        # Remove old configurations
        if [[ "$(uname)" == "Darwin" ]]; then
            # macOS (BSD sed)
            sed -i '' '/fastclaude/d' "$PROFILE_FILE"
            sed -i '' '/FastClaude/d' "$PROFILE_FILE"
        else
            # Linux (GNU sed)
            sed -i '/fastclaude/d' "$PROFILE_FILE"
            sed -i '/FastClaude/d' "$PROFILE_FILE"
        fi
    fi

    # Add to profile
    cat >> "$PROFILE_FILE" << EOF

# FastClaude - Multi-repo quick launcher for Claude Code
source "\$HOME/.fastclaude/fastclaude.sh"
EOF

    echo -e "      \033[32mAdded to profile: $PROFILE_FILE\033[0m"
else
    echo -e "      \033[33m[SKIPPED] Shell type unknown\033[0m"
fi

echo ""
echo -e "\033[33m[5/5] Checking dependencies...\033[0m"

# Check for jq
if command -v jq &> /dev/null; then
    echo -e "      \033[32m✓ jq is installed\033[0m"
else
    echo -e "      \033[33m⚠ jq is not installed (optional but recommended)\033[0m"
    echo ""
    echo "      FastClaude can work without jq, but it's recommended for better performance."
    echo "      Install jq using your package manager:"
    echo ""
    if [[ "$(uname)" == "Darwin" ]]; then
        echo "        brew install jq"
    elif command -v apt-get &> /dev/null; then
        echo "        sudo apt-get install jq"
    elif command -v yum &> /dev/null; then
        echo "        sudo yum install jq"
    elif command -v dnf &> /dev/null; then
        echo "        sudo dnf install jq"
    elif command -v pacman &> /dev/null; then
        echo "        sudo pacman -S jq"
    fi
    echo ""
fi

# Check for claude
if command -v claude &> /dev/null; then
    echo -e "      \033[32m✓ claude command is available\033[0m"
else
    echo -e "      \033[33m⚠ claude command not found\033[0m"
    echo "      Please ensure Claude Code is installed"
fi

echo ""
echo -e "\033[32m========================================"
echo "  Installation Complete!"
echo "========================================\033[0m"
echo ""
echo -e "\033[36mNext Steps:\033[0m"
echo ""
echo -e "\033[33m1. Reload your shell configuration:\033[0m"

if [[ -n "$PROFILE_FILE" ]]; then
    echo -e "   \033[90msource $PROFILE_FILE\033[0m"
else
    echo -e "   \033[90msource \$HOME/.fastclaude/fastclaude.sh\033[0m"
fi

echo ""
echo -e "\033[33m2. You should see:\033[0m"
echo -e "   \033[90m[OK] FastClaude loaded successfully\033[0m"
echo ""
echo -e "\033[33m3. Try these commands:\033[0m"
echo -e "   \033[90mfcl --list              # List all projects\033[0m"
echo -e "   \033[90mfcl add my-app PATH     # Add a project\033[0m"
echo -e "   \033[90mfcl my-app              # Launch project\033[0m"
echo -e "   \033[90mfcl my-app --yolo       # Launch with YOLO mode\033[0m"
echo ""
echo -e "\033[36mFor more help, see FASTCLAUDE_README.md\033[0m"
echo ""
