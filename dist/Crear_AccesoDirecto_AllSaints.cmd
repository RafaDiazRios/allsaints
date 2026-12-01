@echo off
setlocal EnableExtensions
set "ALLSAINTS_DIR=%~dp0"

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$d=$env:ALLSAINTS_DIR; $w=New-Object -ComObject WScript.Shell; $p=[Environment]::GetFolderPath('Desktop'); $s=$w.CreateShortcut((Join-Path $p 'AllSaints.lnk')); $s.TargetPath=(Join-Path $d 'Lanzar_AllSaints_Portable.cmd'); $s.WorkingDirectory=$d; $s.IconLocation=((Join-Path $d 'AllSaints.ico')+',0'); $s.Description='AllSaints / Hope - OpenAI API + stealth'; $s.Save()"
if errorlevel 1 goto ERROR

echo Acceso directo AllSaints creado en el Escritorio.
exit /b 0

:ERROR
echo No se pudo crear el acceso directo.
pause
exit /b 1
