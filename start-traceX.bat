@echo off
setlocal
cd /d "%~dp0"
title TraceX Launcher
if not exist "%~dp0TraceX.ps1" (
  echo [ERROR] TraceX.ps1 is not in this folder.
  echo Put Start-TraceX.bat next to TraceX.ps1 and try again.
  pause
  exit /b 1
)
echo Starting TraceX...
echo Script: "%~dp0TraceX.ps1"
echo.
powershell.exe -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -NoExit -File "%~dp0TraceX.ps1"
if errorlevel 1 (
  echo.
  echo TraceX returned an error. Copy the message above and send it to ChatGPT.
  pause
)
endlocal
