#Requires -Version 5.0
<#
    FN-OPTIMIZER v2 - Modernes Gaming Tweak Utility
    Abgerundete UI, Hover-Effekte, aktive Navigation, konsistentes
    Dark/Cyan Theme (passend zur Download-Website).
#>

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ---------- Farben (Dark / Cyan Theme) ----------
$colBg      = [System.Drawing.Color]::FromArgb(10,13,18)
$colSide    = [System.Drawing.Color]::FromArgb(7,9,13)
$colPanel   = [System.Drawing.Color]::FromArgb(17,21,29)
$colCard    = [System.Drawing.Color]::FromArgb(20,24,33)
$colAccent  = [System.Drawing.Color]::FromArgb(0,212,255)
$colAccent2 = [System.Drawing.Color]::FromArgb(124,92,255)
$colText    = [System.Drawing.Color]::White
$colSubText = [System.Drawing.Color]::FromArgb(140,148,163)
$colLog     = [System.Drawing.Color]::FromArgb(120,220,255)
$colNavAct  = [System.Drawing.Color]::FromArgb(20,26,38)

# ---------- Helper ----------
function New-Pt($x,$y) { New-Object System.Drawing.Point($x,$y) }
function New-Sz($w,$h) { New-Object System.Drawing.Size($w,$h) }

function Set-Rounded($ctrl, $radius) {
    $w = $ctrl.Width; $h = $ctrl.Height
    if ($w -lt 1 -or $h -lt 1) { return }
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc(0,0,$radius,$radius,180,90)
    $path.AddArc(($w-$radius),0,$radius,$radius,270,90)
    $path.AddArc(($w-$radius),($h-$radius),$radius,$radius,0,90)
    $path.AddArc(0,($h-$radius),$radius,$radius,90,90)
    $path.CloseFigure()
    $ctrl.Region = New-Object System.Drawing.Region($path)
}

function Write-Log {
    param([string]$msg)
    $logBox.AppendText("[$(Get-Date -Format 'HH:mm:ss')] $msg`r`n")
    $logBox.SelectionStart = $logBox.Text.Length
    $logBox.ScrollToCaret()
}

function Set-RegValue {
    param($Path, $Name, $Value, $Type = "DWord")
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

function New-SectionLabel($text, $x, $y, $parent) {
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = $text
    $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 15, [System.Drawing.FontStyle]::Bold)
    $lbl.ForeColor = $colText
    $lbl.AutoSize = $true
    $lbl.Location = New-Pt $x $y
    $parent.Controls.Add($lbl)
    return $lbl
}

function New-SubLabel($text, $x, $y, $parent) {
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = $text
    $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $lbl.ForeColor = $colSubText
    $lbl.AutoSize = $true
    $lbl.Location = New-Pt $x $y
    $parent.Controls.Add($lbl)
    return $lbl
}

function New-Check($text, $x, $y, $parent, $checked = $true) {
    $cb = New-Object System.Windows.Forms.CheckBox
    $cb.Text = $text
    $cb.AutoSize = $true
    $cb.ForeColor = $colText
    $cb.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)
    $cb.Location = New-Pt $x $y
    $cb.Checked = $checked
    $parent.Controls.Add($cb)
    return $cb
}

function New-ActionButton($text, $x, $y, $w, $h, $parent, $action, $primary = $true) {
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $text
    $btn.Location = New-Pt $x $y
    $btn.Size = New-Sz $w $h
    $btn.FlatStyle = "Flat"
    $btn.FlatAppearance.BorderSize = 0
    $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
    if ($primary) {
        $btn.BackColor = $colAccent
        $btn.ForeColor = [System.Drawing.Color]::Black
        $hoverCol = [System.Drawing.Color]::FromArgb(60,225,255)
    } else {
        $btn.BackColor = $colCard
        $btn.ForeColor = $colText
        $hoverCol = [System.Drawing.Color]::FromArgb(30,35,46)
    }
    $btn.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
    $normalCol = $btn.BackColor
    $btn.Add_MouseEnter({ $btn.BackColor = $hoverCol }.GetNewClosure())
    $btn.Add_MouseLeave({ $btn.BackColor = $normalCol }.GetNewClosure())
    $btn.Add_Click($action)
    $parent.Controls.Add($btn)
    Set-Rounded $btn 8
    return $btn
}

function New-Card($x, $y, $w, $h, $parent) {
    $card = New-Object System.Windows.Forms.Panel
    $card.Location = New-Pt $x $y
    $card.Size = New-Sz $w $h
    $card.BackColor = $colCard
    $parent.Controls.Add($card)
    Set-Rounded $card 12
    return $card
}

# ================= TWEAK-FUNKTIONEN =================
function Tweak-UltimatePower {
    Write-Log "Aktiviere Ultimate Performance Energieplan..."
    powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 | Out-Null
    $g = (powercfg -list | Select-String "Ultimate Performance").ToString().Split()[3]
    if ($g) { powercfg -setactive $g }
    Write-Log "OK: Ultimate Performance aktiv."
}
function Tweak-DisableGameDVR {
    Write-Log "Deaktiviere Game DVR / Xbox Game Bar..."
    Set-RegValue "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0
    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" 0
    Write-Log "OK."
}
function Tweak-GpuScheduling {
    Write-Log "Aktiviere Hardware GPU-Planung..."
    Set-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode" 2
    Write-Log "OK (Neustart noetig)."
}
function Tweak-DisableFSE {
    Write-Log "Deaktiviere Fullscreen Optimizations..."
    Set-RegValue "HKCU:\System\GameConfigStore" "GameDVR_FSEBehaviorMode" 2
    Set-RegValue "HKCU:\System\GameConfigStore" "GameDVR_DXGIHonorFSEWindowsCompatible" 1
    Write-Log "OK."
}
function Tweak-VisualEffects {
    Write-Log "Stelle visuelle Effekte auf beste Leistung..."
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" 2
    Write-Log "OK (teilweise erst nach Neustart sichtbar)."
}
function Tweak-NagleOff {
    Write-Log "Deaktiviere Nagle's Algorithm..."
    $ifPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    Get-ChildItem $ifPath | ForEach-Object {
        Set-RegValue $_.PSPath "TcpAckFrequency" 1
        Set-RegValue $_.PSPath "TCPNoDelay" 1
    }
    Write-Log "OK (Neustart noetig)."
}
function Tweak-NetworkThrottling {
    Write-Log "Deaktiviere Network Throttling Index..."
    Set-RegValue "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex" 0xffffffff
    Set-RegValue "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "SystemResponsiveness" 0
    Write-Log "OK."
}
function Tweak-SetDNS {
    Write-Log "Setze DNS auf Cloudflare (1.1.1.1 / 1.0.0.1)..."
    $adapters = Get-DnsClient | Where-Object { $_.InterfaceAlias -notmatch "Loopback" }
    foreach ($a in $adapters) {
        try { Set-DnsClientServerAddress -InterfaceIndex $a.InterfaceIndex -ServerAddresses ("1.1.1.1","1.0.0.1") -ErrorAction SilentlyContinue } catch {}
    }
    Write-Log "OK."
}
function Test-Ping {
    Write-Log "Teste Ping zu 1.1.1.1 ..."
    $r = Test-Connection -ComputerName 1.1.1.1 -Count 4 -ErrorAction SilentlyContinue
    if ($r) {
        $avg = ($r | Measure-Object -Property ResponseTime -Average).Average
        Write-Log "Durchschnitt: $([math]::Round($avg,1)) ms"
    } else { Write-Log "Ping fehlgeschlagen." }
}
function Tweak-DisableService($name) {
    try {
        Stop-Service -Name $name -Force -ErrorAction SilentlyContinue
        Set-Service -Name $name -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Log "Dienst '$name' deaktiviert."
    } catch { Write-Log "Konnte '$name' nicht deaktivieren." }
}
function Remove-Bloatware($pkg) {
    try {
        Get-AppxPackage -Name $pkg -AllUsers -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue
        Write-Log "Entfernt: $pkg"
    } catch { Write-Log "Konnte $pkg nicht entfernen (evtl. nicht installiert)." }
}
function Create-RestorePoint {
    Write-Log "Erstelle Wiederherstellungspunkt..."
    try {
        Enable-ComputerRestore -Drive "$($env:SystemDrive)\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "FN-Optimizer Backup" -RestorePointType "MODIFY_SETTINGS"
        Write-Log "Wiederherstellungspunkt erstellt."
    } catch { Write-Log "Fehler: $($_.Exception.Message)" }
}

# ================= FORM =================
$form = New-Object System.Windows.Forms.Form
$form.Text = "FN-Optimizer"
$form.Size = New-Sz 1000 700
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false
$form.BackColor = $colBg
$form.Font = New-Object System.Drawing.Font("Segoe UI", 9)

# Header
$header = New-Object System.Windows.Forms.Panel
$header.Size = New-Sz 1000 56
$header.Location = New-Pt 0 0
$header.BackColor = $colSide
$form.Controls.Add($header)

$logoDot = New-Object System.Windows.Forms.Panel
$logoDot.Size = New-Sz 10 10
$logoDot.Location = New-Pt 20 23
$logoDot.BackColor = $colAccent
$header.Controls.Add($logoDot)
Set-Rounded $logoDot 10

$logoLbl = New-Object System.Windows.Forms.Label
$logoLbl.Text = "FN-OPTIMIZER"
$logoLbl.ForeColor = $colText
$logoLbl.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
$logoLbl.AutoSize = $true
$logoLbl.Location = New-Pt 38 16
$header.Controls.Add($logoLbl)

$verLbl = New-Object System.Windows.Forms.Label
$verLbl.Text = "v2.0  |  Gaming Performance Suite"
$verLbl.ForeColor = $colSubText
$verLbl.Font = New-Object System.Drawing.Font("Segoe UI", 8.5)
$verLbl.AutoSize = $true
$verLbl.Location = New-Pt 780 20
$header.Controls.Add($verLbl)

# Sidebar
$sidebar = New-Object System.Windows.Forms.Panel
$sidebar.Size = New-Sz 210 620
$sidebar.Location = New-Pt 0 56
$sidebar.BackColor = $colSide
$form.Controls.Add($sidebar)

# Content-Container
$content = New-Object System.Windows.Forms.Panel
$content.Size = New-Sz 790 560
$content.Location = New-Pt 210 56
$content.BackColor = $colBg
$form.Controls.Add($content)

$panels = @{}
function New-Page($name) {
    $p = New-Object System.Windows.Forms.Panel
    $p.Size = New-Sz 790 560
    $p.Location = New-Pt 0 0
    $p.BackColor = $colBg
    $p.Visible = $false
    $content.Controls.Add($p)
    $panels[$name] = $p
    return $p
}
function Show-Page($name) {
    foreach ($k in $panels.Keys) { $panels[$k].Visible = $false }
    $panels[$name].Visible = $true
}

# ---------- Seite: Dashboard ----------
$pgHome = New-Page "home"
New-SectionLabel "Dashboard" 30 25 $pgHome | Out-Null
New-SubLabel "Live-Systemstatus und Schnellzugriff" 30 55 $pgHome | Out-Null

$cardCpu = New-Card 30 90 220 90 $pgHome
New-SubLabel "CPU AUSLASTUNG" 18 14 $cardCpu | Out-Null
$cpuLbl = New-Object System.Windows.Forms.Label
$cpuLbl.Text = "--%"
$cpuLbl.ForeColor = $colAccent
$cpuLbl.Font = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
$cpuLbl.AutoSize = $true
$cpuLbl.Location = New-Pt 16 34
$cardCpu.Controls.Add($cpuLbl)

$cardRam = New-Card 265 90 220 90 $pgHome
New-SubLabel "RAM AUSLASTUNG" 18 14 $cardRam | Out-Null
$ramLbl = New-Object System.Windows.Forms.Label
$ramLbl.Text = "--%"
$ramLbl.ForeColor = $colAccent2
$ramLbl.Font = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
$ramLbl.AutoSize = $true
$ramLbl.Location = New-Pt 16 34
$cardRam.Controls.Add($ramLbl)

$cardStatus = New-Card 500 90 260 90 $pgHome
New-SubLabel "STATUS" 18 14 $cardStatus | Out-Null
$statusLbl = New-Object System.Windows.Forms.Label
$statusLbl.Text = "Bereit"
$statusLbl.ForeColor = [System.Drawing.Color]::FromArgb(80,230,150)
$statusLbl.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
$statusLbl.AutoSize = $true
$statusLbl.Location = New-Pt 16 34
$cardStatus.Controls.Add($statusLbl)

$infoCard = New-Card 30 200 730 130 $pgHome
$infoText = "Willkommen bei FN-Optimizer.`n`nWaehle links eine Kategorie: Debloat, Netzwerk, Performance, Services oder BIOS-Guide.`nEmpfehlung: Zuerst einen Wiederherstellungspunkt erstellen, danach Tweaks anwenden und neu starten."
$infoLbl = New-Object System.Windows.Forms.Label
$infoLbl.Text = $infoText
$infoLbl.ForeColor = $colSubText
$infoLbl.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)
$infoLbl.AutoSize = $true
$infoLbl.Location = New-Pt 20 18
$infoCard.Controls.Add($infoLbl)

New-ActionButton "Wiederherstellungspunkt erstellen" 30 350 260 38 $pgHome { Create-RestorePoint } $true
New-ActionButton "Ping-Test (1.1.1.1)" 305 350 200 38 $pgHome { Test-Ping } $false

# ---------- Seite: Debloat ----------
$pgDebloat = New-Page "debloat"
New-SectionLabel "Debloat" 30 25 $pgDebloat | Out-Null
New-SubLabel "Unnoetige Windows-Apps entfernen" 30 55 $pgDebloat | Out-Null

$bloatApps = @(
    @{ Name="Xbox App"; Pkg="Microsoft.XboxApp" }
    @{ Name="Xbox Game Overlay"; Pkg="Microsoft.XboxGamingOverlay" }
    @{ Name="3D Viewer"; Pkg="Microsoft.Microsoft3DViewer" }
    @{ Name="Mixed Reality Portal"; Pkg="Microsoft.MixedReality.Portal" }
    @{ Name="Skype"; Pkg="Microsoft.SkypeApp" }
    @{ Name="Bing Wetter"; Pkg="Microsoft.BingWeather" }
    @{ Name="Bing News"; Pkg="Microsoft.BingNews" }
    @{ Name="Solitaire Collection"; Pkg="Microsoft.MicrosoftSolitaireCollection" }
    @{ Name="Feedback Hub"; Pkg="Microsoft.WindowsFeedbackHub" }
    @{ Name="Get Help"; Pkg="Microsoft.GetHelp" }
    @{ Name="OneNote (Store-Version)"; Pkg="Microsoft.Office.OneNote" }
    @{ Name="Ihr Startvorteil (Tipps)"; Pkg="Microsoft.Getstarted" }
)
$listCard = New-Card 30 90 730 340 $pgDebloat
$debloatChecks = @()
$dy = 20
foreach ($app in $bloatApps) {
    $cb = New-Check $app.Name 25 $dy $listCard $true
    $debloatChecks += @{ Box=$cb; Pkg=$app.Pkg }
    $dy += 27
}
New-ActionButton "Ausgewaehlte entfernen" 30 445 220 38 $pgDebloat {
    foreach ($item in $debloatChecks) {
        if ($item.Box.Checked) { Remove-Bloatware $item.Pkg }
    }
    Write-Log "Debloat abgeschlossen."
} $true

# ---------- Seite: Netzwerk ----------
$pgNet = New-Page "netz"
New-SectionLabel "Netzwerk" 30 25 $pgNet | Out-Null
New-SubLabel "Weniger Ping, stabilere Verbindung" 30 55 $pgNet | Out-Null

$netCard = New-Card 30 90 730 160 $pgNet
$cbNagle = New-Check "Nagle's Algorithm deaktivieren" 25 20 $netCard
$cbDns   = New-Check "DNS auf Cloudflare (1.1.1.1) setzen" 25 55 $netCard
$cbThrot = New-Check "Network Throttling Index deaktivieren" 25 90 $netCard

New-ActionButton "Ausgewaehlte anwenden" 30 270 220 38 $pgNet {
    if ($cbNagle.Checked) { Tweak-NagleOff }
    if ($cbDns.Checked)   { Tweak-SetDNS }
    if ($cbThrot.Checked) { Tweak-NetworkThrottling }
    Write-Log "Netzwerk-Tweaks abgeschlossen."
} $true
New-ActionButton "Ping-Test" 265 270 150 38 $pgNet { Test-Ping } $false

# ---------- Seite: Performance ----------
$pgPerf = New-Page "perf"
New-SectionLabel "Performance" 30 25 $pgPerf | Out-Null
New-SubLabel "Mehr FPS, weniger Input-Delay" 30 55 $pgPerf | Out-Null

$perfCard = New-Card 30 90 730 220 $pgPerf
$cbPower = New-Check "Ultimate Performance Energieplan" 25 20 $perfCard
$cbDvr   = New-Check "Game DVR / Xbox Game Bar deaktivieren" 25 55 $perfCard
$cbGpu   = New-Check "Hardware GPU-Planung aktivieren" 25 90 $perfCard
$cbFse   = New-Check "Fullscreen Optimizations deaktivieren" 25 125 $perfCard
$cbVisual= New-Check "Visuelle Effekte auf 'Beste Leistung'" 25 160 $perfCard

New-ActionButton "Ausgewaehlte anwenden" 30 330 220 38 $pgPerf {
    if ($cbPower.Checked)  { Tweak-UltimatePower }
    if ($cbDvr.Checked)    { Tweak-DisableGameDVR }
    if ($cbGpu.Checked)    { Tweak-GpuScheduling }
    if ($cbFse.Checked)    { Tweak-DisableFSE }
    if ($cbVisual.Checked) { Tweak-VisualEffects }
    Write-Log "Performance-Tweaks abgeschlossen. Neustart empfohlen."
} $true

# ---------- Seite: Services ----------
$pgSvc = New-Page "svc"
New-SectionLabel "Services" 30 25 $pgSvc | Out-Null
New-SubLabel "Unnoetige Hintergrunddienste deaktivieren" 30 55 $pgSvc | Out-Null

$svcCard = New-Card 30 90 730 160 $pgSvc
$svcList = @(
    @{ Name="SysMain (Superfetch)"; Svc="SysMain" }
    @{ Name="Connected User Experiences (Telemetrie)"; Svc="DiagTrack" }
    @{ Name="Fax-Dienst"; Svc="Fax" }
    @{ Name="Remote-Registrierung"; Svc="RemoteRegistry" }
)
$svcChecks = @()
$sy = 20
foreach ($s in $svcList) {
    $cb = New-Check $s.Name 25 $sy $svcCard $true
    $svcChecks += @{ Box=$cb; Svc=$s.Svc }
    $sy += 35
}
New-ActionButton "Ausgewaehlte deaktivieren" 30 270 220 38 $pgSvc {
    foreach ($item in $svcChecks) {
        if ($item.Box.Checked) { Tweak-DisableService $item.Svc }
    }
    Write-Log "Services angepasst."
} $true

# ---------- Seite: BIOS-Guide ----------
$pgBios = New-Page "bios"
New-SectionLabel "BIOS-Guide" 30 25 $pgBios | Out-Null
New-SubLabel "Manuell im UEFI einzustellen" 30 55 $pgBios | Out-Null

$biosCard = New-Card 30 90 730 400 $pgBios
$biosText = "BIOS-Einstellungen koennen aus Sicherheitsgruenden nicht per Software`ngesetzt werden - das muss manuell im UEFI/BIOS erfolgen`n(Taste beim Start: meist ENTF, F2 oder F10, je nach Mainboard).`n`nEmpfohlene Einstellungen fuer Ryzen 7 3800X / RTX 3070:`n`n- XMP / DOCP Profil aktivieren (RAM auf volle Geschwindigkeit)`n- Precision Boost Overdrive (PBO) -> Advanced/Enabled`n- Core Performance Boost -> Enabled`n- Resizable BAR / Smart Access Memory -> Enabled`n- Above 4G Decoding -> Enabled`n- Fast Boot -> Disabled (vermeidet Bootprobleme)`n- Nicht benoetigte Onboard-Geraete deaktivieren`n`nTipp: Nach jeder Aenderung einzeln testen und Stabilitaet pruefen."
$biosLbl = New-Object System.Windows.Forms.Label
$biosLbl.Text = $biosText
$biosLbl.ForeColor = $colSubText
$biosLbl.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)
$biosLbl.AutoSize = $true
$biosLbl.Location = New-Pt 20 20
$biosCard.Controls.Add($biosLbl)

# ---------- Sidebar-Navigation ----------
$navItems = @(
    @{ Text="Dashboard";    Icon="●"; Page="home" }
    @{ Text="Debloat";      Icon="◆"; Page="debloat" }
    @{ Text="Netzwerk";     Icon="◆"; Page="netz" }
    @{ Text="Performance";  Icon="◆"; Page="perf" }
    @{ Text="Services";     Icon="◆"; Page="svc" }
    @{ Text="BIOS-Guide";   Icon="◆"; Page="bios" }
)
$navButtons = @{}
$ny = 20
foreach ($item in $navItems) {
    $navBtn = New-Object System.Windows.Forms.Button
    $navBtn.Text = "$($item.Icon)  $($item.Text)"
    $navBtn.Size = New-Sz 190 44
    $navBtn.Location = New-Pt 10 $ny
    $navBtn.FlatStyle = "Flat"
    $navBtn.FlatAppearance.BorderSize = 0
    $navBtn.BackColor = $colSide
    $navBtn.ForeColor = $colSubText
    $navBtn.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)
    $navBtn.TextAlign = "MiddleLeft"
    $navBtn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $pageName = $item.Page
    $navBtn.Add_Click({
        foreach ($k in $navButtons.Keys) {
            $navButtons[$k].BackColor = $colSide
            $navButtons[$k].ForeColor = $colSubText
        }
        $navButtons[$pageName].BackColor = $colNavAct
        $navButtons[$pageName].ForeColor = $colAccent
        Show-Page $pageName
    }.GetNewClosure())
    $sidebar.Controls.Add($navBtn)
    Set-Rounded $navBtn 8
    $navButtons[$item.Page] = $navBtn
    $ny += 50
}
$navButtons["home"].BackColor = $colNavAct
$navButtons["home"].ForeColor = $colAccent

# ---------- Log-Box ----------
$logCard = New-Card 210 626 780 44 $form
$logBox = New-Object System.Windows.Forms.TextBox
$logBox.Multiline = $true
$logBox.ScrollBars = "Vertical"
$logBox.ReadOnly = $true
$logBox.Location = New-Pt 10 6
$logBox.Size = New-Sz 760 32
$logBox.BackColor = $colCard
$logBox.ForeColor = $colLog
$logBox.BorderStyle = "None"
$logBox.Font = New-Object System.Drawing.Font("Consolas", 9)
$logCard.Controls.Add($logBox)

# ---------- Live-Stats Timer ----------
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 2000
$timer.Add_Tick({
    try {
        $cpu = (Get-Counter '\Prozessor(_Total)\Prozessorzeit (%)' -ErrorAction SilentlyContinue).CounterSamples[0].CookedValue
        if (-not $cpu) { $cpu = (Get-Counter '\Processor(_Total)\% Processor Time' -ErrorAction SilentlyContinue).CounterSamples[0].CookedValue }
        $os = Get-CimInstance Win32_OperatingSystem
        $ramUsed = [math]::Round((($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize) * 100, 0)
        $cpuLbl.Text = "$([math]::Round($cpu,0))%"
        $ramLbl.Text = "$ramUsed%"
    } catch {}
})
$timer.Start()

Show-Page "home"
Write-Log "FN-Optimizer bereit. Waehle links eine Kategorie."

[void]$form.ShowDialog()
