# TraceX Safe ToolHub
# Windows 10/11 | Windows PowerShell 5.1+ or PowerShell 7+
# Opens built-in Windows utilities, read-only diagnostics and official project pages.
# No remote script execution and no automatic downloads.

$ErrorActionPreference = 'Stop'

if (-not $IsWindows -and $PSVersionTable.PSVersion.Major -ge 6) {
    throw "TraceX werkt alleen op Windows."
}

# Windows PowerShell 5.1 does not define $IsWindows.
if ($PSVersionTable.PSVersion.Major -lt 6 -and $env:OS -ne 'Windows_NT') {
    throw "TraceX werkt alleen op Windows."
}

# Windows Forms requires STA. Relaunch this script in STA when needed.
try {
    $apartment = [System.Threading.Thread]::CurrentThread.GetApartmentState()
    if ($apartment -ne [System.Threading.ApartmentState]::STA) {
        $currentExe = (Get-Process -Id $PID).Path
        $quotedScript = '"' + $PSCommandPath + '"'
        Start-Process -FilePath $currentExe -ArgumentList @('-NoProfile','-STA','-ExecutionPolicy','Bypass','-File',$quotedScript)
        exit
    }
} catch {
    # Continue; Add-Type below will show a clear error if the GUI framework is unavailable.
}

try {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()
} catch {
    Write-Error "Windows Forms kon niet worden geladen. Gebruik Windows PowerShell 5.1 of PowerShell 7 op Windows. Details: $($_.Exception.Message)"
    exit 1
}

$script:Tools = @(
    [pscustomobject]@{ Name='Task Manager'; Category='Windows'; Description='Bekijk actieve apps, processen en prestaties.'; Kind='App'; Target='taskmgr.exe'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='System Information'; Category='Windows'; Description='Bekijk hardware, onderdelen en Windows-details.'; Kind='App'; Target='msinfo32.exe'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Device Manager'; Category='Windows'; Description='Bekijk apparaten en de status van stuurprogramma’s.'; Kind='App'; Target='devmgmt.msc'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Event Viewer'; Category='Windows'; Description='Bekijk Windows-systeem- en toepassingsgebeurtenissen.'; Kind='App'; Target='eventvwr.msc'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Windows Security'; Category='Windows'; Description='Open de ingebouwde Windows-beveiligingsapp.'; Kind='Uri'; Target='windowsdefender:'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Settings'; Category='Windows'; Description='Open de Windows-instellingen.'; Kind='Uri'; Target='ms-settings:'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Resource Monitor'; Category='Diagnostics'; Description='Bekijk CPU-, geheugen-, schijf- en netwerkgebruik.'; Kind='App'; Target='resmon.exe'; Tag='DIAGNOSTICS' },
    [pscustomobject]@{ Name='DirectX Diagnostic'; Category='Diagnostics'; Description='Bekijk informatie over beeldscherm, audio en DirectX.'; Kind='App'; Target='dxdiag.exe'; Tag='DIAGNOSTICS' },
    [pscustomobject]@{ Name='Reliability Monitor'; Category='Diagnostics'; Description='Bekijk de stabiliteits- en foutgeschiedenis van Windows.'; Kind='Command'; Target='perfmon.exe'; Arguments='/rel'; Tag='DIAGNOSTICS' },
    [pscustomobject]@{ Name='Disk Cleanup'; Category='Diagnostics'; Description='Open het ingebouwde hulpprogramma Schijfopruiming.'; Kind='App'; Target='cleanmgr.exe'; Tag='DIAGNOSTICS' },

    [pscustomobject]@{ Name='IP Configuration'; Category='CMD & PowerShell'; Description='Toon netwerkadapters en IP-configuratie.'; Kind='CMD'; Target='ipconfig /all'; Tag='CMD' },
    [pscustomobject]@{ Name='Windows Version'; Category='CMD & PowerShell'; Description='Toon de Windows-versie.'; Kind='CMD'; Target='ver'; Tag='CMD' },
    [pscustomobject]@{ Name='Computer Name'; Category='CMD & PowerShell'; Description='Toon de naam van deze computer.'; Kind='CMD'; Target='hostname'; Tag='CMD' },
    [pscustomobject]@{ Name='Current User'; Category='CMD & PowerShell'; Description='Toon de huidige Windows-gebruikersnaam.'; Kind='CMD'; Target='whoami'; Tag='CMD' },
    [pscustomobject]@{ Name='System Information'; Category='CMD & PowerShell'; Description='Toon Windows- en hardware-informatie.'; Kind='CMD'; Target='systeminfo'; Tag='CMD' },
    [pscustomobject]@{ Name='Running Processes'; Category='CMD & PowerShell'; Description='Toon actieve processen.'; Kind='CMD'; Target='tasklist'; Tag='CMD' },
    [pscustomobject]@{ Name='Network Adapters'; Category='CMD & PowerShell'; Description='Toon netwerkadressen van adapters.'; Kind='CMD'; Target='getmac /v'; Tag='CMD' },
    [pscustomobject]@{ Name='Network Connections'; Category='CMD & PowerShell'; Description='Toon actieve netwerkverbindingen en luisterende poorten.'; Kind='CMD'; Target='netstat -ano'; Tag='CMD' },
    [pscustomobject]@{ Name='PowerShell System Info'; Category='CMD & PowerShell'; Description='Toon basisinformatie over Windows en het besturingssysteem.'; Kind='PowerShell'; Target='Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsArchitecture'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Top Processes'; Category='CMD & PowerShell'; Description='Toon processen met de hoogste CPU-tijd.'; Kind='PowerShell'; Target='Get-Process | Sort-Object CPU -Descending | Select-Object -First 20'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Windows Services'; Category='CMD & PowerShell'; Description='Toon Windows-services en hun status.'; Kind='PowerShell'; Target='Get-Service | Sort-Object Status, DisplayName | Format-Table -AutoSize'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Disk Volumes'; Category='CMD & PowerShell'; Description='Toon volumes en beschikbare schijfruimte.'; Kind='PowerShell'; Target='Get-Volume | Format-Table DriveLetter, FileSystemLabel, SizeRemaining, Size -AutoSize'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Network Adapters (PS)'; Category='CMD & PowerShell'; Description='Toon netwerkadapters en verbindingsstatus.'; Kind='PowerShell'; Target='Get-NetAdapter | Format-Table Name, Status, LinkSpeed -AutoSize'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Installed Updates'; Category='CMD & PowerShell'; Description='Toon recent geïnstalleerde Windows-updates.'; Kind='PowerShell'; Target='Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 25'; Tag='POWERSHELL' },

    [pscustomobject]@{ Name='Microsoft PowerToys'; Category='GitHub'; Description='Windows-hulpprogramma’s voor productiviteit.'; Kind='Web'; Target='https://github.com/microsoft/PowerToys'; Tag='GITHUB' },
    [pscustomobject]@{ Name='Windows Terminal'; Category='GitHub'; Description='Moderne terminal voor CMD, PowerShell en andere shells.'; Kind='Web'; Target='https://github.com/microsoft/terminal'; Tag='GITHUB' },
    [pscustomobject]@{ Name='PowerShell'; Category='GitHub'; Description='Officiële open-source PowerShell-repository.'; Kind='Web'; Target='https://github.com/PowerShell/PowerShell'; Tag='GITHUB' },
    [pscustomobject]@{ Name='WinGet CLI'; Category='GitHub'; Description='Broncode van Windows Package Manager.'; Kind='Web'; Target='https://github.com/microsoft/winget-cli'; Tag='GITHUB' },
    [pscustomobject]@{ Name='PSReadLine'; Category='GitHub'; Description='PowerShell-opdrachtregelbewerking en geschiedenis.'; Kind='Web'; Target='https://github.com/PowerShell/PSReadLine'; Tag='GITHUB' },
    [pscustomobject]@{ Name='Visual Studio Code'; Category='GitHub'; Description='Officiële repository van Visual Studio Code.'; Kind='Web'; Target='https://github.com/microsoft/vscode'; Tag='GITHUB' },
    [pscustomobject]@{ Name='Windows Community Toolkit'; Category='GitHub'; Description='Open-source componenten voor Windows-ontwikkelaars.'; Kind='Web'; Target='https://github.com/CommunityToolkit/Windows'; Tag='GITHUB' },
    [pscustomobject]@{ Name='Sysinternals'; Category='GitHub'; Description='Microsoft-hulpmiddelen voor Windows-diagnostiek.'; Kind='Web'; Target='https://github.com/microsoft/Sysinternals'; Tag='GITHUB' },
    [pscustomobject]@{ Name='PowerShell Gallery'; Category='GitHub'; Description='Officiële portal voor PowerShell-modules.'; Kind='Web'; Target='https://www.powershellgallery.com/'; Tag='GITHUB' },

    [pscustomobject]@{ Name='Everything'; Category='Downloads'; Description='Officiële website van de snelle bestandszoeker.'; Kind='Web'; Target='https://www.voidtools.com/downloads/'; Tag='OFFICIAL' },
    [pscustomobject]@{ Name='System Informer'; Category='Downloads'; Description='Officiële website van de systeemmonitor.'; Kind='Web'; Target='https://systeminformer.com/'; Tag='OFFICIAL' },
    [pscustomobject]@{ Name='Microsoft Sysinternals'; Category='Downloads'; Description='Microsoft-hulpmiddelen voor Windows-probleemoplossing.'; Kind='Web'; Target='https://learn.microsoft.com/sysinternals/'; Tag='MICROSOFT' }
)

$script:Categories = @('All Tools','Windows','Diagnostics','CMD & PowerShell','GitHub','Downloads')
$script:CurrentCategory = 'All Tools'
$script:Colors = @{
    Background = [System.Drawing.Color]::FromArgb(7,17,31)
    Panel      = [System.Drawing.Color]::FromArgb(10,27,46)
    Card       = [System.Drawing.Color]::FromArgb(16,39,61)
    Border     = [System.Drawing.Color]::FromArgb(31,75,108)
    Text       = [System.Drawing.Color]::FromArgb(240,247,255)
    Muted      = [System.Drawing.Color]::FromArgb(157,185,212)
    Accent     = [System.Drawing.Color]::FromArgb(20,125,210)
}

function Write-TraceLog([string]$Message) {
    if ($script:LogBox -and -not $script:LogBox.IsDisposed) {
        $stamp = Get-Date -Format 'HH:mm:ss'
        $script:LogBox.AppendText("[$stamp] $Message`r`n")
        $script:LogBox.SelectionStart = $script:LogBox.TextLength
        $script:LogBox.ScrollToCaret()
    }
}

function Open-TraceTool($Tool) {
    try {
        switch ($Tool.Kind) {
            'App' {
                Start-Process -FilePath $Tool.Target
            }
            'Command' {
                Start-Process -FilePath $Tool.Target -ArgumentList $Tool.Arguments
            }
            'Uri' {
                Start-Process -FilePath $Tool.Target
            }
            'Web' {
                Start-Process -FilePath $Tool.Target
            }
            'CMD' {
                $cmdExe = Join-Path $env:WINDIR 'System32\cmd.exe'
                Start-Process -FilePath $cmdExe -ArgumentList @('/k', $Tool.Target)
            }
            'PowerShell' {
                $psExe = Join-Path $PSHOME 'powershell.exe'
                if (-not (Test-Path -LiteralPath $psExe)) {
                    $psExe = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
                }
                $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes([string]$Tool.Target))
                Start-Process -FilePath $psExe -ArgumentList @('-NoLogo','-NoExit','-EncodedCommand',$encoded)
            }
            default {
                throw "Onbekend tooltype: $($Tool.Kind)"
            }
        }
        Write-TraceLog "Geopend: $($Tool.Name)"
    } catch {
        Write-TraceLog "Fout bij $($Tool.Name): $($_.Exception.Message)"
        [System.Windows.Forms.MessageBox]::Show(
            "Kon $($Tool.Name) niet openen.`r`n$($_.Exception.Message)",
            'TraceX',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        ) | Out-Null
    }
}

function New-ToolCard($Tool) {
    $card = New-Object System.Windows.Forms.Panel
    $card.Width = 255
    $card.Height = 142
    $card.Margin = [System.Windows.Forms.Padding]::new(7)
    $card.BackColor = $script:Colors.Card
    $card.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

    $title = New-Object System.Windows.Forms.Label
    $title.Text = $Tool.Name
    $title.Location = [System.Drawing.Point]::new(12,10)
    $title.Size = [System.Drawing.Size]::new(225,24)
    $title.ForeColor = $script:Colors.Text
    $title.Font = [System.Drawing.Font]::new('Segoe UI',11,[System.Drawing.FontStyle]::Bold)
    $title.AutoEllipsis = $true
    [void]$card.Controls.Add($title)

    $tag = New-Object System.Windows.Forms.Label
    $tag.Text = $Tool.Tag
    $tag.Location = [System.Drawing.Point]::new(13,36)
    $tag.Size = [System.Drawing.Size]::new(220,16)
    $tag.ForeColor = [System.Drawing.Color]::FromArgb(117,201,255)
    $tag.Font = [System.Drawing.Font]::new('Segoe UI',8)
    [void]$card.Controls.Add($tag)

    $description = New-Object System.Windows.Forms.Label
    $description.Text = $Tool.Description
    $description.Location = [System.Drawing.Point]::new(13,56)
    $description.Size = [System.Drawing.Size]::new(225,42)
    $description.ForeColor = $script:Colors.Muted
    $description.Font = [System.Drawing.Font]::new('Segoe UI',8.5)
    [void]$card.Controls.Add($description)

    $button = New-Object System.Windows.Forms.Button
    if ($Tool.Kind -eq 'Web') { $button.Text = 'Open project' }
    elseif ($Tool.Kind -eq 'CMD' -or $Tool.Kind -eq 'PowerShell') { $button.Text = 'Open terminal' }
    else { $button.Text = 'Open tool' }
    $button.Location = [System.Drawing.Point]::new(12,105)
    $button.Size = [System.Drawing.Size]::new(112,27)
    $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $button.FlatAppearance.BorderSize = 0
    $button.BackColor = $script:Colors.Accent
    $button.ForeColor = [System.Drawing.Color]::White
    $button.Font = [System.Drawing.Font]::new('Segoe UI',8.5,[System.Drawing.FontStyle]::Bold)
    $button.Tag = $Tool
    $button.Add_Click({
        param($sender,$eventArgs)
        Open-TraceTool $sender.Tag
    })
    [void]$card.Controls.Add($button)

    return $card
}

function Render-Tools {
    if (-not $script:CardsPanel) { return }
    $script:CardsPanel.SuspendLayout()
    $script:CardsPanel.Controls.Clear()
    $query = $script:SearchBox.Text.Trim().ToLowerInvariant()

    $visible = @($script:Tools | Where-Object {
        ($script:CurrentCategory -eq 'All Tools' -or $_.Category -eq $script:CurrentCategory) -and
        ([string]::IsNullOrWhiteSpace($query) -or
         (($_.Name + ' ' + $_.Description + ' ' + $_.Category).ToLowerInvariant().Contains($query)))
    })

    $script:CountLabel.Text = "$($visible.Count) tools"
    foreach ($tool in $visible) {
        [void]$script:CardsPanel.Controls.Add((New-ToolCard $tool))
    }

    if ($visible.Count -eq 0) {
        $empty = New-Object System.Windows.Forms.Label
        $empty.Text = 'Geen tools gevonden. Probeer een andere zoekterm.'
        $empty.AutoSize = $true
        $empty.ForeColor = $script:Colors.Muted
        $empty.Padding = [System.Windows.Forms.Padding]::new(15)
        [void]$script:CardsPanel.Controls.Add($empty)
    }
    $script:CardsPanel.ResumeLayout()
}

function Set-Category([string]$Category) {
    $script:CurrentCategory = $Category
    $script:PageTitle.Text = $Category
    $script:PageSubtitle.Text = switch ($Category) {
        'All Tools' { 'Snelle toegang tot Windows-hulpmiddelen en projectpagina’s.' }
        'Windows' { 'Ingebouwde Windows-hulpmiddelen.' }
        'Diagnostics' { 'Bekijk systeeminformatie en onderzoek Windows-problemen.' }
        'CMD & PowerShell' { 'Alleen-lezen diagnostische opdrachten in een apart terminalvenster.' }
        'GitHub' { 'Officiële open-sourceprojecten op GitHub.' }
        'Downloads' { 'Officiële websites. Controleer downloads voordat je ze installeert.' }
    }
    foreach ($item in $script:NavButtons) {
        if ($item.Tag -eq $Category) {
            $item.BackColor = [System.Drawing.Color]::FromArgb(21,54,83)
            $item.ForeColor = [System.Drawing.Color]::White
        } else {
            $item.BackColor = $script:Colors.Panel
            $item.ForeColor = $script:Colors.Muted
        }
    }
    Render-Tools
}

# Main window
$form = New-Object System.Windows.Forms.Form
$form.Text = 'TraceX - Safe ToolHub'
$form.StartPosition = 'CenterScreen'
$form.Size = [System.Drawing.Size]::new(1180,800)
$form.MinimumSize = [System.Drawing.Size]::new(980,650)
$form.BackColor = $script:Colors.Background
$form.ForeColor = $script:Colors.Text
$form.Font = [System.Drawing.Font]::new('Segoe UI',9)
$form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::Dpi

$header = New-Object System.Windows.Forms.Panel
$header.Dock = [System.Windows.Forms.DockStyle]::Top
$header.Height = 54
$header.BackColor = $script:Colors.Panel
[void]$form.Controls.Add($header)

$brand = New-Object System.Windows.Forms.Label
$brand.Text = 'TraceX  /  WINDOWS TOOL HUB'
$brand.Location = [System.Drawing.Point]::new(20,14)
$brand.AutoSize = $true
$brand.ForeColor = [System.Drawing.Color]::FromArgb(117,201,255)
$brand.Font = [System.Drawing.Font]::new('Segoe UI',14,[System.Drawing.FontStyle]::Bold)
[void]$header.Controls.Add($brand)

$sidebar = New-Object System.Windows.Forms.Panel
$sidebar.Dock = [System.Windows.Forms.DockStyle]::Left
$sidebar.Width = 205
$sidebar.BackColor = $script:Colors.Panel
[void]$form.Controls.Add($sidebar)

$categoryTitle = New-Object System.Windows.Forms.Label
$categoryTitle.Text = 'CATEGORIES'
$categoryTitle.Location = [System.Drawing.Point]::new(17,22)
$categoryTitle.AutoSize = $true
$categoryTitle.ForeColor = [System.Drawing.Color]::FromArgb(98,133,165)
$categoryTitle.Font = [System.Drawing.Font]::new('Segoe UI',8,[System.Drawing.FontStyle]::Bold)
[void]$sidebar.Controls.Add($categoryTitle)

$script:NavButtons = @()
$navY = 55
foreach ($category in $script:Categories) {
    $nav = New-Object System.Windows.Forms.Button
    $nav.Text = $category
    $nav.Tag = $category
    $nav.Location = [System.Drawing.Point]::new(12,$navY)
    $nav.Size = [System.Drawing.Size]::new(180,39)
    $nav.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $nav.FlatAppearance.BorderSize = 0
    $nav.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $nav.Padding = [System.Windows.Forms.Padding]::new(10,0,0,0)
    $nav.BackColor = $script:Colors.Panel
    $nav.ForeColor = $script:Colors.Muted
    $nav.Font = [System.Drawing.Font]::new('Segoe UI',9)
    $nav.Add_Click({
        param($sender,$eventArgs)
        Set-Category ([string]$sender.Tag)
    })
    [void]$sidebar.Controls.Add($nav)
    $script:NavButtons += $nav
    $navY += 45
}

$main = New-Object System.Windows.Forms.Panel
$main.Dock = [System.Windows.Forms.DockStyle]::Fill
$main.BackColor = $script:Colors.Background
$main.Padding = [System.Windows.Forms.Padding]::new(20,18,20,12)
[void]$form.Controls.Add($main)

$script:PageTitle = New-Object System.Windows.Forms.Label
$script:PageTitle.Text = 'All Tools'
$script:PageTitle.Location = [System.Drawing.Point]::new(20,14)
$script:PageTitle.AutoSize = $true
$script:PageTitle.ForeColor = $script:Colors.Text
$script:PageTitle.Font = [System.Drawing.Font]::new('Segoe UI',20,[System.Drawing.FontStyle]::Bold)
[void]$main.Controls.Add($script:PageTitle)

$script:PageSubtitle = New-Object System.Windows.Forms.Label
$script:PageSubtitle.Text = 'Snelle toegang tot Windows-hulpmiddelen en projectpagina’s.'
$script:PageSubtitle.Location = [System.Drawing.Point]::new(22,52)
$script:PageSubtitle.Size = [System.Drawing.Size]::new(700,24)
$script:PageSubtitle.ForeColor = $script:Colors.Muted
[void]$main.Controls.Add($script:PageSubtitle)

$script:SearchBox = New-Object System.Windows.Forms.TextBox
$script:SearchBox.Location = [System.Drawing.Point]::new(22,88)
$script:SearchBox.Size = [System.Drawing.Size]::new(520,30)
$script:SearchBox.Font = [System.Drawing.Font]::new('Segoe UI',11)
$script:SearchBox.BackColor = $script:Colors.Card
$script:SearchBox.ForeColor = $script:Colors.Text
$script:SearchBox.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
[void]$main.Controls.Add($script:SearchBox)

$clear = New-Object System.Windows.Forms.Button
$clear.Text = 'Clear'
$clear.Location = [System.Drawing.Point]::new(550,87)
$clear.Size = [System.Drawing.Size]::new(78,31)
$clear.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$clear.BackColor = $script:Colors.Card
$clear.ForeColor = $script:Colors.Muted
$clear.Add_Click({ $script:SearchBox.Clear() })
[void]$main.Controls.Add($clear)

$script:CountLabel = New-Object System.Windows.Forms.Label
$script:CountLabel.Text = '0 tools'
$script:CountLabel.Location = [System.Drawing.Point]::new(650,94)
$script:CountLabel.AutoSize = $true
$script:CountLabel.ForeColor = $script:Colors.Muted
[void]$main.Controls.Add($script:CountLabel)

$script:CardsPanel = New-Object System.Windows.Forms.FlowLayoutPanel
$script:CardsPanel.Location = [System.Drawing.Point]::new(18,132)
$script:CardsPanel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$script:CardsPanel.Size = [System.Drawing.Size]::new(900,450)
$script:CardsPanel.AutoScroll = $true
$script:CardsPanel.WrapContents = $true
$script:CardsPanel.FlowDirection = [System.Windows.Forms.FlowDirection]::LeftToRight
$script:CardsPanel.BackColor = $script:Colors.Background
[void]$main.Controls.Add($script:CardsPanel)

$activityPanel = New-Object System.Windows.Forms.Panel
$activityPanel.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$activityPanel.Location = [System.Drawing.Point]::new(18,595)
$activityPanel.Size = [System.Drawing.Size]::new(900,125)
$activityPanel.BackColor = $script:Colors.Panel
[void]$main.Controls.Add($activityPanel)

$activityTitle = New-Object System.Windows.Forms.Label
$activityTitle.Text = 'ACTIVITY LOG'
$activityTitle.Location = [System.Drawing.Point]::new(12,8)
$activityTitle.AutoSize = $true
$activityTitle.ForeColor = [System.Drawing.Color]::FromArgb(98,133,165)
$activityTitle.Font = [System.Drawing.Font]::new('Segoe UI',8,[System.Drawing.FontStyle]::Bold)
[void]$activityPanel.Controls.Add($activityTitle)

$script:LogBox = New-Object System.Windows.Forms.TextBox
$script:LogBox.Multiline = $true
$script:LogBox.ReadOnly = $true
$script:LogBox.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
$script:LogBox.Location = [System.Drawing.Point]::new(12,29)
$script:LogBox.Size = [System.Drawing.Size]::new(875,85)
$script:LogBox.BackColor = [System.Drawing.Color]::FromArgb(5,13,22)
$script:LogBox.ForeColor = [System.Drawing.Color]::FromArgb(120,200,255)
$script:LogBox.Font = [System.Drawing.Font]::new('Consolas',8.5)
[void]$activityPanel.Controls.Add($script:LogBox)

$script:SearchBox.Add_TextChanged({ Render-Tools })

$form.Add_Shown({
    Write-TraceLog "TraceX gestart. $($script:Tools.Count) tools geladen."
    Write-TraceLog "CMD/PowerShell-items voeren alleen read-only diagnostische opdrachten uit."
    Write-TraceLog "GitHub-knoppen openen projectpagina's; scripts worden niet automatisch uitgevoerd."
    Set-Category 'All Tools'
    $mainWidth = $main.ClientSize.Width
    $mainHeight = $main.ClientSize.Height
    $script:CardsPanel.Width = [Math]::Max(500,$mainWidth - 38)
    $script:CardsPanel.Height = [Math]::Max(300,$mainHeight - 285)
    $activityPanel.Width = [Math]::Max(500,$mainWidth - 38)
    $activityPanel.Top = $mainHeight - 137
    $script:LogBox.Width = [Math]::Max(450,$activityPanel.ClientSize.Width - 25)
})

$main.Add_Resize({
    if ($script:CardsPanel -and $activityPanel) {
        $mainWidth = $main.ClientSize.Width
        $mainHeight = $main.ClientSize.Height
        $script:CardsPanel.Width = [Math]::Max(500,$mainWidth - 38)
        $script:CardsPanel.Height = [Math]::Max(300,$mainHeight - 285)
        $activityPanel.Width = [Math]::Max(500,$mainWidth - 38)
        $activityPanel.Top = $mainHeight - 137
        $script:LogBox.Width = [Math]::Max(450,$activityPanel.ClientSize.Width - 25)
    }
})

[void]$form.ShowDialog()
