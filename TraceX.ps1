# TraceX - white/blue forensic utility launcher
# Windows PowerShell 5.1+, Windows 10/11. No XAML; uses WinForms.
# Downloads are obtained from the listed project/release URLs. Remote PS scripts are saved for review, never executed.
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -lt 5) { throw 'TraceX requires Windows PowerShell 5.1 or newer.' }
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    if ($PSCommandPath) {
        Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-STA','-File',('"{0}"' -f $PSCommandPath))
        exit
    }
    throw 'Start TraceX in an STA PowerShell window.'
}
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$InstallDir = Join-Path $env:USERPROFILE 'Downloads\TraceX'
if (-not (Test-Path -LiteralPath $InstallDir)) { New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null }

# Catalog based on the public CheesySSTool list. Script entries are downloaded for inspection only.
$Tools = @(
@{Name='PrefetchView';Desc='Parses Windows Prefetch records';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/PrefetchView'},
@{Name='BAMReveal';Desc='Parses Background Activity Moderator records';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/BAMReveal'},
@{Name='StringsParser';Desc='Strings, YARA and signature scanner';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/StringsParser'},
@{Name='Fileless';Desc='Reviews event-log and memory-dump artefacts';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/Fileless'},
@{Name='DPS-Analyzer';Desc='Analyzes DPS diagnostic artefacts';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/DPS-Analyzer'},
@{Name='UserAssistView';Desc='Parses UserAssist registry artefacts';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/UserAssistView'},
@{Name='JournalParser';Desc='Parses NTFS USN Journal entries';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/JournalParser'},
@{Name='InjGen';Desc='Checks JVM-related memory artefacts';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/InjGen'},
@{Name='USBDetector';Desc='Reviews USB device history';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/USBDetector'},
@{Name='PFTrace';Desc='Analyzes Rundll32/Regsvr32 Prefetch artefacts';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/PFTrace'},
@{Name='CheckDeletedUSN';Desc='Compares USN timestamps with boot time';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/CheckDeletedUSN'},
@{Name='JARParser';Desc='Parses JAR-related Prefetch strings';Category='Orbdiff';Type='GitHub';URL='https://github.com/Orbdiff/JARParser'},
@{Name='MFT-HardLink';Desc='Finds hard-link entries in the MFT';Category='Orbdiff';Type='Direct';URL='https://github.com/Orbdiff/MFT-HardLink/releases/download/v1.2/HardLink.exe'},
@{Name='AmcacheParser (Orbdiff)';Desc='Parses Amcache execution records';Category='Orbdiff';Type='Direct';URL='https://github.com/Orbdiff/AmcacheParser/releases/download/v1.0/AmcacheParser.exe'},
@{Name='BAM-parser';Desc='Parses BAM entries for execution history';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/BAM-parser'},
@{Name='PathsParser';Desc='Extracts and analyzes executable paths';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/PathsParser'},
@{Name='JournalTrace';Desc='Reviews file activity through the USN Journal';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/JournalTrace'},
@{Name='KernelLiveDumpTool';Desc='Kernel diagnostic dump utility';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/KernelLiveDumpTool'},
@{Name='BamDeletedKeys';Desc='Finds deleted BAM registry keys';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/BamDeletedKeys'},
@{Name='Espouken Tool';Desc='Forensic utility collection';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/Tool'},
@{Name='pcasvc-executed';Desc='Parses PCA service execution records';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/pcasvc-executed'},
@{Name='process-parser';Desc='Parses process execution artefacts';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/process-parser'},
@{Name='prefetch-parser';Desc='Parses Windows Prefetch files';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/prefetch-parser'},
@{Name='ActivitiesCache';Desc='Parses Windows ActivitiesCache history';Category='Spokwn';Type='GitHub';URL='https://github.com/spokwn/ActivitiesCache-execution'},
@{Name='MeowDoomsdayFucker';Desc='Checks for known Doomsday client artefacts';Category='Tonynoh';Type='GitHub';URL='https://github.com/MeowTonynoh/MeowDoomsdayFucker'},
@{Name='MeowResolver';Desc='Resolves obfuscated strings in binaries';Category='Tonynoh';Type='GitHub';URL='https://github.com/MeowTonynoh/MeowResolver'},
@{Name='MeowNovowareFucker';Desc='Checks for Novoware client artefacts';Category='Tonynoh';Type='GitHub';URL='https://github.com/MeowTonynoh/MeowNovowareFucker'},
@{Name='MeowImportsChecker';Desc='Checks PE imports for suspicious DLL references';Category='Tonynoh';Type='GitHub';URL='https://github.com/MeowTonynoh/MeowImportsChecker'},
@{Name='MeowClientsFucker';Desc='Checks for known client artefacts';Category='Tonynoh';Type='GitHub';URL='https://github.com/MeowTonynoh/MeowClientFucker'},
@{Name='MeowModAnalyzer';Desc='PowerShell analyzer — downloads as a script for review';Category='Tonynoh';Type='Script';URL='https://raw.githubusercontent.com/MeowTonynoh/MeowModAnalyzer/main/MeowModAnalyzer.ps1'},
@{Name='CommonDirectories';Desc='PowerShell directory review script — save and inspect first';Category='Praiselily';Type='Script';URL='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/CommonDirectories.ps1'},
@{Name='DoomsdayFinder';Desc='PowerShell artefact finder — save and inspect first';Category='Praiselily';Type='Script';URL='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/DoomsdayFinder.ps1'},
@{Name='HarddiskConverter';Desc='Converts Windows device-volume paths';Category='Praiselily';Type='Script';URL='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/HarddiskConverter.ps1'},
@{Name='SchedulesV2';Desc='Reviews unsigned or unusual scheduled tasks';Category='Praiselily';Type='Script';URL='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/SchedulesV2.ps1'},
@{Name='SignedScheduledTasks';Desc='Reviews scheduled-task signatures';Category='Praiselily';Type='Script';URL='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Signed-Scheduled-Tasks'},
@{Name='ComputerActivityView';Desc='Timeline of computer activity events';Category='Others';Type='Page';URL='https://www.nirsoft.net/utils/computer_activity_view.html'},
@{Name='AmcacheParser';Desc='Parses Amcache database artefacts';Category='Others';Type='Direct';URL='https://download.ericzimmermanstools.com/net/AmcacheParser.zip'},
@{Name='SystemInformer';Desc='Advanced process and system inspector';Category='Others';Type='Page';URL='https://www.systeminformer.com/canary'},
@{Name='DIE-engine';Desc='Detects file type, packer and compiler';Category='Others';Type='Direct';URL='https://github.com/horsicq/DIE-engine/releases/download/3.10/die_win64_portable_3.10_x64.zip'},
@{Name='RegistryScanner';Desc='Scans registry entries for review';Category='Others';Type='Direct';URL='https://github.com/Inkenal/RegistryScanner/releases/download/main/RegistryScanner.exe'},
@{Name='VigilsTaskParser';Desc='Parses scheduled-task records';Category='Others';Type='Direct';URL='https://github.com/Inkenal/TaskParser/releases/download/main/VigilsTaskParser.exe'},
@{Name='MarsPixelDumpAnalyzer';Desc='Analyzes supplied diagnostic memory dumps';Category='Others';Type='Direct';URL='https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases/download/Dev/MarsPixelDumpAnalyzer.exe'},
@{Name='Storm Fuser Finder';Desc='Finds Fuser-related artefacts';Category='Others';Type='Direct';URL='https://github.com/Sorted1/StormSS-Fuser-Finder/releases/download/Main/Storm.Fuser.Finder.zip'},
@{Name='Recaf';Desc='Java bytecode editor/decompiler';Category='Others';Type='Direct';URL='https://github.com/Col-E/Recaf/releases/download/2.21.14/recaf-2.21.14-J8-jar-with-dependencies.jar'},
@{Name='MSC Event Viewer';Desc='Event-log viewer';Category='Others';Type='Direct';URL='https://github.com/piespeas/MSC-Event-Viewer/releases/download/BETA/Event.Viewer.MSC.exe'},
@{Name='Jarabel';Desc='Locates and reviews JAR files';Category='Others';Type='GitHub';URL='https://github.com/nay-cat/Jarabel'},
@{Name='Luyten';Desc='Java bytecode decompiler GUI';Category='Others';Type='GitHub';URL='https://github.com/deathmarine/Luyten'},
@{Name='VMAware';Desc='Virtual-machine detection library';Category='Others';Type='GitHub';URL='https://github.com/NotRequiem/VMAware'},
@{Name='Velociraptor';Desc='Endpoint DFIR and threat-hunting tool';Category='Others';Type='GitHub';URL='https://github.com/Velocidex/velociraptor'},
@{Name='NTFS Parser';Desc='NTFS, MFT and USN forensic parser';Category='Others';Type='GitHub';URL='https://github.com/thewhiteninja/ntfstool'},
@{Name='Hayabusa';Desc='Forensic timeline generator';Category='Others';Type='Direct';URL='https://github.com/Yamato-Security/hayabusa/releases/download/v4.1.0/hayabusa-4.1.0-win-x64.zip'},
@{Name='Everything';Desc='Fast filename search utility';Category='Others';Type='Page';URL='https://www.voidtools.com/downloads/'},
@{Name='HxD';Desc='Hex editor for inspecting files';Category='Others';Type='Page';URL='https://mh-nexus.de/en/hxd/'},
@{Name='bstrings';Desc='Searches strings with regular expressions and YARA';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/bstrings.zip'},
@{Name='JLECmd';Desc='Parses Jump List files';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/JLECmd.zip'},
@{Name='JumpListExplorer';Desc='GUI for Jump List artefacts';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/JumpListExplorer.zip'},
@{Name='MFTECmd';Desc='Parses MFT, USN Journal, LogFile and Boot records';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/MFTECmd.zip'},
@{Name='PECmd';Desc='Parses Prefetch files';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/PECmd.zip'},
@{Name='RecentFileCacheParser';Desc='Parses RecentFileCache records';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/RecentFileCacheParser.zip'},
@{Name='RegistryExplorer';Desc='GUI for inspecting registry hives';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/RegistryExplorer.zip'},
@{Name='ShellBagsExplorer';Desc='GUI for ShellBags artefacts';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/ShellBagsExplorer.zip'},
@{Name='SrumECmd';Desc='Parses SRUM database records';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/SrumECmd.zip'},
@{Name='TimelineExplorer';Desc='GUI for CSV forensic timelines';Category='Zimmerman';Type='Direct';URL='https://download.ericzimmermanstools.com/net/TimelineExplorer.zip'},
@{Name='FullEventLogView';Desc='Views Windows event-log entries';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/fulleventlogview.zip'},
@{Name='NetworkUsageView';Desc='Shows network usage by process';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/networkusageview.zip'},
@{Name='BrowserDownloadsView';Desc='Reviews browser download history';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/browserdownloadsview.zip'},
@{Name='AlternateStreamView';Desc='Finds NTFS alternate data streams';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/alternatestreamview.zip'},
@{Name='USBDeview';Desc='Lists connected and previously connected USB devices';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/usbdeview.zip'},
@{Name='OpenSaveFilesView';Desc='Reviews files opened/saved through dialogs';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/opensavefilesview.zip'},
@{Name='ExecutedProgramsList';Desc='Reviews program execution records';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/executedprogramslist.zip'},
@{Name='TaskSchedulerView';Desc='Views scheduled tasks and history';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/taskschedulerview.zip'},
@{Name='JumpListsView';Desc='Views Jump List recent/frequent records';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/jumplistsview.zip'},
@{Name='WinPrefetchView';Desc='Views Windows Prefetch details';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/winprefetchview.zip'},
@{Name='RegScanner';Desc='Scans registry values and patterns';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/regscanner.zip'},
@{Name='ShellBagsView';Desc='Views ShellBags folder-access history';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/shellbagsview.zip'},
@{Name='LastActivityView';Desc='Timeline of recent user/system activity';Category='NirSoft';Type='Direct';URL='https://www.nirsoft.net/utils/lastactivityview.zip'},
@{Name='NET 9 Desktop Runtime';Desc='Microsoft .NET 9 desktop runtime';Category='Dependencies';Type='Direct';URL='https://builds.dotnet.microsoft.com/dotnet/WindowsDesktop/9.0.22/windowsdesktop-runtime-9.0.22-win-x64.exe'},
@{Name='NET 10 Desktop Runtime';Desc='Microsoft .NET 10 desktop runtime';Category='Dependencies';Type='Direct';URL='https://builds.dotnet.microsoft.com/dotnet/WindowsDesktop/10.0.14/windowsdesktop-runtime-10.0.14-win-x64.exe'},
@{Name='Visual C++ Redistributable';Desc='Microsoft Visual C++ x64 runtime';Category='Dependencies';Type='Direct';URL='https://aka.ms/vs/17/release/vc_redist.x64.exe'}
)

$Categories = @('All','Orbdiff','Spokwn','Tonynoh','Praiselily','Others','Zimmerman','NirSoft','Dependencies')
$script:CurrentCategory = 'All'
$script:Busy = $false
$script:Activity = New-Object System.Collections.ArrayList

function Add-Activity([string]$Message) {
    $stamp = (Get-Date).ToString('HH:mm:ss')
    [void]$script:Activity.Insert(0,"[$stamp] $Message")
    if ($script:Activity.Count -gt 100) { $script:Activity.RemoveAt(100) }
    if ($script:ActivityList) {
        $script:ActivityList.Items.Clear()
        foreach ($line in $script:Activity) { [void]$script:ActivityList.Items.Add($line) }
    }
    if ($script:StatusLabel) { $script:StatusLabel.Text = $Message }
}
function Get-GitHubAsset([string]$RepoUrl) {
    if ($RepoUrl -notmatch '^https://github\.com/([^/]+)/([^/]+)') { throw 'Invalid GitHub repository URL.' }
    $owner=$Matches[1]; $repo=$Matches[2]
    $api="https://api.github.com/repos/$owner/$repo/releases/latest"
    $release=Invoke-RestMethod -Uri $api -Headers @{ 'User-Agent'='TraceX-PowerShell'; 'Accept'='application/vnd.github+json' } -TimeoutSec 30
    $assets=@($release.assets | Where-Object { $_.browser_download_url -match '\.(exe|zip|jar|msi)$' })
    if (-not $assets.Count) { throw 'No downloadable EXE, ZIP, JAR or MSI found in the latest release.' }
    $asset=$assets | Sort-Object @{Expression={ if ($_.name -match 'win|windows') {2} else {0} };Descending=$true},@{Expression={ if ($_.name -match 'x64|win64|amd64') {1} else {0} };Descending=$true} | Select-Object -First 1
    return @{Url=$asset.browser_download_url;Name=$asset.name}
}
function Start-DownloadedTool([string]$Path) {
    $ext=[IO.Path]::GetExtension($Path).ToLowerInvariant()
    if ($ext -eq '.exe' -or $ext -eq '.msi') {
        $answer=[System.Windows.Forms.MessageBox]::Show("TraceX downloaded $([IO.Path]::GetFileName($Path)). Only launch it if you trust this project.",'TraceX - Confirm launch',[System.Windows.Forms.MessageBoxButtons]::YesNo,[System.Windows.Forms.MessageBoxIcon]::Warning)
        if ($answer -eq [System.Windows.Forms.DialogResult]::Yes) { Start-Process -FilePath $Path; return $true }
        Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f (Split-Path $Path)); return $false
    }
    if ($ext -eq '.jar') {
        $java=Get-Command javaw.exe -ErrorAction SilentlyContinue
        if (-not $java) { $java=Get-Command java.exe -ErrorAction SilentlyContinue }
        if ($java) { Start-Process -FilePath $java.Source -ArgumentList @('-jar',('"{0}"' -f $Path)); return $true }
        Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f (Split-Path $Path)); return $false
    }
    if ($ext -eq '.zip') {
        $dest=Join-Path (Split-Path $Path) ([IO.Path]::GetFileNameWithoutExtension($Path))
        if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Path $dest -Force | Out-Null }
        $exe=Get-ChildItem -LiteralPath $dest -Filter *.exe -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $exe) { Expand-Archive -LiteralPath $Path -DestinationPath $dest -Force }
        $exe=Get-ChildItem -LiteralPath $dest -Filter *.exe -Recurse -File -ErrorAction SilentlyContinue | Sort-Object @{Expression={ if ($_.Name -match 'gui|viewer|explorer|analyzer') {0} else {1} }} | Select-Object -First 1
        if ($exe) {
            $answer=[System.Windows.Forms.MessageBox]::Show("TraceX downloaded $($exe.Name). Only launch it if you trust this project.",'TraceX - Confirm launch',[System.Windows.Forms.MessageBoxButtons]::YesNo,[System.Windows.Forms.MessageBoxIcon]::Warning)
            if ($answer -eq [System.Windows.Forms.DialogResult]::Yes) { Start-Process -FilePath $exe.FullName; return $true }
            Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f $dest); return $false
        }
        Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f $dest); return $false
    }
    return $false
}
function Invoke-TraceTool($Tool) {
    if ($script:Busy) { return }
    if ($Tool.Type -eq 'Page') {
        Add-Activity("Opening official information page: $($Tool.Name)")
        Start-Process $Tool.URL
        return
    }
    $script:Busy=$true
    $script:StatusLabel.Text="Preparing $($Tool.Name)..."
    $script:Form.Cursor=[System.Windows.Forms.Cursors]::WaitCursor
    try {
        $folder=Join-Path (Join-Path $InstallDir $Tool.Category) $Tool.Name
        if (-not (Test-Path $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
        if ($Tool.Type -eq 'GitHub') { $asset=Get-GitHubAsset $Tool.URL; $url=$asset.Url; $fileName=$asset.Name }
        else { $url=$Tool.URL; $fileName=[IO.Path]::GetFileName(([Uri]$url).AbsolutePath); if (-not $fileName) { $fileName=$Tool.Name+'.download' } }
        $dest=Join-Path $folder $fileName
        if (-not (Test-Path -LiteralPath $dest)) {
            Add-Activity("Downloading $($Tool.Name)...")
            Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -TimeoutSec 180
        }
        if ($Tool.Type -eq 'Script') {
            Add-Activity("Saved script for review (not executed): $dest")
            Start-Process notepad.exe -ArgumentList ('"{0}"' -f $dest)
        } else {
            $started=Start-DownloadedTool $dest
            if ($started) { Add-Activity("Downloaded and launched $($Tool.Name)") }
            else { Add-Activity("Downloaded $($Tool.Name); opened its folder because no direct launcher was found") }
        }
    } catch { Add-Activity("ERROR $($Tool.Name): $($_.Exception.Message)"); [System.Windows.Forms.MessageBox]::Show($_.Exception.Message,'TraceX - Download error','OK','Error') | Out-Null }
    finally { $script:Busy=$false; $script:Form.Cursor=[System.Windows.Forms.Cursors]::Default }
}
function New-ToolCard($Tool) {
    $panel=New-Object System.Windows.Forms.Panel
    $panel.Width=258; $panel.Height=104; $panel.Margin=[System.Windows.Forms.Padding]::new(0,0,12,12)
    $panel.BackColor=[System.Drawing.Color]::White
    $panel.BorderStyle=[System.Windows.Forms.BorderStyle]::FixedSingle
    $name=New-Object System.Windows.Forms.Label
    $name.Text=$Tool.Name; $name.Font=[System.Drawing.Font]::new('Segoe UI Semibold',10,[System.Drawing.FontStyle]::Bold)
    $name.ForeColor=[System.Drawing.Color]::FromArgb(23,65,112); $name.Location=[System.Drawing.Point]::new(12,9); $name.Size=[System.Drawing.Size]::new(232,22)
    $desc=New-Object System.Windows.Forms.Label
    $desc.Text=$Tool.Desc; $desc.Font=[System.Drawing.Font]::new('Segoe UI',8.5)
    $desc.ForeColor=[System.Drawing.Color]::FromArgb(91,112,139); $desc.Location=[System.Drawing.Point]::new(12,34); $desc.Size=[System.Drawing.Size]::new(232,30)
    $btn=New-Object System.Windows.Forms.Button
    $btn.Text=if ($Tool.Type -eq 'Page') {'OPEN INFO'} elseif ($Tool.Type -eq 'Script') {'DOWNLOAD SCRIPT'} else {'DOWNLOAD & OPEN'}
    $btn.Location=[System.Drawing.Point]::new(12,68); $btn.Size=[System.Drawing.Size]::new(232,27)
    $btn.FlatStyle='Flat'; $btn.FlatAppearance.BorderSize=0; $btn.BackColor=[System.Drawing.Color]::FromArgb(23,105,210)
    $btn.ForeColor=[System.Drawing.Color]::White; $btn.Font=[System.Drawing.Font]::new('Segoe UI',8,[System.Drawing.FontStyle]::Bold)
    $btn.Cursor=[System.Windows.Forms.Cursors]::Hand
    $toolCopy=$Tool
    $clickHandler={ Invoke-TraceTool $toolCopy }.GetNewClosure()
    $btn.Add_Click($clickHandler)
    $panel.Controls.AddRange(@($name,$desc,$btn))
    return $panel
}
function Render-Tools {
    if (-not $script:CardsPanel) { return }
    $script:CardsPanel.SuspendLayout(); $script:CardsPanel.Controls.Clear()
    $q=$script:SearchBox.Text.Trim()
    $filtered=@($Tools | Where-Object {
        ($script:CurrentCategory -eq 'All' -or $_.Category -eq $script:CurrentCategory) -and
        ([string]::IsNullOrWhiteSpace($q) -or $_.Name -like "*$q*" -or $_.Desc -like "*$q*" -or $_.Category -like "*$q*")
    })
    foreach ($tool in $filtered) { $script:CardsPanel.Controls.Add((New-ToolCard $tool)) }
    $script:CardsPanel.ResumeLayout()
    $script:CountLabel.Text="$($filtered.Count) tools"
    $script:PageTitle.Text=if ($script:CurrentCategory -eq 'All') {'All tools'} else {$script:CurrentCategory}
    $script:PageSubtitle.Text='Choose a tool to download and open it.'
}

# Main window
$Form=New-Object System.Windows.Forms.Form
$script:Form=$Form
$Form.Text='TraceX | Forensic Toolkit'; $Form.Size=[System.Drawing.Size]::new(1220,820); $Form.MinimumSize=[System.Drawing.Size]::new(1020,680)
$Form.StartPosition='CenterScreen'; $Form.BackColor=[System.Drawing.Color]::FromArgb(244,248,255); $Form.Font=[System.Drawing.Font]::new('Segoe UI',9)
$Form.MaximizeBox=$true
$sidebar=New-Object System.Windows.Forms.Panel; $sidebar.Dock='Left'; $sidebar.Width=224; $sidebar.BackColor=[System.Drawing.Color]::White
$Form.Controls.Add($sidebar)
$brand=New-Object System.Windows.Forms.Panel; $brand.Location=[System.Drawing.Point]::new(18,18); $brand.Size=[System.Drawing.Size]::new(188,82); $sidebar.Controls.Add($brand)
$xLabel=New-Object System.Windows.Forms.Label; $xLabel.Text='X'; $xLabel.Font=[System.Drawing.Font]::new('Segoe UI Black',42,[System.Drawing.FontStyle]::Bold); $xLabel.ForeColor=[System.Drawing.Color]::FromArgb(23,105,210); $xLabel.Location=[System.Drawing.Point]::new(0,0); $xLabel.Size=[System.Drawing.Size]::new(62,60); $xLabel.TextAlign='MiddleCenter'; $brand.Controls.Add($xLabel)
$brandTitle=New-Object System.Windows.Forms.Label; $brandTitle.Text='TRACEX'; $brandTitle.Font=[System.Drawing.Font]::new('Segoe UI',20,[System.Drawing.FontStyle]::Bold); $brandTitle.ForeColor=[System.Drawing.Color]::FromArgb(23,105,210); $brandTitle.Location=[System.Drawing.Point]::new(63,11); $brandTitle.Size=[System.Drawing.Size]::new(120,35); $brand.Controls.Add($brandTitle)
$brandSub=New-Object System.Windows.Forms.Label; $brandSub.Text='FORENSIC TOOLKIT'; $brandSub.Font=[System.Drawing.Font]::new('Segoe UI',7,[System.Drawing.FontStyle]::Bold); $brandSub.ForeColor=[System.Drawing.Color]::FromArgb(116,137,165); $brandSub.Location=[System.Drawing.Point]::new(67,43); $brandSub.Size=[System.Drawing.Size]::new(120,20); $brand.Controls.Add($brandSub)
$navTitle=New-Object System.Windows.Forms.Label; $navTitle.Text='LIBRARY'; $navTitle.Font=[System.Drawing.Font]::new('Segoe UI',8,[System.Drawing.FontStyle]::Bold); $navTitle.ForeColor=[System.Drawing.Color]::FromArgb(130,148,174); $navTitle.Location=[System.Drawing.Point]::new(20,115); $navTitle.Size=[System.Drawing.Size]::new(180,20); $sidebar.Controls.Add($navTitle)
$navPanel=New-Object System.Windows.Forms.FlowLayoutPanel; $navPanel.Location=[System.Drawing.Point]::new(12,140); $navPanel.Size=[System.Drawing.Size]::new(200,510); $navPanel.FlowDirection='TopDown'; $navPanel.WrapContents=$false; $navPanel.AutoScroll=$true; $sidebar.Controls.Add($navPanel)
$foot=New-Object System.Windows.Forms.Label; $foot.Text='TraceX  •  PowerShell Edition'; $foot.ForeColor=[System.Drawing.Color]::FromArgb(120,139,165); $foot.Font=[System.Drawing.Font]::new('Segoe UI',8); $foot.Location=[System.Drawing.Point]::new(18,760); $foot.Size=[System.Drawing.Size]::new(195,22); $sidebar.Controls.Add($foot)
$main=New-Object System.Windows.Forms.Panel; $main.Dock='Fill'; $main.Padding=[System.Windows.Forms.Padding]::new(26,20,24,16); $main.BackColor=[System.Drawing.Color]::FromArgb(244,248,255); $Form.Controls.Add($main)
$Form.Controls.SetChildIndex($sidebar,0)
$header=New-Object System.Windows.Forms.Panel; $header.Dock='Top'; $header.Height=94; $main.Controls.Add($header)
$script:PageTitle=New-Object System.Windows.Forms.Label; $script:PageTitle.Text='All tools'; $script:PageTitle.Font=[System.Drawing.Font]::new('Segoe UI',21,[System.Drawing.FontStyle]::Bold); $script:PageTitle.ForeColor=[System.Drawing.Color]::FromArgb(23,43,77); $script:PageTitle.Location=[System.Drawing.Point]::new(0,0); $script:PageTitle.Size=[System.Drawing.Size]::new(500,38); $header.Controls.Add($script:PageTitle)
$script:PageSubtitle=New-Object System.Windows.Forms.Label; $script:PageSubtitle.Text='Choose a tool to download and open it.'; $script:PageSubtitle.Font=[System.Drawing.Font]::new('Segoe UI',9); $script:PageSubtitle.ForeColor=[System.Drawing.Color]::FromArgb(96,119,151); $script:PageSubtitle.Location=[System.Drawing.Point]::new(2,42); $script:PageSubtitle.Size=[System.Drawing.Size]::new(470,25); $header.Controls.Add($script:PageSubtitle)
$script:SearchBox=New-Object System.Windows.Forms.TextBox; $script:SearchBox.Font=[System.Drawing.Font]::new('Segoe UI',10); $script:SearchBox.Location=[System.Drawing.Point]::new(650,8); $script:SearchBox.Size=[System.Drawing.Size]::new(286,32); $script:SearchBox.Anchor='Top,Right'; $script:SearchBox.BorderStyle='FixedSingle'; $script:SearchBox.ForeColor=[System.Drawing.Color]::FromArgb(23,43,77); $script:SearchBox.Text=''; $header.Controls.Add($script:SearchBox)
$searchHint=New-Object System.Windows.Forms.Label; $searchHint.Text='SEARCH TOOLS'; $searchHint.Font=[System.Drawing.Font]::new('Segoe UI',7,[System.Drawing.FontStyle]::Bold); $searchHint.ForeColor=[System.Drawing.Color]::FromArgb(111,132,161); $searchHint.Location=[System.Drawing.Point]::new(650,44); $searchHint.Size=[System.Drawing.Size]::new(286,18); $searchHint.TextAlign='TopRight'; $searchHint.Anchor='Top,Right'; $header.Controls.Add($searchHint)
$script:CountLabel=New-Object System.Windows.Forms.Label; $script:CountLabel.Text=''; $script:CountLabel.Font=[System.Drawing.Font]::new('Segoe UI',8,[System.Drawing.FontStyle]::Bold); $script:CountLabel.ForeColor=[System.Drawing.Color]::FromArgb(23,105,210); $script:CountLabel.Location=[System.Drawing.Point]::new(0,75); $script:CountLabel.Size=[System.Drawing.Size]::new(180,18); $header.Controls.Add($script:CountLabel)
$script:CardsPanel=New-Object System.Windows.Forms.FlowLayoutPanel; $script:CardsPanel.Dock='Fill'; $script:CardsPanel.AutoScroll=$true; $script:CardsPanel.WrapContents=$true; $script:CardsPanel.FlowDirection='LeftToRight'; $script:CardsPanel.Padding=[System.Windows.Forms.Padding]::new(0,4,0,12); $main.Controls.Add($script:CardsPanel)
$bottom=New-Object System.Windows.Forms.Panel; $bottom.Dock='Bottom'; $bottom.Height=34; $main.Controls.Add($bottom)
$main.Controls.SetChildIndex($header,0); $main.Controls.SetChildIndex($bottom,1); $main.Controls.SetChildIndex($script:CardsPanel,2)
$script:StatusLabel=New-Object System.Windows.Forms.Label; $script:StatusLabel.Text='Ready'; $script:StatusLabel.Dock='Fill'; $script:StatusLabel.ForeColor=[System.Drawing.Color]::FromArgb(96,119,151); $script:StatusLabel.TextAlign='MiddleLeft'; $bottom.Controls.Add($script:StatusLabel)
$script:ActivityList=New-Object System.Windows.Forms.ListBox; $script:ActivityList.Visible=$false

foreach ($cat in $Categories) {
    $nav=New-Object System.Windows.Forms.Button; $nav.Text=if ($cat -eq 'All') {'  ◈   All tools'} else {"  ›   $cat"}; $nav.Tag=$cat; $nav.Width=184; $nav.Height=38; $nav.Margin=[System.Windows.Forms.Padding]::new(0,2,0,3)
    $nav.FlatStyle='Flat'; $nav.FlatAppearance.BorderSize=0; $nav.TextAlign='MiddleLeft'; $nav.Font=[System.Drawing.Font]::new('Segoe UI',9,[System.Drawing.FontStyle]::Semibold); $nav.BackColor=[System.Drawing.Color]::White; $nav.ForeColor=[System.Drawing.Color]::FromArgb(55,78,109); $nav.Cursor=[System.Windows.Forms.Cursors]::Hand
    $categoryCopy=$cat
    $navHandler={ $script:CurrentCategory=$categoryCopy; Render-Tools }.GetNewClosure()
    $nav.Add_Click($navHandler)
    [void]$navPanel.Controls.Add($nav)
}
$script:SearchBox.Add_TextChanged({ Render-Tools })
# Animated X logo
$spinTimer=New-Object System.Windows.Forms.Timer; $spinTimer.Interval=55
$script:Angle=0
$spinTimer.Add_Tick({ $script:Angle=($script:Angle+5)%360; $xLabel.Text='X'; $xLabel.ForeColor=if ($script:Angle -lt 180) {[System.Drawing.Color]::FromArgb(23,105,210)} else {[System.Drawing.Color]::FromArgb(72,145,230)}; $xLabel.Left=([int](2*[Math]::Sin($script:Angle*[Math]::PI/180))) })
$Form.Add_Shown({ $spinTimer.Start(); Render-Tools; Add-Activity("TraceX ready. $($Tools.Count) tools in the catalogue.") })
$Form.Add_FormClosed({ $spinTimer.Stop() })
[void]$Form.ShowDialog()
