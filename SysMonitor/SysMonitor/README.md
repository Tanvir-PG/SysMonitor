# Mini System Monitor v1.0 (Bash)

OS Lab project. A terminal tool that shows CPU, memory, disk, processes and
can kill a process, run a live monitor and save reports.

## Run
    chmod +x install.sh monitor.sh
    ./install.sh      # checks requirements
    ./monitor.sh      # start the program

## Structure
    monitor.sh        main menu and control loop
    lib/colors.sh     ANSI colours and message helpers
    lib/functions.sh  all features (CPU, memory, disk, process, kill, live, report)
    reports/          saved reports
    install.sh        dependency check

## Settings (top of monitor.sh)
CPU_WARN, MEM_WARN, DISK_WARN (default 80 %), REFRESH (live monitor seconds)

## OS concepts used
- /proc file system (/proc/stat, /proc/meminfo, /proc/cpuinfo, /proc/loadavg)
- Process, PID, process states (R, S, D, T, Z), signals (SIGTERM, SIGKILL, SIGINT)
- CPU utilisation = 100 * (total - idle) / total, from two /proc/stat samples
- Memory: total, available, used, swap
- File system usage via df; I/O redirection (> and pipes) for reports
