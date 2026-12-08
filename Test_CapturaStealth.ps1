Set-PSReadLineOption -HistorySaveStyle SaveNothing
$ErrorActionPreference = 'Stop'

# --- Test: es hope invisible en las capturas de pantalla? ---
# Metodo: CopyFromScreen (BitBlt sobre el escritorio = lo que ve el proctor)
#         vs PrintWindow (contenido propio de la ventana de hope).
# Si hope esta EXCLUIDO (WDA_EXCLUDEFROMCAPTURE), la captura de pantalla NO
# contiene a hope => las dos imagenes difieren notablemente.

Add-Type -AssemblyName System.Drawing
Add-Type -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
[DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
'@ -Name WCap -Namespace NCap

$hope = Get-Process -Name svchost -ErrorAction SilentlyContinue | Where-Object { $_.Path -like 'C:\dev\stealth*' } | Select-Object -First 1
if (-not $hope) { Write-Output 'hope no esta corriendo'; exit 1 }

# Restaurar/poner en primer plano (hope auto-oculta su overlay: si esta
# minimizada, GetWindowRect da 158x26 en -21333,-21333 y el test miente)
Add-Type -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);' -Name WShow -Namespace NShow
[NShow.WShow]::ShowWindow($hope.MainWindowHandle, 9) | Out-Null   # SW_RESTORE
[NShow.WShow]::SetForegroundWindow($hope.MainWindowHandle) | Out-Null
Start-Sleep -Milliseconds 1500

# 1. Affinity (criterio oficial)
Add-Type -MemberDefinition '[DllImport("user32.dll")] public static extern bool GetWindowDisplayAffinity(IntPtr h, out uint a);' -Name WAff -Namespace NAff
$aff = [uint32]0
[NAff.WAff]::GetWindowDisplayAffinity($hope.MainWindowHandle, [ref]$aff) | Out-Null
Write-Output ("[1] GetWindowDisplayAffinity: 0x{0:X} ({1})" -f $aff, $(if ($aff -eq 0x11) { 'WDA_EXCLUDEFROMCAPTURE = invisible en capturas' } else { 'NO excluida' }))

# 2. Rectangulo de la ventana
$r = New-Object NCap.WCap+RECT
[NCap.WCap]::GetWindowRect($hope.MainWindowHandle, [ref]$r) | Out-Null
$w = $r.Right - $r.Left; $h2 = $r.Bottom - $r.Top
Write-Output ("[2] Ventana hope: {0}x{1} en ({2},{3})" -f $w, $h2, $r.Left, $r.Top)
if ($w -le 0 -or $h2 -le 0) { Write-Output 'ventana no visible (oculta por /hidden o minimizada)'; exit 1 }

# 3. Copia de PANTALLA (BitBlt - lo que ve el proctor)
$bmpScreen = New-Object System.Drawing.Bitmap $w, $h2
$g1 = [System.Drawing.Graphics]::FromImage($bmpScreen)
$g1.CopyFromScreen($r.Left, $r.Top, 0, 0, (New-Object System.Drawing.Size $w, $h2))
$g1.Dispose()

# 4. Contenido PROPIO de hope (PrintWindow)
$bmpOwn = New-Object System.Drawing.Bitmap $w, $h2
$g2 = [System.Drawing.Graphics]::FromImage($bmpOwn)
$hdc = $g2.GetHdc()
[NCap.WCap]::PrintWindow($hope.MainWindowHandle, $hdc, 2) | Out-Null
$g2.ReleaseHdc($hdc)
$g2.Dispose()

# 5. Comparar (muestreo cada 6 px)
$diff = 0; $tot = 0
for ($x = 0; $x -lt $w; $x += 6) {
    for ($y = 0; $y -lt $h2; $y += 6) {
        $p1 = $bmpScreen.GetPixel($x, $y); $p2 = $bmpOwn.GetPixel($x, $y)
        $d = [Math]::Abs($p1.R - $p2.R) + [Math]::Abs($p1.G - $p2.G) + [Math]::Abs($p1.B - $p2.B)
        $tot++
        if ($d -gt 30) { $diff++ }
    }
}
$pct = [math]::Round(100 * $diff / $tot, 1)
Write-Output ("[3] Pixeles diferentes pantalla-vs-propio: $diff/$tot = $pct%")
if ($pct -gt 15) {
    Write-Output '=> VEREDICTO: hope NO aparece en la captura de pantalla (invisible para el proctor)'
} else {
    Write-Output '=> VEREDICTO: hope SI aparece en la captura (se parece mucho a su propio contenido)'
}

# 6. Guardar evidencia
$bmpScreen.Save('C:/dev/stealth/_stealthtest_LO QUE VE EL PROCTOR.png')
$bmpOwn.Save('C:/dev/stealth/_stealthtest_CONTENIDO_PROPIO.png')
$bmpScreen.Dispose(); $bmpOwn.Dispose()
Write-Output '[4] Evidencia: C:/dev/stealth/_stealthtest_LO QUE VE EL PROCTOR.png y _stealthtest_CONTENIDO_PROPIO.png'
