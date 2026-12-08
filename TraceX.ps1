# TraceX - All-in-One
# One self-contained Windows PowerShell file: UI, categories, catalogue and launcher.
# Requires Windows 10/11 and Windows PowerShell 5.1 (built into Windows).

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
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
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

# Main window
$form=New-Object System.Windows.Forms.Form
$form.Text='TraceX'; $form.StartPosition='CenterScreen'; $form.Size=New-Object System.Drawing.Size(1180,780)
$form.MinimumSize=New-Object System.Drawing.Size(1000,680); $form.BackColor=$C.Bg; $form.ForeColor=$C.White
$form.Font=New-Object System.Drawing.Font('Segoe UI',9)
$sidebar=New-Object System.Windows.Forms.Panel; $sidebar.Dock='Left'; $sidebar.Width=225; $sidebar.BackColor=$C.Side
$form.Controls.Add($sidebar)
$brand=New-Label 'TraceX' 28 $C.BlueHover $true; $brand.Location=New-Object System.Drawing.Point(22,22); $sidebar.Controls.Add($brand)
$tag=New-Label 'SCREENSHARE FORENSICS' 8 $C.Muted $true; $tag.Location=New-Object System.Drawing.Point(24,62); $sidebar.Controls.Add($tag)
$navTitle=New-Label 'LIBRARY' 8 $C.Muted $true; $navTitle.Location=New-Object System.Drawing.Point(24,112); $sidebar.Controls.Add($navTitle)
$navY=145
foreach($cat in $Categories){
    $btn=New-Object System.Windows.Forms.Button; $btn.Text=$cat; $btn.Tag=$cat; $btn.Location=New-Object System.Drawing.Point(14,$navY); $btn.Size=New-Object System.Drawing.Size(195,37)
    $btn.FlatStyle='Flat'; $btn.FlatAppearance.BorderSize=0; $btn.TextAlign='MiddleLeft'; $btn.Padding=New-Object System.Windows.Forms.Padding(12,0,0,0)
    $btn.BackColor=$C.Side; $btn.ForeColor=$C.White; $btn.Font=New-Object System.Drawing.Font('Segoe UI',9)
    $btn.Cursor=[System.Windows.Forms.Cursors]::Hand
    $btn.Add_MouseEnter({param($sender,$e) $sender.BackColor=[System.Drawing.Color]::FromArgb(23,56,92)}.GetNewClosure())
    $btn.Add_MouseLeave({param($sender,$e) $sender.BackColor=$C.Side}.GetNewClosure())
    $btn.Add_Click({param($sender,$e) Show-Category ([string]$sender.Tag)}.GetNewClosure())
    $sidebar.Controls.Add($btn); $navY+=42
}
$aboutBtn=New-Object System.Windows.Forms.Button; $aboutBtn.Text='About TraceX'; $aboutBtn.Location=New-Object System.Drawing.Point(14,($form.ClientSize.Height-75)); $aboutBtn.Anchor='Left,Bottom'; $aboutBtn.Size=New-Object System.Drawing.Size(195,36)
$aboutBtn.FlatStyle='Flat'; $aboutBtn.FlatAppearance.BorderSize=0; $aboutBtn.BackColor=$C.Side; $aboutBtn.ForeColor=$C.Muted
$aboutBtn.Add_Click({[void][System.Windows.Forms.MessageBox]::Show('TraceX its a ss tool to chatch cheaters','About TraceX','OK','Information')})
$sidebar.Controls.Add($aboutBtn)

$main=New-Object System.Windows.Forms.Panel; $main.Dock='Fill'; $main.Padding=New-Object System.Windows.Forms.Padding(28,24,28,18); $main.BackColor=$C.Bg
$form.Controls.Add($main)
$sidebar.BringToFront()
$heading=New-Label 'Orbdiff' 25 $C.White $true; $heading.Location=New-Object System.Drawing.Point(28,22); $main.Controls.Add($heading)
$sub=New-Label 'Select a tool to download and launch it locally.' 9 $C.Muted; $sub.Location=New-Object System.Drawing.Point(30,60); $main.Controls.Add($sub)
$search=New-Object System.Windows.Forms.TextBox; $search.Location=New-Object System.Drawing.Point(30,92); $search.Size=New-Object System.Drawing.Size(340,30); $search.Font=New-Object System.Drawing.Font('Segoe UI',10); $search.BackColor=$C.Card; $search.ForeColor=$C.White; $search.BorderStyle='FixedSingle'; $search.Text='Search tools...'
$search.Add_GotFocus({param($sender,$e) if($sender.Text -eq 'Search tools...'){$sender.Text=''}})
$search.Add_LostFocus({param($sender,$e) if([string]::IsNullOrWhiteSpace($sender.Text)){$sender.Text='Search tools...'}})
$search.Add_TextChanged({if($script:CurrentCategory){Show-Category $script:CurrentCategory}})
$main.Controls.Add($search)
$count=New-Label '' 9 $C.Green $true; $count.Location=New-Object System.Drawing.Point(390,100); $main.Controls.Add($count)
$list=New-Object System.Windows.Forms.FlowLayoutPanel; $list.Location=New-Object System.Drawing.Point(28,140); $list.Size=New-Object System.Drawing.Size(880,530); $list.Anchor='Top,Bottom,Left,Right'; $list.AutoScroll=$true; $list.WrapContents=$true; $list.FlowDirection='LeftToRight'; $list.BackColor=$C.Bg
$main.Controls.Add($list)
$script:StatusLabel=New-Label 'Ready • TraceX tool library loaded' 9 $C.Green; $script:StatusLabel.Location=New-Object System.Drawing.Point(30,690); $script:StatusLabel.Anchor='Left,Bottom'; $main.Controls.Add($script:StatusLabel)

function Show-Category([string]$category){
    $script:CurrentCategory=$category; $heading.Text=$category
    $list.SuspendLayout(); $list.Controls.Clear(); $script:ToolCards=@()
    $query=$search.Text.Trim()
    $items=@($ToolData | Where-Object {$_.Category -eq $category -and ($query -eq '' -or $query -eq 'Search tools...' -or $_.Name -like "*$query*" -or $_.Desc -like "*$query*")})
    foreach($tool in $items){
        $card=New-Object System.Windows.Forms.Panel; $card.Size=New-Object System.Drawing.Size(405,112); $card.Margin=New-Object System.Windows.Forms.Padding(0,0,14,13); $card.BackColor=$C.Card
        $name=New-Label $tool.Name 11 $C.White $true; $name.Location=New-Object System.Drawing.Point(14,12); $card.Controls.Add($name)
        $desc=New-Object System.Windows.Forms.Label; $desc.Text=$tool.Desc; $desc.Location=New-Object System.Drawing.Point(14,39); $desc.Size=New-Object System.Drawing.Size(375,32); $desc.ForeColor=$C.Muted; $desc.BackColor=[System.Drawing.Color]::Transparent; $desc.Font=New-Object System.Drawing.Font('Segoe UI',8); $desc.AutoEllipsis=$true; $card.Controls.Add($desc)
        $run=New-Button 'Download / Run' 128; $run.Location=New-Object System.Drawing.Point(14,73); $selected=$tool; $run.Add_Click({Invoke-TraceXTool $selected}.GetNewClosure()); $card.Controls.Add($run)
        $folderBtn=New-Object System.Windows.Forms.Button; $folderBtn.Text='Open folder'; $folderBtn.Location=New-Object System.Drawing.Point(152,73); $folderBtn.Size=New-Object System.Drawing.Size(92,38); $folderBtn.FlatStyle='Flat'; $folderBtn.FlatAppearance.BorderColor=$C.Blue; $folderBtn.BackColor=$C.Card; $folderBtn.ForeColor=$C.Muted; $folderBtn.Cursor='Hand'; $folderBtn.Tag=$tool
        $folderBtn.Add_Click({param($sender,$e) $f=Get-ToolFolder $sender.Tag; New-Item -ItemType Directory -Path $f -Force | Out-Null; Start-Process explorer.exe -ArgumentList @($f)}.GetNewClosure()); $card.Controls.Add($folderBtn)
        $list.Controls.Add($card); $script:ToolCards += $card
    }
    $count.Text="$($items.Count) tools in this category"
    $sub.Text='Click Download / Run to fetch the official release and start it locally. GitHub pages are never used as a substitute for the program.'
    $list.ResumeLayout()
}

$form.Add_Shown({Show-Category 'Orbdiff'})
[void]$form.ShowDialog()


# TraceX is a local launcher. Tool downloads are stored in:
# %LOCALAPPDATA%\TraceX\Tools
# Remote PowerShell scripts are downloaded for review and are never auto-executed.
