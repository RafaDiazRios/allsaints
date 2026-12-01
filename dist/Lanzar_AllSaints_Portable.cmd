@echo off
setlocal EnableExtensions
set "DIR=%~dp0"
set "KEYFILE=%~dp0ofradr_api_key.txt"

tasklist /FI "IMAGENAME eq hope.exe" 2>nul | find /I "hope.exe" >nul
if not errorlevel 1 goto YAABIERTO

if exist "%KEYFILE%" goto LEER
echo Primera vez: escriba su OFADR_OPENAI_API_KEY y pulse Enter.
set /p "OFRADR_OPENAI_API_KEY=API key> "
if "%OFRADR_OPENAI_API_KEY%"=="" goto SINCLAVE
goto LANZAR

:LEER
for /f "usebackq delims=" %%a in ("%KEYFILE%") do set "OFRADR_OPENAI_API_KEY=%%a"

:LANZAR
if not exist "%KEYFILE%" (> "%KEYFILE%" echo %OFRADR_OPENAI_API_KEY%)
cd /d "%DIR%"
start "AllSaints" "%DIR%hope.exe"
echo.
echo AllSaints lanzado. El modo stealth se inicia automaticamente.
exit /b 0

:SINCLAVE
echo No se proporciono ninguna clave. No se lanza AllSaints.
pause
exit /b 1

:YAABIERTO
echo hope.exe ya esta abierto. Cierre primero esa instancia.
pause
exit /b 1
