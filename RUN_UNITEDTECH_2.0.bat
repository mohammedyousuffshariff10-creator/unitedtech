@echo off
setlocal
cd /d "%~dp0"
title UNITEDTECH 2.0 Launcher
powershell.exe -NoLogo -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0UNITEDTECH_2.0.ps1"
endlocal
