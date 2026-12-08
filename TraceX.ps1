# TraceX - forensic utility launcher
# PowerShell 5.1 / Windows 10-11. Downloads official release assets and runs local apps.
# Remote PowerShell scripts are intentionally not executed by this launcher.

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -lt 5) { throw 'TraceX requires Windows PowerShell 5.1 or newer.' }
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    $self = $PSCommandPath
    if ($self) { Start-Process powershell.exe -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-STA','-File',('"{0}"' -f $self)); exit }
    throw 'Start TraceX in an STA PowerShell window.'
}
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml, System.IO.Compression.FileSystem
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
    [pscustomobject]@{ Name=$p[0]; Description=$p[1]; Category=$p[2]; Type=$p[3]; Url=$p[4] }
}
$Categories = @('All','Orbdiff','Spokwn','Tonynoh','Praiselily','Others','Zimmerman','NirSoft','Dependencies')

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Width="1440" Height="900" MinWidth="1120" MinHeight="720"
        WindowStartupLocation="CenterScreen" Background="#F3F8FF" Foreground="#102A43"
        FontFamily="Segoe UI" WindowStyle="SingleBorderWindow" AllowsTransparency="False">
  <Window.Resources>
    <SolidColorBrush x:Key="Accent" Color="#1677D2"/>
    <Style x:Key="NavButton" TargetType="Button">
      <Setter Property="Height" Value="42"/><Setter Property="Margin" Value="0,3"/>
      <Setter Property="Padding" Value="14,0"/><Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Foreground" Value="#45627F"/><Setter Property="Background" Value="Transparent"/>
      <Setter Property="BorderThickness" Value="0"/><Setter Property="FontSize" Value="13"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="bg" Background="{TemplateBinding Background}" CornerRadius="8"><ContentPresenter Margin="{TemplateBinding Padding}" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bg" Property="Background" Value="#E6F1FF"/><Setter Property="Foreground" Value="#FFFFFF"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter TargetName="bg" Property="Opacity" Value="0.7"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="ActionButton" TargetType="Button">
      <Setter Property="Height" Value="36"/><Setter Property="Padding" Value="14,0"/><Setter Property="Foreground" Value="White"/>
      <Setter Property="Background" Value="#176FC1"/><Setter Property="BorderBrush" Value="#1677D2"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FontSize" Value="12"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="7"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" Margin="{TemplateBinding Padding}"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="Background" Value="#2D8FE0"/><Setter TargetName="bd" Property="BorderBrush" Value="#8BC5F5"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter TargetName="bd" Property="Opacity" Value="0.68"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Grid>
    <Grid.RowDefinitions><RowDefinition Height="42"/><RowDefinition Height="*"/></Grid.RowDefinitions>
    <Border Grid.Row="0" Background="#E7F1FF" BorderBrush="#C5D9F0" BorderThickness="0,0,0,1">
      <Grid Margin="18,0"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center"><TextBlock x:Name="BrandMark" Text="X" Foreground="#1677D2" FontSize="19" FontWeight="ExtraBold" RenderTransformOrigin="0.5,0.5"><TextBlock.RenderTransform><RotateTransform Angle="0"/></TextBlock.RenderTransform></TextBlock><TextBlock Text="  TraceX" Foreground="#102A43" FontSize="14" FontWeight="Bold"/><TextBlock Text="  /  FORENSICS TOOLKIT" Foreground="#6388A9" FontSize="10" VerticalAlignment="Center" Margin="8,2,0,0"/></StackPanel>
        <StackPanel Grid.Column="1" Orientation="Horizontal"><Button x:Name="MinBtn" Content="—" Width="42" Background="Transparent" Foreground="#8EABC6" BorderThickness="0"/><Button x:Name="CloseBtn" Content="✕" Width="42" Background="Transparent" Foreground="#8EABC6" BorderThickness="0"/></StackPanel>
      </Grid>
    </Border>
    <Grid Grid.Row="1"><Grid.ColumnDefinitions><ColumnDefinition Width="226"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
      <Border Background="#FFFFFF" BorderBrush="#C9DCF2" BorderThickness="0,0,1,0">
        <Grid Margin="17,22,17,18"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <StackPanel><TextBlock Text="TraceX" FontSize="30" FontWeight="Bold" Foreground="#1677D2"/><TextBlock Text="SCREENSHARE FORENSICS" FontSize="9" Foreground="#64809D" Margin="2,2,0,0"/></StackPanel>
          <TextBlock Grid.Row="1" Text="LIBRARY" FontSize="10" FontWeight="Bold" Foreground="#64809D" Margin="5,30,0,10"/>
          <StackPanel x:Name="NavPanel" Grid.Row="2"/>
          <StackPanel Grid.Row="3"><Border Background="#102A43" CornerRadius="10" Padding="12" Margin="0,0,0,10"><StackPanel><TextBlock Text="● READY" Foreground="#1677D2" FontSize="10" FontWeight="Bold"/><TextBlock Text="Downloads stay on this PC" Foreground="#587795" FontSize="10" Margin="0,5,0,0"/></StackPanel></Border><TextBlock Text="TraceX • Community toolkit" Foreground="#64809D" FontSize="9"/></StackPanel>
        </Grid>
      </Border>
      <Grid Grid.Column="1" Margin="28,24,28,22"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="142"/></Grid.RowDefinitions>
        <Grid Grid.Row="0" Margin="0,0,0,18"><StackPanel><TextBlock x:Name="PageTitle" Text="All tools" FontSize="27" FontWeight="Bold"/><TextBlock x:Name="PageSub" Text="Browse, download and launch trusted local forensic utilities." Foreground="#587795" FontSize="12" Margin="0,5,0,0"/></StackPanel><Border HorizontalAlignment="Right" VerticalAlignment="Top" Background="#102A43" BorderBrush="#BBD2EC" BorderThickness="1" CornerRadius="16" Padding="12,7"><TextBlock Text="TRACEX  /  LOCAL" Foreground="#1677D2" FontSize="10" FontWeight="Bold"/></Border></Grid>
        <Grid Grid.Row="1" Margin="0,0,0,15"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><Border Background="#F0F6FF" BorderBrush="#C5D9F0" BorderThickness="1" CornerRadius="8" Padding="12,0"><Grid><Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="⌕" Foreground="#1677D2" FontSize="20" VerticalAlignment="Center" Margin="0,0,8,0"/><TextBox x:Name="SearchBox" Grid.Column="1" Background="Transparent" Foreground="#102A43" CaretBrush="#1677D2" BorderThickness="0" FontSize="13" Height="40" VerticalContentAlignment="Center"/></Grid></Border><Button x:Name="DownloadAllBtn" Grid.Column="1" Content="Download visible" Style="{StaticResource ActionButton}" Margin="10,0,0,0"/><Button x:Name="ClearSearchBtn" Grid.Column="2" Content="Clear" Height="36" Padding="14,0" Background="#F0F6FF" Foreground="#45627F" BorderBrush="#C5D9F0" Margin="8,0,0,0"/></Grid>
        <Border Grid.Row="2" Background="#FFFFFF" BorderBrush="#C9DCF2" BorderThickness="1" CornerRadius="12" Padding="14"><ScrollViewer VerticalScrollBarVisibility="Auto"><WrapPanel x:Name="CardsPanel"/></ScrollViewer></Border>
        <Border Grid.Row="3" Background="#EAF2FC" BorderBrush="#C9DCF2" BorderThickness="1" CornerRadius="10" Padding="13" Margin="0,14,0,0"><Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Text="ACTIVITY CONSOLE" Foreground="#64809D" FontSize="9" FontWeight="Bold"/><TextBlock x:Name="CountText" Grid.Column="1" Text="87 tools" Foreground="#64809D" FontSize="9"/><TextBox x:Name="LogBox" Grid.Row="1" Grid.ColumnSpan="2" Background="Transparent" Foreground="#245F9B" FontFamily="Consolas" FontSize="10" BorderThickness="0" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" Margin="0,7,0,0"/></Grid></Border>
      </Grid>
    </Grid>
  </Grid>
</Window>
"@
$reader = New-Object System.Xml.XmlNodeReader $xaml
$Window = [Windows.Markup.XamlReader]::Load($reader)
$script:CurrentCategory = 'All'
$script:VisibleTools = @()
$script:CardButtons = @()
$script:Busy = $false
$NavPanel = $Window.FindName('NavPanel'); $CardsPanel = $Window.FindName('CardsPanel'); $SearchBox = $Window.FindName('SearchBox'); $LogBox = $Window.FindName('LogBox')
$PageTitle = $Window.FindName('PageTitle'); $PageSub = $Window.FindName('PageSub'); $CountText = $Window.FindName('CountText')
function Write-TraceLog([string]$Message) { $stamp = Get-Date -Format 'HH:mm:ss'; $LogBox.AppendText("[$stamp] $Message`r`n"); $LogBox.ScrollToEnd() }
function Set-TraceStatus([string]$Category) { $script:CurrentCategory=$Category; $PageTitle.Text=if($Category -eq 'All'){'All tools'}else{$Category}; $PageSub.Text=if($Category -eq 'All'){'Browse the TraceX tool library.'}{"Browse $Category tools. Downloads are saved locally."}; Render-Cards }
function New-Card([object]$Tool,[int]$Index) {
    $card = New-Object Windows.Controls.Border
    $card.Width=330; $card.Height=142; $card.Margin='7'; $card.Padding='15'; $card.CornerRadius='10'
    $card.Background=[Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(255,255,255))
    $card.BorderBrush=[Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(197,217,240)); $card.BorderThickness='1'
    $stack=New-Object Windows.Controls.StackPanel
    $top=New-Object Windows.Controls.DockPanel
    $name=New-Object Windows.Controls.TextBlock; $name.Text=$Tool.Name; $name.FontSize=14; $name.FontWeight='SemiBold'; $name.Foreground='#102A43'; $name.TextTrimming='CharacterEllipsis'; [Windows.Controls.DockPanel]::SetDock($name,'Left'); [void]$top.Children.Add($name)
    $tag=New-Object Windows.Controls.TextBlock; $tag.Text=$Tool.Type.ToUpperInvariant(); $tag.FontSize=8; $tag.Foreground='#1677D2'; $tag.Margin='8,3,0,0'; $tag.HorizontalAlignment='Right'; [void]$top.Children.Add($tag); [void]$stack.Children.Add($top)
    $desc=New-Object Windows.Controls.TextBlock; $desc.Text=$Tool.Description; $desc.Foreground='#587795'; $desc.FontSize=10; $desc.TextWrapping='Wrap'; $desc.Height=34; $desc.Margin='0,8,0,8'; [void]$stack.Children.Add($desc)
    $bottom=New-Object Windows.Controls.DockPanel
    $button=New-Object Windows.Controls.Button; $button.Content=if($Tool.Type -eq 'Script'){'Not included'}elseif($Tool.Type -eq 'Link'){'Source info'}elseif($Tool.Category -eq 'Dependencies'){'Download'}else{'Download / Run'}; $button.Style=$Window.FindResource('ActionButton'); $button.Width=116; $button.HorizontalAlignment='Left'; $button.Tag=$Tool
    $button.Add_Click({ param($sender,$eventArgs) Invoke-ToolAction -Tool $sender.Tag })
    [void]$bottom.Children.Add($button)
    $state=New-Object Windows.Controls.TextBlock; $state.Text=if($Tool.Type -eq 'Script'){'Remote script disabled'}elseif($Tool.Type -eq 'Link'){'Website-only listing'}else{'Ready to download'}; $state.Foreground='#64809D'; $state.FontSize=9; $state.VerticalAlignment='Center'; $state.Margin='10,0,0,0'; [void]$bottom.Children.Add($state)
    [void]$stack.Children.Add($bottom); $card.Child=$stack
    $card.Opacity=0
    $card.Add_MouseEnter({param($sender,$e) $sender.BorderBrush='#1677D2'; $sender.Background='#E6F1FF'})
    $card.Add_MouseLeave({param($sender,$e) $sender.BorderBrush='#BBD2EC'; $sender.Background='#FFFFFF'})
    $card.Add_Loaded(({param($sender,$e) $a=New-Object Windows.Media.Animation.DoubleAnimation(0,1,[TimeSpan]::FromMilliseconds(230)); $a.BeginTime=[TimeSpan]::FromMilliseconds([Math]::Min(500,$Index*18)); $sender.BeginAnimation([Windows.UIElement]::OpacityProperty,$a)}.GetNewClosure()))
    return $card
}
function Render-Cards {
    $CardsPanel.Children.Clear(); $q=$SearchBox.Text.Trim().ToLowerInvariant()
    $list=@($Tools | Where-Object { ($script:CurrentCategory -eq 'All' -or $_.Category -eq $script:CurrentCategory) -and ([string]::IsNullOrWhiteSpace($q) -or ($_.Name+' '+$_.Description+' '+$_.Category).ToLowerInvariant().Contains($q)) })
    $script:VisibleTools=$list; $CountText.Text="$($list.Count) tools"; $i=0
    foreach($t in $list){ [void]$CardsPanel.Children.Add((New-Card $t $i)); $i++ }
    if($list.Count -eq 0){ $empty=New-Object Windows.Controls.TextBlock; $empty.Text='No tools match your search.'; $empty.Foreground='#587795'; $empty.Margin='20'; [void]$CardsPanel.Children.Add($empty) }
}
function Get-ReleaseAsset([string]$ReleaseUrl) {
    if($ReleaseUrl -notmatch '^https://github\.com/([^/]+)/([^/]+)/releases/latest'){ throw 'Invalid GitHub release URL.' }
    $owner=$Matches[1]; $repo=$Matches[2]
    $release=Invoke-RestMethod -Uri "https://api.github.com/repos/$owner/$repo/releases/latest" -Headers @{'User-Agent'='TraceX'} -TimeoutSec 25
    $assets=@($release.assets | Where-Object { $_.name -match '\.(exe|zip|jar|msi)$' })
    if(-not $assets){ throw 'No downloadable EXE, ZIP, JAR or MSI asset in the latest release.' }
    $asset=$assets | Sort-Object @{Expression={if($_.name -match '(?i)win.*(x64|64)|x64.*win'){0}elseif($_.name -match '(?i)win'){1}elseif($_.name -match '(?i)\.exe$'){2}else{3}}} | Select-Object -First 1
    return [pscustomobject]@{Url=$asset.browser_download_url;Name=$asset.name}
}
function Download-And-Launch([object]$Tool) {
    if($script:Busy){return}; $script:Busy=$true
    try {
        $url=$Tool.Url; $fileName=$null
        if($Tool.Type -eq 'GitHub') { Write-TraceLog "Checking latest release: $($Tool.Name)"; $asset=Get-ReleaseAsset $url; $url=$asset.Url; $fileName=$asset.Name }
        else { $fileName=[Uri]::UnescapeDataString(($url -split '/')[-1].Split('?')[0]) }
        if($url -notmatch '^https://'){throw 'Only HTTPS downloads are allowed.'}
        if($fileName -notmatch '\.(exe|zip|jar|msi)$'){throw 'The source does not provide a supported downloadable file.'}
        $dir=Join-Path (Join-Path $InstallDir $Tool.Category) $Tool.Name; New-Item -ItemType Directory -Path $dir -Force | Out-Null
        $path=Join-Path $dir $fileName
        if(-not(Test-Path -LiteralPath $path)){ Write-TraceLog "Downloading $fileName"; Invoke-WebRequest -Uri $url -OutFile $path -UseBasicParsing -Headers @{'User-Agent'='TraceX'} -TimeoutSec 180 }
        else { Write-TraceLog "Using cached file: $fileName" }
        if($fileName -match '\.zip$') {
            $extract=Join-Path $dir 'app'; New-Item -ItemType Directory -Path $extract -Force | Out-Null
            Expand-Archive -LiteralPath $path -DestinationPath $extract -Force
            $exe=Get-ChildItem -LiteralPath $extract -Recurse -File -Filter '*.exe' | Where-Object {$_.Name -notmatch '(?i)unins|setup|install|vc_redist|runtime'} | Select-Object -First 1
            if($Tool.Category -eq 'Dependencies'){Write-TraceLog "Downloaded dependency package: $fileName (not installed automatically)."; return}
            if($exe){ Start-Process -FilePath $exe.FullName -WorkingDirectory $exe.DirectoryName; Write-TraceLog "Launched $($exe.Name)" }
            else { Write-TraceLog "Extracted $fileName; no obvious application executable was found." }
        } elseif($fileName -match '\.jar$') {
            $java=Get-Command javaw.exe -ErrorAction SilentlyContinue; if(-not $java){$java=Get-Command java.exe -ErrorAction SilentlyContinue}; if(-not $java){throw 'Java was not found. Install Java, then click again.'}
            Start-Process -FilePath $java.Source -ArgumentList @('-jar',('"'+$path+'"')) -WorkingDirectory $dir; Write-TraceLog "Launched $fileName"
        } elseif($fileName -match '\.msi$') { Write-TraceLog "Downloaded installer $fileName. It was not started automatically." }
        elseif($Tool.Category -eq 'Dependencies'){Write-TraceLog "Downloaded dependency installer $fileName. It was not started automatically."}
        else { Start-Process -FilePath $path -WorkingDirectory $dir; Write-TraceLog "Launched $fileName" }
    } catch { Write-TraceLog "ERROR - $($Tool.Name): $($_.Exception.Message)"; [System.Windows.MessageBox]::Show($_.Exception.Message,'TraceX - Download error',[System.Windows.MessageBoxButton]::OK,[System.Windows.MessageBoxImage]::Error) | Out-Null }
    finally {$script:Busy=$false}
}
function Invoke-ToolAction([object]$Tool) {
    if($Tool.Type -eq 'Script'){ [System.Windows.MessageBox]::Show("This entry is a remote PowerShell script. TraceX does not download-and-execute remote scripts. Use the source only after reviewing it.",'TraceX - Script blocked',[System.Windows.MessageBoxButton]::OK,[System.Windows.MessageBoxImage]::Information) | Out-Null; Write-TraceLog "Blocked remote script entry: $($Tool.Name)"; return }
    if($Tool.Type -eq 'Link'){ [System.Windows.MessageBox]::Show("This entry points to a project website rather than a direct program download:`n$($Tool.Url)",'TraceX - Website listing',[System.Windows.MessageBoxButton]::OK,[System.Windows.MessageBoxImage]::Information) | Out-Null; Write-TraceLog "Website-only item: $($Tool.Name)"; return }
    Download-And-Launch $Tool
}
foreach($cat in $Categories){
    $btn=New-Object Windows.Controls.Button; $btn.Content=if($cat -eq 'All'){'▦   All tools'}else{"   $cat"}; $btn.Style=$Window.FindResource('NavButton'); $btn.Tag=$cat
    $btn.Add_Click({param($s,$e) Set-TraceStatus $s.Tag}); [void]$NavPanel.Children.Add($btn)
}
$aboutBtn=New-Object Windows.Controls.Button; $aboutBtn.Content='ⓘ   About TraceX'; $aboutBtn.Style=$Window.FindResource('NavButton'); $aboutBtn.Margin='0,18,0,3'; $aboutBtn.Add_Click({[System.Windows.MessageBox]::Show('TraceX its a ss tool to chatch cheaters','About TraceX',[System.Windows.MessageBoxButton]::OK,[System.Windows.MessageBoxImage]::Information) | Out-Null}); [void]$NavPanel.Children.Add($aboutBtn)
$Window.FindName('CloseBtn').Add_Click({$Window.Close()}); $Window.FindName('MinBtn').Add_Click({$Window.WindowState='Minimized'})
$Window.FindName('ClearSearchBtn').Add_Click({$SearchBox.Clear()})
$SearchBox.Add_TextChanged({Render-Cards})
$Window.FindName('DownloadAllBtn').Add_Click({ if($script:Busy){return}; $items=@($script:VisibleTools | Where-Object {$_.Type -in @('GitHub','Web') -and $_.Category -ne 'Dependencies'}); if($items.Count -eq 0){Write-TraceLog 'No downloadable items in this view.';return}; $answer=[System.Windows.MessageBox]::Show("Download $($items.Count) visible tools? Each tool comes from its listed project/maintainer. Applications will not be run in bulk.",'TraceX - Download confirmation',[System.Windows.MessageBoxButton]::YesNo,[System.Windows.MessageBoxImage]::Question); if($answer -ne 'Yes'){return}; foreach($t in $items){ try { $url=$t.Url; $name=$null; if($t.Type -eq 'GitHub'){$a=Get-ReleaseAsset $url;$url=$a.Url;$name=$a.Name}else{$name=[Uri]::UnescapeDataString(($url -split '/')[-1].Split('?')[0])}; if($name -notmatch '\.(exe|zip|jar|msi)$'){continue};$d=Join-Path (Join-Path $InstallDir $t.Category) $t.Name;New-Item -ItemType Directory -Path $d -Force|Out-Null;$f=Join-Path $d $name;if(-not(Test-Path $f)){Invoke-WebRequest -Uri $url -OutFile $f -UseBasicParsing -Headers @{'User-Agent'='TraceX'} -TimeoutSec 180};Write-TraceLog "Downloaded $($t.Name)" } catch {Write-TraceLog "FAILED $($t.Name): $($_.Exception.Message)"} } })

$brandMark = $Window.FindName('BrandMark')
$brandSpin = New-Object Windows.Media.Animation.DoubleAnimation(0,360,[TimeSpan]::FromSeconds(7))
$brandSpin.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever
$brandMark.RenderTransform.BeginAnimation([Windows.Media.RotateTransform]::AngleProperty,$brandSpin)

$Window.Add_ContentRendered({ $Window.Opacity=0; $anim=New-Object Windows.Media.Animation.DoubleAnimation(0,1,[TimeSpan]::FromMilliseconds(380)); $Window.BeginAnimation([Windows.UIElement]::OpacityProperty,$anim); Write-TraceLog "TraceX ready. $($Tools.Count) catalogue entries loaded."; Write-TraceLog "Tools folder: $InstallDir"; Render-Cards })
Set-TraceStatus 'All'
[void]$Window.ShowDialog()
