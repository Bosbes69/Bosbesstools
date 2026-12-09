
# TraceX ScreenShare Scanner - PowerShell Menu
# Read-only local system inspection

$Host.UI.RawUI.WindowTitle = "TraceX | ScreenShare Scanner"
try {
    $Host.UI.RawUI.ForegroundColor = "White"
    $Host.UI.RawUI.BackgroundColor = "Black"
    Clear-Host
} catch {}

$script:ScanData = $null

function Show-Header {
    Clear-Host
    Write-Host ""
    Write-Host "  X  TRACE" -ForegroundColor Cyan -NoNewline
    Write-Host "X" -ForegroundColor White
    Write-Host "  ScreenShare Scanner | v1.0" -ForegroundColor Blue
    Write-Host "  ----------------------------------------" -ForegroundColor DarkCyan
    Write-Host "  Alleen-lezen controle. Geen data wordt" -ForegroundColor Gray
    Write-Host "  verwijderd of verstuurd." -ForegroundColor Gray
    Write-Host ""
}

function Get-TraceXScan {
    $os = Get-CimInstance Win32_OperatingSystem
    $java = @(Get-Process -Name java,javaw -ErrorAction SilentlyContinue)
    $minecraft = Join-Path $env:APPDATA ".minecraft"

    $processes = @(Get-Process -ErrorAction SilentlyContinue |
        Sort-Object ProcessName)

    [PSCustomObject]@{
        PC          = $env:COMPUTERNAME
        User        = $env:USERNAME
        Windows     = $os.Caption
        BootTime    = $os.LastBootUpTime
        ScanTime    = Get-Date
        Processes   = $processes
        JavaCount   = $java.Count
        Minecraft   = $minecraft
        MinecraftExists = Test-Path $minecraft
    }
}

function Show-Dashboard {
    Show-Header
    if (-not $script:ScanData) {
        $script:ScanData = Get-TraceXScan
    }

    Write-Host "  [ SYSTEM ]" -ForegroundColor Cyan
    Write-Host "  PC:          $($script:ScanData.PC)"
    Write-Host "  Gebruiker:   $($script:ScanData.User)"
    Write-Host "  Windows:     $($script:ScanData.Windows)"
    Write-Host "  Opgestart:   $($script:ScanData.BootTime)"
    Write-Host "  Scan tijd:   $($script:ScanData.ScanTime)"
    Write-Host ""

    Write-Host "  [ STATUS ]" -ForegroundColor Cyan
    Write-Host "  Processen:   $($script:ScanData.Processes.Count)"
    Write-Host "  Java:        $($script:ScanData.JavaCount)"
    if ($script:ScanData.MinecraftExists) {
        Write-Host "  Minecraft:   Map gevonden" -ForegroundColor Green
    } else {
        Write-Host "  Minecraft:   Map niet gevonden" -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "  Druk op een toets om terug te gaan..." -ForegroundColor DarkGray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Show-Processes {
    Show-Header
    if (-not $script:ScanData) {
        $script:ScanData = Get-TraceXScan
    }

    Write-Host "  [ RUNNING PROCESSES ]" -ForegroundColor Cyan
    $script:ScanData.Processes |
        Select-Object -First 35 ProcessName, Id |
        Format-Table -AutoSize

    Write-Host "  Java-processen: $($script:ScanData.JavaCount)" -ForegroundColor Blue
    Write-Host ""
    Write-Host "  Druk op een toets om terug te gaan..." -ForegroundColor DarkGray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Show-Minecraft {
    Show-Header
    if (-not $script:ScanData) {
        $script:ScanData = Get-TraceXScan
    }

    Write-Host "  [ MINECRAFT ]" -ForegroundColor Cyan
    Write-Host "  Pad:" -ForegroundColor Gray
    Write-Host "  $($script:ScanData.Minecraft)" -ForegroundColor White

    if ($script:ScanData.MinecraftExists) {
        Write-Host ""
        Write-Host "  [OK] Minecraft-map bestaat." -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "  [!] Minecraft-map niet gevonden." -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "  Druk op een toets om terug te gaan..." -ForegroundColor DarkGray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Start-TraceXScan {
    Show-Header
    Write-Host "  Scanner wordt uitgevoerd..." -ForegroundColor Cyan
    $script:ScanData = Get-TraceXScan
    Write-Host ""
    Write-Host "  [OK] Scan voltooid." -ForegroundColor Green
    Start-Sleep -Seconds 1
}

do {
    Show-Header

    Write-Host "  [1] Dashboard / Systeeminfo" -ForegroundColor White
    Write-Host "  [2] Processen bekijken" -ForegroundColor White
    Write-Host "  [3] Minecraft-map controleren" -ForegroundColor White
    Write-Host "  [4] Scan opnieuw uitvoeren" -ForegroundColor White
    Write-Host "  [5] TraceX afsluiten" -ForegroundColor Red
    Write-Host ""
    Write-Host "  ----------------------------------------" -ForegroundColor DarkCyan

    $choice = Read-Host "  TraceX > Kies een optie"

    switch ($choice) {
        "1" { Show-Dashboard }
        "2" { Show-Processes }
        "3" { Show-Minecraft }
        "4" { Start-TraceXScan }
        "5" { break }
        default {
            Write-Host "  Ongeldige keuze." -ForegroundColor Yellow
            Start-Sleep -Seconds 1
        }
    }
} while ($choice -ne "5")

Clear-Host
Write-Host "  TraceX afgesloten." -ForegroundColor Cyan
