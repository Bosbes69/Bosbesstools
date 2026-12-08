# TraceX - Full UI Redesign
# Start from CMD: powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File .\TraceX_Full_Redesign.ps1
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
<Window xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="TraceX" Height="800" Width="1180" MinHeight="650" MinWidth="980" WindowStartupLocation="CenterScreen" Background="#F4F8FF" Foreground="#172B4D" FontFamily="Segoe UI">
 <Grid>
  <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
  <Border Grid.Column="0" Background="#FFFFFF" BorderBrush="#D7E5F8" BorderThickness="0,0,1,0">
   <DockPanel Margin="16">
    <StackPanel DockPanel.Dock="Top" Margin="4,12,4,28">
     <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
      <Border Width="34" Height="34" CornerRadius="8" Background="#1769D2" Margin="0,0,9,0">
       <TextBlock Text="X" Foreground="White" FontSize="23" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
      </Border>
      <TextBlock Text="TRACEX" FontSize="27" FontWeight="Bold" Foreground="#1769D2" VerticalAlignment="Center"/>
     </StackPanel>
     <TextBlock Text="SCREENSHARE TOOLKIT" FontSize="9" Foreground="#7F91AE" Margin="2,4,0,0"/>
    </StackPanel>
    <StackPanel x:Name="NavPanel" DockPanel.Dock="Top"/>
    <StackPanel DockPanel.Dock="Bottom" Margin="4,0,4,10">
     <Border Background="#EAF2FF" CornerRadius="9" Padding="10">
      <StackPanel><TextBlock Text="TRACEX STATUS" FontSize="10" FontWeight="Bold" Foreground="#1769D2"/><TextBlock Text="Ready to use" FontSize="12" Margin="0,5,0,0" Foreground="#243B5E"/></StackPanel>
     </Border>
     <TextBlock Text="TraceX • PowerShell Edition" Foreground="#7186A5" FontSize="10" Margin="2,12,0,0"/>
    </StackPanel>
   </DockPanel>
  </Border>
  <Grid Grid.Column="1" Margin="26,22,26,18">
   <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
   <Grid Grid.Row="0" Margin="0,0,0,18">
    <StackPanel><TextBlock x:Name="PageTitle" Text="Dashboard" FontSize="25" FontWeight="Bold"/><TextBlock x:Name="PageSubtitle" Text="Welcome back to TraceX" Foreground="#607797" FontSize="12" Margin="1,4,0,0"/></StackPanel>
    <Border HorizontalAlignment="Right" Background="#EAF2FF" CornerRadius="8" Padding="12,7"><TextBlock Text="WHITE / BLUE THEME" Foreground="#1769D2" FontSize="10" FontWeight="SemiBold"/></Border>
   </Grid>
   <Grid Grid.Row="1">
    <Grid x:Name="DashboardPage" Visibility="Visible">
     <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel>
      <Border Background="#EAF2FF" CornerRadius="14" Padding="22" Margin="0,0,0,16">
       <StackPanel><TextBlock Text="Welcome to TraceX" FontSize="22" FontWeight="Bold" Foreground="#172B4D"/><TextBlock Text="Your tools, organized in one place." Foreground="#536B8D" FontSize="13" Margin="0,7,0,16"/><Button x:Name="GoToolsButton" Content="OPEN TOOLS  →" Width="155" Height="38" HorizontalAlignment="Left" Background="#1769D2" Foreground="White" BorderThickness="0" FontWeight="Bold" Cursor="Hand"/></StackPanel>
      </Border>
      <UniformGrid Columns="3" Margin="0,0,0,16">
       <Border Background="#FFFFFF" CornerRadius="10" Padding="15" Margin="0,0,10,0"><StackPanel><TextBlock Text="TOOLS" Foreground="#607797" FontSize="10"/><TextBlock x:Name="ToolCount" Text="0" FontSize="25" FontWeight="Bold" Foreground="#1769D2" Margin="0,5,0,0"/></StackPanel></Border>
       <Border Background="#FFFFFF" CornerRadius="10" Padding="15" Margin="0,0,10,0"><StackPanel><TextBlock Text="CATEGORIES" Foreground="#607797" FontSize="10"/><TextBlock x:Name="CategoryCount" Text="0" FontSize="25" FontWeight="Bold" Foreground="#1769D2" Margin="0,5,0,0"/></StackPanel></Border>
       <Border Background="#FFFFFF" CornerRadius="10" Padding="15"><StackPanel><TextBlock Text="SESSION" Foreground="#607797" FontSize="10"/><TextBlock Text="Active" FontSize="25" FontWeight="Bold" Foreground="#1769D2" Margin="0,5,0,0"/></StackPanel></Border>
      </UniformGrid>
      <TextBlock Text="QUICK ACCESS" Foreground="#607797" FontSize="11" FontWeight="Bold" Margin="2,4,0,10"/>
      <WrapPanel>
       <Button x:Name="QuickSearchButton" Content="SEARCH TOOLS" Width="150" Height="42" Margin="0,0,10,10" Background="#EAF2FF" Foreground="#174477" BorderBrush="#6A9FE8" Cursor="Hand"/>
       <Button x:Name="QuickActivityButton" Content="VIEW ACTIVITY" Width="150" Height="42" Margin="0,0,10,10" Background="#EAF2FF" Foreground="#174477" BorderBrush="#6A9FE8" Cursor="Hand"/>
      </WrapPanel>
     </StackPanel></ScrollViewer>
    </Grid>
    <Grid x:Name="ToolsPage" Visibility="Collapsed">
     <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
     <Grid Grid.Row="0" Margin="0,0,0,12"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="230"/></Grid.ColumnDefinitions><TextBlock Text="Browse the available tools by category." Foreground="#607797" VerticalAlignment="Center"/><TextBox x:Name="SearchBox" Grid.Column="1" Height="34" Padding="10,6" Background="#F5F9FF" Foreground="#172B4D" BorderBrush="#A9C5EA" CaretBrush="#1769D2" VerticalContentAlignment="Center"/></Grid>
     <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto"><StackPanel x:Name="ToolGroups"/></ScrollViewer>
    </Grid>
    <Grid x:Name="ActivityPage" Visibility="Collapsed">
     <StackPanel><TextBlock Text="RECENT ACTIVITY" FontSize="13" FontWeight="Bold" Foreground="#607797" Margin="0,0,0,10"/><Border Background="#FFFFFF" CornerRadius="10" Padding="14"><ScrollViewer MaxHeight="540"><StackPanel x:Name="ActivityList"><TextBlock Text="No tools opened yet." Foreground="#607797"/></StackPanel></ScrollViewer></Border></StackPanel>
    </Grid>
    <Grid x:Name="SettingsPage" Visibility="Collapsed">
     <StackPanel><TextBlock Text="APP SETTINGS" FontSize="13" FontWeight="Bold" Foreground="#607797" Margin="0,0,0,12"/>
      <Border Background="#FFFFFF" CornerRadius="10" Padding="16" Margin="0,0,0,12"><DockPanel><StackPanel><TextBlock Text="Button animations" FontWeight="SemiBold"/><TextBlock Text="Hover highlight on tool buttons" Foreground="#607797" FontSize="11" Margin="0,4,0,0"/></StackPanel><CheckBox x:Name="AnimationToggle" IsChecked="True" DockPanel.Dock="Right" VerticalAlignment="Center" Foreground="#1769D2"/></DockPanel></Border>
      <Border Background="#FFFFFF" CornerRadius="10" Padding="16"><StackPanel><TextBlock Text="About TraceX" FontWeight="SemiBold"/><TextBlock Text="TraceX is a screen-share toolkit for reviewing system activity" Foreground="#536B8D" FontSize="12" Margin="0,7,0,0"/><TextBlock Text="PowerShell WPF • Button grid interface" Foreground="#607797" FontSize="10" Margin="0,5,0,0"/></StackPanel></Border>
     </StackPanel>
    </Grid>
   </Grid>
   <DockPanel Grid.Row="2" Margin="0,14,0,0"><TextBlock x:Name="StatusText" Text="Ready" Foreground="#607797" FontSize="11" VerticalAlignment="Center"/><TextBlock Text="TraceX" Foreground="#607797" FontSize="11" DockPanel.Dock="Right"/></DockPanel>
  </Grid>
 </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
$navPanel = $window.FindName('NavPanel')
$groupsPanel = $window.FindName('ToolGroups')
$searchBox = $window.FindName('SearchBox')
$statusText = $window.FindName('StatusText')
$pages = @{
    Dashboard = $window.FindName('DashboardPage')
    Tools = $window.FindName('ToolsPage')
    Activity = $window.FindName('ActivityPage')
    Settings = $window.FindName('SettingsPage')
}
$activityList = $window.FindName('ActivityList')
$activity = New-Object System.Collections.Generic.List[string]

function Show-Page([string]$name) {
    foreach ($key in $pages.Keys) { $pages[$key].Visibility = 'Collapsed' }
    $pages[$name].Visibility = 'Visible'
    $window.FindName('PageTitle').Text = $name
    $window.FindName('PageSubtitle').Text = switch ($name) {
        'Dashboard' { 'Welcome back to TraceX' }
        'Tools' { 'Browse and launch your tools' }
        'Activity' { 'See which tool pages you opened' }
        'Settings' { 'Customize your TraceX experience' }
    }
    foreach ($child in $navPanel.Children) {
        if ($child.Tag -eq $name) { $child.Background = '#D8E9FF' } else { $child.Background = '#FFFFFF' }
    }
}
foreach ($name in @('Dashboard','Tools','Activity','Settings')) {
    $nav = New-Object Windows.Controls.Button
    $nav.Content = "   $name"; $nav.Tag = $name; $nav.Height = 42; $nav.Margin = '0,0,0,7'
    $nav.HorizontalContentAlignment = 'Left'; $nav.Padding = '12,0'
    $nav.Background = '#FFFFFF'; $nav.Foreground = '#243B5E'; $nav.BorderThickness = 0
    $nav.FontSize = 13; $nav.Cursor = [Windows.Input.Cursors]::Hand
    $nav.Add_Click({ Show-Page ([string]$this.Tag) })
    [void]$navPanel.Children.Add($nav)
}
function New-ToolButton($tool) {
    $b = New-Object Windows.Controls.Button
    $b.Content = $tool.N; $b.Tag = $tool; $b.Height = 42; $b.MinWidth = 145
    $b.Margin = '0,0,10,10'; $b.Padding = '10,6'; $b.FontSize = 12; $b.FontWeight = 'SemiBold'
    $b.Foreground = '#174477'
    $b.Background = '#EAF2FF'; $b.BorderBrush = '#6A9FE8'; $b.BorderThickness = '1'
    $b.Cursor = [Windows.Input.Cursors]::Hand
    $b.Add_MouseEnter({ if ($window.FindName('AnimationToggle').IsChecked) { $this.Background = '#D8E9FF' } })
    $b.Add_MouseLeave({ $this.Background = '#EAF2FF' })
    $b.Add_Click({
        $t = $this.Tag
        try {
            Start-Process $t.U
            $statusText.Text = "Opened official page: $($t.N)"
            $activity.Insert(0, "$(Get-Date -Format 'HH:mm:ss')  •  $($t.N)")
            $activityList.Children.Clear()
            foreach ($entry in $activity) {
                $line = New-Object Windows.Controls.TextBlock
                $line.Text = $entry; $line.Foreground = '#405777'; $line.Margin = '2,5,2,5'
                [void]$activityList.Children.Add($line)
            }
        } catch { $statusText.Text = "Could not open: $($t.N)" }
    })
    return $b
}
function Build-ToolGroups([string]$filter) {
    $groupsPanel.Children.Clear()
    $filtered = @($tools | Where-Object { [string]::IsNullOrWhiteSpace($filter) -or $_.N -like "*$filter*" -or $_.C -like "*$filter*" })
    foreach ($category in ($filtered.C | Sort-Object -Unique)) {
        $header = New-Object Windows.Controls.TextBlock
        $header.Text = $category.ToUpper(); $header.FontSize = 13; $header.FontWeight = 'Bold'
        $header.Foreground = '#1769D2'; $header.Margin = '2,12,0,9'
        [void]$groupsPanel.Children.Add($header)
        $wrap = New-Object Windows.Controls.WrapPanel
        foreach ($item in @($filtered | Where-Object C -eq $category)) { [void]$wrap.Children.Add((New-ToolButton $item)) }
        [void]$groupsPanel.Children.Add($wrap)
    }
    if ($filtered.Count -eq 0) {
        $empty = New-Object Windows.Controls.TextBlock; $empty.Text = 'No tools found.'
        $empty.Foreground = '#405777'; $empty.Margin = '4,20,0,0'; [void]$groupsPanel.Children.Add($empty)
    }
    $statusText.Text = "$($filtered.Count) tools shown • Buttons open official pages"
}
$searchBox.Add_TextChanged({ Build-ToolGroups $searchBox.Text.Trim() })
$window.FindName('GoToolsButton').Add_Click({ Show-Page 'Tools' })
$window.FindName('QuickSearchButton').Add_Click({ Show-Page 'Tools'; $searchBox.Focus() })
$window.FindName('QuickActivityButton').Add_Click({ Show-Page 'Activity' })
$window.FindName('ToolCount').Text = [string]$tools.Count
$window.FindName('CategoryCount').Text = [string](($tools.C | Sort-Object -Unique).Count)
Build-ToolGroups ''
Show-Page 'Dashboard'
[void]$window.ShowDialog()
