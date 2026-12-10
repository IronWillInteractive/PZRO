@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Project REDEMPTION — Uninstall

set "ROOT=%~dp0"
set "INSTALLER=%ROOT%ProjectREDEMPTION\INSTALL.ps1"

where powershell.exe >nul 2>&1
if errorlevel 1 (
  echo ERROR: powershell.exe is not on PATH.
  pause
  exit /b 1
)

if not exist "%INSTALLER%" (
  echo ERROR: Installer script not found:
  echo   %INSTALLER%
  pause
  exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%INSTALLER%" -Uninstall
set "EC=%ERRORLEVEL%"
if not "%EC%"=="0" (
  echo.
  echo Uninstall failed with exit code %EC%.
  pause
  endlocal & exit /b %EC%
)

endlocal
exit /b 0