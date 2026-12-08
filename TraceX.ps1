#requires -Version 5.1
<#
    TraceX - Screenshare controle tool
    - Alleen-lezen: wijzigt of verwijdert niets
    - Stuurt niets over het netwerk
    - Schrijft een rapport naar het bureaublad van de gecontroleerde speler
    Draai bij voorkeur als Administrator (voor Prefetch en Event Logs).
#>

$ErrorActionPreference = 'SilentlyContinue'
$Host.UI.RawUI.WindowTitle = 'TraceX'

# ---------------- Instellingen ----------------
$Keywords = @(
    'vape','meteor','wurst','impact','liquidbounce','aristois','futureclient',
    'novoline','rise','sigma','astolfo','azura','entropy','drip','slinky',
    'autoclicker','auto-clicker','killaura','aimassist','triggerbot',
    'xray','freecam','cheatengine','injector','dllinject','jnic','ghostclient'
)
# Woorden die vaak per ongeluk matchen: tellen minder zwaar
$WeakKeywords = @('rise','sigma','drip','impact','entropy','xray')

$CheckServices = @{
    'SysMain'  = 'Prefetch/Superfetch'
    'EventLog' = 'Windows Event Log'
    'DPS'      = 'Diagnostic Policy Service'
    'PcaSvc'   = 'Program Compatibility Assistant'
    'BAM'      = 'Background Activity Moderator'
}

$DaysBack   = 7
$ReportPath = Join-Path ([Environment]::GetFolderPath('Desktop')) ("TraceX_Report_{0}.txt" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))

# ---------------- Hulpfuncties ----------------
$script:Score    = 0
$script:Findings = New-Object System.Collections.Generic.List[string]
$script:Log      = New-Object System.Collections.Generic.List[string]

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
    foreach ($k in $Keywords) {
        if ($Text -match [regex]::Escape($k)) { return $k }
    }
    return $null
}

function Weight-For([string]$Keyword, [int]$Strong = 3) {
    if ($WeakKeywords -contains $Keyword) { return 1 }
    return $Strong
}

# ---------------- Start ----------------
Clear-Host
Out-Line ' _____                     __  __' 'Cyan'
Out-Line '|_   _| __ __ _  ___ ___  \ \/ /' 'Cyan'
Out-Line '  | || ''__/ _` |/ __/ _ \  \  / ' 'Cyan'
Out-Line '  | || | | (_| | (_|  __/  /  \ ' 'Cyan'
Out-Line '  |_||_|  \__,_|\___\___| /_/\_\' 'Cyan'
Out-Line '        screenshare scanner  |  v1.0' 'DarkGray'
Out-Line ''
Out-Line 'Alleen-lezen controle. Er wordt niets verwijderd of verstuurd.' 'DarkGray'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Out-Line 'Waarschuwing: niet als Administrator gestart. Prefetch en Event Logs worden overgeslagen.' 'Red'
}

# ---------------- 1. Systeem ----------------
Header 'Systeem'
$os   = Get-CimInstance Win32_OperatingSystem
$boot = $os.LastBootUpTime
Info ("PC: {0} | Gebruiker: {1}" -f $env:COMPUTERNAME, $env:USERNAME)
Info ("Windows: {0}" -f $os.Caption)
Info ("Laatst opgestart: {0}" -f $boot)
Info ("Tool gestart: {0}" -f (Get-Date))
if (((Get-Date) - $boot).TotalMinutes -lt 30) {
    Flag 'PC is minder dan 30 minuten geleden herstart' 1
}

# ---------------- 2. Draaiende processen ----------------
Header 'Draaiende processen'
$procs = Get-Process | Select-Object Name, Id, Path, MainWindowTitle
$hit = $false
foreach ($p in $procs) {
    $text = "{0} {1} {2}" -f $p.Name, $p.Path, $p.MainWindowTitle
    $k = Match-Keyword $text
    if ($k) {
        $hit = $true
        Flag ("Proces '{0}' (PID {1}) matcht '{2}'  {3}" -f $p.Name, $p.Id, $k, $p.Path) (Weight-For $k 4)
    }
}
if (-not $hit) { Ok 'Geen verdachte processen gevonden' }

$java = $procs | Where-Object { $_.Name -match '^javaw?$' }
Info ("Java-processen actief: {0}" -f @($java).Count)

# ---------------- 3. Minecraft mods & clients ----------------
Header 'Minecraft mappen'
$mcRoots = @(
    "$env:APPDATA\.minecraft",
    "$env:APPDATA\.tlauncher",
    "$env:APPDATA\PrismLauncher",
    "$env:APPDATA\ModrinthApp",
    "$env:APPDATA\.lunarclient",
    "$env:USERPROFILE\.lunarclient",
    "$env:APPDATA\.feather"
) | Where-Object { Test-Path $_ }

if (-not $mcRoots) { Info 'Geen standaard Minecraft-mappen gevonden' }

foreach ($root in $mcRoots) {
    Info ("Map: {0}" -f $root)

    $jars = Get-ChildItem $root -Recurse -Include *.jar -ErrorAction SilentlyContinue
    foreach ($j in $jars) {
        $k = Match-Keyword $j.Name
        if ($k) {
            Flag ("Jar met verdachte naam: {0} (matcht '{1}')" -f $j.FullName, $k) (Weight-For $k 4)
        }
    }

    # Versies-mappen die niet bij vanilla / bekende loaders horen
    $versions = Join-Path $root 'versions'
    if (Test-Path $versions) {
        Get-ChildItem $versions -Directory | ForEach-Object {
            $k = Match-Keyword $_.Name
            if ($k) { Flag ("Verdachte versie-map: {0}" -f $_.Name) (Weight-For $k 3) }
        }
    }

    # Mods die zeer recent zijn gewijzigd
    $modsDir = Join-Path $root 'mods'
    if (Test-Path $modsDir) {
        $recent = Get-ChildItem $modsDir -Filter *.jar | Where-Object { $_.LastWriteTime -gt (Get-Date).AddHours(-2) }
        foreach ($r in $recent) {
            Flag ("Mod in de laatste 2 uur aangepast: {0} ({1})" -f $r.Name, $r.LastWriteTime) 1
        }
    }

    # Logs: zoek naar verdachte regels
    $logFile = Join-Path $root 'logs\latest.log'
    if (Test-Path $logFile) {
        $logHits = Select-String -Path $logFile -Pattern ($Keywords -join '|') -SimpleMatch:$false |
                   Select-Object -First 5
        foreach ($l in $logHits) {
            Flag ("latest.log regel {0}: {1}" -f $l.LineNumber, $l.Line.Trim().Substring(0, [Math]::Min(120, $l.Line.Trim().Length))) 1
        }
    }
}

# ---------------- 4. Recente bestanden in Downloads/Desktop/Temp ----------------
Header ("Recente bestanden (laatste {0} dagen)" -f $DaysBack)
$scanDirs = @(
    "$env:USERPROFILE\Downloads",
    "$env:USERPROFILE\Desktop",
    "$env:TEMP"
) | Where-Object { Test-Path $_ }

$since = (Get-Date).AddDays(-$DaysBack)
$foundRecent = $false
foreach ($d in $scanDirs) {
    Get-ChildItem $d -Recurse -File -Include *.exe,*.jar,*.dll,*.zip,*.rar,*.7z -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -gt $since } |
        ForEach-Object {
            $k = Match-Keyword $_.Name
            if ($k) {
                $foundRecent = $true
                Flag ("Recent bestand: {0} (matcht '{1}')" -f $_.FullName, $k) (Weight-For $k 3)
            }
        }
}
if (-not $foundRecent) { Ok 'Geen verdachte recente bestanden' }

# ---------------- 5. Prefetch ----------------
Header 'Prefetch'
if ($isAdmin -and (Test-Path 'C:\Windows\Prefetch')) {
    $pf = Get-ChildItem 'C:\Windows\Prefetch' -Filter *.pf
    Info ("Prefetch-bestanden: {0}" -f @($pf).Count)
    if (@($pf).Count -lt 20) {
        Flag 'Opvallend weinig Prefetch-bestanden (mogelijk gewist)' 3
    }
    $pfHit = $false
    foreach ($f in $pf) {
        $k = Match-Keyword $f.Name
        if ($k) {
            $pfHit = $true
            Flag ("Prefetch: {0} (laatst {1})" -f $f.Name, $f.LastWriteTime) (Weight-For $k 3)
        }
    }
    if (-not $pfHit) { Ok 'Geen verdachte Prefetch-items' }
} else {
    Info 'Overgeslagen (geen admin of map ontbreekt)'
}

# ---------------- 6. Prullenbak ----------------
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

# ---------------- 7. Belangrijke services ----------------
Header 'Services'
foreach ($name in $CheckServices.Keys) {
    $svc = Get-Service -Name $name
    if (-not $svc) { Info ("{0} ({1}): niet aanwezig" -f $name, $CheckServices[$name]); continue }
    if ($svc.Status -ne 'Running') {
        Flag ("Service {0} ({1}) staat op {2}" -f $name, $CheckServices[$name], $svc.Status) 2
    } else {
        Ok ("{0} draait" -f $name)
    }
}

# ---------------- 8. Event logs gewist? ----------------
Header 'Event Logs'
if ($isAdmin) {
    $cleared = Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 1102; StartTime = (Get-Date).AddDays(-$DaysBack) } -MaxEvents 5
    $cleared2 = Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 104; StartTime = (Get-Date).AddDays(-$DaysBack) } -MaxEvents 5
    foreach ($e in @($cleared) + @($cleared2)) {
        if ($e) { Flag ("Event log gewist op {0} (Event {1})" -f $e.TimeCreated, $e.Id) 4 }
    }
    if (-not $cleared -and -not $cleared2) { Ok 'Geen gewiste logs in de afgelopen dagen' }

    $usnLast = Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 1; ProviderName = 'Microsoft-Windows-Kernel-General'; StartTime = (Get-Date).AddDays(-1) } -MaxEvents 3
    foreach ($u in $usnLast) { Info ("Tijdwijziging/boot-event: {0}" -f $u.TimeCreated) }
} else {
    Info 'Overgeslagen (geen admin)'
}

# ---------------- Uitslag ----------------
Header 'Uitslag'
$verdict = switch ($true) {
    ($script:Score -ge 10) { 'HOOG: meerdere sterke aanwijzingen, handmatige controle nodig'; break }
    ($script:Score -ge 4)  { 'MIDDEL: een paar verdachte punten, kijk ze na'; break }
    default                { 'LAAG: weinig tot niets gevonden' }
}
$color = if ($script:Score -ge 10) { 'Red' } elseif ($script:Score -ge 4) { 'Yellow' } else { 'Green' }
Out-Line ("Score: {0}  ->  {1}" -f $script:Score, $verdict) $color
Out-Line 'Let op: dit zijn aanwijzingen, geen bewijs. Controleer altijd handmatig.' 'DarkGray'

try {
    $script:Log | Out-File -FilePath $ReportPath -Encoding utf8
    Out-Line ("Rapport opgeslagen: {0}" -f $ReportPath) 'Cyan'
} catch {
    Out-Line 'Kon het rapport niet opslaan' 'Red'
}

Write-Host ''
Read-Host 'Druk op Enter om af te sluiten'
