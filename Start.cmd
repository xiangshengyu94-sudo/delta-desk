@echo off
setlocal
cd /d "%~dp0"
echo Starting Delta Desk. Keep this window open. Press Ctrl+C to stop.
if exist "runtime\node.exe" (
  "runtime\node.exe" local.cjs
) else (
  node local.cjs
)
if errorlevel 1 pause
