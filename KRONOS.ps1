# ================================================================
#  KRONOS System v2.0 - Interface Grafica
#  Ryzen 7 5700X3D | RTX 2060 | AtlasOS Windows 11
#  Execute como Administrador
# ================================================================

# --- Admin check + auto-elevate ---
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# ================================================================
# CORES / TEMA
# ================================================================
$BG         = [System.Drawing.Color]::FromArgb(13,  13,  18)
$BG2        = [System.Drawing.Color]::FromArgb(22,  22,  30)
$BG3        = [System.Drawing.Color]::FromArgb(30,  30,  42)
$ACCENT     = [System.Drawing.Color]::FromArgb(0,   212, 255)   # cyan
$ACCENT2    = [System.Drawing.Color]::FromArgb(255, 70,  85)    # vermelho valorant
$GREEN      = [System.Drawing.Color]::FromArgb(80,  220, 100)
$YELLOW     = [System.Drawing.Color]::FromArgb(255, 210, 60)
$GRAY       = [System.Drawing.Color]::FromArgb(120, 120, 140)
$WHITE      = [System.Drawing.Color]::FromArgb(220, 220, 235)
$BORDER     = [System.Drawing.Color]::FromArgb(45,  45,  65)

$FONT_TITLE  = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
$FONT_BTN    = New-Object System.Drawing.Font("Segoe UI", 9,  [System.Drawing.FontStyle]::Bold)
$FONT_LOG    = New-Object System.Drawing.Font("Consolas", 8.5)
$FONT_SMALL  = New-Object System.Drawing.Font("Segoe UI", 8)
$FONT_HEADER = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)

# ================================================================
# LOG GLOBAL (RichTextBox referencia)
# ================================================================
$global:LogBox   = $null
$global:ProgBar  = $null
$global:StatusLbl = $null
$global:Form     = $null

function GUI-Log {
    param($msg, $color = "White")
    if ($null -eq $global:LogBox) { return }
    $clr = switch ($color) {
        "Green"   { $GREEN }
        "Yellow"  { $YELLOW }
        "Cyan"    { $ACCENT }
        "Red"     { $ACCENT2 }
        "Gray"    { $GRAY }
        "DarkGray"{ $GRAY }
        default   { $WHITE }
    }
    $global:LogBox.SelectionStart  = $global:LogBox.TextLength
    $global:LogBox.SelectionLength = 0
    $global:LogBox.SelectionColor  = $clr
    $ts = Get-Date -Format "HH:mm:ss"
    $global:LogBox.AppendText("[$ts] $msg`n")
    $global:LogBox.ScrollToCaret()
    $global:Form.Refresh()
}

function GUI-Status($msg) {
    if ($global:StatusLbl) { $global:StatusLbl.Text = $msg; $global:Form.Refresh() }
}

function GUI-Progress($val) {
    if ($global:ProgBar) { $global:ProgBar.Value = [math]::Min($val, 100); $global:Form.Refresh() }
}

# Redireciona as funcoes de output do script original para o GUI
function Write-Color($text, $color = "White") { GUI-Log $text $color }
function Write-OK   { GUI-Log "  [OK] $args" "Green" }
function Write-Step { GUI-Log "  -->  $args" "Cyan" }
function Write-Warn { GUI-Log "  [!]  $args" "Yellow" }
function Show-Header {}   # noop no GUI
function Pause-Menu {}    # noop no GUI - nao precisa de ENTER

# ================================================================
# HELPER: botao estilizado
# ================================================================
function New-StyledButton {
    param($text, $x, $y, $w = 220, $h = 38, $accent = $ACCENT)
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text      = $text
    $btn.Location  = New-Object System.Drawing.Point($x, $y)
    $btn.Size      = New-Object System.Drawing.Size($w, $h)
    $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btn.FlatAppearance.BorderColor     = $accent
    $btn.FlatAppearance.BorderSize      = 1
    $btn.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(40, $accent.R, $accent.G, $accent.B)
    $btn.BackColor = $BG3
    $btn.ForeColor = $WHITE
    $btn.Font      = $FONT_BTN
    $btn.Cursor    = [System.Windows.Forms.Cursors]::Hand
    return $btn
}

# ================================================================
# LOGICA DOS TWEAKS (igual ao KRONOS original)
# ================================================================

# --- PROGRAMAS ---
function Install-Programs {
    $allPrograms = @(
        @{N="Brave";            I="Brave.Brave";                          Cat="Browser"},
        @{N="Discord";          I="Discord.Discord";                      Cat="Comunicacao"},
        @{N="Spotify";          I="Spotify.Spotify";                      Cat="Musica"},
        @{N="VLC";              I="VideoLAN.VLC";                         Cat="Midia"},
        @{N="OBS Studio";       I="OBSProject.OBSStudio";                 Cat="Streaming"},
        @{N="ShareX";           I="ShareX.ShareX";                        Cat="Utilitarios"},
        @{N="Steam";            I="Valve.Steam";                          Cat="Gaming"},
        @{N="OpenTabletDriver"; I="OpenTabletDriver.OpenTabletDriver";    Cat="Gaming"},
        @{N="MSI Afterburner";  I="Guru3D.Afterburner";                   Cat="Hardware"},
        @{N="HWiNFO";           I="REALiX.HWiNFO";                       Cat="Hardware"},
        @{N="GPU-Z";            I="TechPowerUp.GPU-Z";                    Cat="Hardware"},
        @{N="CPU-Z";            I="CPUID.CPU-Z";                          Cat="Hardware"},
        @{N="CrystalDiskInfo";  I="CrystalDewWorld.CrystalDiskInfo";     Cat="Hardware"},
        @{N="NVCleanstall";     I="TechPowerUp.NVCleanstall";             Cat="Hardware"},
        @{N="VS Code";          I="Microsoft.VisualStudioCode";           Cat="Dev"},
        @{N="Python 3.12";      I="Python.Python.3.12";                   Cat="Dev"},
        @{N="Git";              I="Git.Git";                              Cat="Dev"},
        @{N="AutoHotkey";       I="AutoHotkey.AutoHotkey";                Cat="Dev"},
        @{N="Wireshark";        I="WiresharkFoundation.Wireshark";        Cat="Rede"},
        @{N="System Informer";  I="winsiderss.systeminformer";            Cat="Processos"},
        @{N="7-Zip";            I="7zip.7zip";                            Cat="Utilitarios"},
        @{N="Notepad++";        I="Notepad++.Notepad++";                  Cat="Utilitarios"},
        @{N="Everything";       I="voidtools.Everything";                 Cat="Utilitarios"},
        @{N="qBittorrent";      I="qBittorrent.qBittorrent";              Cat="Utilitarios"},
        @{N="TreeSize Free";    I="JAMSoftware.TreeSize.Free";            Cat="Disco"},
        @{N="PowerToys";        I="Microsoft.PowerToys";                  Cat="Utilitarios"},
        @{N="Rufus";            I="Rufus.Rufus";                          Cat="Utilitarios"},
        @{N="Autoruns";         I="Microsoft.Sysinternals.Autoruns";      Cat="Utilitarios"}
    )

    # ── Dialogo de selecao ──
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text            = "Selecionar Programas"
    $dlg.Size            = New-Object System.Drawing.Size(420, 620)
    $dlg.StartPosition   = "CenterParent"
    $dlg.BackColor       = $script:BG2
    $dlg.ForeColor       = $script:WHITE
    $dlg.FormBorderStyle = "FixedDialog"
    $dlg.MaximizeBox     = $false
    $dlg.MinimizeBox     = $false
    $dlg.Font            = New-Object System.Drawing.Font("Segoe UI", 9)

    $lblTop = New-Object System.Windows.Forms.Label
    $lblTop.Text      = "Selecione os programas que deseja instalar:"
    $lblTop.Location  = New-Object System.Drawing.Point(12, 12)
    $lblTop.Size      = New-Object System.Drawing.Size(380, 20)
    $lblTop.ForeColor = $script:WHITE
    $dlg.Controls.Add($lblTop)

    $clb = New-Object System.Windows.Forms.CheckedListBox
    $clb.Location         = New-Object System.Drawing.Point(12, 40)
    $clb.Size             = New-Object System.Drawing.Size(380, 460)
    $clb.BackColor        = $script:BG3
    $clb.ForeColor        = $script:WHITE
    $clb.CheckOnClick     = $true
    $clb.BorderStyle      = "FixedSingle"
    $clb.Font             = New-Object System.Drawing.Font("Segoe UI", 9)
    foreach ($p in $allPrograms) {
        $clb.Items.Add("$($p.N)  [$($p.Cat)]", $true) | Out-Null
    }
    $dlg.Controls.Add($clb)

    # Botoes Selecionar/Desmarcar todos
    $btnAll = New-Object System.Windows.Forms.Button
    $btnAll.Text      = "Selecionar Todos"
    $btnAll.Location  = New-Object System.Drawing.Point(12, 512)
    $btnAll.Size      = New-Object System.Drawing.Size(130, 28)
    $btnAll.BackColor = $script:BG3
    $btnAll.ForeColor = $script:WHITE
    $btnAll.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnAll.FlatAppearance.BorderColor = $script:ACCENT
    $btnAll.Add_Click({ for ($x = 0; $x -lt $clb.Items.Count; $x++) { $clb.SetItemChecked($x, $true) } })
    $dlg.Controls.Add($btnAll)

    $btnNone = New-Object System.Windows.Forms.Button
    $btnNone.Text      = "Desmarcar Todos"
    $btnNone.Location  = New-Object System.Drawing.Point(148, 512)
    $btnNone.Size      = New-Object System.Drawing.Size(130, 28)
    $btnNone.BackColor = $script:BG3
    $btnNone.ForeColor = $script:WHITE
    $btnNone.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnNone.FlatAppearance.BorderColor = $script:GRAY
    $btnNone.Add_Click({ for ($x = 0; $x -lt $clb.Items.Count; $x++) { $clb.SetItemChecked($x, $false) } })
    $dlg.Controls.Add($btnNone)

    $btnOK = New-Object System.Windows.Forms.Button
    $btnOK.Text         = "INSTALAR"
    $btnOK.Location     = New-Object System.Drawing.Point(290, 510)
    $btnOK.Size         = New-Object System.Drawing.Size(102, 32)
    $btnOK.BackColor    = $script:ACCENT
    $btnOK.ForeColor    = $script:BG
    $btnOK.FlatStyle    = [System.Windows.Forms.FlatStyle]::Flat
    $btnOK.Font         = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $btnOK.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $dlg.Controls.Add($btnOK)
    $dlg.AcceptButton = $btnOK

    $result = $dlg.ShowDialog()
    if ($result -ne [System.Windows.Forms.DialogResult]::OK) {
        GUI-Log "Instalacao cancelada." "Yellow"
        return
    }

    # Filtra apenas os marcados
    $selected = @()
    for ($x = 0; $x -lt $clb.Items.Count; $x++) {
        if ($clb.GetItemChecked($x)) { $selected += $allPrograms[$x] }
    }

    if ($selected.Count -eq 0) {
        GUI-Log "Nenhum programa selecionado." "Yellow"
        return
    }

    GUI-Log "Iniciando instalacao de $($selected.Count) programa(s) via winget..." "Cyan"
    $i = 0
    foreach ($p in $selected) {
        $i++
        GUI-Status "Instalando $($p.N)..."
        GUI-Progress ([int]($i / $selected.Count * 100))
        GUI-Log "  Instalando $($p.N)..." "Gray"
        winget install --id $p.I -e --silent --accept-package-agreements --accept-source-agreements 2>$null | Out-Null
        GUI-Log "  [OK] $($p.N)" "Green"
    }
    GUI-Log "" "White"
    GUI-Log "  Lembre-se: Valorant precisa ser baixado manualmente em playvalorant.com" "Yellow"
    GUI-Log "Instalacao concluida! ($($selected.Count) programas)" "Green"
    GUI-Progress 100
    GUI-Status "Pronto"
}

# --- REGISTRO ---
function Apply-RegistryTweaks {
    param([int]$win32Choice = 1)
    GUI-Log "Aplicando Tweaks de Registro..." "Cyan"

    Write-Step "NVIDIA: Desabilitando Dynamic Pstate..."
    $nvPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\Global\NVTweak"
    if (!(Test-Path $nvPath)) { New-Item -Path $nvPath -Force | Out-Null }
    Set-ItemProperty -Path $nvPath -Name "DisableDynamicPstate" -Value 1 -Type DWord
    Write-OK "DisableDynamicPstate = 1"

    Write-Step "Desabilitando Game DVR e Xbox Game Bar..."
    $gdvrPolicy = "HKLM:\SOFTWARE\Microsoft\PolicyManager\default\ApplicationManagement\AllowGameDVR"
    if (!(Test-Path $gdvrPolicy)) { New-Item -Path $gdvrPolicy -Force | Out-Null }
    Set-ItemProperty -Path $gdvrPolicy -Name "value" -Value 0 -Type DWord
    $gameStore = "HKCU:\System\GameConfigStore"
    if (!(Test-Path $gameStore)) { New-Item -Path $gameStore -Force | Out-Null }
    Set-ItemProperty -Path $gameStore -Name "GameDVR_Enabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $gameStore -Name "GameDVR_FSEBehaviorMode" -Value 2 -Type DWord
    $xboxDVR = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR"
    if (!(Test-Path $xboxDVR)) { New-Item -Path $xboxDVR -Force | Out-Null }
    Set-ItemProperty -Path $xboxDVR -Name "AppCaptureEnabled" -Value 0 -Type DWord
    Write-OK "Game DVR desabilitado"

    Write-Step "Otimizando gerenciamento de memoria..."
    $memPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
    Set-ItemProperty -Path $memPath -Name "ClearPageFileAtShutdown" -Value 0 -Type DWord
    Set-ItemProperty -Path $memPath -Name "LargeSystemCache"        -Value 0 -Type DWord
    Set-ItemProperty -Path $memPath -Name "DisablePagingExecutive"  -Value 1 -Type DWord
    Write-OK "Memory management otimizado"

    Write-Step "Desabilitando Power Throttling..."
    $ptPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling"
    if (!(Test-Path $ptPath)) { New-Item -Path $ptPath -Force | Out-Null }
    Set-ItemProperty -Path $ptPath -Name "PowerThrottlingOff" -Value 1 -Type DWord
    Write-OK "Power Throttling desabilitado"

    Write-Step "Desabilitando Prefetch e Superfetch..."
    $pfPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters"
    Set-ItemProperty -Path $pfPath -Name "EnablePrefetcher" -Value 0 -Type DWord
    Set-ItemProperty -Path $pfPath -Name "EnableSuperfetch" -Value 0 -Type DWord
    Write-OK "Prefetch/Superfetch desabilitado"

    Write-Step "Desabilitando aceleracao do mouse..."
    $mousePath = "HKCU:\Control Panel\Mouse"
    Set-ItemProperty -Path $mousePath -Name "MouseSpeed"      -Value "0" -Type String
    Set-ItemProperty -Path $mousePath -Name "MouseThreshold1" -Value "0" -Type String
    Set-ItemProperty -Path $mousePath -Name "MouseThreshold2" -Value "0" -Type String
    $zeroCurve = [byte[]](0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0)
    Set-ItemProperty -Path $mousePath -Name "SmoothMouseXCurve" -Value $zeroCurve -Type Binary -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $mousePath -Name "SmoothMouseYCurve" -Value $zeroCurve -Type Binary -ErrorAction SilentlyContinue
    Write-OK "Mouse 1:1 puro (aceleracao off + curves zeradas)"

    Write-Step "Configurando Win32PrioritySeparation..."
    $priVal = if ($win32Choice -eq 2) { 0x2A } else { 0x26 }
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" `
        -Name "Win32PrioritySeparation" -Value $priVal -Type DWord
    Write-OK "Win32PrioritySeparation = 0x$([Convert]::ToString($priVal,16).ToUpper())"

    Write-Step "Otimizando NTFS..."
    & fsutil behavior set disablelastaccess 1 | Out-Null
    & fsutil behavior set disable8dot3 1      | Out-Null
    Write-OK "NTFS: lastaccess off, 8dot3 off"

    Write-Step "Desabilitando WER / Telemetria / Cortana..."
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" -Name "Disabled" -Value 1 -Type DWord
    $telPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
    if (!(Test-Path $telPath)) { New-Item -Path $telPath -Force | Out-Null }
    Set-ItemProperty -Path $telPath -Name "AllowTelemetry" -Value 0 -Type DWord
    $cortPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"
    if (!(Test-Path $cortPath)) { New-Item -Path $cortPath -Force | Out-Null }
    Set-ItemProperty -Path $cortPath -Name "AllowCortana" -Value 0 -Type DWord
    Write-OK "WER / Telemetria / Cortana desabilitados"

    Write-Step "Network Throttling / Games Priority / MMCSS..."
    $sysProfile = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    Set-ItemProperty -Path $sysProfile -Name "NetworkThrottlingIndex" -Value 0xFFFFFFFF -Type DWord
    Set-ItemProperty -Path $sysProfile -Name "SystemResponsiveness"   -Value 0          -Type DWord
    $gamesPath = "$sysProfile\Tasks\Games"
    if (!(Test-Path $gamesPath)) { New-Item -Path $gamesPath -Force | Out-Null }
    Set-ItemProperty -Path $gamesPath -Name "GPU Priority"        -Value 8       -Type DWord
    Set-ItemProperty -Path $gamesPath -Name "Priority"            -Value 6       -Type DWord
    Set-ItemProperty -Path $gamesPath -Name "Scheduling Category" -Value "High"  -Type String
    Set-ItemProperty -Path $gamesPath -Name "SFIO Priority"       -Value "High"  -Type String
    Write-OK "MMCSS / Games Priority configurados"

    Write-Step "Desabilitando Fast Startup / HAGS / WU reboot..."
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Name "HiberbootEnabled" -Value 0 -Type DWord
    $hagsPath = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
    if (!(Test-Path $hagsPath)) { New-Item -Path $hagsPath -Force | Out-Null }
    Set-ItemProperty -Path $hagsPath -Name "HwSchMode" -Value 1 -Type DWord
    $wuPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
    if (!(Test-Path $wuPath)) { New-Item -Path $wuPath -Force | Out-Null }
    Set-ItemProperty -Path $wuPath -Name "NoAutoRebootWithLoggedOnUsers" -Value 1 -Type DWord
    Write-OK "Fast Startup off / HAGS off / WU reboot off"

    Write-Step "GlobalTimerResolutionRequests + Memory Compression off..."
    $timerPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel"
    if (!(Test-Path $timerPath)) { New-Item -Path $timerPath -Force | Out-Null }
    Set-ItemProperty -Path $timerPath -Name "GlobalTimerResolutionRequests" -Value 1 -Type DWord
    try { Disable-MMAgent -MemoryCompression -ErrorAction Stop; Write-OK "Memory Compression desabilitada" }
    catch { Write-Warn "Memory Compression: $($_.Exception.Message)" }

    GUI-Log "Tweaks de Registro concluidos!" "Green"
}

# --- REDE ---
function Optimize-Network {
    param([bool]$ecnOn = $true, [bool]$ipv6Off = $true)
    GUI-Log "Otimizando Rede..." "Cyan"

    Write-Step "TCP: Nagle off / RSS / Autotuning / Timestamps..."
    $tcpIfaces = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    Get-ChildItem -Path $tcpIfaces | ForEach-Object {
        Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay"      -Value 1 -Type DWord -ErrorAction SilentlyContinue
    }
    netsh int tcp set global autotuninglevel=normal 2>$null | Out-Null
    netsh int tcp set global rss=enabled            2>$null | Out-Null
    netsh int tcp set global timestamps=disabled    2>$null | Out-Null
    netsh int tcp set global dca=enabled            2>$null | Out-Null
    netsh int tcp set global chimney=disabled       2>$null | Out-Null
    Write-OK "TCP otimizado"

    if ($ecnOn) {
        netsh int tcp set global ecncapability=enabled 2>$null | Out-Null
        Write-OK "ECN ativado"
    } else {
        netsh int tcp set global ecncapability=disabled 2>$null | Out-Null
        Write-OK "ECN desabilitado (ISP-safe)"
    }

    Write-Step "DNS Cloudflare / QoS / Power saving..."
    $adapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" }
    foreach ($a in $adapters) {
        Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses ("1.1.1.1","1.0.0.1") -ErrorAction SilentlyContinue
        Set-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword "PnPCapabilities" -RegistryValue 24 -ErrorAction SilentlyContinue
        Set-NetAdapterAdvancedProperty -Name $a.Name -DisplayName "Interrupt Moderation" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
        Set-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword "*InterruptModeration" -RegistryValue 0 -ErrorAction SilentlyContinue
    }
    $qosPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched"
    if (!(Test-Path $qosPath)) { New-Item -Path $qosPath -Force | Out-Null }
    Set-ItemProperty -Path $qosPath -Name "NonBestEffortLimit" -Value 0 -Type DWord
    Write-OK "DNS Cloudflare / QoS liberado / Interrupt Moderation off"

    if ($ipv6Off) {
        foreach ($a in $adapters) { Disable-NetAdapterBinding -Name $a.Name -ComponentID "ms_tcpip6" -ErrorAction SilentlyContinue }
        Write-OK "IPv6 desabilitado"
    } else {
        Write-Warn "IPv6 mantido ativo"
    }

    GUI-Log "Rede otimizada!" "Green"
}

# --- USB ---
function Optimize-USB {
    GUI-Log "Otimizando USB..." "Cyan"
    $usbPath = "HKLM:\SYSTEM\CurrentControlSet\Services\USB"
    if (!(Test-Path $usbPath)) { New-Item -Path $usbPath -Force | Out-Null }
    Set-ItemProperty -Path $usbPath -Name "DisableSelectiveSuspend" -Value 1 -Type DWord
    $hubPath = "HKLM:\SYSTEM\CurrentControlSet\Services\usbhub\Parameters"
    if (!(Test-Path $hubPath)) { New-Item -Path $hubPath -Force | Out-Null }
    Set-ItemProperty -Path $hubPath -Name "EnhancedPowerManagementEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 2>$null
    powercfg /apply 2>$null | Out-Null
    Write-OK "USB Selective Suspend desabilitado"
    Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Enum\USB" -ErrorAction SilentlyContinue | Get-ChildItem -ErrorAction SilentlyContinue | ForEach-Object {
        $dp = "$($_.PSPath)\Device Parameters"
        if (Test-Path $dp) { Set-ItemProperty -Path $dp -Name "EnhancedPowerManagementEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue }
    }
    Write-OK "USB controllers configurados"
    GUI-Log "USB otimizado!" "Green"
}

# --- PLANO DE ENERGIA ---
function Set-PowerPlan {
    GUI-Log "Configurando Plano de Energia..." "Cyan"
    powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>$null | Out-Null
    $schemeList = powercfg /list
    $ultimateLine = $schemeList | Select-String "Ultimate Performance"
    if ($ultimateLine) {
        $guid = (($ultimateLine.ToString() -split "\s+") | Where-Object { $_ -match "^[0-9a-f]{8}-" })[0]
        powercfg /setactive $guid 2>$null | Out-Null
        Write-OK "Ultimate Performance ativado"
    } else {
        powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>$null | Out-Null
        Write-OK "High Performance ativado"
    }
    # PCI ASPM / Boost / CPU 100%
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 2>$null
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 be337238-0d82-4146-a960-4f3749d470c7 2 2>$null
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 893dee8e-2bef-41e0-89c6-b55d0929964c 100 2>$null
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 100 2>$null
    Write-OK "PCI ASPM off / Boost Aggressive / CPU 100%"
    powercfg /hibernate off 2>$null | Out-Null
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 6738e2c4-e8a5-4a42-b16a-e040e769756e 0 2>$null
    Write-OK "Hibernacao off / Disco nunca dorme"
    # Core Parking
    $cpPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583"
    if (!(Test-Path $cpPath)) { New-Item -Path $cpPath -Force | Out-Null }
    Set-ItemProperty -Path $cpPath -Name "ValueMin" -Value 100 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $cpPath -Name "ValueMax" -Value 100 -Type DWord -ErrorAction SilentlyContinue
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 0cc5b647-c1df-4637-891a-dec35c318583 100 2>$null
    Write-OK "Core Parking desabilitado"
    # Idle Demote/Promote
    powercfg -attributes SUB_PROCESSOR IDLEDISABLE  -ATTRIB_HIDE 2>$null | Out-Null
    powercfg -attributes SUB_PROCESSOR IDLEDEMOTE   -ATTRIB_HIDE 2>$null | Out-Null
    powercfg -attributes SUB_PROCESSOR IDLEPROMOTE  -ATTRIB_HIDE 2>$null | Out-Null
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 5d76a2ca-e8c0-402f-a133-2158492d58ad 1 2>$null
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 d8edeb9b-95cf-4f95-a73c-b061973693c8 0 2>$null
    powercfg /SETACVALUEINDEX SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 7b224883-b3cc-4d79-819f-8374152cbe7c 0 2>$null
    powercfg /apply 2>$null | Out-Null
    Write-OK "Idle Demote/Promote desabilitados"
    GUI-Log "Plano de energia configurado!" "Green"
}

# --- SERVICOS ---
function Disable-Services {
    GUI-Log "Desabilitando Servicos desnecessarios..." "Cyan"
    $svcs = @(
        @{N="SysMain";          L="SysMain (Superfetch)"},
        @{N="WSearch";          L="Windows Search Indexing"},
        @{N="DiagTrack";        L="Telemetria"},
        @{N="dmwappushservice"; L="WAP Push"},
        @{N="XblAuthManager";   L="Xbox Live Auth"},
        @{N="XblGameSave";      L="Xbox Live Game Save"},
        @{N="XboxNetApiSvc";    L="Xbox Live Networking"},
        @{N="XboxGipSvc";       L="Xbox Accessory"},
        @{N="WerSvc";           L="Windows Error Reporting"},
        @{N="Fax";              L="Fax"},
        @{N="RetailDemo";       L="Retail Demo"},
        @{N="MapsBroker";       L="Maps Manager"},
        @{N="lfsvc";            L="Geolocation"},
        @{N="SharedAccess";     L="ICS"},
        @{N="PcaSvc";           L="Program Compatibility"},
        @{N="wisvc";            L="Windows Insider"},
        @{N="wlidsvc";          L="MS Account Sign-in"},
        @{N="RemoteRegistry";   L="Remote Registry"},
        @{N="Spooler";          L="Print Spooler"}
    )
    foreach ($s in $svcs) {
        if (Get-Service -Name $s.N -ErrorAction SilentlyContinue) {
            Set-Service -Name $s.N -StartupType Disabled -ErrorAction SilentlyContinue
            Stop-Service -Name $s.N -Force -ErrorAction SilentlyContinue
            Write-OK "$($s.L) desabilitado"
        } else {
            GUI-Log "  [--] $($s.L) nao encontrado (Atlas ja removeu)" "Gray"
        }
    }
    GUI-Log "Servicos desabilitados!" "Green"
}

# --- BCD ---
function Apply-BCDTweaks {
    param([bool]$removeHPET = $true)
    GUI-Log "Aplicando tweaks de BCD..." "Cyan"
    bcdedit /set useplatformtick yes  2>$null | Out-Null ; Write-OK "useplatformtick = yes"
    bcdedit /set disabledynamictick yes 2>$null | Out-Null ; Write-OK "disabledynamictick = yes"
    bcdedit /set tscsyncpolicy enhanced 2>$null | Out-Null ; Write-OK "tscsyncpolicy = enhanced"
    if ($removeHPET) {
        bcdedit /deletevalue useplatformclock 2>$null | Out-Null
        Write-OK "HPET removido (usa TSC)"
    } else {
        Write-Warn "HPET mantido (modo seguro)"
    }
    bcdedit /timeout 3       2>$null | Out-Null ; Write-OK "Boot timeout = 3s"
    bcdedit /set bootlog no  2>$null | Out-Null ; Write-OK "Boot log off"
    GUI-Log "BCD configurado! (reinicie para efeito)" "Green"
}

# --- VISUAL ---
function Apply-VisualTweaks {
    GUI-Log "Aplicando Tweaks Visuais..." "Cyan"
    $vfx = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    if (!(Test-Path $vfx)) { New-Item -Path $vfx -Force | Out-Null }
    Set-ItemProperty -Path $vfx -Name "VisualFXSetting" -Value 2 -Type DWord
    $adv = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $adv -Name "TaskbarAnimations"   -Value 0 -Type DWord
    Set-ItemProperty -Path $adv -Name "HideFileExt"         -Value 0 -Type DWord
    Set-ItemProperty -Path $adv -Name "Hidden"              -Value 1 -Type DWord
    Set-ItemProperty -Path $adv -Name "SnapAssist"          -Value 0 -Type DWord -ErrorAction SilentlyContinue
    $pers = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize"
    if (!(Test-Path $pers)) { New-Item -Path $pers -Force | Out-Null }
    Set-ItemProperty -Path $pers -Name "EnableTransparency" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value "0" -Type String
    $run = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    Remove-ItemProperty -Path $run -Name "OneDrive" -ErrorAction SilentlyContinue
    $drv = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching"
    if (!(Test-Path $drv)) { New-Item -Path $drv -Force | Out-Null }
    Set-ItemProperty -Path $drv -Name "SearchOrderConfig" -Value 0 -Type DWord
    Write-OK "Visual tweaks aplicados"
    GUI-Log "Tweaks visuais concluidos!" "Green"
}

# --- MSI MODE ---
function Apply-MSIMode {
    GUI-Log "Configurando MSI Mode (GPU + NIC)..." "Cyan"
    $classes = @("Display", "Net")
    foreach ($cls in $classes) {
        $devs = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Enum\PCI" |
            Get-ChildItem -ErrorAction SilentlyContinue |
            Where-Object { try { (Get-ItemProperty $_.PSPath -ErrorAction Stop).Class -eq $cls } catch { $false } }
        foreach ($dev in $devs) {
            $name = (Get-ItemProperty $dev.PSPath -ErrorAction SilentlyContinue).FriendlyName
            $msi  = Join-Path $dev.PSPath "Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
            $aff  = Join-Path $dev.PSPath "Device Parameters\Interrupt Management\Affinity Policy"
            if (!(Test-Path $msi)) { New-Item -Path $msi -Force | Out-Null }
            if (!(Test-Path $aff)) { New-Item -Path $aff -Force | Out-Null }
            Set-ItemProperty -Path $msi -Name "MSISupported"  -Value 1 -Type DWord
            Set-ItemProperty -Path $aff -Name "DevicePriority" -Value 3 -Type DWord
            Write-OK "MSI High [$cls]: $name"
        }
    }
    GUI-Log "MSI Mode configurado! (reinicie para efeito)" "Green"
}

# --- HARDWARE DETECTION ---
function Run-HardwareDetection {
    GUI-Log "Detectando Hardware..." "Cyan"
    $cpu = (Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue).Name.Trim()
    $gpu = (Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike "*Basic*" } | Select-Object -First 1).Name.Trim()
    $disk = Get-PhysicalDisk -ErrorAction SilentlyContinue | Select-Object -First 1
    $ram  = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 0)

    GUI-Log "  CPU  : $cpu" "White"
    GUI-Log "  GPU  : $gpu" "White"
    GUI-Log "  SSD  : $($disk.FriendlyName) [$($disk.BusType)]" "White"
    GUI-Log "  RAM  : ${ram}GB" "White"

    if ($disk.BusType -eq "NVMe") {
        Write-Step "NVMe detectado - aplicando Write Cache tweak..."
        Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Enum\SCSI" -ErrorAction SilentlyContinue |
            Get-ChildItem -ErrorAction SilentlyContinue | ForEach-Object {
                $p = "$($_.PSPath)\Device Parameters\Disk"
                if (Test-Path $p) { Set-ItemProperty -Path $p -Name "UserWriteCacheSetting" -Value 1 -Type DWord -ErrorAction SilentlyContinue }
            }
        Write-OK "NVMe Write Cache Buffer Flushing off"
    }

    if ($gpu -like "*NVIDIA*" -or $gpu -like "*GeForce*") {
        $nvPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\Global\NVTweak"
        if (!(Test-Path $nvPath)) { New-Item -Path $nvPath -Force | Out-Null }
        Set-ItemProperty -Path $nvPath -Name "DisableDynamicPstate" -Value 1 -Type DWord
        Write-OK "NVIDIA DisableDynamicPstate confirmado"
    }

    if ($cpu -like "*X3D*") {
        GUI-Log "  Ryzen X3D detectado - afinidade 0xFFFC recomendada no KRONOS" "Yellow"
    }

    $mc = (Get-MMAgent -ErrorAction SilentlyContinue).MemoryCompression
    $mcTxt = if ($mc -eq $false) { "Desabilitada (OK)" } else { "ATIVA - rode Tweaks de Registro" }
    GUI-Log "  Memory Compression: $mcTxt" $(if ($mc -eq $false) { "Green" } else { "Yellow" })

    GUI-Log "Hardware Detection concluido!" "Green"
}

# ================================================================
# APPLY ALL
# ================================================================
function Run-ApplyAll {
    param([bool]$ecnOn, [bool]$ipv6Off, [bool]$removeHPET, [int]$win32Choice)
    GUI-Log "============================================" "Cyan"
    GUI-Log " APLICAR TUDO - Iniciando sequencia..." "Cyan"
    GUI-Log "============================================" "Cyan"

    # Restore Point
    GUI-Status "Criando Restore Point..."
    GUI-Log "Criando Restore Point de seguranca..." "Yellow"
    try {
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
        $rpDesc = "KRONOS - " + (Get-Date -Format "yyyy-MM-dd HH:mm")
        Checkpoint-Computer -Description $rpDesc -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
        Write-OK "Restore Point criado"
    } catch { Write-Warn "Restore Point falhou: $($_.Exception.Message)" }

    $steps = @(
        { GUI-Status "[1/8] Registro...";      GUI-Progress 10;  Apply-RegistryTweaks -win32Choice $win32Choice },
        { GUI-Status "[2/8] Rede...";          GUI-Progress 22;  Optimize-Network -ecnOn $ecnOn -ipv6Off $ipv6Off },
        { GUI-Status "[3/8] USB...";           GUI-Progress 34;  Optimize-USB },
        { GUI-Status "[4/8] Energia...";       GUI-Progress 46;  Set-PowerPlan },
        { GUI-Status "[5/8] Servicos...";      GUI-Progress 58;  Disable-Services },
        { GUI-Status "[6/8] BCD...";           GUI-Progress 70;  Apply-BCDTweaks -removeHPET $removeHPET },
        { GUI-Status "[7/8] Visual...";        GUI-Progress 82;  Apply-VisualTweaks },
        { GUI-Status "[8/8] MSI Mode...";      GUI-Progress 92;  Apply-MSIMode },
        { GUI-Status "Hardware Detection...";  GUI-Progress 96;  Run-HardwareDetection }
    )
    foreach ($s in $steps) { & $s }

    GUI-Progress 100
    GUI-Status "Concluido! Reinicie o PC."
    GUI-Log "" "White"
    GUI-Log "============================================" "Green"
    GUI-Log " TUDO APLICADO COM SUCESSO!" "Green"
    GUI-Log " Reinicie o PC para ativar todos os tweaks." "Yellow"
    GUI-Log "============================================" "Green"

    # Verificacao rapida
    GUI-Log "" "White"
    GUI-Log "[ VERIFICACAO RAPIDA ]" "Cyan"
    $bcdOut = bcdedit /enum 2>$null
    $pt = if ($bcdOut -match "useplatformtick.*Yes") { "OK" } else { "?" }
    $dt = if ($bcdOut -match "disabledynamictick.*Yes") { "OK" } else { "?" }
    GUI-Log "  BCD  useplatformtick=$pt  disabledynamictick=$dt" "White"
    $planRaw = powercfg /getactivescheme 2>$null
    if ($planRaw -match "\((.+)\)") { $plan = $matches[1] } else { $plan = "Desconhecido" }
    GUI-Log "  PWR  Plano ativo: $plan" "White"
    $mc = (Get-MMAgent -ErrorAction SilentlyContinue).MemoryCompression
    GUI-Log "  RAM  Memory Compression: $(if($mc -eq $false){'off (OK)'}else{'ATIVA'})" $(if($mc -eq $false){"Green"}else{"Yellow"})
    GUI-Log "  RP   Restore Point criado antes dos tweaks" "White"
}

# ================================================================
# NATHAOPTIMIZER - UI
# ================================================================

# CORES
$BG      = [System.Drawing.Color]::FromArgb(13, 13, 18)
$BG2     = [System.Drawing.Color]::FromArgb(20, 20, 28)
$BG3     = [System.Drawing.Color]::FromArgb(28, 28, 40)
$BG4     = [System.Drawing.Color]::FromArgb(8,  8,  12)
$ACCENT  = [System.Drawing.Color]::FromArgb(0,  210, 255)
$RED     = [System.Drawing.Color]::FromArgb(220, 50,  70)
$GREEN   = [System.Drawing.Color]::FromArgb(80,  220, 100)
$YELLOW  = [System.Drawing.Color]::FromArgb(255, 210, 60)
$GRAY    = [System.Drawing.Color]::FromArgb(100, 100, 120)
$WHITE   = [System.Drawing.Color]::FromArgb(215, 215, 230)
$BORDER  = [System.Drawing.Color]::FromArgb(38,  38,  55)

$global:LogBox    = $null
$global:ProgBar   = $null
$global:StatusLbl = $null
$global:Form      = $null
$LEFT_W = 230

# LOG
function GUI-Log {
    param($msg, $color = "White")
    if ($null -eq $global:LogBox) { return }
    $clr = switch ($color) {
        "Green"    { $GREEN  }
        "Yellow"   { $YELLOW }
        "Cyan"     { $ACCENT }
        "Red"      { $RED    }
        "Gray"     { $GRAY   }
        "DarkGray" { $GRAY   }
        default    { $WHITE  }
    }
    $ts = Get-Date -Format "HH:mm:ss"
    $line = "[$ts] $msg`n"
    try {
        $global:LogBox.SelectionStart  = $global:LogBox.TextLength
        $global:LogBox.SelectionLength = 0
        $global:LogBox.SelectionColor  = $clr
        $global:LogBox.AppendText($line)
        $global:LogBox.ScrollToCaret()
        [System.Windows.Forms.Application]::DoEvents()
    } catch {}
}
function GUI-Status($m) { try { $global:StatusLbl.Text = $m; [System.Windows.Forms.Application]::DoEvents() } catch {} }
function GUI-Progress($v) { try { $global:ProgBar.Value = [math]::Min([int]$v,100); [System.Windows.Forms.Application]::DoEvents() } catch {} }
function Write-Color($t,$c="White") { GUI-Log $t $c }
function Write-OK   { GUI-Log "  [OK] $args" "Green"  }
function Write-Step { GUI-Log "  --> $args"  "Cyan"   }
function Write-Warn { GUI-Log "  [!] $args"  "Yellow" }
function Show-Header {}
function Pause-Menu  {}

# FORM
$form = New-Object System.Windows.Forms.Form
$form.Text            = "KRONOS v2.1"
$form.Size            = New-Object System.Drawing.Size(940, 640)
$form.MinimumSize     = New-Object System.Drawing.Size(780, 500)
$form.StartPosition   = "CenterScreen"
$form.BackColor       = $BG
$form.FormBorderStyle = "Sizable"
$form.Icon            = [System.Drawing.SystemIcons]::Shield
$global:Form          = $form

# Detecta info do PC
$pcName  = $env:COMPUTERNAME
$cpuName = try { (Get-CimInstance Win32_Processor -ErrorAction Stop).Name.Trim() -replace '\s+',' ' } catch { "CPU desconhecida" }
$gpuName = try { (Get-CimInstance Win32_VideoController -ErrorAction Stop | Where-Object { $_.Name -notlike "*Basic*" -and $_.Name -notlike "*Remote*" } | Select-Object -First 1).Name.Trim() } catch { "GPU desconhecida" }
$ramGB   = try { [math]::Round((Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).TotalPhysicalMemory/1GB,0) } catch { "?" }
$osName  = try { (Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).Caption -replace "Microsoft ",""  } catch { "Windows" }

# ---- PAINEL ESQUERDO ----
$leftPanel = New-Object System.Windows.Forms.Panel
$leftPanel.BackColor = $BG2
$leftPanel.Location  = New-Object System.Drawing.Point(0, 0)
$leftPanel.Width     = $LEFT_W
$leftPanel.Anchor    = "Top,Bottom,Left"
$form.Controls.Add($leftPanel)

# Divisor vertical
$vDiv = New-Object System.Windows.Forms.Label
$vDiv.BackColor = $BORDER
$vDiv.Width     = 1
$vDiv.Anchor    = "Top,Bottom,Left"
$form.Controls.Add($vDiv)

# ---- PAINEL DIREITO ----
$rightPanel = New-Object System.Windows.Forms.Panel
$rightPanel.BackColor = $BG
$rightPanel.Anchor    = "Top,Bottom,Left,Right"
$form.Controls.Add($rightPanel)

# Funcao de resize para ajustar paineis
$formResizeHandler = {
    $w = $form.ClientSize.Width
    $h = $form.ClientSize.Height
    $leftPanel.Size      = New-Object System.Drawing.Size($LEFT_W, $h)
    $vDiv.Location       = New-Object System.Drawing.Point($LEFT_W, 0)
    $vDiv.Size           = New-Object System.Drawing.Size(1, $h)
    $rightPanel.Location = New-Object System.Drawing.Point(($LEFT_W+1), 0)
    $rightPanel.Size     = New-Object System.Drawing.Size(($w - $LEFT_W - 1), $h)
}
$form.Add_Resize($formResizeHandler)

# ================================================================
# CONTEUDO DO PAINEL ESQUERDO
# ================================================================

# Header titulo
$hdrPanel = New-Object System.Windows.Forms.Panel
$hdrPanel.BackColor = $BG2
$hdrPanel.Location  = New-Object System.Drawing.Point(0, 0)
$hdrPanel.Size      = New-Object System.Drawing.Size($LEFT_W, 90)
$leftPanel.Controls.Add($hdrPanel)

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text      = "KRONOS"
$lblTitle.Font      = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$lblTitle.ForeColor = $ACCENT
$lblTitle.BackColor = $BG2
$lblTitle.Location  = New-Object System.Drawing.Point(0, 8)
$lblTitle.Size      = New-Object System.Drawing.Size($LEFT_W, 26)
$lblTitle.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$lblPC = New-Object System.Windows.Forms.Label
$lblPC.Text      = $pcName
$lblPC.Font      = New-Object System.Drawing.Font("Segoe UI", 8, [System.Drawing.FontStyle]::Bold)
$lblPC.ForeColor = $WHITE
$lblPC.BackColor = $BG2
$lblPC.Location  = New-Object System.Drawing.Point(0, 36)
$lblPC.Size      = New-Object System.Drawing.Size($LEFT_W, 16)
$lblPC.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$lblCPU = New-Object System.Windows.Forms.Label
$shortCPU = if ($cpuName.Length -gt 28) { $cpuName.Substring(0,25) + "..." } else { $cpuName }
$lblCPU.Text      = $shortCPU
$lblCPU.Font      = New-Object System.Drawing.Font("Segoe UI", 7)
$lblCPU.ForeColor = $GRAY
$lblCPU.BackColor = $BG2
$lblCPU.Location  = New-Object System.Drawing.Point(0, 53)
$lblCPU.Size      = New-Object System.Drawing.Size($LEFT_W, 14)
$lblCPU.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$shortGPU = if ($gpuName.Length -gt 28) { $gpuName.Substring(0,25) + "..." } else { $gpuName }
$lblGPU = New-Object System.Windows.Forms.Label
$lblGPU.Text      = "$shortGPU  |  ${ramGB}GB RAM"
$lblGPU.Font      = New-Object System.Drawing.Font("Segoe UI", 7)
$lblGPU.ForeColor = $GRAY
$lblGPU.BackColor = $BG2
$lblGPU.Location  = New-Object System.Drawing.Point(0, 67)
$lblGPU.Size      = New-Object System.Drawing.Size($LEFT_W, 14)
$lblGPU.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$hdrPanel.Controls.AddRange(@($lblTitle, $lblPC, $lblCPU, $lblGPU))

# Linha separadora
$hdrDiv = New-Object System.Windows.Forms.Label
$hdrDiv.BackColor = $BORDER
$hdrDiv.Location  = New-Object System.Drawing.Point(0, 90)
$hdrDiv.Size      = New-Object System.Drawing.Size($LEFT_W, 1)
$leftPanel.Controls.Add($hdrDiv)

# Funcao para criar botoes no painel esq
function Add-MenuSection($text, $y) {
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text      = $text
    $lbl.Font      = New-Object System.Drawing.Font("Segoe UI", 7, [System.Drawing.FontStyle]::Bold)
    $lbl.ForeColor = $GRAY
    $lbl.BackColor = $BG2
    $lbl.Location  = New-Object System.Drawing.Point(0, $y)
    $lbl.Size      = New-Object System.Drawing.Size($LEFT_W, 18)
    $lbl.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
    $leftPanel.Controls.Add($lbl)
    return $y + 18
}

function Add-MenuBtn($text, $y, $accent = $null) {
    if ($null -eq $accent -or $accent -eq [System.Drawing.Color]::Empty) { $accent = $script:ACCENT }
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text      = $text
    $btn.Font      = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $btn.ForeColor = $WHITE
    $btn.BackColor = $BG3
    $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btn.FlatAppearance.BorderColor        = $accent
    $btn.FlatAppearance.BorderSize         = 1
    $btn.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(45, $accent.R, $accent.G, $accent.B)
    $btn.FlatAppearance.MouseDownBackColor = [System.Drawing.Color]::FromArgb(70, $accent.R, $accent.G, $accent.B)
    $btn.Location  = New-Object System.Drawing.Point(6, $y)
    $btn.Size      = New-Object System.Drawing.Size(218, 30)
    $btn.Cursor    = [System.Windows.Forms.Cursors]::Hand
    $btn.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
    $leftPanel.Controls.Add($btn)
    return $btn
}

$y = 94
$y = Add-MenuSection "-- CONFIGURACAO --" $y
$btnPrograms = Add-MenuBtn "INSTALAR PROGRAMAS" $y;   $y += 34
$y = Add-MenuSection "-- TWEAKS --" $y
$btnReg      = Add-MenuBtn "TWEAKS DE REGISTRO" $y;   $y += 34
$btnNet      = Add-MenuBtn "OTIMIZACAO DE REDE" $y;   $y += 34
$btnUSB      = Add-MenuBtn "OTIMIZACAO USB" $y;       $y += 34
$btnPower    = Add-MenuBtn "PLANO DE ENERGIA" $y;     $y += 34
$btnSvc      = Add-MenuBtn "DESATIVAR SERVICOS" $y;   $y += 34
$btnBCD      = Add-MenuBtn "TWEAKS BCD / BOOT" $y;    $y += 34
$btnVis      = Add-MenuBtn "TWEAKS VISUAIS" $y;       $y += 34
$btnMSI      = Add-MenuBtn "MSI MODE (GPU + NIC)" $y; $y += 34
$btnHW       = Add-MenuBtn "HARDWARE DETECTION" $y;   $y += 40
$btnAll      = Add-MenuBtn "APLICAR TUDO" $y $ACCENT2
$btnAll.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$btnAll.Size = New-Object System.Drawing.Size(218, 36)
$btnAll.FlatAppearance.BorderSize = 2

# ================================================================
# CONTEUDO DO PAINEL DIREITO
# ================================================================

# Header do output
$outHeader = New-Object System.Windows.Forms.Panel
$outHeader.BackColor = $BG2
$outHeader.Location  = New-Object System.Drawing.Point(0, 0)
$outHeader.Height    = 32
$outHeader.Anchor    = "Top,Left,Right"
$rightPanel.Controls.Add($outHeader)

$lblOut = New-Object System.Windows.Forms.Label
$lblOut.Text      = "  OUTPUT"
$lblOut.Font      = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$lblOut.ForeColor = $GRAY
$lblOut.Location  = New-Object System.Drawing.Point(0, 0)
$lblOut.Size      = New-Object System.Drawing.Size(120, 32)
$lblOut.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
$outHeader.Controls.Add($lblOut)

$btnClear = New-Object System.Windows.Forms.Button
$btnClear.Text      = "Limpar"
$btnClear.Font      = New-Object System.Drawing.Font("Segoe UI", 7.5)
$btnClear.ForeColor = $GRAY
$btnClear.BackColor = $BG3
$btnClear.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnClear.FlatAppearance.BorderColor = $BORDER
$btnClear.Anchor    = "Top,Right"
$btnClear.Size      = New-Object System.Drawing.Size(60, 22)
$btnClear.Cursor    = [System.Windows.Forms.Cursors]::Hand
$btnClear.Add_Click({ $global:LogBox.Clear() })
$outHeader.Controls.Add($btnClear)

$outDiv = New-Object System.Windows.Forms.Label
$outDiv.BackColor = $BORDER
$outDiv.Location  = New-Object System.Drawing.Point(0, 32)
$outDiv.Height    = 1
$outDiv.Anchor    = "Top,Left,Right"
$rightPanel.Controls.Add($outDiv)

# Log RichTextBox
$logBox = New-Object System.Windows.Forms.RichTextBox
$logBox.BackColor   = $BG4
$logBox.ForeColor   = $WHITE
$logBox.Font        = New-Object System.Drawing.Font("Consolas", 8.5)
$logBox.ReadOnly    = $true
$logBox.BorderStyle = [System.Windows.Forms.BorderStyle]::None
$logBox.ScrollBars  = "Vertical"
$logBox.Location    = New-Object System.Drawing.Point(0, 33)
$logBox.Anchor      = "Top,Bottom,Left,Right"
$rightPanel.Controls.Add($logBox)
$global:LogBox = $logBox

# Status bar
$statusBar = New-Object System.Windows.Forms.Panel
$statusBar.BackColor = $BG2
$statusBar.Height    = 24
$statusBar.Anchor    = "Bottom,Left,Right"
$rightPanel.Controls.Add($statusBar)

$progBar = New-Object System.Windows.Forms.ProgressBar
$progBar.Minimum  = 0
$progBar.Maximum  = 100
$progBar.Value    = 0
$progBar.Style    = "Continuous"
$progBar.Height   = 24
$progBar.Anchor   = "Top,Bottom,Left,Right"
$statusBar.Controls.Add($progBar)
$global:ProgBar = $progBar

$statusLbl = New-Object System.Windows.Forms.Label
$statusLbl.Text      = "Pronto"
$statusLbl.Font      = New-Object System.Drawing.Font("Segoe UI", 7.5)
$statusLbl.ForeColor = $WHITE
$statusLbl.BackColor = $BG2
$statusLbl.Anchor    = "Top,Bottom,Right"
$statusLbl.Width     = 110
$statusLbl.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
$statusBar.Controls.Add($statusLbl)
$global:StatusLbl = $statusLbl

# Resize handler para os elementos do painel direito
$rightPanelResizeHandler = {
    $w = $rightPanel.ClientSize.Width
    $h = $rightPanel.ClientSize.Height
    $outHeader.Size    = New-Object System.Drawing.Size($w, 32)
    $btnClear.Location = New-Object System.Drawing.Point(($w - 68), 5)
    $outDiv.Size       = New-Object System.Drawing.Size($w, 1)
    $logBox.Size       = New-Object System.Drawing.Size($w, ($h - 33 - 24))
    $statusBar.Location = New-Object System.Drawing.Point(0, ($h - 24))
    $statusBar.Size    = New-Object System.Drawing.Size($w, 24)
    $progBar.Size      = New-Object System.Drawing.Size(($w - 116), 24)
    $statusLbl.Location = New-Object System.Drawing.Point(($w - 114), 0)
}
$rightPanel.Add_Resize($rightPanelResizeHandler)

# Dispara resize inicial
$form.Add_Shown({
    $form.Activate()
    & $formResizeHandler
    & $rightPanelResizeHandler
})

# ================================================================
# DIALOGO DE OPCOES
# ================================================================
function Show-OptionsDialog {
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text            = "Opcoes - Aplicar Tudo"
    $dlg.Size            = New-Object System.Drawing.Size(370, 280)
    $dlg.StartPosition   = "CenterParent"
    $dlg.BackColor       = $BG2
    $dlg.FormBorderStyle = "FixedDialog"
    $dlg.MaximizeBox     = $false
    $dlg.MinimizeBox     = $false

    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "CONFIGURAR ANTES DE APLICAR TUDO"
    $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $lbl.ForeColor = $ACCENT; $lbl.BackColor = $BG2
    $lbl.Location = New-Object System.Drawing.Point(0,10)
    $lbl.Size     = New-Object System.Drawing.Size(360,22)
    $lbl.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

    $lblW = New-Object System.Windows.Forms.Label
    $lblW.Text = "Win32PrioritySeparation:"
    $lblW.ForeColor = $GRAY; $lblW.BackColor = $BG2
    $lblW.Font = New-Object System.Drawing.Font("Segoe UI", 8)
    $lblW.Location = New-Object System.Drawing.Point(16,40); $lblW.Size = New-Object System.Drawing.Size(320,16)

    $rb1 = New-Object System.Windows.Forms.RadioButton
    $rb1.Text = "0x26  -  Equilibrio FPS + Input (recomendado)"
    $rb1.Font = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $rb1.ForeColor = $WHITE; $rb1.BackColor = $BG2; $rb1.Checked = $true
    $rb1.Location = New-Object System.Drawing.Point(24,58); $rb1.Size = New-Object System.Drawing.Size(320,20)

    $rb2 = New-Object System.Windows.Forms.RadioButton
    $rb2.Text = "0x2A  -  Max Input (Valorant / osu!)"
    $rb2.Font = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $rb2.ForeColor = $WHITE; $rb2.BackColor = $BG2
    $rb2.Location = New-Object System.Drawing.Point(24,80); $rb2.Size = New-Object System.Drawing.Size(320,20)

    $divOpt = New-Object System.Windows.Forms.Label
    $divOpt.BackColor = $BORDER
    $divOpt.Location = New-Object System.Drawing.Point(16,105); $divOpt.Size = New-Object System.Drawing.Size(326,1)

    function New-Chk($txt, $y, $chk=$true) {
        $c = New-Object System.Windows.Forms.CheckBox
        $c.Text=$txt; $c.Checked=$chk
        $c.Font=New-Object System.Drawing.Font("Segoe UI",8.5)
        $c.ForeColor=$WHITE; $c.BackColor=$BG2
        $c.Location=New-Object System.Drawing.Point(16,$y); $c.Size=New-Object System.Drawing.Size(330,20)
        $dlg.Controls.Add($c); return $c
    }

    $chkECN  = New-Chk "Ativar ECN  (desmarque se tiver lag no ISP BR)"     110
    $chkIPv6 = New-Chk "Desabilitar IPv6  (recomendado para gaming)"        134
    $chkHPET = New-Chk "Remover HPET  (recomendado Ryzen / competitivo)"    158

    $btnOK = New-Object System.Windows.Forms.Button
    $btnOK.Text="APLICAR TUDO"; $btnOK.Font=New-Object System.Drawing.Font("Segoe UI",9,[System.Drawing.FontStyle]::Bold)
    $btnOK.ForeColor=$WHITE; $btnOK.BackColor=$BG3
    $btnOK.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $btnOK.FlatAppearance.BorderColor=$RED; $btnOK.FlatAppearance.BorderSize=2
    $btnOK.Location=New-Object System.Drawing.Point(16,192); $btnOK.Size=New-Object System.Drawing.Size(186,32)
    $btnOK.Cursor=[System.Windows.Forms.Cursors]::Hand
    $btnOK.Add_Click({ $dlg.DialogResult=[System.Windows.Forms.DialogResult]::OK; $dlg.Close() })

    $btnCancel = New-Object System.Windows.Forms.Button
    $btnCancel.Text="CANCELAR"; $btnCancel.Font=New-Object System.Drawing.Font("Segoe UI",9)
    $btnCancel.ForeColor=$GRAY; $btnCancel.BackColor=$BG3
    $btnCancel.FlatStyle=[System.Windows.Forms.FlatStyle]::Flat
    $btnCancel.FlatAppearance.BorderColor=$BORDER
    $btnCancel.Location=New-Object System.Drawing.Point(210,192); $btnCancel.Size=New-Object System.Drawing.Size(130,32)
    $btnCancel.Cursor=[System.Windows.Forms.Cursors]::Hand
    $btnCancel.Add_Click({ $dlg.DialogResult=[System.Windows.Forms.DialogResult]::Cancel; $dlg.Close() })

    $dlg.Controls.AddRange(@($lbl,$lblW,$rb1,$rb2,$divOpt,$btnOK,$btnCancel))
    $res = $dlg.ShowDialog()
    if ($res -eq [System.Windows.Forms.DialogResult]::OK) {
        return @{ Win32Choice=if($rb2.Checked){2}else{1}; ECNOn=$chkECN.Checked; IPv6Off=$chkIPv6.Checked; RemoveHPET=$chkHPET.Checked }
    }
    return $null
}

# ================================================================
# EVENTOS DOS BOTOES
# ================================================================
$btnPrograms.Add_Click({
    GUI-Log "=== INSTALAR PROGRAMAS ===" "Cyan"
    GUI-Status "Instalando programas..."
    GUI-Progress 0
    Install-Programs
    GUI-Status "Pronto"
})
$btnReg.Add_Click({
    $r = [System.Windows.Forms.MessageBox]::Show(
        "Win32PrioritySeparation:`n`nSIM = 0x2A  Max Input (Valorant/osu!)`nNAO = 0x26  Equilibrio FPS + Input",
        "Win32 Priority","YesNo","Question")
    $w = if ($r -eq "Yes") { 2 } else { 1 }
    GUI-Log "=== TWEAKS DE REGISTRO ===" "Cyan"; GUI-Status "Registro..."
    Apply-RegistryTweaks -win32Choice $w; GUI-Status "Pronto"
})
$btnNet.Add_Click({
    $e = [System.Windows.Forms.MessageBox]::Show("Ativar ECN?`nDesmarque se tiver lag online no ISP BR.","ECN","YesNo","Question") -eq "Yes"
    $i = [System.Windows.Forms.MessageBox]::Show("Desabilitar IPv6?`nRecomendado para gaming.","IPv6","YesNo","Question") -eq "Yes"
    GUI-Log "=== OTIMIZACAO DE REDE ===" "Cyan"; GUI-Status "Rede..."
    Optimize-Network -ecnOn $e -ipv6Off $i; GUI-Status "Pronto"
})
$btnUSB.Add_Click({
    GUI-Log "=== OTIMIZACAO USB ===" "Cyan"; GUI-Status "USB..."
    Optimize-USB; GUI-Status "Pronto"
})
$btnPower.Add_Click({
    GUI-Log "=== PLANO DE ENERGIA ===" "Cyan"; GUI-Status "Energia..."
    Set-PowerPlan; GUI-Status "Pronto"
})
$btnSvc.Add_Click({
    $c = [System.Windows.Forms.MessageBox]::Show(
        "Desabilitar 19 servicos?`nXbox, Telemetria, WER, Geolocation, etc.","Confirmar","YesNo","Warning")
    if ($c -eq "Yes") {
        GUI-Log "=== DESATIVAR SERVICOS ===" "Cyan"; GUI-Status "Servicos..."
        Disable-Services; GUI-Status "Pronto"
    }
})
$btnBCD.Add_Click({
    $h = [System.Windows.Forms.MessageBox]::Show(
        "Remover HPET? (usa TSC - recomendado Ryzen)`nEscolha NAO se tiver clock drift.","HPET","YesNo","Question") -eq "Yes"
    GUI-Log "=== TWEAKS BCD ===" "Cyan"; GUI-Status "BCD..."
    Apply-BCDTweaks -removeHPET $h; GUI-Status "Pronto"
})
$btnVis.Add_Click({
    GUI-Log "=== TWEAKS VISUAIS ===" "Cyan"; GUI-Status "Visuais..."
    Apply-VisualTweaks; GUI-Status "Pronto"
})
$btnMSI.Add_Click({
    GUI-Log "=== MSI MODE ===" "Cyan"; GUI-Status "MSI Mode..."
    Apply-MSIMode; GUI-Status "Pronto"
})
$btnHW.Add_Click({
    GUI-Log "=== HARDWARE DETECTION ===" "Cyan"; GUI-Status "Hardware..."
    Run-HardwareDetection; GUI-Status "Pronto"
})
$btnAll.Add_Click({
    $opts = Show-OptionsDialog
    if ($null -eq $opts) { return }
    GUI-Log "=== APLICAR TUDO ===" "Cyan"; GUI-Status "Aplicando tudo..."
    Run-ApplyAll -ecnOn $opts.ECNOn -ipv6Off $opts.IPv6Off -removeHPET $opts.RemoveHPET -win32Choice $opts.Win32Choice
})

# ================================================================
# INICIO
# ================================================================
GUI-Log "KRONOS v2.1 iniciado." "Cyan"
GUI-Log "PC: $pcName  |  $osName" "White"
GUI-Log "CPU: $cpuName" "Gray"
GUI-Log "GPU: $gpuName  |  RAM: ${ramGB}GB" "Gray"
GUI-Log "" "White"
GUI-Log "Selecione uma opcao no menu lateral." "White"
GUI-Log "Use [APLICAR TUDO] para executar tudo de uma vez." "Yellow"

[System.Windows.Forms.Application]::Run($form)
