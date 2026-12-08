# TraceX - fresh PowerShell WPF launcher
# Compatible with Windows PowerShell 5.1 and PowerShell 7 on Windows.
# Safety: downloads are saved locally and are NEVER auto-executed.
# Remote PowerShell scripts are opened as source pages, never downloaded or run.

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -lt 5) { throw 'TraceX requires PowerShell 5.1 or newer.' }
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    if ($PSCommandPath) {
        Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-STA','-File',('"{0}"' -f $PSCommandPath))
        exit
    }
    throw 'Start TraceX in an STA PowerShell window.'
}
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$InstallDir = Join-Path $env:USERPROFILE 'Downloads\TraceX'
New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null

$ToolRows = @'
PrefetchView|Parses prefetch, extracts file info|Orbdiff|GitHub|https://github.com/Orbdiff/PrefetchView/releases/latest
BAMReveal|Parses BAM forensic artefact|Orbdiff|GitHub|https://github.com/Orbdiff/BAMReveal/releases/latest
StringsParser|Strings + YARA + signatures scanner|Orbdiff|GitHub|https://github.com/Orbdiff/StringsParser/releases/latest
Fileless|Detects fileless via eventlog + memdump|Orbdiff|GitHub|https://github.com/Orbdiff/Fileless/releases/latest
DPS-Analyzer|Analyzes DPS memory|Orbdiff|GitHub|https://github.com/Orbdiff/DPS-Analyzer/releases/latest
UserAssistView|Parses UserAssist registry artifact|Orbdiff|GitHub|https://github.com/Orbdiff/UserAssistView/releases/latest
JournalParser|Parses NTFS USNJournal entries|Orbdiff|GitHub|https://github.com/Orbdiff/JournalParser/releases/latest
InjGen|Detects JNI/JVMTI memory injections|Orbdiff|GitHub|https://github.com/Orbdiff/InjGen/releases/latest
USBDetector|Detects USB device history|Orbdiff|GitHub|https://github.com/Orbdiff/USBDetector/releases/latest
PFTrace|Rundll32/Regsvr32 prefetch analysis|Orbdiff|GitHub|https://github.com/Orbdiff/PFTrace/releases/latest
CheckDeletedUSN|Compares USN timestamp vs boot time|Orbdiff|GitHub|https://github.com/Orbdiff/CheckDeletedUSN/releases/latest
JARParser|Parses JAR prefetch, DcomLaunch strings|Orbdiff|GitHub|https://github.com/Orbdiff/JARParser/releases/latest
MFT-HardLink|Finds hard link entries in the MFT|Orbdiff|Web|https://github.com/Orbdiff/MFT-HardLink/releases/download/v1.2/HardLink.exe
AmcacheParser (Orbdiff)|Parses Amcache execution records|Orbdiff|Web|https://github.com/Orbdiff/AmcacheParser/releases/download/v1.0/AmcacheParser.exe
BAM-parser|Parses BAM entries for execution history|Spokwn|GitHub|https://github.com/spokwn/BAM-parser/releases/latest
PathsParser|Extracts and analyzes executable paths|Spokwn|GitHub|https://github.com/spokwn/PathsParser/releases/latest
JournalTrace|Traces file activity via USN journal|Spokwn|GitHub|https://github.com/spokwn/JournalTrace/releases/latest
KernelLiveDumpTool|Captures live kernel memory dump|Spokwn|GitHub|https://github.com/spokwn/KernelLiveDumpTool/releases/latest
BamDeletedKeys|Finds deleted BAM registry keys|Spokwn|GitHub|https://github.com/spokwn/BamDeletedKeys/releases/latest
Espouken Tool|All-in-one SS forensics toolkit|Spokwn|GitHub|https://github.com/spokwn/Tool/releases/latest
pcasvc-executed|Extracts PCA service execution records|Spokwn|GitHub|https://github.com/spokwn/pcasvc-executed/releases/latest
process-parser|Parses process execution artefacts|Spokwn|GitHub|https://github.com/spokwn/process-parser/releases/latest
prefetch-parser|Parses Windows prefetch files|Spokwn|GitHub|https://github.com/spokwn/prefetch-parser/releases/latest
ActivitiesCache|Parses ActivitiesCache execution history|Spokwn|GitHub|https://github.com/spokwn/ActivitiesCache-execution/releases/latest
MeowDoomsdayFucker|Detects Doomsday cheat artefacts|Tonynoh|GitHub|https://github.com/MeowTonynoh/MeowDoomsdayFucker/releases/latest
MeowModAnalyzer|Analyzes mod files for suspicious content|Tonynoh|Script|https://raw.githubusercontent.com/MeowTonynoh/MeowModAnalyzer/main/MeowModAnalyzer.ps1
MeowResolver|Resolves obfuscated strings in binaries|Tonynoh|GitHub|https://github.com/MeowTonynoh/MeowResolver/releases/latest
MeowNovowareFucker|Detects Novoware cheat artefacts|Tonynoh|GitHub|https://github.com/MeowTonynoh/MeowNovowareFucker/releases/latest
MeowImportsChecker|Checks PE imports for suspicious DLLs|Tonynoh|GitHub|https://github.com/MeowTonynoh/MeowImportsChecker/releases/latest
MeowClientsFucker|Detects known cheat client artefacts|Tonynoh|GitHub|https://github.com/MeowTonynoh/MeowClientFucker/releases/latest
AltDetector|Lists Minecraft + Discord accounts on the PC|Praiselily|Web|https://github.com/praiselily/AltDetector/releases/latest/download/AltDetector.exe
Collector|Downloads SS tools (adds Defender exclusion)|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Collector.ps1
CommonDirectories|Lists files in common suspicious dirs|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/CommonDirectories.ps1
DoomsdayFinder|Hunts for Doomsday client traces|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/DoomsdayFinder.ps1
HarddiskConverter|Converts \\Device\\HarddiskVolume paths|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/HarddiskConverter.ps1
IHateScreensharing|Lily's screenshare check script (admin)|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/IHateScreensharing.ps1
SchedulesV2|Finds suspicious / unsigned scheduled tasks|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/SchedulesV2.ps1
Service-Enabler|GUI to re-enable SS-relevant services|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Service-Enabler.ps1
Services|Lists and analyzes services (admin)|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Services.ps1
ShellSearch|Searches PowerShell event logs (admin)|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/ShellSearch.ps1
SignedScheduledTasks|Finds unsigned / suspicious scheduled tasks|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Signed-Scheduled-Tasks
Spokwn-Collect|Downloads Spokwn's tools to C:\\Screenshare|Praiselily|Script|https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Spokwn-Collect.ps1
ComputerActivityView|Timeline of computer activity events|Others|Link|https://www.nirsoft.net/utils/computer_activity_view.html
AmcacheParser|Parses AMCache with YARA + signatures|Others|Web|https://download.ericzimmermanstools.com/net/AmcacheParser.zip
SystemInformer|Advanced process and kernel inspector|Others|Link|https://www.systeminformer.com/canary
DIE-engine|Detects file type, packer, compiler|Others|Web|https://github.com/horsicq/DIE-engine/releases/download/3.10/die_win64_portable_3.10_x64.zip
RegistryScanner|Scans registry for suspicious entries|Others|Web|https://github.com/Inkenal/RegistryScanner/releases/download/main/RegistryScanner.exe
VigilsTaskParser|Parses scheduled tasks for review|Others|Web|https://github.com/Inkenal/TaskParser/releases/download/main/VigilsTaskParser.exe
MarsPixelDumpAnalyzer|Analyzes memory dumps for cheat traces|Others|Web|https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases/download/Dev/MarsPixelDumpAnalyzer.exe
Storm Fuser Finder|Finds Fuser artefacts on the system|Others|Web|https://github.com/Sorted1/StormSS-Fuser-Finder/releases/download/Main/Storm.Fuser.Finder.zip
Recaf|Java bytecode editor / decompiler (needs Java)|Others|Web|https://github.com/Col-E/Recaf/releases/download/2.21.14/recaf-2.21.14-J8-jar-with-dependencies.jar
MSC Event Viewer|Event log viewer for SS checks|Others|Web|https://github.com/piespeas/MSC-Event-Viewer/releases/download/BETA/Event.Viewer.MSC.exe
DQRKIS-FUCKER|Detects DQRKIS cheat artefacts|Others|Script|https://raw.githubusercontent.com/cheesecatlol/DQRKIS-FUCKER/refs/heads/main/DqrkisFucker.ps1
Jarabel|Locates .jar files with detailed checks|Others|GitHub|https://github.com/nay-cat/Jarabel/releases/latest
Luyten|Open source Java decompiler GUI (Procyon)|Others|GitHub|https://github.com/deathmarine/Luyten/releases/latest
VMAware|Advanced VM detection library and tool|Others|GitHub|https://github.com/NotRequiem/VMAware/releases/latest
Velociraptor|Endpoint DFIR and threat hunting agent|Others|GitHub|https://github.com/Velocidex/velociraptor/releases/latest
NTFS Parser|NTFS forensics: MFT, Bitlocker, USN|Others|GitHub|https://github.com/thewhiteninja/ntfstool/releases/latest
Hayabusa|Fast forensics timeline generator|Others|Web|https://github.com/Yamato-Security/hayabusa/releases/download/v4.1.0/hayabusa-4.1.0-win-x64.zip
Everything|Instant filename search engine for Windows|Others|Link|https://www.voidtools.com/downloads/
HxD|Fast hex editor with disk and RAM editing|Others|Link|https://mh-nexus.de/en/hxd/
bstrings|Searches strings with regex + YARA|Zimmerman|Web|https://download.ericzimmermanstools.com/net/bstrings.zip
JLECmd|Parses Jump List files (CLI)|Zimmerman|Web|https://download.ericzimmermanstools.com/net/JLECmd.zip
JumpListExplorer|GUI explorer for Jump List artefacts|Zimmerman|Web|https://download.ericzimmermanstools.com/net/JumpListExplorer.zip
MFTECmd|Parses MFT, UsnJrnl, LogFile, Boot|Zimmerman|Web|https://download.ericzimmermanstools.com/net/MFTECmd.zip
PECmd|Parses Windows prefetch files (CLI)|Zimmerman|Web|https://download.ericzimmermanstools.com/net/PECmd.zip
RecentFileCacheParser|Parses RecentFileCache.bcf artefact|Zimmerman|Web|https://download.ericzimmermanstools.com/net/RecentFileCacheParser.zip
RegistryExplorer|GUI explorer for registry hives|Zimmerman|Web|https://download.ericzimmermanstools.com/net/RegistryExplorer.zip
ShellBagsExplorer|GUI explorer for ShellBags artefacts|Zimmerman|Web|https://download.ericzimmermanstools.com/net/ShellBagsExplorer.zip
SrumECmd|Parses SRUM database for usage data|Zimmerman|Web|https://download.ericzimmermanstools.com/net/SrumECmd.zip
TimelineExplorer|GUI viewer for CSV timeline output|Zimmerman|Web|https://download.ericzimmermanstools.com/net/TimelineExplorer.zip
FullEventLogView|Views all Windows event log entries|NirSoft|Web|https://www.nirsoft.net/utils/fulleventlogview.zip
NetworkUsageView|Shows network usage per process|NirSoft|Web|https://www.nirsoft.net/utils/networkusageview.zip
BrowserDownloadsView|Lists all browser download history|NirSoft|Web|https://www.nirsoft.net/utils/browserdownloadsview.zip
AlternateStreamView|Reveals hidden NTFS alternate streams|NirSoft|Web|https://www.nirsoft.net/utils/alternatestreamview.zip
USBDeview|Lists all USB devices ever connected|NirSoft|Web|https://www.nirsoft.net/utils/usbdeview.zip
OpenSaveFilesView|Shows files opened/saved via dialogs|NirSoft|Web|https://www.nirsoft.net/utils/opensavefilesview.zip
ExecutedProgramsList|Lists programs run from various sources|NirSoft|Web|https://www.nirsoft.net/utils/executedprogramslist.zip
TaskSchedulerView|Views all scheduled tasks and history|NirSoft|Web|https://www.nirsoft.net/utils/taskschedulerview.zip
JumpListsView|Views Jump List recent/frequent files|NirSoft|Web|https://www.nirsoft.net/utils/jumplistsview.zip
WinPrefetchView|Views Windows prefetch file details|NirSoft|Web|https://www.nirsoft.net/utils/winprefetchview.zip
RegScanner|Scans registry for values / patterns|NirSoft|Web|https://www.nirsoft.net/utils/regscanner.zip
ShellBagsView|Views ShellBags folder access history|NirSoft|Web|https://www.nirsoft.net/utils/shellbagsview.zip
LastActivityView|Timeline of recent user/system actions|NirSoft|Web|https://www.nirsoft.net/utils/lastactivityview.zip
NET 9.0|Microsoft .NET 9 Desktop runtime|Dependencies|Web|https://builds.dotnet.microsoft.com/dotnet/WindowsDesktop/9.0.22/windowsdesktop-runtime-9.0.22-win-x64.exe
NET 10.0|Microsoft .NET 10 Desktop runtime|Dependencies|Web|https://builds.dotnet.microsoft.com/dotnet/WindowsDesktop/10.0.14/windowsdesktop-runtime-10.0.14-win-x64.exe
VSRedist|Visual C++ redistributable (x64)|Dependencies|Web|https://aka.ms/vs/17/release/vc_redist.x64.exe
'@
$Tools = foreach ($line in ($ToolRows -split "`r?`n")) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    $p = $line -split '\|',5
    if ($p.Count -eq 5) {
        [pscustomobject]@{ Name=$p[0]; Description=$p[1]; Category=$p[2]; Type=$p[3]; Url=$p[4] }
    }
}
$Categories = @('All','Orbdiff','Spokwn','Tonynoh','Praiselily','Others','Zimmerman','NirSoft','Dependencies')

# ----- Theme helpers -----
function New-Brush([string]$Hex) { return [Windows.Media.BrushConverter]::new().ConvertFromString($Hex) }
function New-Text([string]$Value,[double]$Size,[string]$Color,[bool]$Bold=$false) {
    $t = New-Object Windows.Controls.TextBlock
    $t.Text=$Value; $t.FontSize=$Size; $t.Foreground=New-Brush $Color
    if ($Bold) { $t.FontWeight='SemiBold' }
    $t.TextWrapping='Wrap'
    return $t
}
function New-Button([string]$Caption,[string]$Background='#1769D2',[string]$Foreground='#FFFFFF') {
    $b=New-Object Windows.Controls.Button
    $b.Content=$Caption; $b.Height=34; $b.Padding='13,0'; $b.Margin='0,0,8,0'
    $b.Background=New-Brush $Background; $b.Foreground=New-Brush $Foreground
    $b.BorderBrush=New-Brush $Background; $b.BorderThickness='0'; $b.Cursor='Hand'
    $b.FontWeight='SemiBold'; $b.FontSize=11
    return $b
}

# ----- Main window (built in PowerShell; no XAML parser dependency) -----
$Window=New-Object Windows.Window
$Window.Title='TraceX'; $Window.Width=1240; $Window.Height=820
$Window.MinWidth=1000; $Window.MinHeight=650; $Window.WindowStartupLocation='CenterScreen'
$Window.Background=New-Brush '#F3F7FD'; $Window.FontFamily='Segoe UI'; $Window.Foreground=New-Brush '#172B4D'
$Root=New-Object Windows.Controls.Grid
$Root.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition -Property @{Width='225'}))
$Root.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition -Property @{Width='*'}))
$Window.Content=$Root

# Sidebar
$Side=New-Object Windows.Controls.Border; $Side.Background=New-Brush '#FFFFFF'; $Side.BorderBrush=New-Brush '#D9E5F3'; $Side.BorderThickness='0,0,1,0'
[Windows.Controls.Grid]::SetColumn($Side,0); [void]$Root.Children.Add($Side)
$SideStack=New-Object Windows.Controls.DockPanel; $SideStack.Margin='17,22,17,18'; $Side.Child=$SideStack
$Brand=New-Object Windows.Controls.StackPanel; [Windows.Controls.DockPanel]::SetDock($Brand,'Top'); [void]$SideStack.Children.Add($Brand)
[void]$Brand.Children.Add((New-Text 'TraceX' 30 '#1769D2' $true))
$sub=New-Text 'SCREENSHARE TOOLKIT' 9 '#7B91AC' $true; $sub.Margin='2,2,0,25'; [void]$Brand.Children.Add($sub)
$NavTitle=New-Text 'LIBRARY' 10 '#8296AF' $true; $NavTitle.Margin='4,0,0,9'; [void]$SideStack.Children.Add($NavTitle)
$Nav=New-Object Windows.Controls.StackPanel; [void]$SideStack.Children.Add($Nav)
$SideBottom=New-Object Windows.Controls.StackPanel; [Windows.Controls.DockPanel]::SetDock($SideBottom,'Bottom'); [void]$SideStack.Children.Add($SideBottom)
$ready=New-Object Windows.Controls.Border; $ready.Background=New-Brush '#EAF2FF'; $ready.CornerRadius='9'; $ready.Padding='11'; $ready.Margin='0,0,0,10'
$readyStack=New-Object Windows.Controls.StackPanel; [void]$readyStack.Children.Add((New-Text '●  TRACEX READY' 10 '#1769D2' $true)); [void]$readyStack.Children.Add((New-Text 'Files are saved on this PC' 10 '#526B89')); $ready.Child=$readyStack; [void]$SideBottom.Children.Add($ready)
[void]$SideBottom.Children.Add((New-Text 'TraceX • PowerShell Edition' 9 '#8296AF'))

# Main content
$Main=New-Object Windows.Controls.Grid; $Main.Margin='27,23,27,20'; [Windows.Controls.Grid]::SetColumn($Main,1); [void]$Root.Children.Add($Main)
$Main.RowDefinitions.Add((New-Object Windows.Controls.RowDefinition -Property @{Height='Auto'}))
$Main.RowDefinitions.Add((New-Object Windows.Controls.RowDefinition -Property @{Height='Auto'}))
$Main.RowDefinitions.Add((New-Object Windows.Controls.RowDefinition -Property @{Height='*'}))
$Main.RowDefinitions.Add((New-Object Windows.Controls.RowDefinition -Property @{Height='135'}))
$Header=New-Object Windows.Controls.Grid; $Header.Margin='0,0,0,17'; [Windows.Controls.Grid]::SetRow($Header,0); [void]$Main.Children.Add($Header)
$Header.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition -Property @{Width='*'})); $Header.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition -Property @{Width='Auto'}))
$HeaderStack=New-Object Windows.Controls.StackPanel; [void]$Header.Children.Add($HeaderStack)
$PageTitle=New-Text 'All tools' 26 '#172B4D' $true; [void]$HeaderStack.Children.Add($PageTitle)
$PageSubtitle=New-Text 'Browse the tool library. Search, inspect sources and download files.' 12 '#627A98'; $PageSubtitle.Margin='1,4,0,0'; [void]$HeaderStack.Children.Add($PageSubtitle)
$ThemeTag=New-Text 'WHITE  /  BLUE' 10 '#1769D2' $true; $ThemeTag.Margin='18,8,0,0'; [Windows.Controls.Grid]::SetColumn($ThemeTag,1); [void]$Header.Children.Add($ThemeTag)

$SearchRow=New-Object Windows.Controls.DockPanel; $SearchRow.LastChildFill=$true; $SearchRow.Margin='0,0,0,13'; [Windows.Controls.Grid]::SetRow($SearchRow,1); [void]$Main.Children.Add($SearchRow)
$ClearButton=New-Button 'Clear' '#E5EFFB' '#315477'; [Windows.Controls.DockPanel]::SetDock($ClearButton,'Right'); [void]$SearchRow.Children.Add($ClearButton)
$SearchBox=New-Object Windows.Controls.TextBox; $SearchBox.Height=38; $SearchBox.Padding='11,8'; $SearchBox.FontSize=13; $SearchBox.Background=New-Brush '#FFFFFF'; $SearchBox.Foreground=New-Brush '#172B4D'; $SearchBox.BorderBrush=New-Brush '#C9D9EC'; $SearchBox.BorderThickness='1'; $SearchBox.VerticalContentAlignment='Center'; $SearchBox.Margin='0,0,9,0'; [void]$SearchRow.Children.Add($SearchBox)

$CardsBorder=New-Object Windows.Controls.Border; $CardsBorder.Background=New-Brush '#FFFFFF'; $CardsBorder.BorderBrush=New-Brush '#D9E5F3'; $CardsBorder.BorderThickness='1'; $CardsBorder.CornerRadius='11'; $CardsBorder.Padding='11'; [Windows.Controls.Grid]::SetRow($CardsBorder,2); [void]$Main.Children.Add($CardsBorder)
$Scroll=New-Object Windows.Controls.ScrollViewer; $Scroll.VerticalScrollBarVisibility='Auto'; $CardsBorder.Child=$Scroll
$CardsPanel=New-Object Windows.Controls.WrapPanel; $Scroll.Content=$CardsPanel
$LogBorder=New-Object Windows.Controls.Border; $LogBorder.Background=New-Brush '#EAF2FC'; $LogBorder.BorderBrush=New-Brush '#D4E1F0'; $LogBorder.BorderThickness='1'; $LogBorder.CornerRadius='9'; $LogBorder.Padding='11'; $LogBorder.Margin='0,12,0,0'; [Windows.Controls.Grid]::SetRow($LogBorder,3); [void]$Main.Children.Add($LogBorder)
$LogStack=New-Object Windows.Controls.DockPanel; $LogBorder.Child=$LogStack
$LogTitle=New-Text 'ACTIVITY' 9 '#7188A4' $true; [Windows.Controls.DockPanel]::SetDock($LogTitle,'Top'); [void]$LogStack.Children.Add($LogTitle)
$LogBox=New-Object Windows.Controls.TextBox; $LogBox.IsReadOnly=$true; $LogBox.AcceptsReturn=$true; $LogBox.TextWrapping='Wrap'; $LogBox.BorderThickness='0'; $LogBox.Background=New-Brush '#EAF2FC'; $LogBox.Foreground=New-Brush '#315477'; $LogBox.FontFamily='Consolas'; $LogBox.FontSize=10; $LogBox.VerticalScrollBarVisibility='Auto'; $LogBox.Margin='0,5,0,0'; [void]$LogStack.Children.Add($LogBox)

$script:CurrentCategory='All'; $script:VisibleTools=@(); $script:Busy=$false
function Write-TraceLog([string]$Message) {
    $LogBox.AppendText("[$(Get-Date -Format 'HH:mm:ss')] $Message`r`n")
    $LogBox.ScrollToEnd()
}
function Get-ReleaseAsset([string]$ReleaseUrl) {
    if ($ReleaseUrl -notmatch '^https://github\.com/([^/]+)/([^/]+)/releases/latest') { throw 'Invalid GitHub release URL.' }
    $owner=$Matches[1]; $repo=$Matches[2]
    $release=Invoke-RestMethod -Uri "https://api.github.com/repos/$owner/$repo/releases/latest" -Headers @{'User-Agent'='TraceX'} -TimeoutSec 25
    $assets=@($release.assets | Where-Object { $_.name -match '(?i)\.(exe|zip|jar|msi)$' })
    if (-not $assets) { throw 'No EXE, ZIP, JAR or MSI asset was found in the latest release.' }
    $asset=$assets | Sort-Object @{Expression={ if($_.name -match '(?i)win.*(x64|64)|x64.*win'){0}elseif($_.name -match '(?i)win'){1}elseif($_.name -match '(?i)\.exe$'){2}else{3} }} | Select-Object -First 1
    return [pscustomobject]@{Url=$asset.browser_download_url;Name=$asset.name}
}
function Download-Tool([object]$Tool) {
    if ($script:Busy) { return }
    if ($Tool.Type -eq 'Script') { [void][System.Windows.MessageBox]::Show("This is a PowerShell script. TraceX will only open its source page; it will not download or execute remote scripts.`n`n$($Tool.Url)",'TraceX - Safe source', 'OK','Information'); return }
    if ($Tool.Type -eq 'Link') { [void][System.Windows.MessageBox]::Show("This item is a project page, not a direct download. Use the Source button to view it.`n`n$($Tool.Url)",'TraceX - Source page','OK','Information'); return }
    $confirm=[System.Windows.MessageBox]::Show("Download $($Tool.Name) to:`n$InstallDir`n`nThe file will NOT be opened or executed automatically.",'Confirm download','YesNo','Question')
    if ($confirm -ne 'Yes') { return }
    $script:Busy=$true
    try {
        $url=$Tool.Url; $fileName=$null
        if ($Tool.Type -eq 'GitHub') { $asset=Get-ReleaseAsset $url; $url=$asset.Url; $fileName=$asset.Name }
        else { $fileName=[Uri]::UnescapeDataString(($url -split '/')[-1].Split('?')[0]) }
        if ($url -notmatch '^https://') { throw 'Only HTTPS downloads are allowed.' }
        if ($fileName -notmatch '(?i)\.(exe|zip|jar|msi)$') { throw 'This entry does not point to a supported file download.' }
        $folder=Join-Path (Join-Path $InstallDir $Tool.Category) $Tool.Name
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        $path=Join-Path $folder $fileName
        Invoke-WebRequest -Uri $url -OutFile $path -UseBasicParsing -Headers @{'User-Agent'='TraceX'} -TimeoutSec 180
        Write-TraceLog "Downloaded $($Tool.Name) -> $path"
        [void][System.Windows.MessageBox]::Show("Download complete:`n$path`n`nTraceX did not run the file.",'TraceX - Download complete','OK','Information')
    } catch {
        Write-TraceLog "ERROR $($Tool.Name): $($_.Exception.Message)"
        [void][System.Windows.MessageBox]::Show($_.Exception.Message,'TraceX - Download error','OK','Error')
    } finally { $script:Busy=$false }
}
function Open-ToolSource([object]$Tool) {
    try { Start-Process -FilePath $Tool.Url; Write-TraceLog "Opened source page for $($Tool.Name)" }
    catch { Write-TraceLog "Could not open source for $($Tool.Name): $($_.Exception.Message)" }
}
function New-ToolCard([object]$Tool) {
    $card=New-Object Windows.Controls.Border; $card.Width=300; $card.MinHeight=145; $card.Margin='6'; $card.Padding='13'; $card.CornerRadius='9'; $card.Background=New-Brush '#FFFFFF'; $card.BorderBrush=New-Brush '#D9E5F3'; $card.BorderThickness='1'
    $stack=New-Object Windows.Controls.StackPanel; $card.Child=$stack
    $head=New-Object Windows.Controls.DockPanel
    $name=New-Text $Tool.Name 14 '#172B4D' $true; $name.TextTrimming='CharacterEllipsis'; [Windows.Controls.DockPanel]::SetDock($name,'Left'); [void]$head.Children.Add($name)
    $type=New-Text $Tool.Type.ToUpperInvariant() 8 '#1769D2' $true; $type.Margin='7,4,0,0'; [Windows.Controls.DockPanel]::SetDock($type,'Right'); [void]$head.Children.Add($type); [void]$stack.Children.Add($head)
    $desc=New-Text $Tool.Description 10 '#627A98'; $desc.Margin='0,9,0,11'; $desc.MinHeight=32; [void]$stack.Children.Add($desc)
    $buttons=New-Object Windows.Controls.StackPanel; $buttons.Orientation='Horizontal'
    $actionText=if($Tool.Type -in @('Script','Link')){'View source'}else{'Download'}
    $action=New-Button $actionText
    $captured=$Tool
    if ($Tool.Type -in @('Script','Link')) { $action.Add_Click({ Open-ToolSource $captured }.GetNewClosure()) }
    else { $action.Add_Click({ Download-Tool $captured }.GetNewClosure()) }
    [void]$buttons.Children.Add($action)
    $source=New-Button 'Source' '#E5EFFB' '#315477'; $source.Add_Click({ Open-ToolSource $captured }.GetNewClosure()); [void]$buttons.Children.Add($source)
    [void]$stack.Children.Add($buttons)
    $card.Add_MouseEnter({ param($sender,$e) $sender.BorderBrush=New-Brush '#83B5EA'; $sender.Background=New-Brush '#F8FBFF' })
    $card.Add_MouseLeave({ param($sender,$e) $sender.BorderBrush=New-Brush '#D9E5F3'; $sender.Background=New-Brush '#FFFFFF' })
    return $card
}
function Render-Cards {
    $CardsPanel.Children.Clear()
    $query=$SearchBox.Text.Trim().ToLowerInvariant()
    $items=@($Tools | Where-Object { ($script:CurrentCategory -eq 'All' -or $_.Category -eq $script:CurrentCategory) -and ([string]::IsNullOrWhiteSpace($query) -or (($_.Name+' '+$_.Description+' '+$_.Category).ToLowerInvariant().Contains($query))) })
    $script:VisibleTools=$items
    foreach($tool in $items) { [void]$CardsPanel.Children.Add((New-ToolCard $tool)) }
    if ($items.Count -eq 0) { [void]$CardsPanel.Children.Add((New-Text 'No tools match your search.' 13 '#627A98')) }
    $script:CountLabel="$($items.Count) tools"
    Write-TraceLog "Showing $($items.Count) tools in $script:CurrentCategory"
}
function Set-Category([string]$Category) {
    $script:CurrentCategory=$Category
    $PageTitle.Text=if($Category -eq 'All'){'All tools'}else{$Category}
    $PageSubtitle.Text=if($Category -eq 'All'){'Browse the complete TraceX tool library.'}{"Browse $Category tools. Downloads are saved locally."}
    Render-Cards
}
foreach($category in $Categories) {
    $caption=if($category -eq 'All'){'▦   All tools'}else{"   $category"}
    $navButton=New-Button $caption '#FFFFFF' '#36516F'; $navButton.HorizontalContentAlignment='Left'; $navButton.Width=185; $navButton.Margin='0,2,0,3'; $navButton.Tag=$category
    $selectedCategory=$category
    $navButton.Add_Click({ param($sender,$e) Set-Category $selectedCategory }.GetNewClosure())
    [void]$Nav.Children.Add($navButton)
}
$ClearButton.Add_Click({$SearchBox.Clear()})
$SearchBox.Add_TextChanged({Render-Cards})
$Window.Add_ContentRendered({ Write-TraceLog "TraceX ready. $($Tools.Count) catalogue entries loaded."; Write-TraceLog "Download folder: $InstallDir"; Render-Cards })
Set-Category 'All'
[void]$Window.ShowDialog()
