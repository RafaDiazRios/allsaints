# Devuelve exit code 1 si AllSaints (svchost.exe) ya esta corriendo desde $dir; 0 si no.
# Se usa desde los lanzadores .cmd para no confundirnos con los svchost.exe del sistema.
param([Parameter(Mandatory=$true)][string]$Dir)

$found = Get-CimInstance Win32_Process -Filter "Name='svchost.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($Dir, 'OrdinalIgnoreCase') }

if ($found) { exit 1 } else { exit 0 }
