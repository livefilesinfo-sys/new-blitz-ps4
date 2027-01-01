@echo off
title New Blitz for PS4
rem Double-click this. Everything it does is in scripts\windows_builder.ps1.
if not exist "%~dp0scripts\windows_builder.ps1" (
  echo Unzip the whole download first: right-click NewBlitz-PS4.zip, then Extract All. Then open this file again.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\windows_builder.ps1"
echo.
pause
