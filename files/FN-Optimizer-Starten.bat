@echo off
title FN-Optimizer wird gestartet...
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0FN-Optimizer.ps1"
exit
