#!/usr/bin/env bash
# ============================================================
#  Mini System Monitor v1.0  -  OS Lab Project (Bash)
#  Run:  ./monitor.sh
# ============================================================

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------- settings (change here) ----------
CPU_WARN=80          # warn when CPU  usage >= 80 %
MEM_WARN=80          # warn when RAM  usage >= 80 %
DISK_WARN=80         # warn when disk usage >= 80 %
REFRESH=2            # live monitor refresh (seconds)
REPORT_DIR="$BASE_DIR/reports"

# ---------- load modules ----------
source "$BASE_DIR/lib/colors.sh"
source "$BASE_DIR/lib/functions.sh"

# ---------- dependency check ----------
check_dependencies() {
    local missing=0 c
    for c in ps df awk sed uptime; do
        if ! command -v "$c" > /dev/null 2>&1; then
            error "Required command not found: $c"
            missing=1
        fi
    done
    [[ -r /proc/stat && -r /proc/meminfo ]] || { error "/proc is not available."; missing=1; }
    return $missing
}

show_menu() {
    clear
    printf '%s========================================%s\n' "$BLUE" "$NC"
    printf '%s        MINI SYSTEM MONITOR v1.0%s\n' "$BOLD" "$NC"
    printf '%s========================================%s\n' "$BLUE" "$NC"
    echo " [1] CPU Information"
    echo " [2] Memory Usage"
    echo " [3] Disk Usage"
    echo " [4] Running Processes"
    echo " [5] Top 5 Resource Consuming Processes"
    echo " [6] Kill a Process"
    echo " [7] System Uptime & Load"
    echo " [8] Live Monitor"
    echo " [9] Save Report to File"
    echo " [0] Exit"
    printf '%s========================================%s\n' "$BLUE" "$NC"
}

# Ctrl+C at the menu -> exit politely
trap 'echo; success "Goodbye!"; exit 0' INT

check_dependencies || exit 1

while true; do
    show_menu
    read -r -p "Select an option: " choice || { echo; exit 0; }
    case "$choice" in
        1) show_cpu;        pause ;;
        2) show_memory;     pause ;;
        3) show_disk;       pause ;;
        4) show_processes;  pause ;;
        5) show_top5;       pause ;;
        6) kill_process;    pause ;;
        7) show_uptime;     pause ;;
        8) live_monitor ;;
        9) save_report;     pause ;;
        0) success "Goodbye!"; exit 0 ;;
        *) error "Invalid option. Choose 0-9."; sleep 1 ;;
    esac
done
