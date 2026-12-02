@echo off
title AllSaints - Inyecciones stealth en vivo (Ctrl+C para salir)
echo Mostrando en tiempo real las inyecciones de Dll1.dll...
echo (Espera a que aparezcan lineas: Stealth: injected SmowlCM.exe pid=NNN)
echo (Cierra hope o pulsa Ctrl+C para terminar)
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Content -LiteralPath (Join-Path $env:APPDATA 'ofradr\seb_debug.log') -Wait -Tail 30 | Where-Object { $_ -match 'Stealth: injected|window created|WinMain START' }"
