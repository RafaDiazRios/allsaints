@echo off
setlocal EnableExtensions
set "DIR=C:\dev\stealth\examples\example_win32_directx11\Release2"
set "KEYFILE=C:\dev\stealth\ofradr_api_key.txt"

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

rem --- Stealth guard: hope.exe solo tiene modo stealth si estas dependencias existen junto a el ---
if not exist "%DIR%\hope.exe" (
    echo ERROR: no existe %DIR%\hope.exe
    pause
    exit /b 1
)
if not exist "%DIR%\Dll1.dll" (
    echo ERROR: falta Dll1.dll junto a hope.exe. Sin ella el modo stealth no inyecta.
    pause
    exit /b 1
)
if not exist "%DIR%\MinHook.x64.dll" (
    echo AVISO: falta MinHook.x64.dll junto a hope.exe; parte del stealth interno puede quedar limitado.
)

cd /d "%DIR%"
echo Lanzando AllSaints: proveedor OpenAI (API, Bearer) + stealth automatico...
echo Build endurecido: inyeccion con reintento + PID-reciclado + ventana invisible en capturas (WDA_EXCLUDEFROMCAPTURE).
start "AllSaints (API)" hope.exe
echo.
echo Hecho. Overlay: Alt + tecla toggle (VK 191). Stealth: automatico.
exit /b 0

:SINCLAVE
echo No se proporciono ninguna clave. No se lanza AllSaints.
pause
exit /b 1

:YAABIERTO
echo hope.exe ya esta abierto. Cierre primero esa instancia.
pause
exit /b 1
