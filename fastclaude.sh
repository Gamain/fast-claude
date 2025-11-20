#!/usr/bin/env bash

# ========================
# FastClaude for Bash/Zsh
# Multi-repo quick launcher for Claude Code
# ========================

# Configuration
FASTCLAUDE_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fastclaude"
FASTCLAUDE_CONFIG_FILE="$FASTCLAUDE_CONFIG_DIR/projects.json"

# ====================
# Helper Functions
# ====================

# Initialize config file
fastclaude_init_config() {
    if [[ ! -d "$FASTCLAUDE_CONFIG_DIR" ]]; then
        mkdir -p "$FASTCLAUDE_CONFIG_DIR"
    fi

    if [[ ! -f "$FASTCLAUDE_CONFIG_FILE" ]]; then
        echo '{"projects":[]}' > "$FASTCLAUDE_CONFIG_FILE"
        echo -e "\033[32m[OK]\033[0m Created config file: $FASTCLAUDE_CONFIG_FILE"
    fi
}

# Check if jq is available
fastclaude_check_jq() {
    if ! command -v jq &> /dev/null; then
        echo -e "\033[33m[WARNING]\033[0m 'jq' is not installed. Using basic JSON parsing."
        return 1
    fi
    return 0
}

# Get all project names (for tab completion)
fastclaude_get_projects() {
    if [[ ! -f "$FASTCLAUDE_CONFIG_FILE" ]]; then
        return
    fi

    if fastclaude_check_jq; then
        jq -r '.projects[].name' "$FASTCLAUDE_CONFIG_FILE" 2>/dev/null
    else
        # Fallback: basic grep parsing
        grep -o '"name"[[:space:]]*:[[:space:]]*"[^"]*"' "$FASTCLAUDE_CONFIG_FILE" | cut -d'"' -f4
    fi
}

# Get project path by name
fastclaude_get_project_path() {
    local name="$1"
    if [[ ! -f "$FASTCLAUDE_CONFIG_FILE" ]]; then
        return 1
    fi

    if fastclaude_check_jq; then
        jq -r ".projects[] | select(.name==\"$name\") | .path" "$FASTCLAUDE_CONFIG_FILE" 2>/dev/null
    else
        # Fallback: basic parsing
        local in_project=0
        local found_name=0
        while IFS= read -r line; do
            if [[ "$line" =~ \"name\"[[:space:]]*:[[:space:]]*\"$name\" ]]; then
                found_name=1
            fi
            if [[ $found_name -eq 1 && "$line" =~ \"path\"[[:space:]]*:[[:space:]]*\"([^\"]+)\" ]]; then
                echo "${BASH_REMATCH[1]}"
                return 0
            fi
            if [[ "$line" =~ \} ]]; then
                found_name=0
            fi
        done < "$FASTCLAUDE_CONFIG_FILE"
        return 1
    fi
}

# Check if project exists
fastclaude_project_exists() {
    local name="$1"
    if [[ ! -f "$FASTCLAUDE_CONFIG_FILE" ]]; then
        return 1
    fi

    if fastclaude_check_jq; then
        local count=$(jq -r ".projects[] | select(.name==\"$name\") | .name" "$FASTCLAUDE_CONFIG_FILE" 2>/dev/null | wc -l)
        [[ $count -gt 0 ]]
    else
        grep -q "\"name\"[[:space:]]*:[[:space:]]*\"$name\"" "$FASTCLAUDE_CONFIG_FILE"
    fi
}

# ====================
# Command Functions
# ====================

# Show usage
fastclaude_usage() {
    cat << 'EOF'

FastClaude - Multi-repo quick launcher for Claude Code

Usage:
  fcl PROJECT_NAME             Switch to project and launch Claude Code
  fcl PROJECT_NAME --yolo      Launch with --dangerously-skip-permissions
  fcl --list, fcl -l           List all configured projects
  fcl add NAME PATH            Add new project (PATH optional, defaults to current dir)
  fcl remove NAME              Remove project from config

Examples:
  fcl user-service             # Launch user-service project
  fcl user-service --yolo      # Launch with YOLO mode (skip permissions)
  fcl user-service -y          # Same as above (short form)
  fcl add my-app ~/work/my-app # Add project
  fcl remove my-app            # Remove project

EOF
}

# List all projects
fastclaude_list() {
    fastclaude_init_config

    if [[ ! -f "$FASTCLAUDE_CONFIG_FILE" ]]; then
        echo -e "\033[31m[ERROR]\033[0m Cannot read config file"
        return 1
    fi

    local count=0
    if fastclaude_check_jq; then
        count=$(jq -r '.projects | length' "$FASTCLAUDE_CONFIG_FILE" 2>/dev/null)
    else
        count=$(grep -c '"name"' "$FASTCLAUDE_CONFIG_FILE")
    fi

    if [[ $count -eq 0 ]]; then
        echo -e "\033[33m[INFO]\033[0m No projects configured yet"
        echo ""
        echo -e "\033[36mAdd a project using:\033[0m"
        echo "  fcl add PROJECT_NAME PROJECT_PATH"
        echo ""
        echo "Example:"
        echo "  fcl add my-app ~/work/my-app"
        return
    fi

    echo ""
    echo -e "\033[36mConfigured Projects:\033[0m"
    echo ""

    if fastclaude_check_jq; then
        jq -r '.projects[] | "\(.name)|\(.path)"' "$FASTCLAUDE_CONFIG_FILE" 2>/dev/null | while IFS='|' read -r name path; do
            if [[ -d "$path" ]]; then
                printf "  \033[32m[OK]\033[0m %-25s -> \033[90m%s\033[0m\n" "$name" "$path"
            else
                printf "  \033[31m[NOT FOUND]\033[0m %-25s -> \033[90m%s\033[0m\n" "$name" "$path"
            fi
        done
    else
        # Fallback parsing
        local name="" path=""
        while IFS= read -r line; do
            if [[ "$line" =~ \"name\"[[:space:]]*:[[:space:]]*\"([^\"]+)\" ]]; then
                name="${BASH_REMATCH[1]}"
            fi
            if [[ "$line" =~ \"path\"[[:space:]]*:[[:space:]]*\"([^\"]+)\" ]]; then
                path="${BASH_REMATCH[1]}"
                if [[ -d "$path" ]]; then
                    printf "  \033[32m[OK]\033[0m %-25s -> \033[90m%s\033[0m\n" "$name" "$path"
                else
                    printf "  \033[31m[NOT FOUND]\033[0m %-25s -> \033[90m%s\033[0m\n" "$name" "$path"
                fi
            fi
        done < "$FASTCLAUDE_CONFIG_FILE"
    fi

    echo ""
}

# Add project
fastclaude_add() {
    local name="$1"
    local path="${2:-$PWD}"

    if [[ -z "$name" ]]; then
        echo -e "\033[31m[ERROR]\033[0m Usage: fcl add PROJECT_NAME PROJECT_PATH"
        echo "Example: fcl add my-app ~/work/my-app"
        return 1
    fi

    # Validate project name
    if [[ "$name" =~ [[:space:]] ]]; then
        echo -e "\033[31m[ERROR]\033[0m Project name cannot contain spaces"
        return 1
    fi

    # Normalize path
    path="${path/#\~/$HOME}"
    if [[ ! -d "$path" ]]; then
        echo -e "\033[33m[WARNING]\033[0m Path does not exist: $path"
        read -p "Add this project anyway? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Cancelled"
            return 0
        fi
    fi

    # Convert to absolute path
    if [[ -d "$path" ]]; then
        path=$(cd "$path" && pwd)
    else
        path=$(realpath "$path" 2>/dev/null || echo "$path")
    fi

    fastclaude_init_config

    # Check if project exists
    if fastclaude_project_exists "$name"; then
        local old_path=$(fastclaude_get_project_path "$name")
        echo -e "\033[31m[ERROR]\033[0m Project already exists: $name"
        echo -e "   Current path: \033[90m$old_path\033[0m"
        echo ""
        read -p "Update to new path? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Cancelled"
            return 0
        fi

        # Update existing project
        if fastclaude_check_jq; then
            local tmp=$(mktemp)
            jq ".projects |= map(if .name == \"$name\" then .path = \"$path\" else . end)" "$FASTCLAUDE_CONFIG_FILE" > "$tmp"
            mv "$tmp" "$FASTCLAUDE_CONFIG_FILE"
        else
            # Fallback: remove and re-add
            fastclaude_remove "$name" --force
            fastclaude_add "$name" "$path"
            return $?
        fi

        echo -e "\033[32m[OK]\033[0m Updated project: $name -> $path"
        return 0
    fi

    # Add new project
    if fastclaude_check_jq; then
        local tmp=$(mktemp)
        jq ".projects += [{\"name\": \"$name\", \"path\": \"$path\"}]" "$FASTCLAUDE_CONFIG_FILE" > "$tmp"
        mv "$tmp" "$FASTCLAUDE_CONFIG_FILE"
    else
        # Fallback: manual JSON append
        local content=$(cat "$FASTCLAUDE_CONFIG_FILE")
        if [[ "$content" =~ \"projects\":[[:space:]]*\[\] ]]; then
            # Empty array
            content="${content//\"projects\":[]/"\"projects\":[{\"name\":\"$name\",\"path\":\"$path\"}]"}"
        else
            # Non-empty array
            content="${content//]}/,{\"name\":\"$name\",\"path\":\"$path\"}]}"
        fi
        echo "$content" > "$FASTCLAUDE_CONFIG_FILE"
    fi

    echo -e "\033[32m[OK]\033[0m Added project: $name -> $path"
}

# Remove project
fastclaude_remove() {
    local name="$1"
    local force="${2:-}"

    if [[ -z "$name" ]]; then
        echo -e "\033[31m[ERROR]\033[0m Usage: fcl remove PROJECT_NAME"
        echo "Example: fcl remove my-app"
        return 1
    fi

    fastclaude_init_config

    if ! fastclaude_project_exists "$name"; then
        echo -e "\033[31m[ERROR]\033[0m Project not found: $name"
        echo ""
        echo "Use 'fcl --list' to see all projects"
        return 1
    fi

    local path=$(fastclaude_get_project_path "$name")

    if [[ "$force" != "--force" ]]; then
        echo -e "\033[33mAbout to remove project:\033[0m"
        echo "  Name: $name"
        echo "  Path: $path"
        echo ""
        read -p "Confirm deletion? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Cancelled"
            return 0
        fi
    fi

    # Remove project
    if fastclaude_check_jq; then
        local tmp=$(mktemp)
        jq ".projects |= map(select(.name != \"$name\"))" "$FASTCLAUDE_CONFIG_FILE" > "$tmp"
        mv "$tmp" "$FASTCLAUDE_CONFIG_FILE"
    else
        # Fallback: complex manual removal - recreate file
        local tmp=$(mktemp)
        echo '{"projects":[' > "$tmp"
        local first=1
        local skip=0
        while IFS= read -r line; do
            if [[ "$line" =~ \"name\"[[:space:]]*:[[:space:]]*\"$name\" ]]; then
                skip=1
            fi
            if [[ $skip -eq 0 ]]; then
                if [[ "$line" =~ \{[[:space:]]*\"name\" ]]; then
                    [[ $first -eq 0 ]] && echo "," >> "$tmp"
                    first=0
                fi
                if [[ "$line" =~ \"name\"|\"path\" ]]; then
                    echo "$line" >> "$tmp"
                fi
            fi
            if [[ "$line" =~ \}[[:space:]]*,?$ ]] && [[ $skip -eq 1 ]]; then
                skip=0
            fi
        done < "$FASTCLAUDE_CONFIG_FILE"
        echo ']}' >> "$tmp"
        mv "$tmp" "$FASTCLAUDE_CONFIG_FILE"
    fi

    echo -e "\033[32m[OK]\033[0m Removed project: $name"
}

# Switch to project
fastclaude_switch() {
    local name="$1"
    local yolo="${2:-}"

    if [[ ! -f "$FASTCLAUDE_CONFIG_FILE" ]]; then
        echo -e "\033[31m[ERROR]\033[0m Config file not found or invalid format"
        echo "Use 'fcl add NAME PATH' to add a project"
        return 1
    fi

    if ! fastclaude_project_exists "$name"; then
        echo -e "\033[31m[ERROR]\033[0m Project not found: $name"
        echo ""
        echo -e "\033[33mAvailable projects:\033[0m"
        fastclaude_get_projects | while read -r proj; do
            echo -e "  - \033[36m$proj\033[0m"
        done
        echo ""
        echo "Or use 'fcl --list' for detailed view"
        return 1
    fi

    local path=$(fastclaude_get_project_path "$name")

    if [[ ! -d "$path" ]]; then
        echo -e "\033[31m[ERROR]\033[0m Project path does not exist: $path"
        echo ""
        echo -e "\033[33mHint: Update the path using these commands\033[0m"
        echo "  fcl remove $name"
        echo "  fcl add $name NEW_PATH"
        return 1
    fi

    echo -e "\033[36mLaunching project: $name\033[0m"
    echo -e "\033[90mDirectory: $path\033[0m"

    if [[ "$yolo" == "--yolo" || "$yolo" == "-y" ]]; then
        echo -e "\033[33mMode: YOLO (skipping permissions)\033[0m"
    fi

    echo ""

    cd "$path" || return 1

    # Check if claude command exists
    if ! command -v claude &> /dev/null; then
        echo -e "\033[33m[WARNING]\033[0m 'claude' command not found"
        echo "Please ensure Claude Code is properly installed"
        return 1
    fi

    # Launch with or without YOLO mode
    if [[ "$yolo" == "--yolo" || "$yolo" == "-y" ]]; then
        claude --dangerously-skip-permissions code
    else
        claude code
    fi
}

# ====================
# Main Command
# ====================

fastclaude() {
    local cmd="$1"
    shift || true

    case "$cmd" in
        --list|-l)
            fastclaude_list
            ;;
        add)
            fastclaude_add "$@"
            ;;
        remove)
            fastclaude_remove "$@"
            ;;
        --help|-h|help|"")
            fastclaude_usage
            ;;
        *)
            # Check if second argument is yolo flag
            local yolo=""
            if [[ "$1" == "--yolo" || "$1" == "-y" ]]; then
                yolo="$1"
            fi
            fastclaude_switch "$cmd" "$yolo"
            ;;
    esac
}

# Create alias
alias fcl='fastclaude'

# ====================
# Tab Completion
# ====================

# Bash completion
if [[ -n "$BASH_VERSION" ]]; then
    _fastclaude_completions() {
        local cur="${COMP_WORDS[COMP_CWORD]}"
        local prev="${COMP_WORDS[COMP_CWORD-1]}"
        local cmd="${COMP_WORDS[1]}"

        # Complete subcommands and project names for first argument
        if [[ $COMP_CWORD -eq 1 ]]; then
            local subcommands="add remove --list -l --help -h"
            local projects=$(fastclaude_get_projects 2>/dev/null)
            COMPREPLY=($(compgen -W "$subcommands $projects" -- "$cur"))
            return 0
        fi

        # Complete path for 'add' command (third argument)
        if [[ "$cmd" == "add" && $COMP_CWORD -eq 2 ]]; then
            COMPREPLY=($(compgen -d -- "$cur"))
            return 0
        fi

        # Complete project names for 'remove' command
        if [[ "$cmd" == "remove" && $COMP_CWORD -eq 2 ]]; then
            local projects=$(fastclaude_get_projects 2>/dev/null)
            COMPREPLY=($(compgen -W "$projects" -- "$cur"))
            return 0
        fi

        # Complete --yolo flag for project names
        if [[ $COMP_CWORD -eq 2 ]]; then
            COMPREPLY=($(compgen -W "--yolo -y" -- "$cur"))
            return 0
        fi
    }

    complete -F _fastclaude_completions fastclaude fcl
fi

# Zsh completion
if [[ -n "$ZSH_VERSION" ]]; then
    _fastclaude_zsh_completions() {
        local -a subcommands projects

        subcommands=(
            'add:Add new project'
            'remove:Remove project from config'
            '--list:List all configured projects'
            '-l:List all configured projects'
            '--help:Show help message'
            '-h:Show help message'
        )

        if (( CURRENT == 2 )); then
            # First argument: subcommands and project names
            projects=(${(f)"$(fastclaude_get_projects 2>/dev/null)"})
            _describe 'subcommands' subcommands
            _describe 'projects' projects
        elif (( CURRENT == 3 )); then
            case "$words[2]" in
                add)
                    _directories
                    ;;
                remove)
                    projects=(${(f)"$(fastclaude_get_projects 2>/dev/null)"})
                    _describe 'projects' projects
                    ;;
                *)
                    _values 'flags' '--yolo' '-y'
                    ;;
            esac
        fi
    }

    compdef _fastclaude_zsh_completions fastclaude fcl
fi

# ====================
# Initialization Message
# ====================

echo -e "\033[32m[OK]\033[0m FastClaude loaded successfully"
echo -e "     Use 'fcl --list' to view all projects"
echo -e "     Use 'fcl PROJECT_NAME' to launch"
