@echo off
title AllSaints - 2. Restaurar Antivirus
rem --- Auto-elevacion a administrador (UAC) ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Solicitando permisos de administrador...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ModoExamen_AV.ps1" -Accion ON
echo.
pause
