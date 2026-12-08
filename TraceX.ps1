# TraceX - safe tool catalogue UI (PowerShell WPF)
# Opens project/source pages only. It does not download or execute remote scripts.

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$ToolData = @(
    # ORBDIFF - catalogue copied from the requested CheesySSTool categories
    @{ Name='PrefetchView'; Desc='Parses Windows Prefetch artefacts'; Category='Orbdiff'; Repo='Orbdiff/PrefetchView' },
    @{ Name='BAMReveal'; Desc='Reviews BAM forensic artefacts'; Category='Orbdiff'; Repo='Orbdiff/BAMReveal' },
    @{ Name='StringsParser'; Desc='Strings, YARA and signature analysis'; Category='Orbdiff'; Repo='Orbdiff/StringsParser' },
    @{ Name='Fileless'; Desc='Reviews event-log and memory-dump indicators'; Category='Orbdiff'; Repo='Orbdiff/Fileless' },
    @{ Name='DPS-Analyzer'; Desc='Analyzes DPS memory artefacts'; Category='Orbdiff'; Repo='Orbdiff/DPS-Analyzer' },
    @{ Name='UserAssistView'; Desc='Parses UserAssist registry artefacts'; Category='Orbdiff'; Repo='Orbdiff/UserAssistView' },
    @{ Name='JournalParser'; Desc='Parses NTFS USN Journal entries'; Category='Orbdiff'; Repo='Orbdiff/JournalParser' },
    @{ Name='InjGen'; Desc='Reviews JNI/JVMTI memory-injection indicators'; Category='Orbdiff'; Repo='Orbdiff/InjGen' },
    @{ Name='USBDetector'; Desc='Reviews USB device history'; Category='Orbdiff'; Repo='Orbdiff/USBDetector' },
    @{ Name='PFTrace'; Desc='Analyzes Rundll32/Regsvr32 Prefetch artefacts'; Category='Orbdiff'; Repo='Orbdiff/PFTrace' },
    @{ Name='CheckDeletedUSN'; Desc='Compares USN timestamps with boot time'; Category='Orbdiff'; Repo='Orbdiff/CheckDeletedUSN' },
    @{ Name='JARParser'; Desc='Parses JAR-related Prefetch and strings'; Category='Orbdiff'; Repo='Orbdiff/JARParser' },
    @{ Name='MFT-HardLink'; Desc='Reviews hard-link entries in the MFT'; Category='Orbdiff'; Repo='Orbdiff/MFT-HardLink' },
    @{ Name='AmcacheParser (Orbdiff)'; Desc='Parses Amcache execution records'; Category='Orbdiff'; Repo='Orbdiff/AmcacheParser' },

    # TON Y NOH
    @{ Name='MeowDoomsdayFucker'; Desc='Checks for known Doomsday client artefacts'; Category='Tonynoh'; Repo='MeowTonynoh/MeowDoomsdayFucker' },
    @{ Name='MeowModAnalyzer'; Desc='Analyzes mod files for suspicious content'; Category='Tonynoh'; Repo='MeowTonynoh/MeowModAnalyzer' },
    @{ Name='MeowResolver'; Desc='Resolves obfuscated strings in binaries'; Category='Tonynoh'; Repo='MeowTonynoh/MeowResolver' },
    @{ Name='MeowNovowareFucker'; Desc='Checks for known Novoware client artefacts'; Category='Tonynoh'; Repo='MeowTonynoh/MeowNovowareFucker' },
    @{ Name='MeowImportsChecker'; Desc='Checks PE imports for suspicious DLLs'; Category='Tonynoh'; Repo='MeowTonynoh/MeowImportsChecker' },
    @{ Name='MeowClientsFucker'; Desc='Checks for known cheat-client artefacts'; Category='Tonynoh'; Repo='MeowTonynoh/MeowClientFucker' },

    # OTHERS
    @{ Name='DIE-engine'; Desc='Identifies file type, packer and compiler'; Category='Others'; Repo='horsicq/DIE-engine' },
    @{ Name='RegistryScanner'; Desc='Scans registry entries for review'; Category='Others'; Repo='Inkenal/RegistryScanner' },
    @{ Name='VigilsTaskParser'; Desc='Parses scheduled-task information'; Category='Others'; Repo='Inkenal/TaskParser' },
    @{ Name='MarsPixelDumpAnalyzer'; Desc='Analyzes memory dumps'; Category='Others'; Repo='zedoonvm1/MarsPixelDumpAnalyzer' },
    @{ Name='Storm Fuser Finder'; Desc='Checks for Fuser-related artefacts'; Category='Others'; Repo='Sorted1/StormSS-Fuser-Finder' },
    @{ Name='Recaf'; Desc='Java bytecode editor and decompiler'; Category='Others'; Repo='Col-E/Recaf' },
    @{ Name='MSC Event Viewer'; Desc='Windows event-log viewer'; Category='Others'; Repo='piespeas/MSC-Event-Viewer' },
    @{ Name='DQRKIS-FUCKER'; Desc='Checks for known DQRKIS artefacts'; Category='Others'; Repo='cheesecatlol/DQRKIS-FUCKER' },
    @{ Name='Jarabel'; Desc='Locates and reviews JAR files'; Category='Others'; Repo='nay-cat/Jarabel' },
    @{ Name='Luyten'; Desc='Java decompiler GUI'; Category='Others'; Repo='deathmarine/Luyten' },
    @{ Name='VMAware'; Desc='Virtual-machine detection project'; Category='Others'; Repo='NotRequiem/VMAware' },
    @{ Name='Velociraptor'; Desc='Endpoint DFIR and threat-hunting project'; Category='Others'; Repo='Velocidex/velociraptor' },
    @{ Name='NTFS Parser'; Desc='NTFS forensic parser'; Category='Others'; Repo='thewhiteninja/ntfstool' },
    @{ Name='Hayabusa'; Desc='Windows event-log timeline generator'; Category='Others'; Repo='Yamato-Security/hayabusa' }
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
        <StackPanel x:Name="PageHome"><Border Background="#10243B" BorderBrush="#20476E" BorderThickness="1" CornerRadius="16" Padding="25" Margin="0,0,0,17"><StackPanel><TextBlock Text="WELCOME TO TRACEX" Foreground="#63BFFF" FontSize="11" FontWeight="Bold"/><TextBlock Text="A clean workspace for reviewing system artefacts." FontSize="24" FontWeight="SemiBold" Margin="0,9,0,8"/><TextBlock Text="Browse the Orbdiff, Tonynoh and Others project catalogues." Foreground="#A5C0DD" TextWrapping="Wrap"/></StackPanel></Border>
          <UniformGrid Columns="2" Margin="0,0,0,18"><Border Background="#0F2035" CornerRadius="12" Padding="17" Margin="0,0,9,0"><StackPanel><TextBlock Text="PROJECTS" Foreground="#7398BD" FontSize="10"/><TextBlock x:Name="ProjectCount" Text="35" Foreground="#67D7B1" FontSize="22" Margin="0,5,0,0"/></StackPanel></Border><Border Background="#0F2035" CornerRadius="12" Padding="17" Margin="9,0,0,0"><StackPanel><TextBlock Text="CATEGORIES" Foreground="#7398BD" FontSize="10"/><TextBlock Text="3" FontSize="22" Margin="0,5,0,0"/></StackPanel></Border></UniformGrid>
          <Button x:Name="HomeTools" Content="Browse tools  →" Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/>
        </StackPanel>
        <Grid x:Name="PageTools" Visibility="Collapsed"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <StackPanel Grid.Row="0"><TextBlock Text="Tool library" FontSize="22" FontWeight="SemiBold"/><TextBlock Text="Choose a category, then run a tool already installed in your TraceX tools folder. Buttons open PowerShell, not GitHub." Foreground="#9DB9D8" Margin="0,5,0,13" TextWrapping="Wrap"/></StackPanel>
          <WrapPanel Grid.Row="1" Margin="0,0,0,13"><Button x:Name="CatOrbdiff" Content="Orbdiff" Style="{StaticResource ActionButton}" Margin="0,0,9,0"/><Button x:Name="CatTonynoh" Content="Tonynoh" Style="{StaticResource ActionButton}" Margin="0,0,9,0"/><Button x:Name="CatOthers" Content="Others" Style="{StaticResource ActionButton}"/></WrapPanel>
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
  # Only launches a copy the user has already placed in TraceX's own Tools folder.
  # It does not download files, run remote scripts, elevate privileges, or scan silently.
  $safeName = ($tool.Name -replace '[^A-Za-z0-9._ -]', '_')
  $toolDir = Join-Path (Join-Path (Join-Path $env:LOCALAPPDATA 'TraceX\Tools') $tool.Category) $safeName
  $ps = @"
`$ErrorActionPreference = 'Stop'
`$toolDir = '$($toolDir.Replace("'", "''"))'
Write-Host 'TraceX - $($tool.Name)' -ForegroundColor Cyan
Write-Host 'Looking only in: ' -NoNewline; Write-Host `$toolDir -ForegroundColor Yellow
New-Item -ItemType Directory -Path `$toolDir -Force | Out-Null
`$files = @(Get-ChildItem -LiteralPath `$toolDir -File -Recurse -ErrorAction SilentlyContinue | Where-Object { `$_.Extension -in '.exe','.jar' })
if (`$files.Count -eq 0) {
  Write-Host 'No .exe or .jar was found. Extract the tool archive into this folder first.' -ForegroundColor Yellow
  Read-Host 'Press Enter to close'; exit
}
if (`$files.Count -eq 1) { `$chosen = `$files[0] }
else {
  Write-Host 'Choose the file to run:' -ForegroundColor Cyan
  for (`$i=0; `$i -lt `$files.Count; `$i++) { Write-Host "[`$(`$i+1)] `$(`$files[`$i].Name)" }
  `$pick = 0
  if (-not [int]::TryParse((Read-Host 'Number'), [ref]`$pick) -or `$pick -lt 1 -or `$pick -gt `$files.Count) { Write-Host 'Invalid choice.' -ForegroundColor Red; Read-Host 'Press Enter'; exit }
  `$chosen = `$files[`$pick-1]
}
Set-Location -LiteralPath `$chosen.DirectoryName
if (`$chosen.Extension -eq '.jar') {
  if (-not (Get-Command java -ErrorAction SilentlyContinue)) { Write-Host 'Java is not installed or is not on PATH.' -ForegroundColor Red }
  else { & java -jar `$chosen.FullName }
} else { & `$chosen.FullName }
Write-Host ''; Write-Host 'Process finished.' -ForegroundColor Green
Read-Host 'Press Enter to close'
"@
  $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($ps))
  Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoExit','-EncodedCommand',$encoded) | Out-Null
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
(Find-Control 'NavTools').Add_Click({ Navigate 'Tools' 'Browse the project catalogue'; Show-Category 'Orbdiff' })
(Find-Control 'NavActivity').Add_Click({ Navigate 'Activity' 'Recent interface activity' })
(Find-Control 'NavSettings').Add_Click({ Navigate 'Settings' 'Customize the interface' })
(Find-Control 'NavAbout').Add_Click({ Navigate 'About' 'About this TraceX build' })
(Find-Control 'HomeTools').Add_Click({ Navigate 'Tools' 'Browse the project catalogue'; Show-Category 'Orbdiff' })
(Find-Control 'CatOrbdiff').Add_Click({ Show-Category 'Orbdiff' })
(Find-Control 'CatTonynoh').Add_Click({ Show-Category 'Tonynoh' })
(Find-Control 'CatOthers').Add_Click({ Show-Category 'Others' })
(Find-Control 'ProjectCount').Text=[string]$ToolData.Count
Show-Category 'Orbdiff'
[void]$window.ShowDialog()
