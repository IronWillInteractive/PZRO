@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Project REDEMPTION — Install

set "ROOT=%~dp0"
set "INSTALLER=%ROOT%ProjectREDEMPTION\INSTALL.ps1"
set "MODSRC=%ROOT%ProjectREDEMPTION\Contents\mods\RedemptionOverhaul"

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

if not exist "%MODSRC%" (
  echo ERROR: Mod package folder not found:
  echo   %MODSRC%
  pause
  exit /b 1
)

set "LOG=%TEMP%\RedemptionInstall.log"
echo Log: %LOG%

powershell.exe -Sta -NoProfile -ExecutionPolicy Bypass -File "%INSTALLER%" -Install *>>"%LOG%"
set "EC=%ERRORLEVEL%"
if not "%EC%"=="0" (
  echo.
  echo Install failed with exit code %EC%.
  echo See log: %LOG%
  pause
  endlocal & exit /b %EC%
)

echo.
echo Installer finished. If the window closed instantly before, use -Sta fix in this build.
echo Log: %LOG%
pause
endlocal
exit /b 0