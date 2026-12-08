# TraceX - All-in-One
# One self-contained Windows PowerShell file: UI, categories, catalogue and launcher.
# Requires Windows 10/11 and Windows PowerShell 5.1 (built into Windows).

# Load WinForms before any MessageBox calls, including the STA fallback.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# WinForms needs STA. If started from PowerShell 7/MTA, relaunch in Windows PowerShell 5.1 STA.
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    $winPS = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if (-not (Test-Path -LiteralPath $winPS)) {
        [System.Windows.Forms.MessageBox]::Show('Windows PowerShell 5.1 was not found.','TraceX','OK','Error') | Out-Null
        exit 1
    }
    $quotedScript = '"' + $PSCommandPath + '"'
    Start-Process -FilePath $winPS -ArgumentList "-NoProfile -ExecutionPolicy Bypass -STA -File $quotedScript"
    exit
}

$ErrorActionPreference = 'Stop'
[System.Windows.Forms.Application]::EnableVisualStyles()
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$InstallDir = Join-Path $env:LOCALAPPDATA 'TraceX\Tools'
New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null

$ToolData = @(
    # ORBDIFF
    @{Name='PrefetchView';Desc='Parses Windows Prefetch artefacts';Category='Orbdiff';Repo='Orbdiff/PrefetchView'},
    @{Name='BAMReveal';Desc='Parses BAM forensic artefacts';Category='Orbdiff';Repo='Orbdiff/BAMReveal'},
    @{Name='StringsParser';Desc='Strings, YARA and signature analysis';Category='Orbdiff';Repo='Orbdiff/StringsParser'},
    @{Name='Fileless';Desc='Reviews PowerShell event logs and memory artefacts';Category='Orbdiff';Repo='Orbdiff/Fileless'},
    @{Name='DPS-Analyzer';Desc='Analyzes DPS memory artefacts';Category='Orbdiff';Repo='Orbdiff/DPS-Analyzer'},
    @{Name='UserAssistView';Desc='Parses UserAssist registry artefacts';Category='Orbdiff';Repo='Orbdiff/UserAssistView'},
    @{Name='JournalParser';Desc='Parses NTFS USN Journal entries';Category='Orbdiff';Repo='Orbdiff/JournalParser'},
    @{Name='InjGen';Desc='Reviews JNI/JVMTI memory-injection indicators';Category='Orbdiff';Repo='Orbdiff/InjGen'},
    @{Name='USBDetector';Desc='Reviews USB device history';Category='Orbdiff';Repo='Orbdiff/USBDetector'},
    @{Name='PFTrace';Desc='Analyzes Rundll32 and Regsvr32 Prefetch artefacts';Category='Orbdiff';Repo='Orbdiff/PFTrace'},
    @{Name='CheckDeletedUSN';Desc='Compares USN timestamps with boot time';Category='Orbdiff';Repo='Orbdiff/CheckDeletedUSN'},
    @{Name='JARParser';Desc='Parses JAR-related Prefetch artefacts';Category='Orbdiff';Repo='Orbdiff/JARParser'},
    @{Name='MFT-HardLink';Desc='Reviews hard-link entries in the MFT';Category='Orbdiff';Url='https://github.com/Orbdiff/MFT-HardLink/releases/download/v1.2/HardLink.exe'},
    @{Name='AmcacheParser (Orbdiff)';Desc='Parses Amcache execution records';Category='Orbdiff';Url='https://github.com/Orbdiff/AmcacheParser/releases/download/v1.0/AmcacheParser.exe'},
    # SPOKWN
    @{Name='BAM-parser';Desc='Parses BAM execution history';Category='Spokwn';Repo='spokwn/BAM-parser'},
    @{Name='PathsParser';Desc='Reviews executable paths and signatures';Category='Spokwn';Repo='spokwn/PathsParser'},
    @{Name='JournalTrace';Desc='Traces file activity through the USN journal';Category='Spokwn';Repo='spokwn/JournalTrace'},
    @{Name='KernelLiveDumpTool';Desc='Captures a live kernel memory dump';Category='Spokwn';Repo='spokwn/KernelLiveDumpTool'},
    @{Name='BamDeletedKeys';Desc='Reviews deleted BAM registry keys';Category='Spokwn';Repo='spokwn/BamDeletedKeys'},
    @{Name='Espouken Tool';Desc='Screenshare forensic toolkit';Category='Spokwn';Repo='spokwn/Tool'},
    @{Name='pcasvc-executed';Desc='Parses PCA service execution records';Category='Spokwn';Repo='spokwn/pcasvc-executed'},
    @{Name='process-parser';Desc='Parses process execution artefacts';Category='Spokwn';Repo='spokwn/process-parser'},
    @{Name='prefetch-parser';Desc='Parses Windows Prefetch files';Category='Spokwn';Repo='spokwn/prefetch-parser'},
    @{Name='ActivitiesCache';Desc='Reviews ActivitiesCache execution history';Category='Spokwn';Repo='spokwn/ActivitiesCache-execution'},
    # TON Y NOH
    @{Name='MeowDoomsdayFucker';Desc='Checks for known Doomsday client artefacts';Category='Tonynoh';Repo='MeowTonynoh/MeowDoomsdayFucker'},
    @{Name='MeowModAnalyzer';Desc='Analyzes Minecraft mod files';Category='Tonynoh';ScriptUrl='https://raw.githubusercontent.com/MeowTonynoh/MeowModAnalyzer/main/MeowModAnalyzer.ps1'},
    @{Name='MeowResolver';Desc='Resolves obfuscated strings in binaries';Category='Tonynoh';Repo='MeowTonynoh/MeowResolver'},
    @{Name='MeowNovowareFucker';Desc='Checks for known Novoware client artefacts';Category='Tonynoh';Repo='MeowTonynoh/MeowNovowareFucker'},
    @{Name='MeowImportsChecker';Desc='Checks PE imports for suspicious DLLs';Category='Tonynoh';Repo='MeowTonynoh/MeowImportsChecker'},
    @{Name='MeowClientsFucker';Desc='Checks for known cheat-client artefacts';Category='Tonynoh';Repo='MeowTonynoh/MeowClientFucker'},
    # PRAISELILY (non-admin, non-security-modifying scripts only)
    @{Name='AltDetector';Desc='Reviews local Minecraft and Discord account artefacts';Category='Praiselily';Url='https://github.com/praiselily/AltDetector/releases/latest/download/AltDetector.exe'},
    @{Name='CommonDirectories';Desc='Lists files in common review directories';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/CommonDirectories.ps1'},
    @{Name='DoomsdayFinder';Desc='Checks for Doomsday client artefacts';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/DoomsdayFinder.ps1'},
    @{Name='HarddiskConverter';Desc='Converts device paths to drive-letter paths';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/HarddiskConverter.ps1'},
    @{Name='SchedulesV2';Desc='Reviews scheduled tasks and signatures';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/SchedulesV2.ps1'},
    @{Name='SignedScheduledTasks';Desc='Reviews unsigned and suspicious scheduled tasks';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Signed-Scheduled-Tasks'},
    @{Name='ShellSearch';Desc='Searches PowerShell event logs';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/ShellSearch.ps1'},
    @{Name='PraiseLily Services';Desc='Lists and reviews Windows services';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Services.ps1'},
    # OTHERS
    @{Name='ComputerActivityView';Desc='Timeline of computer activity events';Category='Others';Url='https://www.nirsoft.net/utils/computer_activity_view.html'},
    @{Name='AmcacheParser';Desc='Parses Amcache with YARA and signatures';Category='Others';Url='https://download.ericzimmermanstools.com/net/AmcacheParser.zip'},
    @{Name='SystemInformer';Desc='Advanced process and kernel inspector';Category='Others';Url='https://www.systeminformer.com/canary'},
    @{Name='DIE-engine';Desc='Identifies file type, packer and compiler';Category='Others';Url='https://github.com/horsicq/DIE-engine/releases/download/3.10/die_win64_portable_3.10_x64.zip'},
    @{Name='RegistryScanner';Desc='Reviews registry entries';Category='Others';Url='https://github.com/Inkenal/RegistryScanner/releases/download/main/RegistryScanner.exe'},
    @{Name='VigilsTaskParser';Desc='Parses scheduled-task information';Category='Others';Url='https://github.com/Inkenal/TaskParser/releases/download/main/VigilsTaskParser.exe'},
    @{Name='MarsPixelDumpAnalyzer';Desc='Analyzes memory dumps';Category='Others';Url='https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases/download/Dev/MarsPixelDumpAnalyzer.exe'},
    @{Name='Storm Fuser Finder';Desc='Reviews Fuser-related artefacts';Category='Others';Url='https://github.com/Sorted1/StormSS-Fuser-Finder/releases/download/Main/Storm.Fuser.Finder.zip'},
    @{Name='Recaf';Desc='Java bytecode editor and decompiler';Category='Others';Url='https://github.com/Col-E/Recaf/releases/download/2.21.14/recaf-2.21.14-J8-jar-with-dependencies.jar'},
    @{Name='MSC Event Viewer';Desc='Windows event-log viewer';Category='Others';Url='https://github.com/piespeas/MSC-Event-Viewer/releases/download/BETA/Event.Viewer.MSC.exe'},
    @{Name='DQRKIS-FUCKER';Desc='Checks for known DQRKIS artefacts';Category='Others';ScriptUrl='https://raw.githubusercontent.com/cheesecatlol/DQRKIS-FUCKER/refs/heads/main/DqrkisFucker.ps1'},
    @{Name='Jarabel';Desc='Locates and reviews JAR files';Category='Others';Repo='nay-cat/Jarabel'},
    @{Name='Luyten';Desc='Java decompiler GUI';Category='Others';Repo='deathmarine/Luyten'},
    @{Name='VMAware';Desc='Virtual-machine detection project';Category='Others';Repo='NotRequiem/VMAware'},
    @{Name='Velociraptor';Desc='Endpoint DFIR and threat-hunting project';Category='Others';Repo='Velocidex/velociraptor'},
    @{Name='NTFS Parser';Desc='NTFS forensic parser';Category='Others';Repo='thewhiteninja/ntfstool'},
    @{Name='Hayabusa';Desc='Windows event-log timeline generator';Category='Others';Url='https://github.com/Yamato-Security/hayabusa/releases/download/v4.1.0/hayabusa-4.1.0-win-x64.zip'},
    @{Name='Everything';Desc='Instant filename search for Windows';Category='Others';Url='https://www.voidtools.com/downloads/'},
    @{Name='HxD';Desc='Hex editor';Category='Others';Url='https://mh-nexus.de/en/hxd/'},
    # ERIC ZIMMERMAN
    @{Name='bstrings';Desc='Searches strings with regex and YARA';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/bstrings.zip'},
    @{Name='JLECmd';Desc='Parses Jump List files';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/JLECmd.zip'},
    @{Name='JumpListExplorer';Desc='GUI explorer for Jump List artefacts';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/JumpListExplorer.zip'},
    @{Name='MFTECmd';Desc='Parses MFT, USN Journal and LogFile';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/MFTECmd.zip'},
    @{Name='PECmd';Desc='Parses Windows Prefetch files';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/PECmd.zip'},
    @{Name='RecentFileCacheParser';Desc='Parses RecentFileCache artefacts';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/RecentFileCacheParser.zip'},
    @{Name='RegistryExplorer';Desc='GUI explorer for registry hives';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/RegistryExplorer.zip'},
    @{Name='ShellBagsExplorer';Desc='GUI explorer for ShellBags artefacts';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/ShellBagsExplorer.zip'},
    @{Name='SrumECmd';Desc='Parses SRUM database';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/SrumECmd.zip'},
    @{Name='TimelineExplorer';Desc='GUI viewer for CSV timelines';Category='Zimmerman';Url='https://download.ericzimmermanstools.com/net/TimelineExplorer.zip'},
    # NIRSOFT
    @{Name='FullEventLogView';Desc='Views Windows event-log entries';Category='NirSoft';Url='https://www.nirsoft.net/utils/fulleventlogview.zip'},
    @{Name='NetworkUsageView';Desc='Shows network usage per process';Category='NirSoft';Url='https://www.nirsoft.net/utils/networkusageview.zip'},
    @{Name='BrowserDownloadsView';Desc='Reviews browser download history';Category='NirSoft';Url='https://www.nirsoft.net/utils/browserdownloadsview.zip'},
    @{Name='AlternateStreamView';Desc='Reviews NTFS alternate data streams';Category='NirSoft';Url='https://www.nirsoft.net/utils/alternatestreamview.zip'},
    @{Name='USBDeview';Desc='Lists USB devices connected to Windows';Category='NirSoft';Url='https://www.nirsoft.net/utils/usbdeview.zip'},
    @{Name='OpenSaveFilesView';Desc='Shows files opened or saved via dialogs';Category='NirSoft';Url='https://www.nirsoft.net/utils/opensavefilesview.zip'},
    @{Name='ExecutedProgramsList';Desc='Lists programs run from Windows';Category='NirSoft';Url='https://www.nirsoft.net/utils/executedprogramslist.zip'},
    @{Name='TaskSchedulerView';Desc='Views scheduled tasks and history';Category='NirSoft';Url='https://www.nirsoft.net/utils/taskschedulerview.zip'},
    @{Name='JumpListsView';Desc='Views Jump List recent and frequent files';Category='NirSoft';Url='https://www.nirsoft.net/utils/jumplistsview.zip'},
    @{Name='WinPrefetchView';Desc='Views Windows Prefetch details';Category='NirSoft';Url='https://www.nirsoft.net/utils/winprefetchview.zip'},
    @{Name='RegScanner';Desc='Scans registry values and patterns';Category='NirSoft';Url='https://www.nirsoft.net/utils/regscanner.zip'},
    @{Name='ShellBagsView';Desc='Views ShellBags folder-access history';Category='NirSoft';Url='https://www.nirsoft.net/utils/shellbagsview.zip'},
    @{Name='LastActivityView';Desc='Timeline of recent user and system actions';Category='NirSoft';Url='https://www.nirsoft.net/utils/lastactivityview.zip'},
    # DEPENDENCIES
    @{Name='NET Desktop Runtime 9';Desc='Microsoft .NET 9 Desktop runtime installer';Category='Dependencies';Url='https://builds.dotnet.microsoft.com/dotnet/WindowsDesktop/9.0.22/windowsdesktop-runtime-9.0.22-win-x64.exe'},
    @{Name='NET Desktop Runtime 10';Desc='Microsoft .NET 10 Desktop runtime installer';Category='Dependencies';Url='https://builds.dotnet.microsoft.com/dotnet/WindowsDesktop/10.0.14/windowsdesktop-runtime-10.0.14-win-x64.exe'},
    @{Name='Visual C++ Redistributable';Desc='Microsoft Visual C++ x64 runtime';Category='Dependencies';Url='https://aka.ms/vs/17/release/vc_redist.x64.exe'},
    @{Name='Collector';Desc='Downloads the Praiselily screenshare toolkit';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Collector.ps1';ReviewOnly=$true;Note='Review script before running; the original description mentions Defender exclusions.'},
    @{Name='IHateScreensharing';Desc='Praiselily screenshare review script';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/IHateScreensharing.ps1';ReviewOnly=$true},
    @{Name='Service-Enabler';Desc='Reviews and re-enables selected Windows services';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Service-Enabler.ps1';ReviewOnly=$true},
    @{Name='Spokwn-Collect';Desc='Spokwn tool collection helper';Category='Praiselily';ScriptUrl='https://raw.githubusercontent.com/praiselily/lilith-ps/refs/heads/main/Spokwn-Collect.ps1';ReviewOnly=$true}
)

# Original Cheesy categories, retained in TraceX.
$Categories = @('Orbdiff','Spokwn','Tonynoh','Praiselily','Others','Zimmerman','NirSoft','Dependencies')
$script:CurrentCategory = 'Orbdiff'
$script:CurrentPage = 'Tools'
$script:ToolCards = @()

$C = @{
    Bg = [System.Drawing.Color]::FromArgb(7,17,31)
    Side = [System.Drawing.Color]::FromArgb(11,26,45)
    Card = [System.Drawing.Color]::FromArgb(16,36,59)
    Card2 = [System.Drawing.Color]::FromArgb(15,32,53)
    Blue = [System.Drawing.Color]::FromArgb(22,134,232)
    BlueHover = [System.Drawing.Color]::FromArgb(67,174,255)
    White = [System.Drawing.Color]::FromArgb(244,248,255)
    Muted = [System.Drawing.Color]::FromArgb(157,185,216)
    Green = [System.Drawing.Color]::FromArgb(102,215,176)
}
function New-Label($text,$size,$color,$bold=$false) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Font = New-Object System.Drawing.Font('Segoe UI',[single]$size, $(if($bold){[System.Drawing.FontStyle]::Bold}else{[System.Drawing.FontStyle]::Regular}))
    $l.ForeColor = $color; $l.BackColor = [System.Drawing.Color]::Transparent
    $l.AutoSize = $true
    return $l
}
function New-Button($text,$width=150) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.Width=$width; $b.Height=38; $b.FlatStyle='Flat'; $b.FlatAppearance.BorderSize=0
    $b.BackColor=$C.Blue; $b.ForeColor=[System.Drawing.Color]::White
    $b.Font=New-Object System.Drawing.Font('Segoe UI',9,[System.Drawing.FontStyle]::Bold)
    $b.Cursor=[System.Windows.Forms.Cursors]::Hand
    $b.Add_MouseEnter({ param($sender,$e) if($sender.Enabled){$sender.BackColor=$C.BlueHover} }.GetNewClosure())
    $b.Add_MouseLeave({ param($sender,$e) if($sender.Enabled){$sender.BackColor=$C.Blue} }.GetNewClosure())
    return $b
}
function Set-Status([string]$message) {
    if($script:StatusLabel){ $script:StatusLabel.Text=$message; $script:StatusLabel.Refresh() }
}
function Get-ToolFolder($tool) {
    $safe = ($tool.Name -replace '[^A-Za-z0-9._ -]','_')
    $cat = ($tool.Category -replace '[^A-Za-z0-9._ -]','_')
    return (Join-Path (Join-Path $InstallDir $cat) $safe)
}
function Resolve-Download($tool) {
    if($tool.ScriptUrl){
        $uri=[Uri]$tool.ScriptUrl
        return [pscustomobject]@{Url=$tool.ScriptUrl;Name=[IO.Path]::GetFileName($uri.AbsolutePath);Kind='Script'}
    }
    if($tool.Repo){
        $parts=$tool.Repo.Split('/')
        if($parts.Count -ne 2){ throw 'Invalid GitHub repository entry.' }
        $api="https://api.github.com/repos/$($parts[0])/$($parts[1])/releases/latest"
        $release=Invoke-RestMethod -Uri $api -Headers @{ 'User-Agent'='TraceX'; 'Accept'='application/vnd.github+json' } -TimeoutSec 30
        $assets=@($release.assets | Where-Object { $_.name -match '\.(exe|zip|jar|msi|7z)$' })
        if($assets.Count -eq 0){ throw 'This repository has no downloadable Windows release asset. No GitHub page will be opened.' }
        $asset=$assets | Sort-Object @{Expression={if($_.name -match 'win|windows|x64|win64|amd64'){0}else{1}}},@{Expression={if($_.name -match '\.exe$'){0}else{1}}} | Select-Object -First 1
        return [pscustomobject]@{Url=$asset.browser_download_url;Name=$asset.name;Kind='Binary'}
    }
    if($tool.Url){
        $u=[Uri]$tool.Url
        $leaf=[IO.Path]::GetFileName($u.AbsolutePath)
        if($leaf -match '\.(exe|zip|jar|msi|7z)$'){
            return [pscustomobject]@{Url=$tool.Url;Name=$leaf;Kind='Binary'}
        }
        return [pscustomobject]@{Url=$tool.Url;Name='';Kind='Website'}
    }
    throw 'No source URL is configured for this tool.'
}
function Find-LaunchFile([string]$folder,[string]$toolName) {
    $files=@(Get-ChildItem -LiteralPath $folder -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in '.exe','.jar' })
    if($files.Count -eq 0){ return $null }
    $key=($toolName -replace '[^A-Za-z0-9]','')
    $sorted=$files | Sort-Object @{Expression={if(($_.BaseName -replace '[^A-Za-z0-9]','').Contains($key)){0}else{1}}},@{Expression={if($_.Extension -eq '.exe'){0}else{1}}},FullName
    return ($sorted | Select-Object -First 1)
}
function Start-InPowerShell([string]$path,[string]$workingDir) {
    $escaped=$path.Replace("'","''")
    if([IO.Path]::GetExtension($path) -eq '.jar'){
        $cmd="if (-not (Get-Command java -ErrorAction SilentlyContinue)) { Write-Host 'Java is not installed.' -ForegroundColor Red } else { & java -jar '$escaped' }"
    } else {
        $cmd="& '$escaped'"
    }
    Start-Process -FilePath 'powershell.exe' -WorkingDirectory $workingDir -ArgumentList @('-NoExit','-NoProfile','-Command',$cmd) | Out-Null
}
function Invoke-TraceXTool($tool) {
    $folder=Get-ToolFolder $tool
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    try {
        Set-Status "Checking source for $($tool.Name)..."
        $asset=Resolve-Download $tool
        if($asset.Kind -eq 'Website'){
            if($tool.Url -match '^https://github\.com/'){
                throw 'This entry only has a GitHub information page, not a downloadable program. TraceX will not open GitHub instead of the tool.'
            }
            [void][System.Windows.Forms.MessageBox]::Show("This entry has no direct installer. TraceX will open the publisher's information/download page.",'TraceX - website entry','OK','Information')
            Start-Process -FilePath $tool.Url
            Set-Status "Opened publisher page for $($tool.Name)."
            return
        }
        $dest=Join-Path $folder $asset.Name
        if(-not (Test-Path -LiteralPath $dest)){
            Set-Status "Downloading $($tool.Name)..."
            Invoke-WebRequest -Uri $asset.Url -OutFile $dest -UseBasicParsing -Headers @{ 'User-Agent'='TraceX' } -TimeoutSec 180
        } else { Set-Status "$($tool.Name) is already downloaded." }
        if($asset.Kind -eq 'Script'){
            $answer=[System.Windows.Forms.MessageBox]::Show("The PowerShell file has been downloaded but will NOT be run automatically.`r`n`r`nOpen it in Notepad to review first?`r`n`r`n$dest",'TraceX - script review','YesNo','Warning')
            if($answer -eq 'Yes'){ Start-Process -FilePath 'notepad.exe' -ArgumentList @($dest) }
            Set-Status "Downloaded script for review: $($tool.Name)"
            return
        }
        if($dest -match '\.(zip|7z)$'){
            if($dest -match '\.7z$'){ throw 'This archive is .7z. Install 7-Zip and extract it manually from the tool folder.' }
            Set-Status "Extracting $($tool.Name)..."
            Expand-Archive -LiteralPath $dest -DestinationPath $folder -Force
            $launch=Find-LaunchFile $folder $tool.Name
            if(-not $launch){
                Start-Process -FilePath 'explorer.exe' -ArgumentList @($folder)
                Set-Status "Extracted $($tool.Name); no EXE/JAR was found, opened its folder."
                return
            }
            $dest=$launch.FullName
        }
        if($dest -match '\.(exe|jar)$'){
            $confirm=[System.Windows.Forms.MessageBox]::Show("Run this third-party program? Only continue if you trust its publisher.`r`n`r`n$dest",'TraceX - confirm launch','YesNo','Warning')
            if($confirm -ne 'Yes'){ Set-Status 'Launch cancelled.'; return }
            Start-InPowerShell -path $dest -workingDir (Split-Path -Parent $dest)
            Set-Status "Started $($tool.Name) in PowerShell."
        } else {
            Set-Status "Downloaded $($tool.Name)."
        }
    } catch {
        $message=$_.Exception.Message
        Set-Status "Error: $message"
        [void][System.Windows.Forms.MessageBox]::Show("Could not open $($tool.Name).`r`n`r`n$message",'TraceX - launch error','OK','Error')
    }
}

# TraceX modern interface - one-file build
# Windows PowerShell 5.1, STA

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:CurrentCategory = 'All tools'
$script:ToolCards = @()
$script:CardAnimations = @()
$script:StatusLabel = $null

$C = @{
    Bg = [Drawing.Color]::FromArgb(7, 13, 25)
    Side = [Drawing.Color]::FromArgb(10, 20, 36)
    Panel = [Drawing.Color]::FromArgb(13, 26, 45)
    Card = [Drawing.Color]::FromArgb(17, 34, 57)
    CardHover = [Drawing.Color]::FromArgb(22, 46, 74)
    Blue = [Drawing.Color]::FromArgb(34, 151, 255)
    BlueHover = [Drawing.Color]::FromArgb(83, 181, 255)
    Cyan = [Drawing.Color]::FromArgb(71, 220, 230)
    White = [Drawing.Color]::FromArgb(240, 246, 255)
    Muted = [Drawing.Color]::FromArgb(145, 169, 199)
    Green = [Drawing.Color]::FromArgb(89, 220, 174)
    Border = [Drawing.Color]::FromArgb(34, 61, 91)
}

function New-TXLabel([string]$Text,[single]$Size,[Drawing.Color]$Color,[bool]$Bold=$false) {
    $l = New-Object Windows.Forms.Label
    $style = if ($Bold) { [Drawing.FontStyle]::Bold } else { [Drawing.FontStyle]::Regular }
    $l.Text = $Text
    $l.Font = New-Object Drawing.Font('Segoe UI',$Size,$style)
    $l.ForeColor = $Color
    $l.BackColor = [Drawing.Color]::Transparent
    $l.AutoSize = $true
    return $l
}
function New-TXButton([string]$Text,[int]$Width=150) {
    $b = New-Object Windows.Forms.Button
    $b.Text=$Text; $b.Size=New-Object Drawing.Size($Width,38)
    $b.FlatStyle='Flat'; $b.FlatAppearance.BorderSize=0
    $b.BackColor=$C.Blue; $b.ForeColor=$C.White
    $b.Font=New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold)
    $b.Cursor=[Windows.Forms.Cursors]::Hand
    $b.Add_MouseEnter({param($s,$e) $s.Tag='hover'; $s.BackColor=$C.BlueHover}.GetNewClosure())
    $b.Add_MouseLeave({param($s,$e) $s.Tag=$null; $s.BackColor=$C.Blue}.GetNewClosure())
    return $b
}
function Set-TXStatus([string]$Message) {
    if ($script:StatusLabel) { $script:StatusLabel.Text=$Message; $script:StatusLabel.Refresh() }
}

# Keep the original catalogue and download/launch routines above this UI block.

# Main window
$form = New-Object Windows.Forms.Form
$form.Text='TraceX | Screenshare Forensics'
$form.StartPosition='CenterScreen'
$form.Size=New-Object Drawing.Size(1440,900)
$form.MinimumSize=New-Object Drawing.Size(1080,700)
$form.BackColor=$C.Bg
$form.ForeColor=$C.White
$form.Font=New-Object Drawing.Font('Segoe UI',9)
$form.Opacity=0

# Fixed sidebar + manually positioned content avoids the old overlapping/docked layout.
$sidebar=New-Object Windows.Forms.Panel
$sidebar.Location=New-Object Drawing.Point(0,0)
$sidebar.Size=New-Object Drawing.Size(264,$form.ClientSize.Height)
$sidebar.Anchor='Top,Bottom,Left'
$sidebar.BackColor=$C.Side
$form.Controls.Add($sidebar)

$brand=New-TXLabel 'TraceX' 30 $C.Blue $true
$brand.Location=New-Object Drawing.Point(24,22)
$sidebar.Controls.Add($brand)
$brandSub=New-TXLabel 'SCREENSHARE FORENSICS' 8 $C.Muted $true
$brandSub.Location=New-Object Drawing.Point(27,68)
$sidebar.Controls.Add($brandSub)
$sideLine=New-Object Windows.Forms.Panel
$sideLine.Location=New-Object Drawing.Point(22,100); $sideLine.Size=New-Object Drawing.Size(202,1); $sideLine.BackColor=$C.Border
$sidebar.Controls.Add($sideLine)
$navCaption=New-TXLabel 'LIBRARY' 8 $C.Muted $true
$navCaption.Location=New-Object Drawing.Point(25,122)
$sidebar.Controls.Add($navCaption)

$navItems=@('All tools') + $Categories
$script:NavButtons=@()
$navY=151
foreach($cat in $navItems){
    $nb=New-Object Windows.Forms.Button
    $nb.Text='   '+$cat; $nb.Tag=$cat
    $nb.Location=New-Object Drawing.Point(13,$navY)
    $nb.Size=New-Object Drawing.Size(220,39)
    $nb.FlatStyle='Flat'; $nb.FlatAppearance.BorderSize=0
    $nb.TextAlign='MiddleLeft'; $nb.Font=New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold)
    $nb.BackColor=$C.Side; $nb.ForeColor=$C.Muted; $nb.Cursor=[Windows.Forms.Cursors]::Hand
    $nb.Add_MouseEnter({param($sender,$e) if($sender.Tag -ne $script:CurrentCategory){$sender.BackColor=$C.CardHover;$sender.ForeColor=$C.White}}.GetNewClosure())
    $nb.Add_MouseLeave({param($sender,$e) if($sender.Tag -ne $script:CurrentCategory){$sender.BackColor=$C.Side;$sender.ForeColor=$C.Muted}}.GetNewClosure())
    $nb.Add_Click({param($sender,$e) Show-Category ([string]$sender.Tag)}.GetNewClosure())
    $sidebar.Controls.Add($nb); $script:NavButtons += $nb; $navY+=44
}
$aboutBtn=New-Object Windows.Forms.Button
$aboutBtn.Text='ⓘ   About TraceX'; $aboutBtn.Location=New-Object Drawing.Point(13,0)
$aboutBtn.Size=New-Object Drawing.Size(220,40); $aboutBtn.Anchor='Left,Bottom'
$aboutBtn.FlatStyle='Flat'; $aboutBtn.FlatAppearance.BorderSize=0
$aboutBtn.BackColor=$C.Side; $aboutBtn.ForeColor=$C.Muted
$aboutBtn.Font=New-Object Drawing.Font('Segoe UI',9)
$aboutBtn.Add_MouseEnter({$aboutBtn.ForeColor=$C.Cyan}.GetNewClosure())
$aboutBtn.Add_MouseLeave({$aboutBtn.ForeColor=$C.Muted}.GetNewClosure())
$aboutBtn.Add_Click({[void][Windows.Forms.MessageBox]::Show('TraceX its a ss tool to chatch cheaters','About TraceX','OK','Information')}.GetNewClosure())
$sidebar.Controls.Add($aboutBtn)

$main=New-Object Windows.Forms.Panel
$main.Location=New-Object Drawing.Point(264,0)
$main.Size=New-Object Drawing.Size(($form.ClientSize.Width-264),$form.ClientSize.Height)
$main.Anchor='Top,Bottom,Left,Right'
$main.BackColor=$C.Bg
$form.Controls.Add($main)

# Header
$top=New-Object Windows.Forms.Panel
$top.Location=New-Object Drawing.Point(0,0); $top.Size=New-Object Drawing.Size($main.ClientSize.Width,118)
$top.Anchor='Top,Left,Right'; $top.BackColor=$C.Panel
$main.Controls.Add($top)
$eyebrow=New-TXLabel 'TRACE X  /  TOOL LIBRARY' 8 $C.Cyan $true
$eyebrow.Location=New-Object Drawing.Point(40,17); $top.Controls.Add($eyebrow)
$heading=New-TXLabel 'All tools' 25 $C.White $true
$heading.Location=New-Object Drawing.Point(38,38); $top.Controls.Add($heading)
$sub=New-TXLabel 'Browse, download and launch trusted forensic utilities.' 9 $C.Muted
$sub.Location=New-Object Drawing.Point(41,82); $top.Controls.Add($sub)

$search=New-Object Windows.Forms.TextBox
$search.Location=New-Object Drawing.Point(0,0); $search.Size=New-Object Drawing.Size(300,34)
$search.Font=New-Object Drawing.Font('Segoe UI',10)
$search.BackColor=$C.Card; $search.ForeColor=$C.White; $search.BorderStyle='FixedSingle'
$search.Text='Search tools...'
$search.Add_GotFocus({if($search.Text -eq 'Search tools...'){$search.Text=''}}.GetNewClosure())
$search.Add_LostFocus({if([string]::IsNullOrWhiteSpace($search.Text)){$search.Text='Search tools...'}}.GetNewClosure())
$search.Add_TextChanged({if($script:CurrentCategory){Show-Category $script:CurrentCategory}}.GetNewClosure())
$top.Controls.Add($search)
$count=New-TXLabel '' 9 $C.Green $true
$top.Controls.Add($count)

# Small overview strip
$overview=New-Object Windows.Forms.Panel
$overview.Location=New-Object Drawing.Point(40,132); $overview.Size=New-Object Drawing.Size(600,65)
$overview.BackColor=$C.Panel; $overview.Anchor='Top,Left'
$main.Controls.Add($overview)
$toolCount=New-TXLabel ([string]$ToolData.Count) 19 $C.White $true
$toolCount.Location=New-Object Drawing.Point(16,8); $overview.Controls.Add($toolCount)
$toolCountCaption=New-TXLabel 'TOOLS IN LIBRARY' 8 $C.Muted $true
$toolCountCaption.Location=New-Object Drawing.Point(67,17); $overview.Controls.Add($toolCountCaption)
$catCount=New-TXLabel ([string]$Categories.Count) 19 $C.Cyan $true
$catCount.Location=New-Object Drawing.Point(300,8); $overview.Controls.Add($catCount)
$catCaption=New-TXLabel 'CATEGORIES' 8 $C.Muted $true
$catCaption.Location=New-Object Drawing.Point(351,17); $overview.Controls.Add($catCaption)

$list=New-Object Windows.Forms.FlowLayoutPanel
$list.Location=New-Object Drawing.Point(40,214)
$list.Size=New-Object Drawing.Size(($main.ClientSize.Width-80),($main.ClientSize.Height-270))
$list.Anchor='Top,Bottom,Left,Right'
$list.AutoScroll=$true; $list.WrapContents=$true; $list.FlowDirection='LeftToRight'
$list.BackColor=$C.Bg; $list.Padding=New-Object Windows.Forms.Padding(10,8,18,16)
$main.Controls.Add($list)

$footer=New-Object Windows.Forms.Panel
$footer.Location=New-Object Drawing.Point(0,($main.ClientSize.Height-42))
$footer.Size=New-Object Drawing.Size($main.ClientSize.Width,42)
$footer.Anchor='Bottom,Left,Right'; $footer.BackColor=$C.Panel
$main.Controls.Add($footer)
$sidebar.BringToFront()
$script:StatusLabel=New-TXLabel '●  Ready — TraceX library loaded' 8 $C.Green
$script:StatusLabel.Location=New-Object Drawing.Point(29,13); $footer.Controls.Add($script:StatusLabel)
$footerNote=New-TXLabel 'Downloads are saved in  %LOCALAPPDATA%\TraceX\Tools' 8 $C.Muted
$footerNote.Anchor='Right,Top'; $footer.Controls.Add($footerNote)

function Update-TraceXLayout {
    $sidebar.Height=$form.ClientSize.Height
    $main.Location=New-Object Drawing.Point(264,0)
    $main.Size=New-Object Drawing.Size(($form.ClientSize.Width-264),$form.ClientSize.Height)
    $top.Width=$main.ClientSize.Width
    $search.Location=New-Object Drawing.Point(($top.ClientSize.Width-350),42)
    $count.Location=New-Object Drawing.Point(($top.ClientSize.Width-350),82)
    $list.Size=New-Object Drawing.Size(($main.ClientSize.Width-80),($main.ClientSize.Height-270))
    $footer.Location=New-Object Drawing.Point(0,($main.ClientSize.Height-42)); $footer.Width=$main.ClientSize.Width
    $aboutBtn.Location=New-Object Drawing.Point(13,($sidebar.ClientSize.Height-55))
    $footerNote.Location=New-Object Drawing.Point([Math]::Max(300,($footer.ClientSize.Width-410)),13)
}
function Set-ActiveNav([string]$category) {
    foreach($n in $script:NavButtons){
        if($n.Tag -eq $category){$n.BackColor=[Drawing.Color]::FromArgb(20,55,88);$n.ForeColor=$C.Cyan;$n.Font=New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold)}
        else{$n.BackColor=$C.Side;$n.ForeColor=$C.Muted;$n.Font=New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold)}
    }
}
function Show-Category([string]$category) {
    $script:CurrentCategory=$category
    $heading.Text=$category
    Set-ActiveNav $category
    $list.SuspendLayout(); $list.Controls.Clear(); $script:ToolCards=@(); $script:CardAnimations=@()
    $query=$search.Text.Trim()
    $items=@($ToolData | Where-Object {
        ($category -eq 'All tools' -or $_.Category -eq $category) -and
        ($query -eq '' -or $query -eq 'Search tools...' -or $_.Name -like "*$query*" -or $_.Desc -like "*$query*")
    } | Sort-Object Category,Name)
    $availableWidth=[Math]::Max(700,$list.ClientSize.Width-58)
    $columns=[Math]::Max(1,[Math]::Min(3,[Math]::Floor($availableWidth/360)))
    $cardWidth=[Math]::Max(280,[Math]::Floor(($availableWidth-($columns*16))/$columns))
    foreach($tool in $items){
        $card=New-Object Windows.Forms.Panel
        $card.Size=New-Object Drawing.Size($cardWidth,8)
        $card.Margin=New-Object Windows.Forms.Padding(0,0,20,18)
        $card.BackColor=$C.Card
        $card.Tag=$tool
        $card.Add_Paint({param($sender,$e) $pen=New-Object Drawing.Pen($C.Border,1); $e.Graphics.DrawRectangle($pen,0,0,($sender.Width-1),($sender.Height-1)); $pen.Dispose()}.GetNewClosure())
        $card.Add_MouseEnter({param($sender,$e) $sender.BackColor=$C.CardHover}.GetNewClosure())
        $card.Add_MouseLeave({param($sender,$e) $sender.BackColor=$C.Card}.GetNewClosure())
        $categoryTag=New-TXLabel ($tool.Category.ToUpper()) 7 $C.Cyan $true
        $categoryTag.Location=New-Object Drawing.Point(16,12); $card.Controls.Add($categoryTag)
        $name=New-TXLabel $tool.Name 11 $C.White $true
        $name.Location=New-Object Drawing.Point(16,34); $card.Controls.Add($name)
        $desc=New-Object Windows.Forms.Label
        $desc.Text=$tool.Desc; $desc.Location=New-Object Drawing.Point(16,61)
        $desc.Size=New-Object Drawing.Size(($cardWidth-32),34)
        $desc.ForeColor=$C.Muted; $desc.BackColor=[Drawing.Color]::Transparent
        $desc.Font=New-Object Drawing.Font('Segoe UI',8); $desc.AutoEllipsis=$true
        $card.Controls.Add($desc)
        $run=New-TXButton 'Download  /  Launch' 158
        $run.Location=New-Object Drawing.Point(16,96)
        $selected=$tool
        $run.Add_Click({Invoke-TraceXTool $selected}.GetNewClosure())
        $card.Controls.Add($run)
        $list.Controls.Add($card); $script:ToolCards += $card; $script:CardAnimations += @{Control=$card;TargetHeight=142}
    }
    $count.Text=('{0} tools shown' -f $items.Count)
    $sub.Text=if($category -eq 'All tools'){'Search the full library or choose a category from the left.'}else{"Browse $category tools — download and launch from this screen."}
    $list.ResumeLayout()
}

# Responsive card reflow when the window changes size.
$form.Add_Resize({Update-TraceXLayout}.GetNewClosure())
$form.Add_ResizeEnd({Update-TraceXLayout; if($script:CurrentCategory){Show-Category $script:CurrentCategory}}.GetNewClosure())
# Visible animations: window fade-in, staggered expanding cards, pulsing buttons and brand glow.
$anim=New-Object Windows.Forms.Timer; $anim.Interval=16
$script:fade=0; $script:pulse=0; $script:pulseDir=1; $script:animFrame=0
$anim.Add_Tick({
    $script:animFrame++
    if($script:fade -lt 100){$script:fade=[Math]::Min(100,$script:fade+5);$form.Opacity=$script:fade/100.0}
    $script:pulse += 4*$script:pulseDir
    if($script:pulse -ge 36){$script:pulse=36;$script:pulseDir=-1}
    if($script:pulse -le 0){$script:pulse=0;$script:pulseDir=1}
    $brand.ForeColor=[Drawing.Color]::FromArgb(34+$script:pulse,151+[int]($script:pulse*.55),255)
    # Cards visibly unfold in sequence when the page loads or the category changes.
    for($i=0; $i -lt $script:CardAnimations.Count; $i++){
        $entry=$script:CardAnimations[$i]
        if($script:animFrame -ge ($i*2)){
            $ctl=$entry.Control
            if($ctl -and -not $ctl.IsDisposed -and $ctl.Height -lt $entry.TargetHeight){
                $ctl.Height=[Math]::Min($entry.TargetHeight,$ctl.Height+12)
                if($ctl.Height -ge $entry.TargetHeight){$ctl.Refresh()}
            }
        }
    }
    # Soft breathing animation on all primary action buttons.
    $mix=($script:pulse/36.0)
    $r=[int](34+(83-34)*$mix); $g=[int](151+(181-151)*$mix); $b=[int](255)
    foreach($card in $script:ToolCards){
        if($card -and -not $card.IsDisposed){
            foreach($control in $card.Controls){
                if($control -is [Windows.Forms.Button] -and $control.Tag -ne 'hover'){
                    if(-not $control.Focused){$control.BackColor=[Drawing.Color]::FromArgb($r,$g,$b)}
                }
            }
        }
    }
}.GetNewClosure())
$form.Add_Shown({Update-TraceXLayout; Show-Category 'All tools'; $anim.Start()}.GetNewClosure())
$form.Add_FormClosed({$anim.Stop();$anim.Dispose()}.GetNewClosure())
[void]$form.ShowDialog()

# TraceX is a local launcher. Files are stored under %LOCALAPPDATA%\TraceX\Tools.
# PowerShell scripts are downloaded for review and are not auto-executed.
