from pathlib import Path

ps1 = r'''# TraceX - Blue / White utility launcher
# Windows PowerShell 5.1+ | Run with Start-TraceX.bat
# Buttons open the original project/release pages. Nothing is silently executed.

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -lt 5) {
    [System.Windows.Forms.MessageBox]::Show('TraceX requires Windows PowerShell 5.1 or newer.','TraceX')
    exit
}
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    Start-Process powershell.exe -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-STA','-File',"`"$PSCommandPath`"")
    exit
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$InstallDir = Join-Path $env:USERPROFILE 'Downloads\TraceX'
if (!(Test-Path $InstallDir)) { New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null }

$Tools = @(
    @{N='PrefetchView';C='Orbdiff';D='Parses Windows Prefetch files';U='https://github.com/Orbdiff/PrefetchView/releases/latest'},
    @{N='BAMReveal';C='Orbdiff';D='Parses BAM forensic artefacts';U='https://github.com/Orbdiff/BAMReveal/releases/latest'},
    @{N='StringsParser';C='Orbdiff';D='Strings, YARA and signature scanner';U='https://github.com/Orbdiff/StringsParser/releases/latest'},
    @{N='Fileless';C='Orbdiff';D='Reviews fileless activity artefacts';U='https://github.com/Orbdiff/Fileless/releases/latest'},
    @{N='DPS-Analyzer';C='Orbdiff';D='Analyzes DPS artefacts';U='https://github.com/Orbdiff/DPS-Analyzer/releases/latest'},
    @{N='UserAssistView';C='Orbdiff';D='Parses UserAssist registry artefacts';U='https://github.com/Orbdiff/UserAssistView/releases/latest'},
    @{N='JournalParser';C='Orbdiff';D='Parses NTFS USN Journal entries';U='https://github.com/Orbdiff/JournalParser/releases/latest'},
    @{N='InjGen';C='Orbdiff';D='Inspects JVM-related memory artefacts';U='https://github.com/Orbdiff/InjGen/releases/latest'},
    @{N='USBDetector';C='Orbdiff';D='Reviews USB device history';U='https://github.com/Orbdiff/USBDetector/releases/latest'},
    @{N='PFTrace';C='Orbdiff';D='Analyzes Prefetch artefacts';U='https://github.com/Orbdiff/PFTrace/releases/latest'},
    @{N='CheckDeletedUSN';C='Orbdiff';D='Compares USN journal timestamps';U='https://github.com/Orbdiff/CheckDeletedUSN/releases/latest'},
    @{N='JARParser';C='Orbdiff';D='Parses JAR-related Prefetch artefacts';U='https://github.com/Orbdiff/JARParser/releases/latest'},
    @{N='MFT-HardLink';C='Orbdiff';D='Finds hard-link entries in the MFT';U='https://github.com/Orbdiff/MFT-HardLink/releases/latest'},
    @{N='AmcacheParser (Orbdiff)';C='Orbdiff';D='Parses Amcache execution records';U='https://github.com/Orbdiff/AmcacheParser/releases/latest'},

    @{N='BAM-parser';C='Spokwn';D='Parses BAM execution entries';U='https://github.com/spokwn/BAM-parser/releases/latest'},
    @{N='PathsParser';C='Spokwn';D='Extracts and analyzes executable paths';U='https://github.com/spokwn/PathsParser/releases/latest'},
    @{N='JournalTrace';C='Spokwn';D='Reviews file activity in USN Journal';U='https://github.com/spokwn/JournalTrace/releases/latest'},
    @{N='KernelLiveDumpTool';C='Spokwn';D='Kernel memory diagnostics utility';U='https://github.com/spokwn/KernelLiveDumpTool/releases/latest'},
    @{N='BamDeletedKeys';C='Spokwn';D='Finds deleted BAM registry keys';U='https://github.com/spokwn/BamDeletedKeys/releases/latest'},
    @{N='Espouken Tool';C='Spokwn';D='Spokwn forensic toolkit';U='https://github.com/spokwn/Tool/releases/latest'},
    @{N='pcasvc-executed';C='Spokwn';D='Parses PCA service execution records';U='https://github.com/spokwn/pcasvc-executed/releases/latest'},
    @{N='process-parser';C='Spokwn';D='Parses process execution artefacts';U='https://github.com/spokwn/process-parser/releases/latest'},
    @{N='prefetch-parser';C='Spokwn';D='Parses Windows Prefetch files';U='https://github.com/spokwn/prefetch-parser/releases/latest'},
    @{N='ActivitiesCache';C='Spokwn';D='Parses ActivitiesCache records';U='https://github.com/spokwn/ActivitiesCache-execution/releases/latest'},

    @{N='MeowDoomsdayFucker';C='Tonynoh';D='Checks Doomsday client artefacts';U='https://github.com/MeowTonynoh/MeowDoomsdayFucker/releases/latest'},
    @{N='MeowModAnalyzer';C='Tonynoh';D='Analyzes mod files';U='https://github.com/MeowTonynoh/MeowModAnalyzer'},
    @{N='MeowResolver';C='Tonynoh';D='Resolves obfuscated strings';U='https://github.com/MeowTonynoh/MeowResolver/releases/latest'},
    @{N='MeowNovowareFucker';C='Tonynoh';D='Checks Novoware client artefacts';U='https://github.com/MeowTonynoh/MeowNovowareFucker/releases/latest'},
    @{N='MeowImportsChecker';C='Tonynoh';D='Checks PE imports';U='https://github.com/MeowTonynoh/MeowImportsChecker/releases/latest'},
    @{N='MeowClientsFucker';C='Tonynoh';D='Checks known client artefacts';U='https://github.com/MeowTonynoh/MeowClientFucker/releases/latest'},

    @{N='CommonDirectories';C='Praiselily';D='Reviews common diagnostic directories';U='https://github.com/praiselily/lilith-ps'},
    @{N='DoomsdayFinder';C='Praiselily';D='Searches for Doomsday-related artefacts';U='https://github.com/praiselily/lilith-ps'},
    @{N='HarddiskConverter';C='Praiselily';D='Converts Windows device paths';U='https://github.com/praiselily/lilith-ps'},
    @{N='SchedulesV2';C='Praiselily';D='Reviews scheduled tasks';U='https://github.com/praiselily/lilith-ps'},
    @{N='Signed-Scheduled-Tasks';C='Praiselily';D='Reviews task signatures';U='https://github.com/praiselily/lilith-ps'},
    @{N='ShellSearch';C='Praiselily';D='Searches PowerShell event logs';U='https://github.com/praiselily/lilith-ps'},

    @{N='bstrings';C='Zimmerman';D='Searches strings with regex and YARA';U='https://download.ericzimmermanstools.com/net/bstrings.zip'},
    @{N='JLECmd';C='Zimmerman';D='Parses Jump List files';U='https://download.ericzimmermanstools.com/net/JLECmd.zip'},
    @{N='JumpListExplorer';C='Zimmerman';D='GUI for Jump List artefacts';U='https://download.ericzimmermanstools.com/net/JumpListExplorer.zip'},
    @{N='MFTECmd';C='Zimmerman';D='Parses MFT and USN Journal data';U='https://download.ericzimmermanstools.com/net/MFTECmd.zip'},
    @{N='PECmd';C='Zimmerman';D='Parses Windows Prefetch files';U='https://download.ericzimmermanstools.com/net/PECmd.zip'},
    @{N='RecentFileCacheParser';C='Zimmerman';D='Parses RecentFileCache records';U='https://download.ericzimmermanstools.com/net/RecentFileCacheParser.zip'},
    @{N='RegistryExplorer';C='Zimmerman';D='GUI for Windows registry hives';U='https://download.ericzimmermanstools.com/net/RegistryExplorer.zip'},
    @{N='ShellBagsExplorer';C='Zimmerman';D='GUI for ShellBags artefacts';U='https://download.ericzimmermanstools.com/net/ShellBagsExplorer.zip'},
    @{N='SrumECmd';C='Zimmerman';D='Parses SRUM database';U='https://download.ericzimmermanstools.com/net/SrumECmd.zip'},
    @{N='TimelineExplorer';C='Zimmerman';D='Views CSV timeline output';U='https://download.ericzimmermanstools.com/net/TimelineExplorer.zip'},

    @{N='FullEventLogView';C='NirSoft';D='Views Windows event log entries';U='https://www.nirsoft.net/utils/fulleventlogview.zip'},
    @{N='NetworkUsageView';C='NirSoft';D='Views network usage information';U='https://www.nirsoft.net/utils/networkusageview.zip'},
    @{N='BrowserDownloadsView';C='NirSoft';D='Views browser download history';U='https://www.nirsoft.net/utils/browserdownloadsview.zip'},
    @{N='AlternateStreamView';C='NirSoft';D='Views NTFS alternate streams';U='https://www.nirsoft.net/utils/alternatestreamview.zip'},
    @{N='USBDeview';C='NirSoft';D='Views USB device history';U='https://www.nirsoft.net/utils/usbdeview.zip'},
    @{N='OpenSaveFilesView';C='NirSoft';D='Views files opened or saved';U='https://www.nirsoft.net/utils/opensavefilesview.zip'},
    @{N='ExecutedProgramsList';C='NirSoft';D='Views program execution records';U='https://www.nirsoft.net/utils/executedprogramslist.zip'},
    @{N='TaskSchedulerView';C='NirSoft';D='Views scheduled tasks';U='https://www.nirsoft.net/utils/taskschedulerview.zip'},
    @{N='JumpListsView';C='NirSoft';D='Views Jump List records';U='https://www.nirsoft.net/utils/jumplistsview.zip'},
    @{N='WinPrefetchView';C='NirSoft';D='Views Prefetch details';U='https://www.nirsoft.net/utils/winprefetchview.zip'},
    @{N='RegScanner';C='NirSoft';D='Searches registry values';U='https://www.nirsoft.net/utils/regscanner.zip'},
    @{N='ShellBagsView';C='NirSoft';D='Views ShellBags folder history';U='https://www.nirsoft.net/utils/shellbagsview.zip'},
    @{N='LastActivityView';C='NirSoft';D='Views recent computer activity';U='https://www.nirsoft.net/utils/lastactivityview.zip'},

    @{N='NET 9.0';C='Dependencies';D='Microsoft .NET Desktop Runtime 9';U='https://dotnet.microsoft.com/en-us/download/dotnet/9.0'},
    @{N='NET 10.0';C='Dependencies';D='Microsoft .NET Desktop Runtime 10';U='https://dotnet.microsoft.com/en-us/download/dotnet/10.0'},
    @{N='Visual C++ Redistributable';C='Dependencies';D='Microsoft Visual C++ runtime';U='https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist'},

    @{N='ComputerActivityView';C='Others';D='Timeline of computer activity';U='https://www.nirsoft.net/utils/computer_activity_view.html'},
    @{N='AmcacheParser';C='Others';D='Parses Amcache artefacts';U='https://download.ericzimmermantools.com/net/AmcacheParser.zip'},
    @{N='SystemInformer';C='Others';D='Process and system inspector';U='https://www.systeminformer.com/canary'},
    @{N='DIE-engine';C='Others';D='Detects file type and packer information';U='https://github.com/horsicq/DIE-engine/releases/latest'},
    @{N='RegistryScanner';C='Others';D='Registry inspection utility';U='https://github.com/Inkenal/RegistryScanner/releases/latest'},
    @{N='VigilsTaskParser';C='Others';D='Parses scheduled task data';U='https://github.com/Inkenal/TaskParser/releases/latest'},
    @{N='Storm Fuser Finder';C='Others';D='Fuser artefact inspection';U='https://github.com/Sorted1/StormSS-Fuser-Finder/releases/latest'},
    @{N='Recaf';C='Others';D='Java bytecode editor and decompiler';U='https://github.com/Col-E/Recaf/releases/latest'},
    @{N='MSC Event Viewer';C='Others';D='Event log viewer';U='https://github.com/piespeas/MSC-Event-Viewer/releases/latest'},
    @{N='Jarabel';C='Others';D='Locates and inspects JAR files';U='https://github.com/nay-cat/Jarabel/releases/latest'},
    @{N='Luyten';C='Others';D='Java decompiler GUI';U='https://github.com/deathmarine/Luyten/releases/latest'},
    @{N='VMAware';C='Others';D='Virtual machine detection utility';U='https://github.com/NotRequiem/VMAware/releases/latest'},
    @{N='Velociraptor';C='Others';D='DFIR and endpoint investigation platform';U='https://github.com/Velocidex/velociraptor/releases/latest'},
    @{N='NTFS Parser';C='Others';D='NTFS forensic parser';U='https://github.com/thewhiteninja/ntfstool/releases/latest'},
    @{N='Hayabusa';C='Others';D='Windows event log timeline tool';U='https://github.com/Yamato-Security/hayabusa/releases/latest'},
    @{N='Everything';C='Others';D='Fast filename search';U='https://www.voidtools.com/downloads/'},
    @{N='HxD';C='Others';D='Hex editor';U='https://mh-nexus.de/en/hxd/'}
)

$script:CurrentTool = $null
$script:AllCards = @()
$script:Accent = [Drawing.Color]::FromArgb(45,133,235)
$script:Dark = [Drawing.Color]::FromArgb(14,22,36)
$script:Panel = [Drawing.Color]::FromArgb(23,35,54)
$script:White = [Drawing.Color]::FromArgb(240,246,255)
$script:Muted = [Drawing.Color]::FromArgb(155,174,199)

function Add-Log([string]$Message) {
    $time = Get-Date -Format 'HH:mm:ss'
    $LogBox.AppendText("[$time] $Message`r`n")
    $LogBox.SelectionStart = $LogBox.TextLength
    $LogBox.ScrollToCaret()
}

function Open-ToolPage($Tool) {
    if (!$Tool -or !$Tool.U) { return }
    Start-Process $Tool.U
    Add-Log "Opened source page: $($Tool.N)"
    $StatusLabel.Text = "Opened $($Tool.N)"
}

function Build-Card($Tool) {
    $card = New-Object Windows.Forms.Panel
    $card.Width = 220
    $card.Height = 94
    $card.Margin = New-Object Windows.Forms.Padding(8)
    $card.BackColor = $Panel
    $card.BorderStyle = 'FixedSingle'
    $name = New-Object Windows.Forms.Label
    $name.Text = $Tool.N
    $name.Font = New-Object Drawing.Font('Segoe UI Semibold',10,[Drawing.FontStyle]::Bold)
    $name.ForeColor = $White
    $name.Location = New-Object Drawing.Point(12,9)
    $name.Size = New-Object Drawing.Size(194,22)
    $desc = New-Object Windows.Forms.Label
    $desc.Text = $Tool.D
    $desc.Font = New-Object Drawing.Font('Segoe UI',8.5)
    $desc.ForeColor = $Muted
    $desc.Location = New-Object Drawing.Point(12,34)
    $desc.Size = New-Object Drawing.Size(194,27)
    $desc.AutoEllipsis = $true
    $btn = New-Object Windows.Forms.Button
    $btn.Text = 'Open source  →'
    $btn.Font = New-Object Drawing.Font('Segoe UI Semibold',8.5)
    $btn.ForeColor = [Drawing.Color]::White
    $btn.BackColor = $Accent
    $btn.FlatStyle = 'Flat'
    $btn.FlatAppearance.BorderSize = 0
    $btn.Location = New-Object Drawing.Point(12,64)
    $btn.Size = New-Object Drawing.Size(194,23)
    $btn.Add_Click({ Open-ToolPage $Tool }.GetNewClosure())
    $card.Controls.AddRange(@($name,$desc,$btn))
    return $card
}

$form = New-Object Windows.Forms.Form
$form.Text = 'TraceX'
$form.Size = New-Object Drawing.Size(1120,790)
$form.MinimumSize = New-Object Drawing.Size(920,650)
$form.StartPosition = 'CenterScreen'
$form.BackColor = $Dark
$form.ForeColor = $White
$form.Font = New-Object Drawing.Font('Segoe UI',9)
$form.KeyPreview = $true

$header = New-Object Windows.Forms.Panel
$header.Dock = 'Top'
$header.Height = 86
$header.BackColor = [Drawing.Color]::FromArgb(18,31,49)
$logo = New-Object Windows.Forms.Label
$logo.Text = 'Trace'
$logo.Font = New-Object Drawing.Font('Segoe UI Semibold',25,[Drawing.FontStyle]::Bold)
$logo.ForeColor = $White
$logo.AutoSize = $true
$logo.Location = New-Object Drawing.Point(22,12)
$xlogo = New-Object Windows.Forms.Label
$xlogo.Text = 'X'
$xlogo.Font = New-Object Drawing.Font('Segoe UI Semibold',25,[Drawing.FontStyle]::Bold)
$xlogo.ForeColor = $Accent
$xlogo.AutoSize = $true
$xlogo.Location = New-Object Drawing.Point(91,12)
$sub = New-Object Windows.Forms.Label
$sub.Text = 'TOOLS  •  DIAGNOSTICS  •  FORENSICS'
$sub.Font = New-Object Drawing.Font('Segoe UI',8,[Drawing.FontStyle]::Bold)
$sub.ForeColor = $Muted
$sub.AutoSize = $true
$sub.Location = New-Object Drawing.Point(25,57)
$header.Controls.AddRange(@($logo,$xlogo,$sub))
$form.Controls.Add($header)

$footer = New-Object Windows.Forms.Panel
$footer.Dock = 'Bottom'
$footer.Height = 138
$footer.BackColor = [Drawing.Color]::FromArgb(10,17,28)
$status = New-Object Windows.Forms.Label
$status.Text = 'Ready • Select a tool and open its original source page.'
$status.ForeColor = $Accent
$status.Font = New-Object Drawing.Font('Segoe UI Semibold',9)
$status.Location = New-Object Drawing.Point(18,9)
$status.Size = New-Object Drawing.Size(1050,20)
$script:StatusLabel = $status
$LogBox = New-Object Windows.Forms.TextBox
$LogBox.Multiline = $true
$LogBox.ReadOnly = $true
$LogBox.ScrollBars = 'Vertical'
$LogBox.BackColor = [Drawing.Color]::FromArgb(7,12,20)
$LogBox.ForeColor = [Drawing.Color]::FromArgb(115,190,255)
$LogBox.Font = New-Object Drawing.Font('Consolas',8.5)
$LogBox.Location = New-Object Drawing.Point(18,34)
$LogBox.Size = New-Object Drawing.Size(1065,91)
$footer.Controls.AddRange(@($status,$LogBox))
$form.Controls.Add($footer)

$body = New-Object Windows.Forms.Panel
$body.Dock = 'Fill'
$body.Padding = New-Object Windows.Forms.Padding(16,12,16,8)
$body.BackColor = $Dark
$form.Controls.Add($body)
$body.BringToFront()

$search = New-Object Windows.Forms.TextBox
$search.Font = New-Object Drawing.Font('Segoe UI',10)
$search.Location = New-Object Drawing.Point(18,12)
$search.Size = New-Object Drawing.Size(430,30)
$search.BackColor = $Panel
$search.ForeColor = $White
$search.BorderStyle = 'FixedSingle'
$search.Text = ''
$search.AccessibleName = 'Search tools'
$searchHint = New-Object Windows.Forms.Label
$searchHint.Text = 'Search by tool name or description...'
$searchHint.ForeColor = $Muted
$searchHint.Location = New-Object Drawing.Point(25,17)
$searchHint.AutoSize = $true
$searchHint.BackColor = $Panel
$searchHint.Enabled = $false
$body.Controls.AddRange(@($search,$searchHint))
$search.Add_TextChanged({
    $searchHint.Visible = ($search.Text.Length -eq 0)
    foreach ($entry in $script:AllCards) {
        $q = $search.Text.Trim()
        $visible = [string]::IsNullOrWhiteSpace($q) -or ($entry.Tool.N -like "*$q*" -or $entry.Tool.D -like "*$q*")
        $entry.Card.Visible = $visible
    }
})

$tabs = New-Object Windows.Forms.TabControl
$tabs.Location = New-Object Drawing.Point(14,52)
$tabs.Size = New-Object Drawing.Size(1070,510)
$tabs.Anchor = 'Top,Bottom,Left,Right'
$tabs.Font = New-Object Drawing.Font('Segoe UI Semibold',9)
$tabs.BackColor = $Panel
$body.Controls.Add($tabs)

$Categories = @('Orbdiff','Spokwn','Tonynoh','Praiselily','Zimmerman','NirSoft','Dependencies','Others')
foreach ($category in $Categories) {
    $tab = New-Object Windows.Forms.TabPage
    $tab.Text = $category
    $tab.BackColor = $Dark
    $tab.AutoScroll = $true
    $flow = New-Object Windows.Forms.FlowLayoutPanel
    $flow.Dock = 'Fill'
    $flow.AutoScroll = $true
    $flow.WrapContents = $true
    $flow.FlowDirection = 'LeftToRight'
    $flow.Padding = New-Object Windows.Forms.Padding(8)
    $flow.BackColor = $Dark
    foreach ($tool in ($Tools | Where-Object { $_.C -eq $category })) {
        $card = Build-Card $tool
        [void]$flow.Controls.Add($card)
        $script:AllCards += [pscustomobject]@{Tool=$tool;Card=$card;Tab=$tab}
    }
    $tab.Controls.Add($flow)
    [void]$tabs.TabPages.Add($tab)
}

$actions = New-Object Windows.Forms.FlowLayoutPanel
$actions.Location = New-Object Drawing.Point(465,10)
$actions.Size = New-Object Drawing.Size(610,34)
$actions.Anchor = 'Top,Right'
$actions.WrapContents = $false
$actions.BackColor = $Dark
$body.Controls.Add($actions)
$folderBtn = New-Object Windows.Forms.Button
$folderBtn.Text = 'Open TraceX folder'
$folderBtn.Width = 145
$folderBtn.Height = 28
$folderBtn.BackColor = $Panel
$folderBtn.ForeColor = $White
$folderBtn.FlatStyle = 'Flat'
$folderBtn.Add_Click({ Start-Process explorer.exe $InstallDir })
$clearBtn = New-Object Windows.Forms.Button
$clearBtn.Text = 'Clear search'
$clearBtn.Width = 105
$clearBtn.Height = 28
$clearBtn.BackColor = $Panel
$clearBtn.ForeColor = $White
$clearBtn.FlatStyle = 'Flat'
$clearBtn.Add_Click({ $search.Clear() })
$githubBtn = New-Object Windows.Forms.Button
$githubBtn.Text = 'TraceX GitHub'
$githubBtn.Width = 120
$githubBtn.Height = 28
$githubBtn.BackColor = $Accent
$githubBtn.ForeColor = [Drawing.Color]::White
$githubBtn.FlatStyle = 'Flat'
$githubBtn.Add_Click({ Start-Process 'https://github.com/Bosbes69/Bosbesstools' })
$actions.Controls.AddRange(@($folderBtn,$clearBtn,$githubBtn))

$form.Add_Shown({
    Add-Log 'TraceX started.'
    Add-Log ("Loaded {0} entries in {1} categories." -f $Tools.Count,$Categories.Count)
    Add-Log 'Tool buttons open the listed project or download page; they do not execute downloads.'
})
$form.Add_KeyDown({
    if ($_.Control -and $_.KeyCode -eq 'F') { $search.Focus(); $_.SuppressKeyPress = $true }
    if ($_.KeyCode -eq 'Escape') { $search.Clear() }
})

[void]$form.ShowDialog()
'''
out = Path("/mnt/data/TraceX.ps1")
out.write_text(ps1, encoding="utf-8-sig")
print(f"Created {out} ({out.stat().st_size:,} bytes)")
