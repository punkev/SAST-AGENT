@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0pre-scan.ps1" %*
endlocal
