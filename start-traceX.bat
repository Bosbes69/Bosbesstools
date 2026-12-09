
@echo off
title TraceX Launcher
color 09
cd /d "%~dp0"

echo.
echo  ==========================
echo          TRACEX
echo  ==========================
echo.
echo  Starting TraceX...
echo.

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0TraceX.ps1"

if errorlevel 1 (
    echo.
    echo [ERROR] TraceX kon niet starten.
    pause
)

exit /b
