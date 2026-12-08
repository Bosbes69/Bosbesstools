# TraceX - white/blue edition with animated X branding
# Windows PowerShell 5.1. Uses WinForms (no XAML).
# Downloads published EXE/ZIP release assets and launches local applications. It never runs remote PowerShell scripts.

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -lt 5) { throw 'TraceX requires Windows PowerShell 5.1 or newer.' }

# WinForms needs an STA thread. If started from a non-STA host, relaunch this same PS1 in STA.
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    if ([string]::IsNullOrWhiteSpace($PSCommandPath)) {
        throw 'Save TraceX.ps1 to disk, then run it with Windows PowerShell.'
    }
    $quotedScript = '"{0}"' -f $PSCommandPath
    Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-STA','-File',$quotedScript)
    exit
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$tools = @(
    @{N='PrefetchView';C='Orbdiff';D='Parses Windows prefetch files';U='https://github.com/Orbdiff/PrefetchView/releases/latest'},
    @{N='BAMReveal';C='Orbdiff';D='Parses BAM forensic artefacts';U='https://github.com/Orbdiff/BAMReveal/releases/latest'},
    @{N='StringsParser';C='Orbdiff';D='Strings, YARA and signature scanner';U='https://github.com/Orbdiff/StringsParser/releases/latest'},
    @{N='Fileless';C='Orbdiff';D='Reviews fileless activity artefacts';U='https://github.com/Orbdiff/Fileless/releases/latest'},
    @{N='DPS-Analyzer';C='Orbdiff';D='Analyzes DPS data';U='https://github.com/Orbdiff/DPS-Analyzer/releases/latest'},
    @{N='UserAssistView';C='Orbdiff';D='Parses UserAssist registry artefacts';U='https://github.com/Orbdiff/UserAssistView/releases/latest'},
    @{N='JournalParser';C='Orbdiff';D='Parses NTFS USN journal entries';U='https://github.com/Orbdiff/JournalParser/releases/latest'},
    @{N='InjGen';C='Orbdiff';D='Inspects Java instrumentation artefacts';U='https://github.com/Orbdiff/InjGen/releases/latest'},
    @{N='USBDetector';C='Orbdiff';D='Reviews USB device history';U='https://github.com/Orbdiff/USBDetector/releases/latest'},
    @{N='PFTrace';C='Orbdiff';D='Analyzes rundll32 and regsvr32 prefetch';U='https://github.com/Orbdiff/PFTrace/releases/latest'},
    @{N='CheckDeletedUSN';C='Orbdiff';D='Compares USN timestamps with boot time';U='https://github.com/Orbdiff/CheckDeletedUSN/releases/latest'},
    @{N='JARParser';C='Orbdiff';D='Parses JAR-related prefetch strings';U='https://github.com/Orbdiff/JARParser/releases/latest'},
    @{N='MFT-HardLink';C='Orbdiff';D='Finds hard-link entries in the MFT';U='https://github.com/Orbdiff/MFT-HardLink/releases/latest'},
    @{N='AmcacheParser (Orbdiff)';C='Orbdiff';D='Parses Amcache execution records';U='https://github.com/Orbdiff/AmcacheParser/releases/latest'},
    @{N='BAM-parser';C='Spokwn';D='Parses BAM entries';U='https://github.com/spokwn/BAM-parser/releases/latest'},
    @{N='PathsParser';C='Spokwn';D='Extracts and reviews executable paths';U='https://github.com/spokwn/PathsParser/releases/latest'},
    @{N='JournalTrace';C='Spokwn';D='Reviews file activity in the USN journal';U='https://github.com/spokwn/JournalTrace/releases/latest'},
    @{N='KernelLiveDumpTool';C='Spokwn';D='Kernel memory dump utility';U='https://github.com/spokwn/KernelLiveDumpTool/releases/latest'},
    @{N='BamDeletedKeys';C='Spokwn';D='Finds deleted BAM registry keys';U='https://github.com/spokwn/BamDeletedKeys/releases/latest'},
    @{N='Espouken Tool';C='Spokwn';D='Forensics toolkit project';U='https://github.com/spokwn/Tool/releases/latest'},
    @{N='pcasvc-executed';C='Spokwn';D='Parses PCA service execution records';U='https://github.com/spokwn/pcasvc-executed/releases/latest'},
    @{N='process-parser';C='Spokwn';D='Parses process execution artefacts';U='https://github.com/spokwn/process-parser/releases/latest'},
    @{N='prefetch-parser';C='Spokwn';D='Parses Windows prefetch files';U='https://github.com/spokwn/prefetch-parser/releases/latest'},
    @{N='ActivitiesCache';C='Spokwn';D='Parses ActivitiesCache history';U='https://github.com/spokwn/ActivitiesCache-execution/releases/latest'},
    @{N='MeowDoomsdayFucker';C='Tonynoh';D='Reviews known Doomsday client artefacts';U='https://github.com/MeowTonynoh/MeowDoomsdayFucker/releases/latest'},
    @{N='MeowResolver';C='Tonynoh';D='Resolves obfuscated binary strings';U='https://github.com/MeowTonynoh/MeowResolver/releases/latest'},
    @{N='MeowNovowareFucker';C='Tonynoh';D='Reviews known Novoware artefacts';U='https://github.com/MeowTonynoh/MeowNovowareFucker/releases/latest'},
    @{N='MeowImportsChecker';C='Tonynoh';D='Checks PE imports';U='https://github.com/MeowTonynoh/MeowImportsChecker/releases/latest'},
    @{N='MeowClientsFucker';C='Tonynoh';D='Reviews known client artefacts';U='https://github.com/MeowTonynoh/MeowClientFucker/releases/latest'},
    @{N='ComputerActivityView';C='Others';D='Timeline of computer activity events';U='https://www.nirsoft.net/utils/computer_activity_view.html'},
    @{N='AmcacheParser';C='Others';D='Parses Amcache data';U='https://download.ericzimmermanstools.com/net/AmcacheParser.zip'},
    @{N='SystemInformer';C='Others';D='Process and system inspector';U='https://www.systeminformer.com/'},
    @{N='DIE-engine';C='Others';D='Detects file type, packer and compiler';U='https://github.com/horsicq/DIE-engine/releases'},
    @{N='RegistryScanner';C='Others';D='Registry scanning utility';U='https://github.com/Inkenal/RegistryScanner/releases'},
    @{N='VigilsTaskParser';C='Others';D='Parses scheduled tasks';U='https://github.com/Inkenal/TaskParser/releases'},
    @{N='MarsPixelDumpAnalyzer';C='Others';D='Memory dump analysis project';U='https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases'},
    @{N='Storm Fuser Finder';C='Others';D='Fuser artefact review utility';U='https://github.com/Sorted1/StormSS-Fuser-Finder/releases'},
    @{N='Recaf';C='Others';D='Java bytecode editor and decompiler';U='https://github.com/Col-E/Recaf/releases'},
    @{N='MSC Event Viewer';C='Others';D='Event log viewer';U='https://github.com/piespeas/MSC-Event-Viewer/releases'},
    @{N='Jarabel';C='Others';D='Locates and reviews JAR files';U='https://github.com/nay-cat/Jarabel/releases'},
    @{N='Luyten';C='Others';D='Java decompiler GUI';U='https://github.com/deathmarine/Luyten/releases'},
    @{N='VMAware';C='Others';D='Virtual machine detection library';U='https://github.com/NotRequiem/VMAware/releases'},
    @{N='Velociraptor';C='Others';D='Endpoint DFIR and threat hunting';U='https://github.com/Velocidex/velociraptor/releases'},
    @{N='NTFS Parser';C='Others';D='NTFS MFT, BitLocker and USN parser';U='https://github.com/thewhiteninja/ntfstool/releases'},
    @{N='Hayabusa';C='Others';D='Forensics timeline generator';U='https://github.com/Yamato-Security/hayabusa/releases'},
    @{N='Everything';C='Others';D='Fast filename search';U='https://www.voidtools.com/downloads/'},
    @{N='HxD';C='Others';D='Hex editor';U='https://mh-nexus.de/en/hxd/'},
    @{N='bstrings';C='Zimmerman';D='String search with regex and YARA';U='https://download.ericzimmermanstools.com/net/bstrings.zip'},
    @{N='JLECmd';C='Zimmerman';D='Parses Jump List files';U='https://download.ericzimmermanstools.com/net/JLECmd.zip'},
    @{N='JumpListExplorer';C='Zimmerman';D='Jump List explorer';U='https://download.ericzimmermanstools.com/net/JumpListExplorer.zip'},
    @{N='MFTECmd';C='Zimmerman';D='Parses MFT and USN journal';U='https://download.ericzimmermanstools.com/net/MFTECmd.zip'},
    @{N='PECmd';C='Zimmerman';D='Parses Windows prefetch files';U='https://download.ericzimmermanstools.com/net/PECmd.zip'},
    @{N='RecentFileCacheParser';C='Zimmerman';D='Parses RecentFileCache data';U='https://download.ericzimmermanstools.com/net/RecentFileCacheParser.zip'},
    @{N='RegistryExplorer';C='Zimmerman';D='Registry hive explorer';U='https://download.ericzimmermanstools.com/net/RegistryExplorer.zip'},
    @{N='ShellBagsExplorer';C='Zimmerman';D='ShellBags explorer';U='https://download.ericzimmermanstools.com/net/ShellBagsExplorer.zip'},
    @{N='SrumECmd';C='Zimmerman';D='Parses SRUM database';U='https://download.ericzimmermanstools.com/net/SrumECmd.zip'},
    @{N='TimelineExplorer';C='Zimmerman';D='CSV timeline viewer';U='https://download.ericzimmermanstools.com/net/TimelineExplorer.zip'},
    @{N='FullEventLogView';C='NirSoft';D='Views Windows event logs';U='https://www.nirsoft.net/utils/fulleventlogview.zip'},
    @{N='NetworkUsageView';C='NirSoft';D='Shows network usage per process';U='https://www.nirsoft.net/utils/networkusageview.zip'},
    @{N='BrowserDownloadsView';C='NirSoft';D='Views browser download history';U='https://www.nirsoft.net/utils/browserdownloadsview.zip'},
    @{N='AlternateStreamView';C='NirSoft';D='Views NTFS alternate streams';U='https://www.nirsoft.net/utils/alternatestreamview.zip'},
    @{N='USBDeview';C='NirSoft';D='Lists connected USB device history';U='https://www.nirsoft.net/utils/usbdeview.zip'},
    @{N='OpenSaveFilesView';C='NirSoft';D='Views files opened or saved via dialogs';U='https://www.nirsoft.net/utils/opensavefilesview.zip'},
    @{N='ExecutedProgramsList';C='NirSoft';D='Lists programs run from Windows';U='https://www.nirsoft.net/utils/executedprogramslist.zip'},
    @{N='TaskSchedulerView';C='NirSoft';D='Views scheduled tasks';U='https://www.nirsoft.net/utils/taskschedulerview.zip'},
    @{N='JumpListsView';C='NirSoft';D='Views Jump List history';U='https://www.nirsoft.net/utils/jumplistsview.zip'},
    @{N='WinPrefetchView';C='NirSoft';D='Views Windows prefetch details';U='https://www.nirsoft.net/utils/winprefetchview.zip'},
    @{N='RegScanner';C='NirSoft';D='Scans registry values and patterns';U='https://www.nirsoft.net/utils/regscanner.zip'},
    @{N='ShellBagsView';C='NirSoft';D='Views ShellBags folder history';U='https://www.nirsoft.net/utils/shellbagsview.zip'},
    @{N='LastActivityView';C='NirSoft';D='Timeline of recent system activity';U='https://www.nirsoft.net/utils/lastactivityview.zip'},
    @{N='.NET Desktop Runtime';C='Dependencies';D='Microsoft .NET desktop runtime downloads';U='https://dotnet.microsoft.com/en-us/download/dotnet'},
    @{N='Visual C++ Redistributable';C='Dependencies';D='Microsoft Visual C++ runtime';U='https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist'}
)

# Palette
$navy = [Drawing.Color]::FromArgb(24,52,88)
$blue = [Drawing.Color]::FromArgb(35,112,210)
$pale = [Drawing.Color]::FromArgb(235,244,255)
$white = [Drawing.Color]::White
$muted = [Drawing.Color]::FromArgb(94,117,148)

$form = [System.Windows.Forms.Form]::new()
$form.Text = 'TraceX'
$form.StartPosition = 'CenterScreen'
$form.Size = [System.Drawing.Size]::new(1120,720)
$form.MinimumSize = [System.Drawing.Size]::new(900,600)
$form.BackColor = [Drawing.Color]::FromArgb(246,249,255)
$form.Font = [System.Drawing.Font]::new('Segoe UI',9)

$header = [System.Windows.Forms.Panel]::new()
$header.Dock = 'Top'; $header.Height = 76; $header.BackColor = $white
$form.Controls.Add($header)
$logo = [System.Windows.Forms.Label]::new()
$logo.Text = 'X'; $logo.Font = [System.Drawing.Font]::new('Segoe UI',25,[System.Drawing.FontStyle]::Bold)
$logo.ForeColor = $white; $logo.BackColor = $blue; $logo.TextAlign = 'MiddleCenter'
$logo.Location = [System.Drawing.Point]::new(22,16); $logo.Size = [System.Drawing.Size]::new(44,44)
$header.Controls.Add($logo)
$brand = [System.Windows.Forms.Label]::new()
$brand.Text = 'TraceX'; $brand.Font = [System.Drawing.Font]::new('Segoe UI',22,[System.Drawing.FontStyle]::Bold)
$brand.ForeColor = $navy; $brand.AutoSize = $true; $brand.Location = [System.Drawing.Point]::new(78,17)
$header.Controls.Add($brand)
$sub = [System.Windows.Forms.Label]::new()
$sub.Text = 'TOOLS CATALOGUE  •  WHITE / BLUE EDITION'; $sub.ForeColor = $muted
$sub.AutoSize = $true; $sub.Location = [System.Drawing.Point]::new(82,49); $sub.Font = [System.Drawing.Font]::new('Segoe UI',8,[System.Drawing.FontStyle]::Bold)
$header.Controls.Add($sub)

$side = [System.Windows.Forms.Panel]::new()
$side.Dock = 'Left'; $side.Width = 205; $side.BackColor = $white; $form.Controls.Add($side)
$catTitle = [System.Windows.Forms.Label]::new()
$catTitle.Text = 'CATEGORIES'; $catTitle.Font = [System.Drawing.Font]::new('Segoe UI',8,[System.Drawing.FontStyle]::Bold)
$catTitle.ForeColor = $muted; $catTitle.Location = [System.Drawing.Point]::new(18,190); $catTitle.AutoSize = $true
$side.Controls.Add($catTitle)
$category = [System.Windows.Forms.ListBox]::new()
$category.Location = [System.Drawing.Point]::new(12,218); $category.Size = [System.Drawing.Size]::new(180,300)
$category.BorderStyle = 'None'; $category.BackColor = $white; $category.ForeColor = $navy
$category.Font = [System.Drawing.Font]::new('Segoe UI',10)
$side.Controls.Add($category)

# Large animated X replaces the original moving cat
$xPanel = [System.Windows.Forms.Panel]::new()
$xPanel.Location = [System.Drawing.Point]::new(12,42)
$xPanel.Size = [System.Drawing.Size]::new(180,132)
$xPanel.BackColor = [Drawing.Color]::FromArgb(235,244,255)
$xPanel.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$side.Controls.Add($xPanel)
$xMark = [System.Windows.Forms.Label]::new()
$xMark.Text = 'X'
$xMark.Font = [System.Drawing.Font]::new('Segoe UI',68,[System.Drawing.FontStyle]::Bold)
$xMark.ForeColor = $blue
$xMark.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$xMark.Dock = 'Fill'
$xPanel.Controls.Add($xMark)
$script:xPulse = 0
$xTimer = [System.Windows.Forms.Timer]::new()
$xTimer.Interval = 120
$xTimer.Add_Tick({
    $script:xPulse = ($script:xPulse + 1) % 40
    $wave = [Math]::Abs(20 - $script:xPulse)
    $size = 64 + [int]($wave / 2)
    $xMark.Font = [System.Drawing.Font]::new('Segoe UI',$size,[System.Drawing.FontStyle]::Bold)
    if ($script:xPulse -lt 20) { $xMark.ForeColor = [Drawing.Color]::FromArgb(23,105,210) }
    else { $xMark.ForeColor = [Drawing.Color]::FromArgb(72,145,235) }
})
$xTimer.Start()
$folderBtn = [System.Windows.Forms.Button]::new()
$folderBtn.Text = 'Open TraceX folder'; $folderBtn.Location = [System.Drawing.Point]::new(12,545)
$folderBtn.Size = [System.Drawing.Size]::new(180,36); $folderBtn.FlatStyle = 'Flat'
$folderBtn.FlatAppearance.BorderColor = [Drawing.Color]::FromArgb(190,213,243)
$folderBtn.BackColor = $pale; $folderBtn.ForeColor = $blue
$side.Controls.Add($folderBtn)

$main = [System.Windows.Forms.Panel]::new()
$main.Dock = 'Fill'; $main.Padding = [System.Windows.Forms.Padding]::new(22,18,22,18); $form.Controls.Add($main)
$heading = [System.Windows.Forms.Label]::new()
$heading.Text = 'Download and launch tools'; $heading.Font = [System.Drawing.Font]::new('Segoe UI',18,[System.Drawing.FontStyle]::Bold)
$heading.ForeColor = $navy; $heading.Location = [System.Drawing.Point]::new(22,18); $heading.AutoSize = $true
$main.Controls.Add($heading)
$search = [System.Windows.Forms.TextBox]::new()
$search.Location = [System.Drawing.Point]::new(22,62); $search.Size = [System.Drawing.Size]::new(380,30)
$search.Font = [System.Drawing.Font]::new('Segoe UI',10); $search.BorderStyle = 'FixedSingle'
$main.Controls.Add($search)
$hint = [System.Windows.Forms.Label]::new()
$hint.Text = 'Select a tool, then download and open it directly'; $hint.ForeColor = $muted
$hint.Location = [System.Drawing.Point]::new(415,67); $hint.AutoSize = $true
$main.Controls.Add($hint)
$grid = [System.Windows.Forms.DataGridView]::new()
$grid.Location = [System.Drawing.Point]::new(22,105); $grid.Size = [System.Drawing.Size]::new(850,440)
$grid.Anchor = 'Top,Bottom,Left,Right'; $grid.ReadOnly = $true; $grid.AllowUserToAddRows = $false
$grid.AllowUserToDeleteRows = $false; $grid.AllowUserToResizeRows = $false
$grid.SelectionMode = 'FullRowSelect'; $grid.MultiSelect = $false; $grid.RowHeadersVisible = $false
$grid.AutoSizeColumnsMode = 'Fill'; $grid.BackgroundColor = $white; $grid.BorderStyle = 'None'
$grid.EnableHeadersVisualStyles = $false; $grid.ColumnHeadersDefaultCellStyle.BackColor = $pale
$grid.ColumnHeadersDefaultCellStyle.ForeColor = $navy; $grid.ColumnHeadersDefaultCellStyle.Font = [System.Drawing.Font]::new('Segoe UI',9,[Drawing.FontStyle]::Bold)
$grid.DefaultCellStyle.SelectionBackColor = [Drawing.Color]::FromArgb(213,231,255)
$grid.DefaultCellStyle.SelectionForeColor = $navy; $grid.DefaultCellStyle.ForeColor = $navy
$grid.RowTemplate.Height = 30
[void]$grid.Columns.Add('Name','Tool'); [void]$grid.Columns.Add('Category','Category'); [void]$grid.Columns.Add('Description','Description')
$grid.Columns['Name'].FillWeight = 25; $grid.Columns['Category'].FillWeight = 18; $grid.Columns['Description'].FillWeight = 57
$main.Controls.Add($grid)
$openBtn = [System.Windows.Forms.Button]::new()
$openBtn.Text = 'DOWNLOAD & OPEN TOOL'; $openBtn.Location = [System.Drawing.Point]::new(22,558)
$openBtn.Size = [System.Drawing.Size]::new(190,40); $openBtn.Anchor = 'Bottom,Left'
$openBtn.BackColor = $blue; $openBtn.ForeColor = $white; $openBtn.FlatStyle = 'Flat'
$openBtn.FlatAppearance.BorderSize = 0; $openBtn.Font = [System.Drawing.Font]::new('Segoe UI',9,[Drawing.FontStyle]::Bold)
$main.Controls.Add($openBtn)
$status = [System.Windows.Forms.Label]::new()
$status.Text = ('Ready • {0} entries' -f $tools.Count); $status.ForeColor = $muted
$status.Location = [System.Drawing.Point]::new(230,570); $status.AutoSize = $true; $status.Anchor = 'Bottom,Left'
$main.Controls.Add($status)
$side.BringToFront()
$header.BringToFront()

$categories = @('All') + @($tools | ForEach-Object { $_.C } | Sort-Object -Unique)
foreach ($c in $categories) { [void]$category.Items.Add($c) }
$category.SelectedIndex = 0
function Update-ToolList {
    $grid.Rows.Clear()
    $cat = [string]$category.SelectedItem
    $q = $search.Text.Trim()
    $shown = @($tools | Where-Object {
        ($cat -eq 'All' -or $_.C -eq $cat) -and
        ([string]::IsNullOrWhiteSpace($q) -or ($_.N -like "*$q*" -or $_.C -like "*$q*" -or $_.D -like "*$q*"))
    })
    foreach ($t in $shown) { [void]$grid.Rows.Add($t.N,$t.C,$t.D) }
    $status.Text = ('Showing {0} of {1} tools' -f $shown.Count,$tools.Count)
}
$category.Add_SelectedIndexChanged({ Update-ToolList })
$search.Add_TextChanged({ Update-ToolList })
function Get-TraceXReleaseAsset {
    param([string]$ReleaseUrl)
    if ($ReleaseUrl -notmatch '^https://github\.com/([^/]+)/([^/]+)') { return $null }
    $owner = $Matches[1]; $repo = $Matches[2]
    $api = "https://api.github.com/repos/$owner/$repo/releases/latest"
    $release = Invoke-RestMethod -Uri $api -Headers @{ 'User-Agent' = 'TraceX-Launcher' } -ErrorAction Stop
    $assets = @($release.assets | Where-Object { $_.name -match '\.(exe|zip)$' })
    if ($assets.Count -eq 0) { return $null }
    $assets = @($assets | Sort-Object @{Expression={ if ($_.name -match 'win|windows') {0} else {1} }}, @{Expression={ if ($_.name -match 'x64|win64|amd64') {0} else {1} }})
    return $assets[0]
}

function Invoke-TraceXTool {
    param($Item)
    $root = Join-Path $env:USERPROFILE 'Downloads\TraceX'
    $destDir = Join-Path $root (Join-Path $Item.C $Item.N)
    if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
    $url = [string]$Item.U
    $assetName = $null

    try {
        if ($url -match '^https://github\.com/[^/]+/[^/]+/(releases/latest|releases)(/|$)') {
            $status.Text = "Finding latest release for $($Item.N)..."
            [System.Windows.Forms.Application]::DoEvents()
            $asset = Get-TraceXReleaseAsset -ReleaseUrl $url
            if (-not $asset) {
                [Windows.Forms.MessageBox]::Show("No .exe or .zip release asset is published for $($Item.N). TraceX did not open GitHub. You can check the project manually if needed.",'TraceX - no app asset','OK','Information') | Out-Null
                $status.Text = "No downloadable app asset for $($Item.N)"
                return
            }
            $url = [string]$asset.browser_download_url
            $assetName = [string]$asset.name
        }
        elseif ($url -match '\.(exe|zip)(\?.*)?$') {
            $assetName = [System.IO.Path]::GetFileName(([Uri]$url).AbsolutePath)
        }
        else {
            [Windows.Forms.MessageBox]::Show("$($Item.N) is listed as an information page, not a downloadable app. TraceX will not open a GitHub page instead.",'TraceX - website entry','OK','Information') | Out-Null
            $status.Text = "$($Item.N) has no direct app download configured"
            return
        }

        if ([string]::IsNullOrWhiteSpace($assetName)) { throw 'Could not determine the download filename.' }
        $downloadPath = Join-Path $destDir $assetName
        if (-not (Test-Path -LiteralPath $downloadPath)) {
            $status.Text = "Downloading $($Item.N)..."
            [System.Windows.Forms.Application]::DoEvents()
            Invoke-WebRequest -Uri $url -OutFile $downloadPath -UseBasicParsing -Headers @{ 'User-Agent' = 'TraceX-Launcher' }
        }

        if ([IO.Path]::GetExtension($downloadPath).ToLowerInvariant() -eq '.zip') {
            $extractDir = Join-Path $destDir ([IO.Path]::GetFileNameWithoutExtension($downloadPath))
            if (-not (Test-Path -LiteralPath $extractDir)) { New-Item -ItemType Directory -Path $extractDir -Force | Out-Null }
            Expand-Archive -LiteralPath $downloadPath -DestinationPath $extractDir -Force
            $app = Get-ChildItem -LiteralPath $extractDir -Recurse -File -ErrorAction SilentlyContinue |
                Where-Object { $_.Extension -eq '.exe' } |
                Sort-Object @{Expression={ if ($_.BaseName -like "*$($Item.N -replace '[^A-Za-z0-9]','*')*") {0} else {1} }}, FullName |
                Select-Object -First 1
            if (-not $app) {
                Start-Process explorer.exe -ArgumentList ('"' + $extractDir + '"')
                $status.Text = "Extracted $($Item.N); no EXE was found, opened its folder"
                return
            }
            Start-Process -FilePath $app.FullName -WorkingDirectory $app.DirectoryName
        }
        else {
            Start-Process -FilePath $downloadPath -WorkingDirectory $destDir
        }
        $status.Text = "Downloaded and opened $($Item.N)"
    }
    catch {
        [Windows.Forms.MessageBox]::Show("Could not download or open $($Item.N):`r`n$($_.Exception.Message)",'TraceX - error','OK','Error') | Out-Null
        $status.Text = "Error opening $($Item.N)"
    }
}

$openSelected = {
    if ($grid.SelectedRows.Count -eq 0) { [Windows.Forms.MessageBox]::Show('Select a tool first.','TraceX') | Out-Null; return }
    $name = [string]$grid.SelectedRows[0].Cells[0].Value
    $item = $tools | Where-Object { $_.N -eq $name } | Select-Object -First 1
    if ($item) { Invoke-TraceXTool -Item $item }
}
$form.Add_FormClosed({ $xTimer.Stop(); $xTimer.Dispose() })
$folderBtn.Add_Click({
    $path = Join-Path $env:USERPROFILE 'Downloads\TraceX'
    if (-not (Test-Path -LiteralPath $path)) { New-Item -ItemType Directory -Path $path -Force | Out-Null }
    Start-Process explorer.exe -ArgumentList "`"$path`""
})
Update-ToolList
[void]$form.ShowDialog()
