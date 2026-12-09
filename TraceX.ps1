from pathlib import Path

script = r'''# TraceX - CheesySSTool-style catalog with original source links
# Windows PowerShell 5.1, WPF. Links open in the browser; downloaded files are NOT auto-executed.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

$Categories = @('Orbdiff','Spokwn','Tonynoh','Praiselily','Zimmerman','NirSoft','Dependencies','Others')

# Original project/release URLs from the supplied CheesySSTool catalog.
# Privacy-invasive collection, memory-dump, security-bypass, and privileged system-changing
# entries are intentionally omitted. Use tools only on your own device or with permission.
$Tools = @(
@{N='PrefetchView'; C='Orbdiff'; D='Parses Windows Prefetch files'; U='https://github.com/Orbdiff/PrefetchView/releases/latest'; T='GitHub'},
@{N='BAMReveal'; C='Orbdiff'; D='Parses BAM forensic artefacts'; U='https://github.com/Orbdiff/BAMReveal/releases/latest'; T='GitHub'},
@{N='StringsParser'; C='Orbdiff'; D='Strings, YARA and signature scanner'; U='https://github.com/Orbdiff/StringsParser/releases/latest'; T='GitHub'},
@{N='UserAssistView'; C='Orbdiff'; D='Parses UserAssist registry artefacts'; U='https://github.com/Orbdiff/UserAssistView/releases/latest'; T='GitHub'},
@{N='JournalParser'; C='Orbdiff'; D='Parses NTFS USN Journal entries'; U='https://github.com/Orbdiff/JournalParser/releases/latest'; T='GitHub'},
@{N='USBDetector'; C='Orbdiff'; D='Reads USB device history'; U='https://github.com/Orbdiff/USBDetector/releases/latest'; T='GitHub'},
@{N='PFTrace'; C='Orbdiff'; D='Rundll32 and Regsvr32 Prefetch analysis'; U='https://github.com/Orbdiff/PFTrace/releases/latest'; T='GitHub'},
@{N='CheckDeletedUSN'; C='Orbdiff'; D='Compares USN timestamps with boot time'; U='https://github.com/Orbdiff/CheckDeletedUSN/releases/latest'; T='GitHub'},
@{N='JARParser'; C='Orbdiff'; D='Parses JAR-related Prefetch strings'; U='https://github.com/Orbdiff/JARParser/releases/latest'; T='GitHub'},
@{N='MFT-HardLink'; C='Orbdiff'; D='Finds hard-link entries in the MFT'; U='https://github.com/Orbdiff/MFT-HardLink/releases/download/v1.2/HardLink.exe'; T='Download'},
@{N='AmcacheParser (Orbdiff)'; C='Orbdiff'; D='Parses Amcache execution records'; U='https://github.com/Orbdiff/AmcacheParser/releases/download/v1.0/AmcacheParser.exe'; T='Download'},

@{N='BAM-parser'; C='Spokwn'; D='Parses BAM entries'; U='https://github.com/spokwn/BAM-parser/releases/latest'; T='GitHub'},
@{N='PathsParser'; C='Spokwn'; D='Extracts and analyzes executable paths'; U='https://github.com/spokwn/PathsParser/releases/latest'; T='GitHub'},
@{N='JournalTrace'; C='Spokwn'; D='Reads file activity from the USN Journal'; U='https://github.com/spokwn/JournalTrace/releases/latest'; T='GitHub'},
@{N='BamDeletedKeys'; C='Spokwn'; D='Checks for deleted BAM registry keys'; U='https://github.com/spokwn/BamDeletedKeys/releases/latest'; T='GitHub'},
@{N='pcasvc-executed'; C='Spokwn'; D='Parses PCA service execution records'; U='https://github.com/spokwn/pcasvc-executed/releases/latest'; T='GitHub'},
@{N='process-parser'; C='Spokwn'; D='Parses process execution artefacts'; U='https://github.com/spokwn/process-parser/releases/latest'; T='GitHub'},
@{N='prefetch-parser'; C='Spokwn'; D='Parses Windows Prefetch files'; U='https://github.com/spokwn/prefetch-parser/releases/latest'; T='GitHub'},
@{N='ActivitiesCache'; C='Spokwn'; D='Parses ActivitiesCache artefacts'; U='https://github.com/spokwn/ActivitiesCache-execution/releases/latest'; T='GitHub'},

@{N='MeowDoomsdayFucker'; C='Tonynoh'; D='Checks for Doomsday client artefacts'; U='https://github.com/MeowTonynoh/MeowDoomsdayFucker/releases/latest'; T='GitHub'},
@{N='MeowModAnalyzer'; C='Tonynoh'; D='Analyzes mod files; inspect the project before use'; U='https://github.com/MeowTonynoh/MeowModAnalyzer'; T='GitHub'},
@{N='MeowResolver'; C='Tonynoh'; D='Resolves obfuscated strings in binaries'; U='https://github.com/MeowTonynoh/MeowResolver/releases/latest'; T='GitHub'},
@{N='MeowNovowareFucker'; C='Tonynoh'; D='Checks for Novoware client artefacts'; U='https://github.com/MeowTonynoh/MeowNovowareFucker/releases/latest'; T='GitHub'},
@{N='MeowImportsChecker'; C='Tonynoh'; D='Checks PE imports for suspicious DLLs'; U='https://github.com/MeowTonynoh/MeowImportsChecker/releases/latest'; T='GitHub'},
@{N='MeowClientsFucker'; C='Tonynoh'; D='Checks for known client artefacts'; U='https://github.com/MeowTonynoh/MeowClientFucker/releases/latest'; T='GitHub'},

@{N='CommonDirectories'; C='Praiselily'; D='Lists files in common directories for local review'; U='https://github.com/praiselily/lilith-ps/blob/main/CommonDirectories.ps1'; T='GitHub'},
@{N='DoomsdayFinder'; C='Praiselily'; D='Checks for Doomsday client traces'; U='https://github.com/praiselily/lilith-ps/blob/main/DoomsdayFinder.ps1'; T='GitHub'},
@{N='HarddiskConverter'; C='Praiselily'; D='Converts Windows device-volume paths'; U='https://github.com/praiselily/lilith-ps/blob/main/HarddiskConverter.ps1'; T='GitHub'},
@{N='SchedulesV2'; C='Praiselily'; D='Reviews scheduled tasks'; U='https://github.com/praiselily/lilith-ps/blob/main/SchedulesV2.ps1'; T='GitHub'},
@{N='SignedScheduledTasks'; C='Praiselily'; D='Reviews signed and unsigned scheduled tasks'; U='https://github.com/praiselily/lilith-ps/blob/main/Signed-Scheduled-Tasks'; T='GitHub'},
@{N='ShellSearch'; C='Praiselily'; D='Searches PowerShell event logs; review permissions first'; U='https://github.com/praiselily/lilith-ps/blob/main/ShellSearch.ps1'; T='GitHub'},

@{N='bstrings'; C='Zimmerman'; D='Searches strings with regex and YARA'; U='https://download.ericzimmermanstools.com/net/bstrings.zip'; T='Download'},
@{N='JLECmd'; C='Zimmerman'; D='Parses Jump List files (CLI)'; U='https://download.ericzimmermanstools.com/net/JLECmd.zip'; T='Download'},
@{N='JumpListExplorer'; C='Zimmerman'; D='GUI explorer for Jump List artefacts'; U='https://download.ericzimmermanstools.com/net/JumpListExplorer.zip'; T='Download'},
@{N='MFTECmd'; C='Zimmerman'; D='Parses MFT, USN Journal and LogFile data'; U='https://download.ericzimmermanstools.com/net/MFTECmd.zip'; T='Download'},
@{N='PECmd'; C='Zimmerman'; D='Parses Windows Prefetch files (CLI)'; U='https://download.ericzimmermanstools.com/net/PECmd.zip'; T='Download'},
@{N='RecentFileCacheParser'; C='Zimmerman'; D='Parses RecentFileCache artefacts'; U='https://download.ericzimmermanstools.com/net/RecentFileCacheParser.zip'; T='Download'},
@{N='RegistryExplorer'; C='Zimmerman'; D='GUI explorer for registry hives'; U='https://download.ericzimmermanstools.com/net/RegistryExplorer.zip'; T='Download'},
@{N='ShellBagsExplorer'; C='Zimmerman'; D='GUI explorer for ShellBags artefacts'; U='https://download.ericzimmermanstools.com/net/ShellBagsExplorer.zip'; T='Download'},
@{N='SrumECmd'; C='Zimmerman'; D='Parses the SRUM database'; U='https://download.ericzimmermanstools.com/net/SrumECmd.zip'; T='Download'},
@{N='TimelineExplorer'; C='Zimmerman'; D='GUI viewer for CSV timelines'; U='https://download.ericzimmermanstools.com/net/TimelineExplorer.zip'; T='Download'},

@{N='FullEventLogView'; C='NirSoft'; D='Views Windows event log entries'; U='https://www.nirsoft.net/utils/fulleventlogview.zip'; T='Download'},
@{N='NetworkUsageView'; C='NirSoft'; D='Views network usage by process'; U='https://www.nirsoft.net/utils/networkusageview.zip'; T='Download'},
@{N='AlternateStreamView'; C='NirSoft'; D='Views NTFS alternate data streams'; U='https://www.nirsoft.net/utils/alternatestreamview.zip'; T='Download'},
@{N='USBDeview'; C='NirSoft'; D='Views USB devices registered by Windows'; U='https://www.nirsoft.net/utils/usbdeview.zip'; T='Download'},
@{N='TaskSchedulerView'; C='NirSoft'; D='Views scheduled tasks'; U='https://www.nirsoft.net/utils/taskschedulerview.zip'; T='Download'},
@{N='WinPrefetchView'; C='NirSoft'; D='Views Windows Prefetch details'; U='https://www.nirsoft.net/utils/winprefetchview.zip'; T='Download'},
@{N='RegScanner'; C='NirSoft'; D='Searches registry values and patterns'; U='https://www.nirsoft.net/utils/regscanner.zip'; T='Download'},

@{N='NET Desktop Runtime 9'; C='Dependencies'; D='Microsoft .NET 9 Desktop Runtime installer'; U='https://builds.dotnet.microsoft.com/dotnet/WindowsDesktop/9.0.22/windowsdesktop-runtime-9.0.22-win-x64.exe'; T='Download'},
@{N='NET Desktop Runtime 10'; C='Dependencies'; D='Microsoft .NET 10 Desktop Runtime installer'; U='https://builds.dotnet.microsoft.com/dotnet/WindowsDesktop/10.0.14/windowsdesktop-runtime-10.0.14-win-x64.exe'; T='Download'},
@{N='Visual C++ Redistributable'; C='Dependencies'; D='Microsoft Visual C++ x64 runtime'; U='https://aka.ms/vs/17/release/vc_redist.x64.exe'; T='Download'},

@{N='ComputerActivityView'; C='Others'; D='Timeline of computer activity events'; U='https://www.nirsoft.net/utils/computer_activity_view.html'; T='Website'},
@{N='AmcacheParser'; C='Others'; D='Parses Amcache artefacts'; U='https://download.ericzimmermanstools.com/net/AmcacheParser.zip'; T='Download'},
@{N='SystemInformer'; C='Others'; D='Advanced process and system inspector'; U='https://www.systeminformer.com/canary'; T='Website'},
@{N='DIE-engine'; C='Others'; D='Detects file type, packer and compiler'; U='https://github.com/horsicq/DIE-engine/releases'; T='GitHub'},
@{N='RegistryScanner'; C='Others'; D='Scans registry entries'; U='https://github.com/Inkenal/RegistryScanner/releases'; T='GitHub'},
@{N='VigilsTaskParser'; C='Others'; D='Parses scheduled tasks for review'; U='https://github.com/Inkenal/TaskParser/releases'; T='GitHub'},
@{N='Storm Fuser Finder'; C='Others'; D='Checks for Fuser artefacts'; U='https://github.com/Sorted1/StormSS-Fuser-Finder/releases'; T='GitHub'},
@{N='Recaf'; C='Others'; D='Java bytecode editor and decompiler'; U='https://github.com/Col-E/Recaf/releases'; T='GitHub'},
@{N='MSC Event Viewer'; C='Others'; D='Windows event log viewer'; U='https://github.com/piespeas/MSC-Event-Viewer/releases'; T='GitHub'},
@{N='Jarabel'; C='Others'; D='Locates and reviews JAR files'; U='https://github.com/nay-cat/Jarabel/releases/latest'; T='GitHub'},
@{N='Luyten'; C='Others'; D='Java decompiler GUI'; U='https://github.com/deathmarine/Luyten/releases/latest'; T='GitHub'},
@{N='NTFS Parser'; C='Others'; D='NTFS parser for MFT and USN data'; U='https://github.com/thewhiteninja/ntfstool/releases/latest'; T='GitHub'},
@{N='Hayabusa'; C='Others'; D='Forensics timeline generator'; U='https://github.com/Yamato-Security/hayabusa/releases'; T='GitHub'},
@{N='Everything'; C='Others'; D='Fast filename search for Windows'; U='https://www.voidtools.com/downloads/'; T='Website'},
@{N='HxD'; C='Others'; D='Hex editor'; U='https://mh-nexus.de/en/hxd/'; T='Website'}
)

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Height="790" Width="1180" MinHeight="650" MinWidth="900"
        WindowStartupLocation="CenterScreen" Background="#080D18" FontFamily="Segoe UI">
  <Grid Margin="18">
    <Grid.RowDefinitions><RowDefinition Height="76"/><RowDefinition Height="*"/><RowDefinition Height="30"/></Grid.RowDefinitions>
    <Border Grid.Row="0" Background="#0E192B" CornerRadius="13" BorderBrush="#1E3D63" BorderThickness="1" Padding="16">
      <DockPanel>
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <Border Width="43" Height="43" CornerRadius="10" Background="#1677F2" Margin="0,0,12,0">
            <TextBlock x:Name="LogoX" Text="X" FontSize="29" FontWeight="Bold" Foreground="White" HorizontalAlignment="Center" VerticalAlignment="Center" RenderTransformOrigin="0.5,0.5">
              <TextBlock.RenderTransform><RotateTransform Angle="0"/></TextBlock.RenderTransform>
            </TextBlock>
          </Border>
          <StackPanel VerticalAlignment="Center">
            <TextBlock Text="TraceX" FontSize="24" FontWeight="Bold" Foreground="#FFFFFF"/>
            <TextBlock Text="TOOLS CATALOG • BLUE / WHITE" FontSize="10" Foreground="#6FAEFF" FontWeight="SemiBold"/>
          </StackPanel>
        </StackPanel>
        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
          <TextBox x:Name="SearchBox" Width="260" Height="35" Padding="10,7" Background="#091321" Foreground="White" BorderBrush="#24466F" BorderThickness="1" FontSize="13" VerticalContentAlignment="Center"/>
          <Button x:Name="FolderButton" Content="Open TraceX folder" Margin="10,0,0,0" Padding="12,7" Background="#14243D" Foreground="White" BorderBrush="#24466F"/>
        </StackPanel>
      </DockPanel>
    </Border>
    <Border Grid.Row="1" Margin="0,14,0,10" Background="#0D1727" CornerRadius="13" BorderBrush="#1A3557" BorderThickness="1" Padding="10">
      <TabControl x:Name="ToolsTab" Background="Transparent" BorderThickness="0" Padding="4"/>
    </Border>
    <DockPanel Grid.Row="2">
      <TextBlock Text="TraceX • Original source links • Downloads are never auto-run" Foreground="#6E86A6" FontSize="11" VerticalAlignment="Center"/>
      <TextBlock Text="Use only on your own device / with permission" Foreground="#6FAEFF" FontSize="11" DockPanel.Dock="Right" VerticalAlignment="Center"/>
    </DockPanel>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$Window = [Windows.Markup.XamlReader]::Load($reader)
$Tabs = $Window.FindName('ToolsTab')
$SearchBox = $Window.FindName('SearchBox')
$Root = Join-Path $env:LOCALAPPDATA 'TraceX'
New-Item -ItemType Directory -Force -Path $Root | Out-Null
$Window.FindName('FolderButton').Add_Click({ Start-Process explorer.exe $Root })

$script:TabPanels = @{}
foreach ($category in $Categories) {
    $tab = New-Object System.Windows.Controls.TabItem
    $tab.Header = $category
    $tab.Foreground = [Windows.Media.Brushes]::White
    $tab.Background = [Windows.Media.Brushes]::Transparent
    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = 'Auto'
    $panel = New-Object System.Windows.Controls.WrapPanel
    $panel.Margin = '8'
    $scroll.Content = $panel
    $tab.Content = $scroll
    [void]$Tabs.Items.Add($tab)
    $script:TabPanels[$category] = $panel
}

function Open-ToolLink {
    param([string]$Url)
    if ($Url -match '^https://') { Start-Process $Url }
}

function Build-ToolCards {
    $query = [string]$SearchBox.Text
    foreach ($category in $Categories) {
        $panel = $script:TabPanels[$category]
        $panel.Children.Clear()
        $items = @($Tools | Where-Object {
            $_.C -eq $category -and (
                [string]::IsNullOrWhiteSpace($query) -or
                $_.N -like "*$query*" -or $_.D -like "*$query*"
            )
        })
        foreach ($tool in $items) {
            $card = New-Object System.Windows.Controls.Border
            $card.Width = 330
            $card.Margin = '7'
            $card.Padding = '14'
            $card.CornerRadius = '9'
            $card.Background = [Windows.Media.BrushConverter]::new().ConvertFromString('#101E32')
            $card.BorderBrush = [Windows.Media.BrushConverter]::new().ConvertFromString('#1D3C61')
            $card.BorderThickness = '1'

            $layout = New-Object System.Windows.Controls.DockPanel
            $layout.LastChildFill = $true

            $action = New-Object System.Windows.Controls.Button
            $action.Content = if ($tool.T -eq 'Download') { 'Download openen' } elseif ($tool.T -eq 'GitHub') { 'GitHub openen' } else { 'Website openen' }
            $action.Tag = $tool.U
            $action.Padding = '10,7'
            $action.Margin = '12,0,0,0'
            $action.VerticalAlignment = 'Center'
            $action.Foreground = [Windows.Media.Brushes]::White
            $action.Background = [Windows.Media.BrushConverter]::new().ConvertFromString('#1769C2')
            $action.BorderBrush = [Windows.Media.BrushConverter]::new().ConvertFromString('#3188ED')
            $action.Add_Click({
                param($sender,$eventArgs)
                Open-ToolLink ([string]$sender.Tag)
            })
            [System.Windows.Controls.DockPanel]::SetDock($action,'Right')
            [void]$layout.Children.Add($action)

            $info = New-Object System.Windows.Controls.StackPanel
            $name = New-Object System.Windows.Controls.TextBlock
            $name.Text = $tool.N
            $name.FontSize = 15
            $name.FontWeight = 'SemiBold'
            $name.Foreground = [Windows.Media.Brushes]::White
            $desc = New-Object System.Windows.Controls.TextBlock
            $desc.Text = $tool.D
            $desc.FontSize = 11
            $desc.Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#91A9C9')
            $desc.TextWrapping = 'Wrap'
            $desc.Margin = '0,5,0,0'
            [void]$info.Children.Add($name)
            [void]$info.Children.Add($desc)
            [void]$layout.Children.Add($info)
            $card.Child = $layout
            [void]$panel.Children.Add($card)
        }
    }
}

$SearchBox.Add_TextChanged({ Build-ToolCards })
Build-ToolCards

$spin = New-Object System.Windows.Media.Animation.DoubleAnimation
$spin.From = -7
$spin.To = 7
$spin.Duration = [TimeSpan]::FromSeconds(2.2)
$spin.AutoReverse = $true
$spin.RepeatBehavior = [System.Windows.Media.Animation.RepeatBehavior]::Forever
$Window.FindName('LogoX').RenderTransform.BeginAnimation([System.Windows.Media.RotateTransform]::AngleProperty,$spin)

[void]$Window.ShowDialog()
'''
bat = r'''@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0TraceX.ps1"
if errorlevel 1 (
  echo.
  echo TraceX kon niet starten. Controleer de foutmelding hierboven.
  pause
)
endlocal
'''
Path('/mnt/data/TraceX.ps1').write_text(script, encoding='utf-8-sig')
Path('/mnt/data/Start-TraceX.bat').write_text(bat, encoding='utf-8')
print("Created TraceX.ps1 and Start-TraceX.bat")
