#!/bin/bash
#
# Setup script for Claude Code custom commands and agents
# Creates symlinks from ~/.claude/ to this repository
#

set -e

# Color definitions
BOLD='\033[1m'
DIM='\033[2m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
RESET='\033[0m'

# Symbols
CHECK="✓"
CROSS="✗"
ARROW="→"
INFO="ℹ"

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load configuration
[ -f "$SCRIPT_DIR/.env" ] && source "$SCRIPT_DIR/.env"
[ -f "$SCRIPT_DIR/.env.local" ] && source "$SCRIPT_DIR/.env.local"
CLAUDE_USER="${CLAUDE_USERNAME:-$(whoami)}"
# Sanitize: remove / and . characters
CLAUDE_USER="${CLAUDE_USER//[\/.]}"

# Counters (global for summary)
total_existing=0
total_linked=0
total_updated=0
total_skipped=0
total_broken=0

# Sync a directory of .md files to a destination
# Usage: sync_directory <source_dir> <dest_dir> <label>
sync_directory() {
    local src_dir="$1"
    local dest_dir="$2"
    local label="$3"

    local broken_count=0
    local linked_count=0
    local updated_count=0
    local skipped_count=0
    local existing_count=0

    echo -e "${BOLD}${BLUE}${INFO} ${label}${RESET}"
    echo -e "${DIM}   ${src_dir} ${ARROW} ${dest_dir}${RESET}"
    echo -e ""

    # Create destination directory if it doesn't exist
    mkdir -p "$dest_dir"

    # Step 1: Remove broken symlinks that pointed to this source
    for link in "$dest_dir"/*.md; do
        [ -L "$link" ] || continue

        raw_target="$(readlink "$link")"

        if [[ "$raw_target" == "$src_dir"/* ]]; then
            if [ ! -e "$link" ]; then
                echo -e "  ${RED}${CROSS}${RESET} Removing broken: ${BOLD}$(basename "$link")${RESET}"
                unlink "$link"
                ((broken_count++)) || true
            fi
        fi
    done

    # Step 2: Create/update symlinks
    for file in "$src_dir"/*.md; do
        [ -e "$file" ] || continue

        name="$(basename "$file")"
        dest="$dest_dir/$name"

        if [ -L "$dest" ]; then
            current_target="$(readlink "$dest")"
            if [ "$current_target" = "$file" ]; then
                echo -e "  ${GREEN}${CHECK}${RESET} Already linked: ${BOLD}$name${RESET}"
                ((existing_count++)) || true
                continue
            fi
            echo -e "  ${YELLOW}↻${RESET} Updating: ${BOLD}$name${RESET} ${DIM}(target changed)${RESET}"
            unlink "$dest"
            ln -s "$file" "$dest"
            ((updated_count++)) || true
            continue
        elif [ -e "$dest" ]; then
            echo -e "  ${YELLOW}⚠${RESET} Skipped: ${BOLD}$name${RESET} ${DIM}(regular file exists)${RESET}"
            ((skipped_count++)) || true
            continue
        fi

        ln -s "$file" "$dest"
        echo -e "  ${GREEN}+${RESET} Linked: ${BOLD}$name${RESET}"
        ((linked_count++)) || true
    done

    if [ $((existing_count + linked_count + updated_count + skipped_count + broken_count)) -eq 0 ]; then
        echo -e "  ${DIM}No .md files found${RESET}"
    fi

    echo -e ""

    # Update global counters
    ((total_existing += existing_count)) || true
    ((total_linked += linked_count)) || true
    ((total_updated += updated_count)) || true
    ((total_skipped += skipped_count)) || true
    ((total_broken += broken_count)) || true
}

# Sync a single file to a destination
# Usage: sync_file <source_file> <dest_file> <label>
sync_file() {
    local src_file="$1"
    local dest_file="$2"
    local label="$3"

    echo -e "${BOLD}${BLUE}${INFO} ${label}${RESET}"
    echo -e "${DIM}   ${src_file} ${ARROW} ${dest_file}${RESET}"
    echo -e ""

    if [ ! -f "$src_file" ]; then
        echo -e "  ${YELLOW}⚠${RESET} Source file not found: ${BOLD}$(basename "$src_file")${RESET}"
        echo -e ""
        return
    fi

    if [ -L "$dest_file" ]; then
        current_target="$(readlink "$dest_file")"
        if [ "$current_target" = "$src_file" ]; then
            echo -e "  ${GREEN}${CHECK}${RESET} Already linked: ${BOLD}$(basename "$src_file")${RESET}"
            ((total_existing++)) || true
        else
            echo -e "  ${YELLOW}↻${RESET} Updating: ${BOLD}$(basename "$src_file")${RESET} ${DIM}(target changed)${RESET}"
            unlink "$dest_file"
            ln -s "$src_file" "$dest_file"
            ((total_updated++)) || true
        fi
    elif [ -e "$dest_file" ]; then
        echo -e "  ${YELLOW}⚠${RESET} Skipped: ${BOLD}$(basename "$src_file")${RESET} ${DIM}(regular file exists)${RESET}"
        ((total_skipped++)) || true
    else
        ln -s "$src_file" "$dest_file"
        echo -e "  ${GREEN}+${RESET} Linked: ${BOLD}$(basename "$src_file")${RESET}"
        ((total_linked++)) || true
    fi

    echo -e ""
}

# Header
echo -e ""
echo -e "${BOLD}${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e "${BOLD}  Claude Code Setup${RESET}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e ""

# Sync commands
sync_directory \
    "$SCRIPT_DIR/commands" \
    "$HOME/.claude/commands" \
    "Commands"

# Sync agents
sync_directory \
    "$SCRIPT_DIR/agents" \
    "$HOME/.claude/agents" \
    "Agents"

# Sync settings.json
sync_file \
    "$SCRIPT_DIR/settings.json" \
    "$HOME/.claude/settings.json" \
    "Settings"

# Sync global CLAUDE.md
sync_file \
    "$SCRIPT_DIR/GLOBAL_CLAUDE.md" \
    "$HOME/.claude/CLAUDE.md" \
    "Global Instructions"

# Summary
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e "${BOLD}  Summary${RESET}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e ""
echo -e "  ${GREEN}${CHECK}${RESET} Already linked:  ${BOLD}$total_existing${RESET}"
echo -e "  ${GREEN}+${RESET} Newly linked:    ${BOLD}$total_linked${RESET}"
echo -e "  ${YELLOW}↻${RESET} Updated:         ${BOLD}$total_updated${RESET}"
echo -e "  ${YELLOW}⚠${RESET} Skipped:         ${BOLD}$total_skipped${RESET}"
echo -e "  ${RED}${CROSS}${RESET} Broken removed:  ${BOLD}$total_broken${RESET}"
echo -e ""

total=$((total_existing + total_linked + total_updated))
if [ $total -gt 0 ]; then
    echo -e "${GREEN}${BOLD}${CHECK} Done!${RESET} ${total} item(s) available in Claude Code"
else
    echo -e "${YELLOW}⚠ Warning:${RESET} No commands or agents found"
fi
echo -e ""
