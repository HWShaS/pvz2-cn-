@echo off
setlocal
chcp 65001 >nul
title PVZ2 Auto Surrender
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0PVZ2-Auto-Surrender.ps1" %*
set "duel_exit=%errorlevel%"
if not "%duel_exit%"=="0" pause
exit /b %duel_exit%
