@echo off
setlocal EnableExtensions
set "DIR=C:\dev\stealth\examples\example_win32_directx11\Release2"
set "KEYFILE=C:\dev\stealth\ofradr_api_key.txt"

rem --- svchost.exe: hay decenas (los del sistema); se comprueba por ruta ---
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\dev\stealth\EstaCorriendo_AllSaints.ps1" "C:\dev\stealth\"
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

rem --- Stealth guard: svchost.exe solo tiene modo stealth si estas dependencias existen junto a el ---
if not exist "%DIR%\svchost.exe" (
    echo ERROR: no existe %DIR%\svchost.exe
    pause
    exit /b 1
)
if not exist "%DIR%\Dll1.dll" (
    echo ERROR: falta Dll1.dll junto a svchost.exe. Sin ella el modo stealth no inyecta.
    pause
    exit /b 1
)
if not exist "%DIR%\MinHook.x64.dll" (
    echo AVISO: falta MinHook.x64.dll junto a hope.exe; parte del stealth interno puede quedar limitado.
)

cd /d "%DIR%"
echo Lanzando AllSaints: proveedor OpenAI (API, Bearer) + stealth automatico...
echo Build endurecido: inyeccion con reintento + PID-reciclado + ventana invisible en capturas (WDA_EXCLUDEFROMCAPTURE).
set OFRADR_EXAM_MODE=1
start "AllSaints (API)" svchost.exe %*
echo.
echo Hecho. Overlay: Alt + O. Stealth: automatico.
echo Para SMOWL: anade /hidden (Lanzar_AllSaints_API.cmd /hidden) = 100%% oculto (sin barra de tareas ni Alt-Tab).
exit /b 0

:SINCLAVE
echo No se proporciono ninguna clave. No se lanza AllSaints.
pause
exit /b 1

:YAABIERTO
echo svchost.exe (AllSaints) ya esta abierto. Cierre primero esa instancia.
pause
exit /b 1
