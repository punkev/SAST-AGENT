@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0export-findings.ps1" %*
endlocal
