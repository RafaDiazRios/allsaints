@echo off
REM Build AllSaints Release x64
call "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat"

echo === Restoring NuGet packages ===
cd /d "%~dp0"
if not exist "..\packages" mkdir "..\packages"
if not exist "..\packages\nuget.exe" (
    echo Downloading NuGet.exe...
    powershell -Command "Invoke-WebRequest -Uri 'https://dist.nuget.org/win-x86-commandline/latest/nuget.exe' -OutFile '..\packages\nuget.exe'"
)
..\packages\nuget.exe restore example_win32_directx11.vcxproj -PackagesDirectory ..\packages

echo === Building Release x64 ===
"C:\Program Files\Microsoft Visual Studio\2022\Enterprise\MSBuild\Current\Bin\MSBuild.exe" example_win32_directx11.vcxproj /p:Configuration=Release /p:Platform=x64 /m /v:minimal

echo.
echo === Build complete ===
if exist "Release\hope.exe" (
    echo SUCCESS: Release\hope.exe created
) else (
    echo FAILED: Release\hope.exe not found
)