param([int]$Seconds = 7200)

# --- Monitor en vivo del modo examen AllSaints vs SmowlCM ---
# Registra cada 5s: hope (PID/identidad/affinity), procesos SmowlCM y
# si tienen Dll1.dll, y la ultima inyeccion stealth. 2h por defecto.

$log = 'C:\dev\stealth\_smowl_monitor.txt'
$debugLog = Join-Path $env:APPDATA 'ofradr\seb_debug.log'

if (-not ('NCap2.WCap2' -as [type])) {
    Add-Type -MemberDefinition '[DllImport("user32.dll")] public static extern bool GetWindowDisplayAffinity(IntPtr h, out uint a);' -Name WCap2 -Namespace NCap2
}

"=== MONITOR SMOWL INICIO $(Get-Date -Format 'HH:mm:ss') ===" | Out-File -LiteralPath $log -Encoding utf8

$end = (Get-Date).AddSeconds($Seconds)
$prevHopePid = 0
while ((Get-Date) -lt $end) {
    $hope = Get-Process -Name svchost -ErrorAction SilentlyContinue | Where-Object { $_.Path -like 'C:\dev\stealth*' } | Select-Object -First 1
    $hopePart = 'hope: NO'
    if ($hope) {
        if ($prevHopePid -ne 0 -and $hope.Id -ne $prevHopePid) {
            Add-Content -LiteralPath $log ('>>> hope REINICIADO: ahora PID ' + $hope.Id)
        }
        $aff = [uint32]0
        try { [NCap2.WCap2]::GetWindowDisplayAffinity($hope.MainWindowHandle, [ref]$aff) | Out-Null } catch {}
        $hTitle = $hope.MainWindowTitle; if (-not $hTitle) { $hTitle = '(oculta: /hidden)' }
        $hopePart = 'hope: PID{0}({1}) tit="{2}"' -f $hope.Id, ('0x{0:X}' -f $aff), $hTitle
        $prevHopePid = $hope.Id
    } elseif ($prevHopePid -ne 0) {
        Add-Content -LiteralPath $log ('>>> hope CERRADO (era PID ' + $prevHopePid + ')')
        $prevHopePid = 0
    }

    $sm = @(Get-Process -Name 'SmowlCM*' -ErrorAction SilentlyContinue)
    $inj = 0; $tot = 0; $det = ''
    foreach ($p in $sm) {
        $tot++
        $has = $false
        try { $has = ($p.Modules | Where-Object ModuleName -eq 'Dll1.dll') -ne $null; if ($has) { $inj++ } } catch {}
        $det += "PID$($p.Id):$(if($has){'DLL'}else{'--'});"
    }

    $lastInj = ''
    try {
        $cand = Get-Content -LiteralPath $debugLog -Tail 80 -ErrorAction SilentlyContinue | Where-Object { $_ -match 'Stealth: injected' } | Select-Object -Last 1
        if ($cand) { $lastInj = ' | ' + ($cand -replace '^\d\d:\d\d:\d\d\.\d+ \[tid=\d+\] ', '') }
    } catch {}

    $line = '{0} | {1} | Smowl: {2}p/{3}DLL [{4}]{5}' -f (Get-Date -Format 'HH:mm:ss'), $hopePart, $tot, $inj, $det, $lastInj
    Add-Content -LiteralPath $log $line
    Start-Sleep -Seconds 5
}
"=== MONITOR FIN $(Get-Date -Format 'HH:mm:ss') ===" | Add-Content -LiteralPath $log
