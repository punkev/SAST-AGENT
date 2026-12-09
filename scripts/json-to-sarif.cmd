@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0json-to-sarif.ps1" %*
endlocal
