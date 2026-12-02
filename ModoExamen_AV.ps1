param(
    [ValidateSet('OFF','ON')][string]$Accion = 'OFF'
)

# --- AllSaints: modo examen - gestor del antivirus (Bitdefender) ---
# OFF: apaga servicios y procesos de Bitdefender y verifica.
# ON : los reactiva (servicios + agente de bandeja) y verifica.
# NOTA: Bitdefenger tiene vigilante y puede revivir procesos; el script
#       informa de lo que quede vivo. Garantia total = candado de la bandeja.

$svcs = @('BDAppSrv','BDAuxSrv','BDProtSrv','bdredline','bdredline_agent','BDSafepaySrv')

if ($Accion -eq 'OFF') {
    Write-Host '== AllSaints: apagando Bitdefender (ventana de examen) =='
    foreach ($s in $svcs) {
        Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
    }
    Get-Process -Name 'bd*','vsserv*' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 3

    $v = @($svcs | Get-Service -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Running' })
    $p = @(Get-Process -Name 'bd*','vsserv*' -ErrorAction SilentlyContinue)

    if (-not $v -and $p.Count -eq 0) {
        Write-Host '  OK: Bitdefender completamente apagado.'
        Write-Host '  (Ojo: su vigilante puede revivirlo en pocos minutos. Si vuelve,'
        Write-Host '   pausalo con el icono candado de la bandeja durante el examen.)'
    } else {
        if ($v) { Write-Host '  AVISO: servicios aun activos:'; $v | ForEach-Object { Write-Host ('     - ' + $_.Name) } }
        if ($p.Count) { Write-Host ('  AVISO: procesos aun vivos: ' + $p.Count) }
        Write-Host '  Garantia total: icono candado de Bitdefender (bandeja) -> Pausar proteccion.'
    }
} else {
    Write-Host '== AllSaints: reactivando Bitdefender =='
    foreach ($s in $svcs) {
        if (Get-Service -Name $s -ErrorAction SilentlyContinue) {
            Start-Service -Name $s -ErrorAction SilentlyContinue
        }
    }
    if (-not (Get-Process -Name 'bdagent' -ErrorAction SilentlyContinue)) {
        $agent = 'C:\Program Files\Bitdefender\Bitdefender Security\bdagent.exe'
        if (Test-Path -LiteralPath $agent) { Start-Process -FilePath $agent }
    }
    Start-Sleep -Seconds 5

    $v = @($svcs | Get-Service -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Running' })
    $p = @(Get-Process -Name 'bd*','vsserv*' -ErrorAction SilentlyContinue)

    if ($v) {
        Write-Host ('  OK: servicios arriba: ' + (($v | ForEach-Object { $_.Name }) -join ', '))
    } else {
        Write-Host '  AVISO: ningun servicio arriba. El vigilante los revivede solo;'
        Write-Host '  si en unos minutos sigue igual, reinicia el equipo.'
    }
    if ($p.Count) { Write-Host ('  Procesos Bitdefender vivos: ' + $p.Count) }
}
