# Mini System Monitor v1.0

![Bash](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20Windows%20(WSL)%20%7C%20macOS%20(Docker%2FVM)-blue)
![Status](https://img.shields.io/badge/Status-Active-success)

A lightweight, terminal-based **System & Process Monitor** written in **Bash** for an Operating Systems Lab project. It reads live kernel metrics directly from the Linux `/proc` virtual filesystem to display CPU, memory, disk, and process statistics, supports interactive process termination, offers a real-time dashboard, and exports clean text reports.

---

## Table of Contents

- [Features](#-features)
- [Prerequisites](#-prerequisites)
- [Installation & Running](#-installation--running)
  - [Linux](#-linux-ubuntu--debian--fedora--arch)
  - [Windows](#-windows-via-wsl)
  - [macOS](#-macos-via-docker-or-linux-vm)
- [Configuration](#-configuration)
- [Project Structure](#-project-structure)
- [OS Concepts Demonstrated](#-os-concepts-demonstrated)
- [Troubleshooting](#-troubleshooting)

---

## ✨ Features

| Option | Feature | Description |
| :---: | :--- | :--- |
| `[1]` | **CPU Information** | Displays CPU model, core count, load averages (1, 5, 15 min), and live CPU utilization calculated over a 1-second `/proc/stat` sample. |
| `[2]` | **Memory Usage** | Shows total, used, and available RAM plus Swap usage with color-coded progress bars. |
| `[3]` | **Disk Usage** | Lists mounted filesystems (excluding virtual filesystems like `tmpfs`/`squashfs`) with capacity warnings. |
| `[4]` | **Running Processes** | Displays top processes sorted by CPU usage along with a breakdown of process states (`R`, `S`, `D`, `T`, `Z`, `I`). |
| `[5]` | **Top 5 Consumers** | Lists the top 5 CPU-consuming and top 5 memory-consuming processes. |
| `[6]` | **Kill a Process** | Safely terminates a process by PID using `SIGTERM`, with an optional `SIGKILL` (`kill -9`) fallback (blocks killing PID `1`, itself, or its parent). |
| `[7]` | **System Uptime & Load** | Prints hostname, kernel version, uptime, boot time, load average, and logged-in user count. |
| `[8]` | **Live Monitor** | Auto-refreshing real-time dashboard for CPU, RAM, disk, load average, and top 5 processes (press `q` or `Ctrl+C` to exit). |
| `[9]` | **Save Report** | Exports a timestamped system health report (with ANSI color codes stripped) into the `reports/` directory. |

---

## 📋 Prerequisites

- **Bash** (`4.0+` recommended)
- Standard Linux utilities: `ps`, `df`, `awk`, `sed`, `uptime`
- Readable Linux **`/proc` filesystem** (`/proc/stat`, `/proc/meminfo`, `/proc/cpuinfo`, `/proc/loadavg`)

---

## 🚀 Installation & Running

### 1. Clone the Repository

```bash
git clone https://github.com/Tanvir-PG/SysMonitor.git
cd SysMonitor/SysMonitor/SysMonitor
```

---

### 🐧 Linux (Ubuntu / Debian / Fedora / Arch)

Linux supports `/proc` natively, so you can run the monitor directly in your terminal.

1. **Make the scripts executable:**
   ```bash
   chmod +x install.sh monitor.sh
   ```

2. **Check and install dependencies** (supports `apt`, `dnf`, and `pacman`):
   ```bash
   ./install.sh
   ```

3. **Run the System Monitor:**
   ```bash
   ./monitor.sh
   ```

---

### 🪟 Windows (via WSL)

Windows does not natively provide a Linux `/proc` filesystem, so the included `run.bat` launcher runs the monitor seamlessly through **Windows Subsystem for Linux (WSL)**.

#### One-Time Setup (if WSL is not installed)
1. Open **PowerShell as Administrator** and run:
   ```powershell
   wsl --install
   ```
2. **Restart your computer** when prompted, and finish setting up your Linux username/password (Ubuntu by default).

#### Run the Application
- **Option A — 1-Click Launcher (Recommended):**
  Double-click **`run.bat`** inside `SysMonitor/SysMonitor/SysMonitor`.
  > `run.bat` automatically verifies WSL, converts Windows `CRLF` line endings to Unix `LF` using `sed`, and launches `monitor.sh`.

- **Option B — From WSL Terminal:**
  ```bash
  cd "/mnt/c/path/to/SysMonitor/SysMonitor/SysMonitor"
  chmod +x install.sh monitor.sh
  ./install.sh
  ./monitor.sh
  ```

---

### 🍎 macOS (via Docker or Linux VM)

> **Important Note:** macOS uses the Darwin/BSD kernel and **does not have a Linux `/proc` filesystem** (`/proc/stat`, `/proc/meminfo`). Running `./monitor.sh` directly in the macOS Terminal will fail with `/proc is not available.`

To run on macOS, execute it inside a lightweight Linux container using **Docker Desktop** (or a Linux VM such as OrbStack, Lima, or Multipass):

#### Option A — Using Docker (Recommended)
1. Install and start [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop/) (or `brew install --cask docker`).
2. Inside `SysMonitor/SysMonitor/SysMonitor`, run:
   ```bash
   docker run --rm -it -v "$PWD":/app -w /app ubuntu:latest bash -c "apt-get update && apt-get install -y procps gawk sed && chmod +x monitor.sh && ./monitor.sh"
   ```

#### Option B — Using Multipass (Ubuntu VM)
```bash
brew install --cask multipass
multipass launch --name sysmonitor
multipass mount "$PWD" sysmonitor:/home/ubuntu/SysMonitor
multipass exec sysmonitor -- bash -c "cd /home/ubuntu/SysMonitor && chmod +x install.sh monitor.sh && ./install.sh && ./monitor.sh"
```

---

## ⚙️ Configuration

You can customize alert thresholds and refresh intervals at the top of [`monitor.sh`](monitor.sh):

```bash
CPU_WARN=80          # Warn when CPU usage >= 80%
MEM_WARN=80          # Warn when RAM usage >= 80%
DISK_WARN=80         # Warn when disk usage >= 80%
REFRESH=2            # Live monitor refresh interval (seconds)
REPORT_DIR="$BASE_DIR/reports"
```

---

## 📁 Project Structure

```text
SysMonitor/
├── install.sh          # Checks dependencies (ps, df, awk, sed, uptime), creates reports/, sets permissions
├── monitor.sh          # Entry point, configuration variables, interactive menu, and signal traps
├── run.bat             # Windows launcher (checks WSL, fixes CRLF -> LF line endings, runs monitor.sh)
├── README.md           # Project documentation
├── lib/
│   ├── colors.sh       # ANSI color codes and formatted output helpers (info, success, warning, error)
│   └── functions.sh    # Core monitoring modules (CPU, memory, disk, processes, kill, live monitor, reports)
└── reports/            # Generated system reports (created automatically)
```

---

## 🧠 OS Concepts Demonstrated

- **`/proc` Virtual Filesystem:** Parses `/proc/stat`, `/proc/meminfo`, `/proc/cpuinfo`, and `/proc/loadavg`.
- **CPU Utilization Calculation:** Computes `100 * (total - idle) / total` across two `/proc/stat` snapshots taken 1 second apart.
- **Process Management & States:** Inspects PIDs and kernel process states (`R` Running, `S` Sleeping, `D` Uninterruptible wait, `T` Stopped, `Z` Zombie, `I` Idle kernel thread).
- **Signals & Process Termination:** Handles `SIGINT` gracefully via `trap`, and sends `SIGTERM` / `SIGKILL` to target processes.
- **Filesystem & I/O Redirection:** Uses `df`, pipes (`|`), command substitution, and `sed` stream filtering to strip ANSI escape sequences when saving reports.

---

## 🛠️ Troubleshooting

- **`/usr/bin/env: 'bash\r': No such file or directory`**
  The scripts have Windows (`CRLF`) line endings. Fix with:
  ```bash
  sed -i 's/\r$//' *.sh lib/*.sh
  ```
- **`/proc is not available.`**
  You are running directly on Windows or macOS without a Linux environment. Use **`run.bat`** (WSL) on Windows or **Docker / Linux VM** on macOS.
- **`Failed to signal <PID> (permission denied? try sudo)`**
  Killing processes owned by `root` or other users requires elevated privileges (`sudo ./monitor.sh`).
