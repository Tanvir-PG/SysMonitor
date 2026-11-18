#!/usr/bin/env bash
# install.sh - check requirements and set permissions
[ -n "$BASH_VERSION" ] || { echo "Bash is required."; exit 1; }
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
missing=()
for c in ps df awk sed uptime; do command -v "$c" >/dev/null 2>&1 || missing+=("$c"); done
if (( ${#missing[@]} )); then
    echo "Missing: ${missing[*]}  -> installing procps/gawk/sed..."
    if   command -v apt    >/dev/null 2>&1; then sudo apt install -y procps gawk sed
    elif command -v dnf    >/dev/null 2>&1; then sudo dnf install -y procps-ng gawk sed
    elif command -v pacman >/dev/null 2>&1; then sudo pacman -S --noconfirm procps-ng gawk sed
    else echo "Please install manually: ${missing[*]}"; exit 1; fi
fi
mkdir -p reports
chmod +x monitor.sh install.sh
echo "Done. Run:  ./monitor.sh"
