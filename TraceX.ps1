# TraceX - Button Grid Edition
# Start with: powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File ".\TraceX_ButtonGrid.ps1"
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$tools = @(
@{N='PrefetchView';C='Orbdiff';U='https://github.com/Orbdiff/PrefetchView/releases/latest'},
@{N='BAMReveal';C='Orbdiff';U='https://github.com/Orbdiff/BAMReveal/releases/latest'},
@{N='StringsParser';C='Orbdiff';U='https://github.com/Orbdiff/StringsParser/releases/latest'},
@{N='Fileless';C='Orbdiff';U='https://github.com/Orbdiff/Fileless/releases/latest'},
@{N='DPS-Analyzer';C='Orbdiff';U='https://github.com/Orbdiff/DPS-Analyzer/releases/latest'},
@{N='UserAssistView';C='Orbdiff';U='https://github.com/Orbdiff/UserAssistView/releases/latest'},
@{N='JournalParser';C='Orbdiff';U='https://github.com/Orbdiff/JournalParser/releases/latest'},
@{N='InjGen';C='Orbdiff';U='https://github.com/Orbdiff/InjGen/releases/latest'},
@{N='USBDetector';C='Orbdiff';U='https://github.com/Orbdiff/USBDetector/releases/latest'},
@{N='PFTrace';C='Orbdiff';U='https://github.com/Orbdiff/PFTrace/releases/latest'},
@{N='CheckDeletedUSN';C='Orbdiff';U='https://github.com/Orbdiff/CheckDeletedUSN/releases/latest'},
@{N='JARParser';C='Orbdiff';U='https://github.com/Orbdiff/JARParser/releases/latest'},
@{N='MFT-HardLink';C='Orbdiff';U='https://github.com/Orbdiff/MFT-HardLink/releases/latest'},
@{N='AmcacheParser';C='Orbdiff';U='https://github.com/Orbdiff/AmcacheParser/releases/latest'},
@{N='BAM-parser';C='Spokwn';U='https://github.com/spokwn/BAM-parser/releases/latest'},
@{N='PathsParser';C='Spokwn';U='https://github.com/spokwn/PathsParser/releases/latest'},
@{N='JournalTrace';C='Spokwn';U='https://github.com/spokwn/JournalTrace/releases/latest'},
@{N='KernelLiveDumpTool';C='Spokwn';U='https://github.com/spokwn/KernelLiveDumpTool/releases/latest'},
@{N='BamDeletedKeys';C='Spokwn';U='https://github.com/spokwn/BamDeletedKeys/releases/latest'},
@{N='Espouken Tool';C='Spokwn';U='https://github.com/spokwn/Tool/releases/latest'},
@{N='pcasvc-executed';C='Spokwn';U='https://github.com/spokwn/pcasvc-executed/releases/latest'},
@{N='process-parser';C='Spokwn';U='https://github.com/spokwn/process-parser/releases/latest'},
@{N='prefetch-parser';C='Spokwn';U='https://github.com/spokwn/prefetch-parser/releases/latest'},
@{N='ActivitiesCache';C='Spokwn';U='https://github.com/spokwn/ActivitiesCache-execution/releases/latest'},
@{N='MeowDoomsdayFucker';C='Tonynoh';U='https://github.com/MeowTonynoh/MeowDoomsdayFucker/releases/latest'},
@{N='MeowModAnalyzer';C='Tonynoh';U='https://github.com/MeowTonynoh/MeowModAnalyzer'},
@{N='MeowResolver';C='Tonynoh';U='https://github.com/MeowTonynoh/MeowResolver/releases/latest'},
@{N='MeowNovowareFucker';C='Tonynoh';U='https://github.com/MeowTonynoh/MeowNovowareFucker/releases/latest'},
@{N='MeowImportsChecker';C='Tonynoh';U='https://github.com/MeowTonynoh/MeowImportsChecker/releases/latest'},
@{N='MeowClientsFucker';C='Tonynoh';U='https://github.com/MeowTonynoh/MeowClientFucker/releases/latest'},
@{N='AltDetector';C='Praiselily';U='https://github.com/praiselily/AltDetector/releases/latest'},
@{N='Collector';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='CommonDirectories';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='DoomsdayFinder';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='HarddiskConverter';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='IHateScreensharing';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='SchedulesV2';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='Service-Enabler';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='Services';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='ShellSearch';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='SignedScheduledTasks';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='Spokwn-Collect';C='Praiselily';U='https://github.com/praiselily/lilith-ps'},
@{N='ComputerActivityView';C='Others';U='https://www.nirsoft.net/utils/computer_activity_view.html'},
@{N='AmcacheParser';C='Others';U='https://ericzimmerman.github.io/'},
@{N='SystemInformer';C='Others';U='https://www.systeminformer.com/canary'},
@{N='DIE-engine';C='Others';U='https://github.com/horsicq/DIE-engine/releases/latest'},
@{N='RegistryScanner';C='Others';U='https://github.com/Inkenal/RegistryScanner/releases/latest'},
@{N='VigilsTaskParser';C='Others';U='https://github.com/Inkenal/TaskParser/releases/latest'},
@{N='MarsPixelDumpAnalyzer';C='Others';U='https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases/latest'},
@{N='Storm Fuser Finder';C='Others';U='https://github.com/Sorted1/StormSS-Fuser-Finder/releases/latest'},
@{N='Recaf';C='Others';U='https://github.com/Col-E/Recaf/releases/latest'},
@{N='MSC Event Viewer';C='Others';U='https://github.com/piespeas/MSC-Event-Viewer/releases/latest'},
@{N='DQRKIS-FUCKER';C='Others';U='https://github.com/cheesecatlol/DQRKIS-FUCKER'},
@{N='Jarabel';C='Others';U='https://github.com/nay-cat/Jarabel/releases/latest'},
@{N='Luyten';C='Others';U='https://github.com/deathmarine/Luyten/releases/latest'},
@{N='VMAware';C='Others';U='https://github.com/NotRequiem/VMAware/releases/latest'},
@{N='Velociraptor';C='Others';U='https://github.com/Velocidex/velociraptor/releases/latest'},
@{N='NTFS Parser';C='Others';U='https://github.com/thewhiteninja/ntfstool/releases/latest'},
@{N='Hayabusa';C='Others';U='https://github.com/Yamato-Security/hayabusa/releases/latest'},
@{N='Everything';C='Others';U='https://www.voidtools.com/downloads/'},
@{N='HxD';C='Others';U='https://mh-nexus.de/en/hxd/'},
@{N='bstrings';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='JLECmd';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='JumpListExplorer';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='MFTECmd';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='PECmd';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='RecentFileCacheParser';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='RegistryExplorer';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='ShellBagsExplorer';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='SrumECmd';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='TimelineExplorer';C='Zimmerman';U='https://ericzimmerman.github.io/'},
@{N='FullEventLogView';C='NirSoft';U='https://www.nirsoft.net/utils/fulleventlogview.zip'},
@{N='NetworkUsageView';C='NirSoft';U='https://www.nirsoft.net/utils/networkusageview.zip'},
@{N='BrowserDownloadsView';C='NirSoft';U='https://www.nirsoft.net/utils/browserdownloadsview.zip'},
@{N='AlternateStreamView';C='NirSoft';U='https://www.nirsoft.net/utils/alternatestreamview.zip'},
@{N='USBDeview';C='NirSoft';U='https://www.nirsoft.net/utils/usbdeview.zip'},
@{N='OpenSaveFilesView';C='NirSoft';U='https://www.nirsoft.net/utils/opensavefilesview.zip'},
@{N='ExecutedProgramsList';C='NirSoft';U='https://www.nirsoft.net/utils/executedprogramslist.zip'},
@{N='TaskSchedulerView';C='NirSoft';U='https://www.nirsoft.net/utils/taskschedulerview.zip'},
@{N='JumpListsView';C='NirSoft';U='https://www.nirsoft.net/utils/jumplistsview.zip'},
@{N='WinPrefetchView';C='NirSoft';U='https://www.nirsoft.net/utils/winprefetchview.zip'},
@{N='RegScanner';C='NirSoft';U='https://www.nirsoft.net/utils/regscanner.zip'},
@{N='ShellBagsView';C='NirSoft';U='https://www.nirsoft.net/utils/shellbagsview.zip'},
@{N='LastActivityView';C='NirSoft';U='https://www.nirsoft.net/utils/lastactivityview.zip'}
)

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="TraceX" Height="780" Width="1120" MinHeight="620" MinWidth="900" WindowStartupLocation="CenterScreen" Background="#0B1020" Foreground="#F3F6FF" FontFamily="Segoe UI">
 <Grid Margin="22"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
  <Grid Grid.Row="0" Margin="0,0,0,18"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><StackPanel><TextBlock Text="TRACEX" FontSize="30" FontWeight="Bold" Foreground="#78AFFF"/><TextBlock Text="Screenshare tools launcher" FontSize="13" Foreground="#8D9AB5" Margin="2,2,0,0"/></StackPanel><Border Grid.Column="1" Background="#121D35" CornerRadius="10" Padding="14,8" VerticalAlignment="Center"><TextBlock Text="BUTTON GRID EDITION" Foreground="#9CC5FF" FontSize="11" FontWeight="SemiBold"/></Border></Grid>
  <Grid Grid.Row="1" Margin="0,0,0,14"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="210"/></Grid.ColumnDefinitions><TextBlock Text="TOOLS LIBRARY" FontSize="15" FontWeight="SemiBold" VerticalAlignment="Center"/><TextBox x:Name="SearchBox" Grid.Column="1" Height="34" Padding="10,6" Background="#151F35" Foreground="White" BorderBrush="#2D4165" CaretBrush="White" VerticalContentAlignment="Center" FontSize="12"/></Grid>
  <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"><StackPanel x:Name="ToolGroups"/></ScrollViewer>
  <DockPanel Grid.Row="3" Margin="0,14,0,0"><TextBlock x:Name="StatusText" Text="Ready" Foreground="#8493AE" FontSize="11" VerticalAlignment="Center"/><TextBlock Text="TraceX" Foreground="#5E7194" FontSize="11" DockPanel.Dock="Right"/></DockPanel>
 </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
$groupsPanel = $window.FindName('ToolGroups')
$searchBox = $window.FindName('SearchBox')
$statusText = $window.FindName('StatusText')

function New-ToolButton($tool) {
    $b = New-Object Windows.Controls.Button
    $b.Content = $tool.N; $b.Tag = $tool; $b.Height = 42; $b.MinWidth = 145
    $b.Margin = '0,0,10,10'; $b.Padding = '10,6'; $b.FontSize = 12; $b.FontWeight = 'SemiBold'
    $b.Foreground = [Windows.Media.Brushes]::White
    $b.Background = New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color]::FromRgb(24,42,72))
    $b.BorderBrush = New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color]::FromRgb(53,91,145))
    $b.BorderThickness = '1'; $b.Cursor = [Windows.Input.Cursors]::Hand
    $b.Add_MouseEnter({ $this.Background = New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color]::FromRgb(38,76,128)) })
    $b.Add_MouseLeave({ $this.Background = New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color]::FromRgb(24,42,72)) })
    $b.Add_Click({ $t = $this.Tag; Start-Process $t.U; $statusText.Text = "Opened official page: $($t.N)" })
    return $b
}
function Build-ToolGroups([string]$filter) {
    $groupsPanel.Children.Clear()
    $filtered = @($tools | Where-Object { [string]::IsNullOrWhiteSpace($filter) -or $_.N -like "*$filter*" -or $_.C -like "*$filter*" })
    foreach ($category in ($filtered.C | Sort-Object -Unique)) {
        $header = New-Object Windows.Controls.TextBlock
        $header.Text = $category.ToUpper(); $header.FontSize = 13; $header.FontWeight = 'Bold'
        $header.Foreground = New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color]::FromRgb(122,174,255))
        $header.Margin = '2,12,0,9'; [void]$groupsPanel.Children.Add($header)
        $wrap = New-Object Windows.Controls.WrapPanel
        foreach ($item in @($filtered | Where-Object C -eq $category)) { [void]$wrap.Children.Add((New-ToolButton $item)) }
        [void]$groupsPanel.Children.Add($wrap)
    }
    if ($filtered.Count -eq 0) { $empty = New-Object Windows.Controls.TextBlock; $empty.Text = 'No tools found.'; $empty.Margin = '4,20,0,0'; [void]$groupsPanel.Children.Add($empty) }
    $statusText.Text = "$($filtered.Count) buttons shown - click to open the official page"
}
$searchBox.Add_TextChanged({ Build-ToolGroups $searchBox.Text.Trim() })
Build-ToolGroups ''
[void]$window.ShowDialog()
