@echo off
setlocal
title Mini System Monitor Launcher

REM ---- go to the folder where this .bat file is ----
pushd "%~dp0"

REM ---- find the script ----
set "SCRIPT="
if exist "monitor.sh"    set "SCRIPT=monitor.sh"
if not defined SCRIPT if exist "sysmonitor.sh" set "SCRIPT=sysmonitor.sh"
if not defined SCRIPT (
    echo [ERROR] monitor.sh or sysmonitor.sh not found in this folder.
    echo Put run.bat in the same folder as the script.
    goto :end
)

REM ---- check WSL (Windows Subsystem for Linux) ----
where wsl >nul 2>nul
if errorlevel 1 (
    echo [ERROR] WSL is not installed.
    echo This program needs Linux ^(/proc file system^), so it runs through WSL.
    echo.
    echo Install it once: open PowerShell as Administrator and run:
    echo     wsl --install
    echo Restart the PC, then double-click run.bat again.
    goto :end
)

REM ---- fix Windows line endings (CRLF -> LF) if the files were edited in Notepad ----
wsl bash -c "sed -i 's/\r$//' *.sh lib/*.sh 2>/dev/null"

echo Starting %SCRIPT% through WSL ...
echo.
wsl bash ./%SCRIPT%

:end
echo.
pause
popd
endlocal
