# TraceX - safe tool catalogue UI (PowerShell WPF)
# Opens project/source pages only. It does not download or execute remote scripts.

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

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
    @{Name='Visual C++ Redistributable';Desc='Microsoft Visual C++ x64 runtime';Category='Dependencies';Url='https://aka.ms/vs/17/release/vc_redist.x64.exe'}
)

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Width="1100" Height="720" MinWidth="900" MinHeight="600"
        WindowStartupLocation="CenterScreen" Background="#07111F"
        Foreground="#F4F8FF" FontFamily="Segoe UI">
  <Window.Resources>
    <Style x:Key="MenuButton" TargetType="Button">
      <Setter Property="Foreground" Value="#BFD8F5"/><Setter Property="Background" Value="Transparent"/>
      <Setter Property="BorderThickness" Value="0"/><Setter Property="Padding" Value="15,13"/>
      <Setter Property="Margin" Value="0,4"/><Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="FontSize" Value="14"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="RenderTransformOrigin" Value="0.5,0.5"/>
      <Setter Property="RenderTransform"><Setter.Value><ScaleTransform ScaleX="1" ScaleY="1"/></Setter.Value></Setter>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="Surface" Background="{TemplateBinding Background}" CornerRadius="10">
          <ContentPresenter Margin="{TemplateBinding Padding}" HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Background" Value="#17385C"/><Setter Property="Foreground" Value="#FFFFFF"/>
            <Trigger.EnterActions><BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetProperty="RenderTransform.(ScaleTransform.ScaleX)" To="1.035" Duration="0:0:0.12"/><DoubleAnimation Storyboard.TargetProperty="RenderTransform.(ScaleTransform.ScaleY)" To="1.035" Duration="0:0:0.12"/></Storyboard></BeginStoryboard></Trigger.EnterActions>
            <Trigger.ExitActions><BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetProperty="RenderTransform.(ScaleTransform.ScaleX)" To="1" Duration="0:0:0.12"/><DoubleAnimation Storyboard.TargetProperty="RenderTransform.(ScaleTransform.ScaleY)" To="1" Duration="0:0:0.12"/></Storyboard></BeginStoryboard></Trigger.ExitActions>
          </Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="Surface" Property="Opacity" Value="0.72"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="ActionButton" TargetType="Button">
      <Setter Property="Background" Value="#1686E8"/><Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderThickness" Value="0"/><Setter Property="Padding" Value="14,8"/>
      <Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="RenderTransformOrigin" Value="0.5,0.5"/>
      <Setter Property="RenderTransform"><Setter.Value><ScaleTransform/></Setter.Value></Setter>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="Surface" Background="{TemplateBinding Background}" CornerRadius="8"><ContentPresenter Margin="{TemplateBinding Padding}" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Background" Value="#43AEFF"/>
            <Trigger.EnterActions><BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetProperty="RenderTransform.(ScaleTransform.ScaleX)" To="1.06" Duration="0:0:0.12"/><DoubleAnimation Storyboard.TargetProperty="RenderTransform.(ScaleTransform.ScaleY)" To="1.06" Duration="0:0:0.12"/></Storyboard></BeginStoryboard></Trigger.EnterActions>
            <Trigger.ExitActions><BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetProperty="RenderTransform.(ScaleTransform.ScaleX)" To="1" Duration="0:0:0.12"/><DoubleAnimation Storyboard.TargetProperty="RenderTransform.(ScaleTransform.ScaleY)" To="1" Duration="0:0:0.12"/></Storyboard></BeginStoryboard></Trigger.ExitActions>
          </Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="Surface" Property="Opacity" Value="0.7"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="235"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Border Grid.Column="0" Background="#0B1A2D" BorderBrush="#183654" BorderThickness="0,0,1,0">
      <Grid Margin="19"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <StackPanel Margin="2,6,0,28"><TextBlock Text="TraceX" FontSize="31" FontWeight="Bold" Foreground="#5AB8FF"/><TextBlock Text="BLUE • WHITE • CUSTOM" FontSize="9" Foreground="#7196BC" Margin="2,3,0,0"/></StackPanel>
        <StackPanel Grid.Row="1"><TextBlock Text="WORKSPACE" FontSize="10" FontWeight="Bold" Foreground="#5C7FA5" Margin="8,0,0,9"/>
          <Button x:Name="NavHome" Content="⌂   Dashboard" Style="{StaticResource MenuButton}"/>
          <Button x:Name="NavTools" Content="▦   Tools" Style="{StaticResource MenuButton}"/>
          <Button x:Name="NavActivity" Content="◷   Activity" Style="{StaticResource MenuButton}"/>
          <TextBlock Text="PREFERENCES" FontSize="10" FontWeight="Bold" Foreground="#5C7FA5" Margin="8,22,0,9"/>
          <Button x:Name="NavSettings" Content="⚙   Settings" Style="{StaticResource MenuButton}"/>
          <Button x:Name="NavAbout" Content="ⓘ   About TraceX" Style="{StaticResource MenuButton}"/>
        </StackPanel>
        <Border Grid.Row="2" Background="#102943" BorderBrush="#1D4267" BorderThickness="1" CornerRadius="11" Padding="12"><StackPanel><TextBlock Text="●  SYSTEM READY" Foreground="#66D7B0" FontSize="10" FontWeight="Bold"/><TextBlock Text="TraceX UI Edition" Foreground="#86A9CC" FontSize="11" Margin="0,5,0,0"/></StackPanel></Border>
      </Grid>
    </Border>
    <Grid Grid.Column="1" Margin="30,26,30,22"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
      <Grid Grid.Row="0" Margin="0,0,0,20"><StackPanel><TextBlock x:Name="HeaderTitle" Text="Dashboard" FontSize="27" FontWeight="SemiBold"/><TextBlock x:Name="HeaderDescription" Text="Your TraceX workspace" Foreground="#83A5C9" Margin="0,5,0,0"/></StackPanel>
        <Border HorizontalAlignment="Right" VerticalAlignment="Top" Background="#10243B" BorderBrush="#20466B" BorderThickness="1" CornerRadius="20" Padding="12,7"><TextBlock Text="TRACEX  /  LOCAL" Foreground="#72C4FF" FontSize="10" FontWeight="Bold"/></Border>
      </Grid>
      <Grid Grid.Row="1">
        <StackPanel x:Name="PageHome"><Border Background="#10243B" BorderBrush="#20476E" BorderThickness="1" CornerRadius="16" Padding="25" Margin="0,0,0,17"><StackPanel><TextBlock Text="WELCOME TO TRACEX" Foreground="#63BFFF" FontSize="11" FontWeight="Bold"/><TextBlock Text="A clean workspace for reviewing system artefacts." FontSize="24" FontWeight="SemiBold" Margin="0,9,0,8"/><TextBlock Text="Browse the complete TraceX tool library: Orbdiff, Spokwn, Tonynoh, Praiselily, Others, Zimmerman, NirSoft and Dependencies." Foreground="#A5C0DD" TextWrapping="Wrap"/></StackPanel></Border>
          <UniformGrid Columns="2" Margin="0,0,0,18"><Border Background="#0F2035" CornerRadius="12" Padding="17" Margin="0,0,9,0"><StackPanel><TextBlock Text="PROJECTS" Foreground="#7398BD" FontSize="10"/><TextBlock x:Name="ProjectCount" Text="35" Foreground="#67D7B1" FontSize="22" Margin="0,5,0,0"/></StackPanel></Border><Border Background="#0F2035" CornerRadius="12" Padding="17" Margin="9,0,0,0"><StackPanel><TextBlock Text="CATEGORIES" Foreground="#7398BD" FontSize="10"/><TextBlock Text="8" FontSize="22" Margin="0,5,0,0"/></StackPanel></Border></UniformGrid>
          <Button x:Name="HomeTools" Content="Browse tools  →" Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/>
        </StackPanel>
        <Grid x:Name="PageTools" Visibility="Collapsed"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <StackPanel Grid.Row="0"><TextBlock Text="Tool library" FontSize="22" FontWeight="SemiBold"/><TextBlock Text="Choose a category. TraceX downloads the selected release from its listed source and opens the tool locally. PowerShell scripts are downloaded first and require confirmation before they run." Foreground="#9DB9D8" Margin="0,5,0,13" TextWrapping="Wrap"/></StackPanel>
          <WrapPanel x:Name="CategoryButtons" Grid.Row="1" Margin="0,0,0,13"/>
          <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Auto"><StackPanel x:Name="ToolList"/></ScrollViewer>
        </Grid>
        <StackPanel x:Name="PageActivity" Visibility="Collapsed"><TextBlock Text="Activity" FontSize="22" FontWeight="SemiBold" Margin="0,0,0,10"/><Border Background="#10243B" CornerRadius="12" Padding="18"><TextBlock Text="TraceX started • Interface loaded • Tool catalogue ready" Foreground="#A5C0DD" TextWrapping="Wrap"/></Border></StackPanel>
        <StackPanel x:Name="PageSettings" Visibility="Collapsed"><TextBlock Text="Settings" FontSize="22" FontWeight="SemiBold" Margin="0,0,0,10"/><Border Background="#10243B" CornerRadius="12" Padding="18"><StackPanel><TextBlock Text="Appearance" FontWeight="SemiBold"/><TextBlock Text="Navy background · Ice white text · TraceX blue accent" Foreground="#9DB9D8" Margin="0,7,0,0"/><TextBlock Text="Animations: enabled on navigation and buttons" Foreground="#65BFFF" Margin="0,14,0,0"/></StackPanel></Border></StackPanel>
        <StackPanel x:Name="PageAbout" Visibility="Collapsed"><TextBlock Text="About TraceX" FontSize="22" FontWeight="SemiBold" Margin="0,0,0,10"/><Border Background="#10243B" CornerRadius="12" Padding="18"><TextBlock Text="TraceX its a ss tool to chatch cheaters" Foreground="#A5C0DD" FontSize="16" TextWrapping="Wrap"/></Border></StackPanel>
      </Grid>
      <TextBlock Grid.Row="2" Text="TraceX  •  Custom Interface" Foreground="#55799F" FontSize="10" HorizontalAlignment="Right" Margin="0,16,0,0"/>
    </Grid>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
try { $window = [Windows.Markup.XamlReader]::Load($reader) }
catch { Write-Host "TraceX could not load: $($_.Exception.Message)" -ForegroundColor Red; throw }
function Find-Control([string]$name) { $window.FindName($name) }
$pages = @{ Dashboard=(Find-Control 'PageHome'); Tools=(Find-Control 'PageTools'); Activity=(Find-Control 'PageActivity'); Settings=(Find-Control 'PageSettings'); About=(Find-Control 'PageAbout') }
$title = Find-Control 'HeaderTitle'; $desc = Find-Control 'HeaderDescription'
function Navigate([string]$name,[string]$subtitle) {
  foreach ($page in $pages.Values) { $page.Visibility='Collapsed' }
  $target=$pages[$name]; $target.Visibility='Visible'; $title.Text=$name; $desc.Text=$subtitle
  $target.Opacity=0; $fade=New-Object Windows.Media.Animation.DoubleAnimation
  $fade.From=0.0; $fade.To=1.0; $fade.Duration=[TimeSpan]::FromMilliseconds(230)
  $target.BeginAnimation([Windows.UIElement]::OpacityProperty,$fade)
}
function Start-LocalToolInPowerShell($tool) {
  $ErrorActionPreference='Stop'
  $root=Join-Path $env:LOCALAPPDATA 'TraceX\Tools'
  $safeName=($tool.Name -replace '[^A-Za-z0-9._ -]','_')
  $toolDir=Join-Path (Join-Path $root $tool.Category) $safeName
  New-Item -ItemType Directory -Path $toolDir -Force | Out-Null
  $console=@'
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
'@
  try {
    if($tool.ScriptUrl){
      $scriptFile=Join-Path $toolDir ($safeName+'.ps1')
      Invoke-WebRequest -Uri $tool.ScriptUrl -OutFile $scriptFile -UseBasicParsing
      $answer=[System.Windows.MessageBox]::Show("This downloads a PowerShell script from:`n$($tool.ScriptUrl)`n`nOnly continue if you trust this source. The script will run visibly without administrator elevation.","TraceX - confirm script",'YesNo','Warning')
      if($answer -ne 'Yes'){ return }
      Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoExit','-NoProfile','-ExecutionPolicy','RemoteSigned','-File',('"'+$scriptFile+'"')) -WorkingDirectory $toolDir | Out-Null
      return
    }
    $downloadUrl=$null; $fileName=$null
    if($tool.Repo){
      $parts=$tool.Repo.Split('/')
      $release=Invoke-RestMethod -Uri ("https://api.github.com/repos/{0}/{1}/releases/latest" -f $parts[0],$parts[1]) -Headers @{'User-Agent'='TraceX'}
      $asset=$release.assets | Where-Object { $_.name -match '\.(exe|zip|jar)$' } | Sort-Object @{Expression={if($_.name -match 'win|windows|x64|win64'){0}else{1}}} | Select-Object -First 1
      if(-not $asset){ throw 'No downloadable EXE, ZIP or JAR asset was found in the latest release.' }
      $downloadUrl=$asset.browser_download_url; $fileName=$asset.name
    } elseif($tool.Url -match '\.(exe|zip|jar)(\?.*)?$') {
      $downloadUrl=$tool.Url; $fileName=([Uri]$tool.Url).Segments[-1]
    } else {
      Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoExit','-NoProfile','-Command',("Write-Host 'This project provides a website rather than a direct Windows download:' -ForegroundColor Yellow; Write-Host '{0}' -ForegroundColor Cyan; Read-Host 'Press Enter to close'" -f $tool.Url)) | Out-Null
      return
    }
    $dest=Join-Path $toolDir $fileName
    if(-not (Test-Path -LiteralPath $dest)) { Invoke-WebRequest -Uri $downloadUrl -OutFile $dest -UseBasicParsing }
    if($dest -match '\.zip$'){
      $extract=Join-Path $toolDir 'app'
      New-Item -ItemType Directory -Path $extract -Force | Out-Null
      Expand-Archive -LiteralPath $dest -DestinationPath $extract -Force
      $launch=Get-ChildItem -LiteralPath $extract -Recurse -File | Where-Object { $_.Extension -in '.exe','.jar' } | Select-Object -First 1
      if(-not $launch){ Start-Process explorer.exe -ArgumentList ('"'+$extract+'"'); return }
      $dest=$launch.FullName
    }
    if($dest -match '\.jar$'){
      Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoExit','-NoProfile','-Command',('& java -jar "{0}"; Read-Host "Press Enter to close"' -f $dest)) -WorkingDirectory $toolDir | Out-Null
    } elseif($dest -match '\.exe$'){
      Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoExit','-NoProfile','-Command',('& "{0}"; Read-Host "Press Enter to close"' -f $dest)) -WorkingDirectory $toolDir | Out-Null
    }
  } catch {
    $msg=$_.Exception.Message
    Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoExit','-NoProfile','-Command',("Write-Host 'TraceX could not start {0}.' -ForegroundColor Red; Write-Host '{1}'; Read-Host 'Press Enter to close'" -f $tool.Name,$msg)) | Out-Null
  }
}
function Show-Category([string]$category) {
  $list=Find-Control 'ToolList'; $list.Children.Clear()
  $items=@($ToolData | Where-Object { $_.Category -eq $category })
  foreach ($tool in $items) {
    $card=New-Object Windows.Controls.Border
    $card.Background=[Windows.Media.BrushConverter]::new().ConvertFromString('#10243B')
    $card.BorderBrush=[Windows.Media.BrushConverter]::new().ConvertFromString('#20476E')
    $card.BorderThickness=[Windows.Thickness]::new(1); $card.CornerRadius=[Windows.CornerRadius]::new(10)
    $card.Padding=New-Object Windows.Thickness(14); $card.Margin=New-Object Windows.Thickness(0,0,7,9)
    $grid=New-Object Windows.Controls.Grid
    $grid.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition))
    $right=New-Object Windows.Controls.ColumnDefinition; $right.Width=[Windows.GridLength]::Auto; $grid.ColumnDefinitions.Add($right)
    $stack=New-Object Windows.Controls.StackPanel
    $name=New-Object Windows.Controls.TextBlock; $name.Text=$tool.Name; $name.FontSize=14; $name.FontWeight='SemiBold'; $name.Foreground=[Windows.Media.BrushConverter]::new().ConvertFromString('#F4F8FF')
    $detail=New-Object Windows.Controls.TextBlock; $detail.Text=$tool.Desc; $detail.FontSize=11; $detail.Margin=New-Object Windows.Thickness(0,4,10,0); $detail.Foreground=[Windows.Media.BrushConverter]::new().ConvertFromString('#9DB9D8'); $detail.TextWrapping='Wrap'
    [void]$stack.Children.Add($name); [void]$stack.Children.Add($detail); [Windows.Controls.Grid]::SetColumn($stack,0); [void]$grid.Children.Add($stack)
    $button=New-Object Windows.Controls.Button; $button.Content='Run in PowerShell'; $button.Style=$window.FindResource('ActionButton'); $button.Margin=New-Object Windows.Thickness(12,0,0,0); $button.VerticalAlignment='Center'
    $selectedTool=$tool; $button.Add_Click({ Start-LocalToolInPowerShell $selectedTool }.GetNewClosure())
    [Windows.Controls.Grid]::SetColumn($button,1); [void]$grid.Children.Add($button)
    $card.Child=$grid; [void]$list.Children.Add($card)
  }
  $title.Text=$category; $desc.Text="$($items.Count) tools • local PowerShell launcher"
}
(Find-Control 'NavHome').Add_Click({ Navigate 'Dashboard' 'Your TraceX workspace' })
(Find-Control 'NavTools').Add_Click({ Navigate 'Tools' 'Browse the full tool catalogue'; Show-Category 'Orbdiff' })
(Find-Control 'NavActivity').Add_Click({ Navigate 'Activity' 'Recent interface activity' })
(Find-Control 'NavSettings').Add_Click({ Navigate 'Settings' 'Customize the interface' })
(Find-Control 'NavAbout').Add_Click({ Navigate 'About' 'About this TraceX build' })
(Find-Control 'HomeTools').Add_Click({ Navigate 'Tools' 'Browse the full tool catalogue'; Show-Category 'Orbdiff' })
(Find-Control 'CatOrbdiff').Add_Click({ Show-Category 'Orbdiff' })
(Find-Control 'CatTonynoh').Add_Click({ Show-Category 'Tonynoh' })
(Find-Control 'CatOthers').Add_Click({ Show-Category 'Others' })
(Find-Control 'ProjectCount').Text=[string]$ToolData.Count
$catHost=Find-Control 'CategoryButtons'
$categories=@('Orbdiff','Spokwn','Tonynoh','Praiselily','Others','Zimmerman','NirSoft','Dependencies')
foreach($cat in $categories){ $cb=New-Object Windows.Controls.Button; $cb.Content=$cat; $cb.Style=$window.FindResource('ActionButton'); $cb.Margin=New-Object Windows.Thickness(0,0,8,7); $selectedCategory=$cat; $cb.Add_Click({ Show-Category $selectedCategory }.GetNewClosure()); [void]$catHost.Children.Add($cb) }
Show-Category 'Orbdiff'
[void]$window.ShowDialog()
