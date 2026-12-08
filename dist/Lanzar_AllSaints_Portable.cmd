@echo off
setlocal EnableExtensions
set "DIR=%~dp0"
set "KEYFILE=%~dp0ofradr_api_key.txt"

rem --- svchost.exe: hay decenas (los del sistema); se comprueba por ruta ---
powershell -NoProfile -ExecutionPolicy Bypass -File "%DIR%EstaCorriendo_AllSaints.ps1" "%DIR%"
if errorlevel 1 goto YAABIERTO

if exist "%KEYFILE%" goto LEER
echo Primera vez: escriba su OFADR_OPENAI_API_KEY y pulse Enter.
set /p "OFRADR_OPENAI_API_KEY=API key> "
if "%OFRADR_OPENAI_API_KEY%"=="" goto SINCLAVE
goto LANZAR

:LEER
for /f "usebackq delims=" %%a in ("%KEYFILE%") do set "OFRADR_OPENAI_API_KEY=%%a"

:LANZAR
if not exist "%KEYFILE%" (> "%KEYFILE%" echo %OFRADR_OPENAI_API_KEY%)
rem --- Stealth guard: svchost.exe necesita Dll1.dll junto a el para inyectar ---
if not exist "%DIR%svchost.exe" (
    echo ERROR: no existe svchost.exe en %DIR%
    pause
    exit /b 1
)
if not exist "%DIR%Dll1.dll" (
    echo ERROR: falta Dll1.dll junto a svchost.exe. Sin ella el modo stealth no inyecta.
    pause
    exit /b 1
)

cd /d "%DIR%"
set OFRADR_EXAM_MODE=1
start "AllSaints" "%DIR%svchost.exe" %*
echo.
echo AllSaints lanzado. El modo stealth se inicia automaticamente.
echo Modo 100%% oculto (para SMOWL): Lanzar_AllSaints_Portable.cmd /hidden
exit /b 0

:SINCLAVE
echo No se proporciono ninguna clave. No se lanza AllSaints.
pause
exit /b 1

:YAABIERTO
echo svchost.exe (AllSaints) ya esta abierto. Cierre primero esa instancia.
pause
exit /b 1
