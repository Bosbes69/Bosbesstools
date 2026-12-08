#requires -Version 5.1
<#
    TraceX - Screenshare tool met menu
    - Alleen-lezen: wijzigt of verwijdert niets
    - Stuurt niets over het netwerk
    - Rapport wordt lokaal opgeslagen (bureaublad) en alleen als je dat kiest
    Draai als Administrator voor Prefetch, BAM en Event Logs.
#>

$ErrorActionPreference = 'SilentlyContinue'
$Host.UI.RawUI.WindowTitle = 'TraceX'

# ================= Instellingen =================
$Version  = '1.0'
$DaysBack = 7

$Keywords = @(
    'vape','meteor','wurst','impact','liquidbounce','aristois','futureclient',
    'novoline','rise','sigma','astolfo','azura','entropy','drip','slinky',
    'autoclicker','auto-clicker','killaura','aimassist','triggerbot',
    'xray','freecam','cheatengine','injector','dllinject','jnic','ghostclient'
)
# Woorden die vaak per ongeluk matchen: tellen minder zwaar
$WeakKeywords = @('rise','sigma','drip','impact','entropy','xray')

# Termen die binnen een .jar op een cheat wijzen (klassenamen/paden)
$JarTerms = @('killaura','aimassist','autoclicker','triggerbot','reach','velocity','scaffold','nofall','antiknockback','esp','hitbox')

$CheatDomains = @('vape.gg','meteorclient.com','liquidbounce.net','wurstclient.net','aristois.net','novoline.wtf','rise.today')

$CheckServices = [ordered]@{
    'SysMain'  = 'Prefetch/Superfetch'
    'EventLog' = 'Windows Event Log'
    'DPS'      = 'Diagnostic Policy Service'
    'PcaSvc'   = 'Program Compatibility Assistant'
    'bam'      = 'Background Activity Moderator'
}

# ================= State =================
$script:Score    = 0
$script:Findings = New-Object System.Collections.Generic.List[string]
$script:Log      = New-Object System.Collections.Generic.List[string]
$script:isAdmin  = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)

# ================= Hulpfuncties =================
function Out-Line([string]$Text, [string]$Color = 'Gray') {
    Write-Host $Text -ForegroundColor $Color
    $script:Log.Add($Text)
}
function Header([string]$Title) {
    Out-Line ''
    Out-Line ("=== {0} ===" -f $Title) 'Cyan'
}
function Flag([string]$Text, [int]$Weight = 1) {
    $script:Score += $Weight
    $script:Findings.Add($Text)
    Out-Line ("[!] (+{0}) {1}" -f $Weight, $Text) 'Yellow'
}
function Ok([string]$Text)   { Out-Line ("[ok] {0}" -f $Text) 'Green' }
function Info([string]$Text) { Out-Line ("[i]  {0}" -f $Text) 'Gray' }

function Match-Keyword([string]$Text) {
    if (-not $Text) { return $null }
    foreach ($k in $Keywords) {
        if ($Text -match [regex]::Escape($k)) { return $k }
    }
    return $null
}
function Weight-For([string]$Keyword, [int]$Strong = 3) {
    if ($WeakKeywords -contains $Keyword) { return 1 }
    return $Strong
}
function Need-Admin([string]$What) {
    if (-not $script:isAdmin) {
        Info ("{0}: overgeslagen (start TraceX als Administrator)" -f $What)
        return $false
    }
    return $true
}
function Get-McRoots {
    @(
        "$env:APPDATA\.minecraft",
        "$env:APPDATA\.tlauncher",
        "$env:APPDATA\PrismLauncher",
        "$env:APPDATA\ModrinthApp",
        "$env:APPDATA\.lunarclient",
        "$env:USERPROFILE\.lunarclient",
        "$env:APPDATA\.feather"
    ) | Where-Object { Test-Path $_ }
}

# ================= Scan-modules =================
function Scan-System {
    Header 'Systeem'
    $os   = Get-CimInstance Win32_OperatingSystem
    $boot = $os.LastBootUpTime
    Info ("PC: {0} | Gebruiker: {1}" -f $env:COMPUTERNAME, $env:USERNAME)
    Info ("Windows: {0}" -f $os.Caption)
    Info ("Laatst opgestart: {0}" -f $boot)
    Info ("Tool gestart: {0}" -f (Get-Date))
    Info ("Admin: {0}" -f $script:isAdmin)
    if (((Get-Date) - $boot).TotalMinutes -lt 30) {
        Flag 'PC is minder dan 30 minuten geleden herstart' 1
    }
}

function Scan-Processes {
    Header 'Draaiende processen'
    $procs = Get-Process | Select-Object Name, Id, Path, MainWindowTitle
    $hit = $false
    foreach ($p in $procs) {
        $k = Match-Keyword ("{0} {1} {2}" -f $p.Name, $p.Path, $p.MainWindowTitle)
        if ($k) {
            $hit = $true
            Flag ("Proces '{0}' (PID {1}) matcht '{2}'  {3}" -f $p.Name, $p.Id, $k, $p.Path) (Weight-For $k 4)
        }
    }
    if (-not $hit) { Ok 'Geen verdachte processen gevonden' }
    Info ("Java-processen actief: {0}" -f @($procs | Where-Object { $_.Name -match '^javaw?$' }).Count)
}

function Scan-Minecraft {
    Header 'Minecraft mappen'
    $roots = Get-McRoots
    if (-not $roots) { Info 'Geen standaard Minecraft-mappen gevonden'; return }
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    foreach ($root in $roots) {
        Info ("Map: {0}" -f $root)

        foreach ($j in (Get-ChildItem $root -Recurse -Include *.jar -ErrorAction SilentlyContinue)) {
            $k = Match-Keyword $j.Name
            if ($k) { Flag ("Jar met verdachte naam: {0} (matcht '{1}')" -f $j.FullName, $k) (Weight-For $k 4) }
        }

        $versions = Join-Path $root 'versions'
        if (Test-Path $versions) {
            Get-ChildItem $versions -Directory | ForEach-Object {
                $k = Match-Keyword $_.Name
                if ($k) { Flag ("Verdachte versie-map: {0}" -f $_.Name) (Weight-For $k 3) }
            }
        }

        $modsDir = Join-Path $root 'mods'
        if (Test-Path $modsDir) {
            foreach ($m in (Get-ChildItem $modsDir -Filter *.jar)) {
                if ($m.LastWriteTime -gt (Get-Date).AddHours(-2)) {
                    Flag ("Mod in de laatste 2 uur aangepast: {0} ({1})" -f $m.Name, $m.LastWriteTime) 1
                }
                # Kijk in de jar naar verdachte klassenamen
                try {
                    $zip = [IO.Compression.ZipFile]::OpenRead($m.FullName)
                    $hits = @($zip.Entries | Where-Object {
                        $n = $_.FullName.ToLower()
                        $JarTerms | Where-Object { $n -match [regex]::Escape($_) }
                    } | Select-Object -First 3)
                    $zip.Dispose()
                    foreach ($h in $hits) {
                        Flag ("In {0} zit '{1}'" -f $m.Name, $h.FullName) 3
                    }
                } catch { }
            }
        }

        $logFile = Join-Path $root 'logs\latest.log'
        if (Test-Path $logFile) {
            $pattern = ($Keywords | ForEach-Object { [regex]::Escape($_) }) -join '|'
            $logHits = Select-String -Path $logFile -Pattern $pattern | Select-Object -First 5
            foreach ($l in $logHits) {
                $t = $l.Line.Trim()
                Flag ("latest.log regel {0}: {1}" -f $l.LineNumber, $t.Substring(0, [Math]::Min(120, $t.Length))) 1
            }
        }
    }
}

function Scan-ModHashes {
    Header 'Mod hashes (SHA256)'
    $any = $false
    foreach ($root in (Get-McRoots)) {
        $modsDir = Join-Path $root 'mods'
        if (-not (Test-Path $modsDir)) { continue }
        Info ("Map: {0}" -f $modsDir)
        foreach ($m in (Get-ChildItem $modsDir -Filter *.jar)) {
            $any = $true
            $h = (Get-FileHash $m.FullName -Algorithm SHA256).Hash
            Info ("{0} | {1} KB | {2} | {3}" -f $m.Name, [math]::Round($m.Length/1KB), $m.LastWriteTime.ToString('yyyy-MM-dd HH:mm'), $h)
        }
    }
    if (-not $any) { Info 'Geen mods gevonden' }
}

function Scan-RecentFiles {
    Header ("Recente bestanden (laatste {0} dagen)" -f $DaysBack)
    $dirs = @("$env:USERPROFILE\Downloads","$env:USERPROFILE\Desktop","$env:TEMP") | Where-Object { Test-Path $_ }
    $since = (Get-Date).AddDays(-$DaysBack)
    $found = $false
    foreach ($d in $dirs) {
        Get-ChildItem $d -Recurse -File -Include *.exe,*.jar,*.dll,*.zip,*.rar,*.7z -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -gt $since } |
            ForEach-Object {
                $k = Match-Keyword $_.Name
                if ($k) { $found = $true; Flag ("Recent bestand: {0} (matcht '{1}')" -f $_.FullName, $k) (Weight-For $k 3) }
            }
    }
    if (-not $found) { Ok 'Geen verdachte recente bestanden' }
}

function Scan-RecentLnk {
    Header 'Windows Recent (snelkoppelingen)'
    $dir = "$env:APPDATA\Microsoft\Windows\Recent"
    if (-not (Test-Path $dir)) { Info 'Recent-map niet gevonden'; return }
    $found = $false
    Get-ChildItem $dir -Filter *.lnk | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-$DaysBack) } | ForEach-Object {
        $k = Match-Keyword $_.Name
        if ($k) { $found = $true; Flag ("Recent geopend: {0} ({1})" -f $_.Name, $_.LastWriteTime) (Weight-For $k 2) }
    }
    if (-not $found) { Ok 'Geen verdachte recent geopende items' }
}

function Scan-Prefetch {
    Header 'Prefetch'
    if (-not (Need-Admin 'Prefetch')) { return }
    if (-not (Test-Path 'C:\Windows\Prefetch')) { Info 'Prefetch-map ontbreekt'; return }
    $pf = Get-ChildItem 'C:\Windows\Prefetch' -Filter *.pf
    Info ("Prefetch-bestanden: {0}" -f @($pf).Count)
    if (@($pf).Count -lt 20) { Flag 'Opvallend weinig Prefetch-bestanden (mogelijk gewist)' 3 }
    $hit = $false
    foreach ($f in $pf) {
        $k = Match-Keyword $f.Name
        if ($k) { $hit = $true; Flag ("Prefetch: {0} (laatst {1})" -f $f.Name, $f.LastWriteTime) (Weight-For $k 3) }
    }
    if (-not $hit) { Ok 'Geen verdachte Prefetch-items' }
}

function Scan-BAM {
    Header 'BAM (programma-uitvoergeschiedenis)'
    if (-not (Need-Admin 'BAM')) { return }
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings'
    if (-not (Test-Path $base)) { Info 'BAM-sleutel niet gevonden'; return }
    $hit = $false; $count = 0
    foreach ($sid in (Get-ChildItem $base)) {
        $props = Get-ItemProperty $sid.PSPath
        foreach ($n in $props.PSObject.Properties) {
            if ($n.Name -notmatch '^\\Device|^[A-Z]:\\') { continue }
            $count++
            $when = $null
            if ($n.Value -is [byte[]] -and $n.Value.Length -ge 8) {
                $when = [datetime]::FromFileTime([BitConverter]::ToInt64($n.Value, 0))
            }
            $k = Match-Keyword $n.Name
            if ($k) { $hit = $true; Flag ("BAM: {0} (laatst {1})" -f $n.Name, $when) (Weight-For $k 4) }
        }
    }
    Info ("BAM-items bekeken: {0}" -f $count)
    if (-not $hit) { Ok 'Geen verdachte BAM-items' }
}

function Scan-Dns {
    Header 'DNS-cache'
    $cache = Get-DnsClientCache
    if (-not $cache) { Info 'DNS-cache is leeg of niet leesbaar'; return }
    Info ("Items in DNS-cache: {0}" -f @($cache).Count)
    $hit = $false
    foreach ($e in $cache) {
        $name = $e.Entry
        foreach ($d in $CheatDomains) {
            if ($name -like "*$d") { $hit = $true; Flag ("DNS-cache bevat {0}" -f $name) 3; break }
        }
    }
    if (-not $hit) { Ok 'Geen bekende cheat-domeinen in DNS-cache' }
}

function Scan-RecycleBin {
    Header 'Prullenbak'
    try {
        $shell = New-Object -ComObject Shell.Application
        $items = @($shell.NameSpace(0xA).Items())
        Info ("Items in prullenbak: {0}" -f $items.Count)
        foreach ($i in $items) {
            $k = Match-Keyword $i.Name
            if ($k) { Flag ("Prullenbak bevat '{0}' (matcht '{1}')" -f $i.Name, $k) (Weight-For $k 2) }
            $del = $i.ExtendedProperty('System.Recycle.DateDeleted')
            if ($del -and $del -gt (Get-Date).AddHours(-1)) {
                Flag ("Zojuist verwijderd: {0} ({1})" -f $i.Name, $del) 2
            }
        }
    } catch { Info 'Prullenbak kon niet worden gelezen' }
}

function Scan-Services {
    Header 'Services'
    foreach ($name in $CheckServices.Keys) {
        $svc = Get-Service -Name $name
        if (-not $svc) { Info ("{0} ({1}): niet aanwezig" -f $name, $CheckServices[$name]); continue }
        if ($svc.Status -ne 'Running') {
            Flag ("Service {0} ({1}) staat op {2}" -f $name, $CheckServices[$name], $svc.Status) 2
        } else { Ok ("{0} draait" -f $name) }
    }
}

function Scan-EventLogs {
    Header 'Event Logs'
    if (-not (Need-Admin 'Event Logs')) { return }
    $start = (Get-Date).AddDays(-$DaysBack)
    $a = Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=1102; StartTime=$start } -MaxEvents 5
    $b = Get-WinEvent -FilterHashtable @{ LogName='System';   Id=104;  StartTime=$start } -MaxEvents 5
    $any = $false
    foreach ($e in (@($a) + @($b))) {
        if ($e) { $any = $true; Flag ("Event log gewist op {0} (Event {1})" -f $e.TimeCreated, $e.Id) 4 }
    }
    if (-not $any) { Ok 'Geen gewiste logs in de afgelopen dagen' }
}

function Scan-Programs {
    Header 'Geinstalleerde programma''s'
    $keys = @(
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $apps = Get-ItemProperty $keys | Where-Object { $_.DisplayName }
    Info ("Geinstalleerde programma's: {0}" -f @($apps).Count)
    $hit = $false
    foreach ($a in $apps) {
        $k = Match-Keyword $a.DisplayName
        if ($k) { $hit = $true; Flag ("Programma geinstalleerd: {0} (matcht '{1}')" -f $a.DisplayName, $k) (Weight-For $k 3) }
    }
    if (-not $hit) { Ok 'Geen verdachte programma''s' }
}

function Scan-Usb {
    Header 'USB-geschiedenis'
    $devs = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR\*\*' | Where-Object { $_.FriendlyName }
    if (-not $devs) { Info 'Geen USB-opslag in de geschiedenis (of geen toegang)'; return }
    foreach ($d in $devs) { Info ("USB-opslag: {0}" -f $d.FriendlyName) }
}

function Scan-All {
    Scan-System; Scan-Processes; Scan-Minecraft; Scan-RecentFiles; Scan-RecentLnk
    Scan-Prefetch; Scan-BAM; Scan-Dns; Scan-RecycleBin; Scan-Services
    Scan-EventLogs; Scan-Programs; Scan-Usb
    Show-Verdict
}

# ================= Uitslag & rapport =================
function Show-Verdict {
    Header 'Uitslag'
    $s = $script:Score
    if     ($s -ge 10) { $v = 'HOOG: meerdere sterke aanwijzingen, handmatige controle nodig'; $c = 'Red' }
    elseif ($s -ge 4)  { $v = 'MIDDEL: een paar verdachte punten, kijk ze na';                 $c = 'Yellow' }
    else               { $v = 'LAAG: weinig tot niets gevonden';                              $c = 'Green' }
    Out-Line ("Score: {0}  ->  {1}" -f $s, $v) $c
    Out-Line 'Dit zijn aanwijzingen, geen bewijs. Controleer altijd handmatig.' 'DarkGray'
}

function Show-Findings {
    Header 'Alle bevindingen tot nu toe'
    if ($script:Findings.Count -eq 0) { Ok 'Nog geen bevindingen'; return }
    $i = 1
    foreach ($f in $script:Findings) { Out-Line ("{0,2}. {1}" -f $i, $f) 'Yellow'; $i++ }
    Show-Verdict
}

function Save-Report {
    $path = Join-Path ([Environment]::GetFolderPath('Desktop')) ("TraceX_Report_{0}.txt" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
    try {
        $script:Log | Out-File -FilePath $path -Encoding utf8
        Write-Host ("Rapport opgeslagen: {0}" -f $path) -ForegroundColor Cyan
    } catch { Write-Host 'Kon het rapport niet opslaan' -ForegroundColor Red }
}

function Reset-State {
    $script:Score = 0
    $script:Findings.Clear()
    $script:Log.Clear()
    Write-Host 'Score en log zijn gereset.' -ForegroundColor Green
}

# ================= Menu =================
function Show-Banner {
    Clear-Host
    Write-Host ' _____                     __  __' -ForegroundColor Cyan
    Write-Host '|_   _| __ __ _  ___ ___  \ \/ /' -ForegroundColor Cyan
    Write-Host '  | || ''__/ _` |/ __/ _ \  \  / ' -ForegroundColor Cyan
    Write-Host '  | || | | (_| | (_|  __/  /  \ ' -ForegroundColor Cyan
    Write-Host '  |_||_|  \__,_|\___\___| /_/\_\' -ForegroundColor Cyan
    Write-Host ("        screenshare scanner  |  v{0}" -f $Version) -ForegroundColor DarkGray
    Write-Host '  Alleen-lezen. Er wordt niets verwijderd of verstuurd.' -ForegroundColor DarkGray
    Write-Host ''
    $adm = if ($script:isAdmin) { 'Ja' } else { 'Nee (sommige scans overgeslagen)' }
    $col = if ($script:isAdmin) { 'Green' } else { 'Red' }
    Write-Host ("  Admin: {0}" -f $adm) -ForegroundColor $col
    Write-Host ("  Score: {0}   Bevindingen: {1}" -f $script:Score, $script:Findings.Count) -ForegroundColor Yellow
    Write-Host ''
}

function Show-Menu {
    Show-Banner
    Write-Host '  [1]  Volledige scan (alles)'              -ForegroundColor White
    Write-Host '  ----------------------------------------' -ForegroundColor DarkGray
    Write-Host '  [2]  Processen'
    Write-Host '  [3]  Minecraft mappen / mods / logs'
    Write-Host '  [4]  Mod hashes (SHA256)'
    Write-Host '  [5]  Recente bestanden (Downloads/Desktop/Temp)'
    Write-Host '  [6]  Windows Recent (geopende bestanden)'
    Write-Host '  [7]  Prefetch'
    Write-Host '  [8]  BAM (uitgevoerde programma''s)'
    Write-Host '  [9]  DNS-cache'
    Write-Host '  [10] Prullenbak'
    Write-Host '  [11] Services'
    Write-Host '  [12] Event Logs'
    Write-Host '  [13] Geinstalleerde programma''s'
    Write-Host '  [14] USB-geschiedenis'
    Write-Host '  [15] Systeeminfo'
    Write-Host '  ----------------------------------------' -ForegroundColor DarkGray
    Write-Host '  [F]  Bevindingen en uitslag bekijken'
    Write-Host '  [S]  Rapport opslaan'
    Write-Host '  [R]  Reset score en log'
    Write-Host '  [0]  Afsluiten'
    Write-Host ''
}

while ($true) {
    Show-Menu
    $choice = (Read-Host '  Kies een optie').Trim().ToUpper()
    Write-Host ''
    switch ($choice) {
        '1'  { Scan-All }
        '2'  { Scan-Processes }
        '3'  { Scan-Minecraft }
        '4'  { Scan-ModHashes }
        '5'  { Scan-RecentFiles }
        '6'  { Scan-RecentLnk }
        '7'  { Scan-Prefetch }
        '8'  { Scan-BAM }
        '9'  { Scan-Dns }
        '10' { Scan-RecycleBin }
        '11' { Scan-Services }
        '12' { Scan-EventLogs }
        '13' { Scan-Programs }
        '14' { Scan-Usb }
        '15' { Scan-System }
        'F'  { Show-Findings }
        'S'  { Save-Report }
        'R'  { Reset-State }
        '0'  { Write-Host 'Tot ziens.' -ForegroundColor Cyan; return }
        default { Write-Host '  Ongeldige keuze.' -ForegroundColor Red }
    }
    Write-Host ''
    Read-Host '  Druk op Enter om terug te gaan naar het menu' | Out-Null
}
