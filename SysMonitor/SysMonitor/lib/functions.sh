#!/usr/bin/env bash
# functions.sh - all features of Mini System Monitor

# ---------- helpers ----------
line() { printf '%s========================================%s\n' "$BLUE" "$NC"; }

section() {                       # section "Title"
    echo
    line
    printf '%s  %s%s\n' "$BOLD" "$1" "$NC"
    line
}

pause() { echo; read -r -p "Press Enter to return to menu..." _; }

# bar <percent>  -> [#####-----] 50%
bar() {
    local pct=$1 width=20 filled i out=""
    (( pct > 100 )) && pct=100
    filled=$(( pct * width / 100 ))
    for ((i = 0; i < width; i++)); do
        if (( i < filled )); then out+="#"; else out+="-"; fi
    done
    printf '[%s] %3d%%' "$out" "$pct"
}

# colour_for <percent> <warn-limit>  -> prints colour code
colour_for() {
    if   (( $1 >= $2 )); then printf '%s' "$RED"
    elif (( $1 >= $2 - 20 )); then printf '%s' "$YELLOW"
    else printf '%s' "$GREEN"
    fi
}

# ---------- 1. CPU ----------
cpu_usage() {                     # prints CPU usage % (samples 1 second)
    local u1 n1 s1 i1 w1 q1 sq1 u2 n2 s2 i2 w2 q2 sq2
    read -r _ u1 n1 s1 i1 w1 q1 sq1 _ < /proc/stat
    sleep 1
    read -r _ u2 n2 s2 i2 w2 q2 sq2 _ < /proc/stat
    local idle=$(( (i2 + w2) - (i1 + w1) ))
    local total=$(( (u2+n2+s2+i2+w2+q2+sq2) - (u1+n1+s1+i1+w1+q1+sq1) ))
    (( total <= 0 )) && { echo 0; return; }
    echo $(( 100 * (total - idle) / total ))
}

show_cpu() {
    section "CPU INFORMATION"
    local model cores usage col
    model=$(awk -F': ' '/model name/ {print $2; exit}' /proc/cpuinfo)
    cores=$(nproc 2>/dev/null || grep -c '^processor' /proc/cpuinfo)
    echo "Model : ${model:-Unknown}"
    echo "Cores : $cores"
    echo "Load  : $(cut -d' ' -f1-3 /proc/loadavg)  (1, 5, 15 min)"
    info "Measuring CPU usage (1 second)..."
    usage=$(cpu_usage)
    col=$(colour_for "$usage" "$CPU_WARN")
    printf 'Usage : %s%s%s\n' "$col" "$(bar "$usage")" "$NC"
    (( usage >= CPU_WARN )) && warning "CPU usage is above ${CPU_WARN}%!"
    return 0
}

# ---------- 2. Memory ----------
show_memory() {
    section "MEMORY USAGE"
    local total avail used pct stotal sfree sused spct col
    total=$(awk '/^MemTotal:/ {print int($2/1024)}' /proc/meminfo)
    avail=$(awk '/^MemAvailable:/ {print int($2/1024)}' /proc/meminfo)
    stotal=$(awk '/^SwapTotal:/ {print int($2/1024)}' /proc/meminfo)
    sfree=$(awk '/^SwapFree:/ {print int($2/1024)}' /proc/meminfo)
    used=$(( total - avail ))
    pct=$(( total > 0 ? 100 * used / total : 0 ))
    col=$(colour_for "$pct" "$MEM_WARN")
    echo "RAM total : ${total} MB"
    echo "RAM used  : ${used} MB"
    echo "RAM free  : ${avail} MB (available)"
    printf 'RAM usage : %s%s%s\n' "$col" "$(bar "$pct")" "$NC"
    echo
    if (( stotal > 0 )); then
        sused=$(( stotal - sfree ))
        spct=$(( 100 * sused / stotal ))
        echo "Swap total: ${stotal} MB"
        echo "Swap used : ${sused} MB"
        printf 'Swap usage: %s\n' "$(bar "$spct")"
    else
        echo "Swap      : not configured"
    fi
    (( pct >= MEM_WARN )) && warning "Memory usage is above ${MEM_WARN}%!"
    return 0
}

# ---------- 3. Disk ----------
show_disk() {
    section "DISK USAGE"
    printf '%s%-22s %8s %8s %8s  %s%s\n' "$BOLD" "Mounted on" "Size" "Used" "Avail" "Usage" "$NC"
    local found=0 fs size used avail pct mnt val col
    while read -r fs size used avail pct mnt; do
        val=${pct%\%}
        [[ "$val" =~ ^[0-9]+$ ]] || continue
        col=$(colour_for "$val" "$DISK_WARN")
        printf '%-22s %8s %8s %8s  %s%s%s\n' "$mnt" "$size" "$used" "$avail" "$col" "$(bar "$val")" "$NC"
        (( val >= DISK_WARN )) && warning "$mnt is ${val}% full!"
        found=1
    done < <(df -hP -x tmpfs -x devtmpfs -x squashfs -x overlay 2>/dev/null | tail -n +2)
    (( found )) || df -hP | head -n 5
    return 0
}

# ---------- 4. Processes ----------
show_processes() {
    section "RUNNING PROCESSES"
    local n
    read -r -p "How many processes to show? [15]: " n
    n=${n:-15}
    if ! [[ "$n" =~ ^[0-9]+$ ]] || (( n < 1 || n > 200 )); then
        error "Enter a number between 1 and 200."
        return 1
    fi
    ps -eo pid,user,stat,pcpu,pmem,comm --sort=-pcpu | head -n $(( n + 1 ))
    echo
    echo "Total processes: $(( $(ps -e --no-headers | wc -l) ))"
    echo
    echo "Process states (STAT first letter):"
    ps -eo stat --no-headers | cut -c1 | sort | uniq -c | while read -r cnt st; do
        case "$st" in
            R) d="Running" ;;  S) d="Sleeping" ;;  D) d="Uninterruptible wait" ;;
            T) d="Stopped" ;;  Z) d="Zombie" ;;    I) d="Idle kernel thread" ;;
            *) d="Other" ;;
        esac
        printf '  %-3s %-22s %s\n' "$st" "$d" "$cnt"
    done
    return 0
}

# ---------- 5. Top 5 ----------
show_top5() {
    section "TOP 5 CPU CONSUMING PROCESSES"
    ps -eo pid,user,pcpu,pmem,comm --sort=-pcpu | head -n 6
    section "TOP 5 MEMORY CONSUMING PROCESSES"
    ps -eo pid,user,pcpu,pmem,comm --sort=-pmem | head -n 6
    return 0
}

# ---------- 6. Kill ----------
kill_process() {
    section "KILL A PROCESS"
    local pid ans
    read -r -p "Enter PID (or 0 to cancel): " pid
    [[ "$pid" == "0" ]] && { info "Cancelled."; return 0; }
    if ! [[ "$pid" =~ ^[0-9]+$ ]]; then
        error "PID must be a number."; return 1
    fi
    if (( pid == 1 || pid == $$ || pid == PPID )); then
        error "Refusing to kill PID $pid (init / this monitor / its parent)."; return 1
    fi
    if ! ps -p "$pid" > /dev/null 2>&1; then
        error "No process with PID $pid."; return 1
    fi
    ps -p "$pid" -o pid,user,stat,pcpu,pmem,comm
    read -r -p "Send SIGTERM to this process? (y/n): " ans
    if [[ "$ans" != "y" && "$ans" != "Y" ]]; then
        info "Cancelled."; return 0
    fi
    if kill "$pid" 2>/dev/null; then
        sleep 1
        if ps -p "$pid" > /dev/null 2>&1; then
            warning "Process $pid is still running."
            read -r -p "Force kill with SIGKILL? (y/n): " ans
            if [[ "$ans" == "y" || "$ans" == "Y" ]]; then
                kill -9 "$pid" 2>/dev/null && success "Process $pid killed (SIGKILL)." \
                    || error "Could not kill $pid (permission?)."
            fi
        else
            success "Process $pid terminated."
        fi
    else
        error "Failed to signal $pid (permission denied? try sudo)."
        return 1
    fi
}

# ---------- 7. Uptime ----------
show_uptime() {
    section "SYSTEM UPTIME & LOAD"
    echo "Hostname : $(hostname)"
    echo "Kernel   : $(uname -sr)"
    echo "Uptime   : $(uptime -p 2>/dev/null || uptime)"
    echo "Boot time: $(uptime -s 2>/dev/null || echo unknown)"
    echo "Load avg : $(cut -d' ' -f1-3 /proc/loadavg)  (1, 5, 15 min)"
    echo "Users    : $(who | wc -l) logged in"
    return 0
}

# ---------- 8. Live monitor ----------
live_monitor() {
    (
        trap 'exit 0' INT
        while true; do
            clear
            local usage mem_t mem_a mem_u mem_p d_pct
            usage=$(cpu_usage)
            mem_t=$(awk '/^MemTotal:/ {print int($2/1024)}' /proc/meminfo)
            mem_a=$(awk '/^MemAvailable:/ {print int($2/1024)}' /proc/meminfo)
            mem_u=$(( mem_t - mem_a ))
            mem_p=$(( mem_t > 0 ? 100 * mem_u / mem_t : 0 ))
            d_pct=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
            line
            printf '%s  LIVE MONITOR   (press q or Ctrl+C to stop)%s\n' "$BOLD" "$NC"
            line
            printf 'Time   : %s\n' "$(date '+%F %T')"
            printf 'CPU    : %s%s%s\n' "$(colour_for "$usage" "$CPU_WARN")" "$(bar "$usage")" "$NC"
            printf 'Memory : %s%s%s  (%d/%d MB)\n' "$(colour_for "$mem_p" "$MEM_WARN")" "$(bar "$mem_p")" "$NC" "$mem_u" "$mem_t"
            printf 'Disk / : %s%s%s\n' "$(colour_for "$d_pct" "$DISK_WARN")" "$(bar "$d_pct")" "$NC"
            printf 'Load   : %s\n' "$(cut -d' ' -f1-3 /proc/loadavg)"
            echo
            echo "Top 5 processes by CPU:"
            ps -eo pid,user,pcpu,pmem,comm --sort=-pcpu | head -n 6
            (( usage >= CPU_WARN )) && warning "High CPU usage!"
            (( mem_p >= MEM_WARN )) && warning "High memory usage!"
            (( d_pct >= DISK_WARN )) && warning "Disk almost full!"
            if read -r -s -n 1 -t "$REFRESH" key; then
                [[ "$key" == "q" || "$key" == "Q" ]] && exit 0
            fi
        done
    )
    return 0
}

# ---------- 9. Save report ----------
save_report() {
    section "SAVE REPORT"
    mkdir -p "$REPORT_DIR" || { error "Cannot create $REPORT_DIR"; return 1; }
    local file="$REPORT_DIR/report_$(date +%Y%m%d_%H%M%S).txt"
    {
        echo "MINI SYSTEM MONITOR REPORT"
        echo "Generated: $(date '+%F %T')  by $(whoami)@$(hostname)"
        show_uptime
        show_cpu
        show_memory
        show_disk
        show_top5
    } 2>&1 | sed 's/\x1b\[[0-9;]*m//g' > "$file"
    if [[ -s "$file" ]]; then
        success "Report saved: $file"
        echo "Size: $(stat -c %s "$file") bytes"
    else
        error "Report file is empty."
        return 1
    fi
}
