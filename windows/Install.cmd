@echo off
rem Claude Accounts - installer for Windows (installs into %LOCALAPPDATA%\Programs\Claude Accounts)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Unblock-File -Path '%~dp0switcher.ps1' -ErrorAction SilentlyContinue"
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0switcher.ps1"
