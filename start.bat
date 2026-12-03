@echo off
rem Launch the floating Ctrl+C / Ctrl+V buttons (no console window)
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -STA -File "%~dp0copy-paste-buttons.ps1"
