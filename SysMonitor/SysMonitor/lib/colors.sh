#!/usr/bin/env bash
# colors.sh - ANSI colour codes and message helpers

RED=$'\033[1;31m'
GREEN=$'\033[1;32m'
YELLOW=$'\033[1;33m'
BLUE=$'\033[1;34m'
CYAN=$'\033[1;36m'
BOLD=$'\033[1m'
NC=$'\033[0m'

success() { printf '%s[OK] %s%s\n' "$GREEN" "$1" "$NC"; }
error()   { printf '%s[ERROR] %s%s\n' "$RED" "$1" "$NC" >&2; }
warning() { printf '%s[WARNING] %s%s\n' "$YELLOW" "$1" "$NC"; }
info()    { printf '%s[INFO] %s%s\n' "$CYAN" "$1" "$NC"; }
