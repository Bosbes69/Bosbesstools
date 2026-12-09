script = r'''# TraceX ScreenShare Scanner - WPF PowerShell Menu
# Read-only local diagnostics. No network transfer or changes to the system.
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX | ScreenShare Scanner" Height="610" Width="900"
        MinHeight="560" MinWidth="820" WindowStartupLocation="CenterScreen"
        Background="#07111F" Foreground="#F2F7FF">
  <Window.Resources>
    <Style x:Key="Nav" TargetType="Button">
      <Setter Property="Background" Value="#102640"/>
      <Setter Property="Foreground" Value="#EAF4FF"/>
      <Setter Property="BorderBrush" Value="#287BEE"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="14,12"/>
      <Setter Property="Margin" Value="0,6,0,0"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Cursor" Value="Hand"/>
    </Style>
    <Style x:Key="Action" TargetType="Button">
      <Setter Property="Background" Value="#12365C"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderBrush" Value="#398FFF"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="13,9"/>
      <Setter Property="Margin" Value="5"/>
      <Setter Property="Cursor" Value="Hand"/>
    </Style>
  </Window.Resources>
  <Grid Margin="22">
    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
    <DockPanel Grid.Row="0" Margin="0,0,0,18">
      <StackPanel Orientation="Horizontal">
        <TextBlock Text="X" FontSize="48" FontWeight="Bold" Foreground="#55A5FF" Width="70"
                   RenderTransformOrigin="0.5,0.5">
          <TextBlock.RenderTransform><RotateTransform x:Name="XRotation"/></TextBlock.RenderTransform>
        </TextBlock>
        <StackPanel VerticalAlignment="Center">
          <TextBlock Text="TraceX" FontSize="29" FontWeight="Bold"/>
          <TextBlock Text="SCREENSHARE SCANNER  |  v1.0" FontSize="11" Foreground="#7ABEFF"/>
        </StackPanel>
      </StackPanel>
      <TextBlock DockPanel.Dock="Right" Text="LOCAL • READ-ONLY" Foreground="#7ABEFF"
                 VerticalAlignment="Center" HorizontalAlignment="Right"/>
    </DockPanel>
    <Grid Grid.Row="1">
      <Grid.ColumnDefinitions><ColumnDefinition Width="205"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
      <StackPanel Grid.Column="0">
        <TextBlock Text="TRACE MENU" Foreground="#79B9FF" FontSize="11" Margin="0,0,0,5"/>
        <Button x:Name="DashBtn" Style="{StaticResource Nav}" Content="▦  Dashboard"/>
        <Button x:Name="SystemBtn" Style="{StaticResource Nav}" Content="▣  Systeem"/>
        <Button x:Name="ProcBtn" Style="{StaticResource Nav}" Content="≡  Processen"/>
        <Button x:Name="MinecraftBtn" Style="{StaticResource Nav}" Content="◆  Minecraft"/>
        <Button x:Name="ScanBtn" Style="{StaticResource Nav}" Content="⟳  Scan uitvoeren"/>
        <Button x:Name="ExitBtn" Style="{StaticResource Nav}" Content="×  Afsluiten"/>
      </StackPanel>
      <Border Grid.Column="1" Margin="18,0,0,0" Background="#0C1C30" BorderBrush="#1D4B7D"
              BorderThickness="1" CornerRadius="13" Padding="20">
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <StackPanel>
            <TextBlock x:Name="PageTitle" Text="TraceX Dashboard" FontSize="23" FontWeight="SemiBold"/>
            <TextBlock x:Name="PageSub" Text="Alleen-lezen lokale controle. Er wordt niets verwijderd of verstuurd."
                       Foreground="#BBD4F1" Margin="0,8,0,14" TextWrapping="Wrap"/>
          </StackPanel>
          <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
            <TextBox x:Name="Output" IsReadOnly="True" TextWrapping="Wrap" AcceptsReturn="True"
                     FontFamily="Consolas" FontSize="13" Background="#081423" Foreground="#DDEEFF"
                     BorderBrush="#193B60" Padding="14" VerticalScrollBarVisibility="Auto"/>
          </ScrollViewer>
          <DockPanel Grid.Row="2" Margin="0,12,0,0">
            <TextBlock x:Name="Status" Text="STATUS • READY" Foreground="#79B9FF" FontWeight="Bold"
                       VerticalAlignment="Center"/>
            <Button x:Name="RefreshBtn" Content="Refresh" Style="{StaticResource Action}" DockPanel.Dock="Right"/>
          </DockPanel>
        </Grid>
      </Border>
    </Grid>
    <TextBlock Grid.Row="2" Text="TraceX | Personal local diagnostics" Foreground="#56799F" FontSize="10" Margin="0,15,0,0"/>
  </Grid>
</Window>
"@

$window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$uiNames = "XRotation","PageTitle","PageSub","Output","Status","DashBtn","SystemBtn","ProcBtn","MinecraftBtn","ScanBtn","ExitBtn","RefreshBtn"
$ui = @{}
foreach ($n in $uiNames) { $ui[$n] = $window.FindName($n) }

# Animated TraceX mark
$rot = New-Object System.Windows.Media.Animation.DoubleAnimation
$rot.From = -6; $rot.To = 6
$rot.Duration = [TimeSpan]::FromSeconds(2.2)
$rot.AutoReverse = $true
$rot.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever
$ui.XRotation.BeginAnimation([Windows.Media.RotateTransform]::AngleProperty, $rot)

function Get-Scan {
    $os = Get-CimInstance Win32_OperatingSystem
    $procs = @(Get-Process -ErrorAction SilentlyContinue | Sort-Object ProcessName)
    $java = @(Get-Process -Name java,javaw -ErrorAction SilentlyContinue)
    $mcPath = Join-Path $env:APPDATA ".minecraft"
    [PSCustomObject]@{
        Computer = $env:COMPUTERNAME
        User = $env:USERNAME
        OS = $os.Caption
        Boot = $os.LastBootUpTime
        Time = Get-Date
        Processes = $procs
        JavaCount = $java.Count
        MinecraftPath = $mcPath
        MinecraftFound = Test-Path $mcPath
    }
}
$script:data = Get-Scan

function Render-Page([string]$title, [string]$subtitle, [string]$content) {
    $ui.PageTitle.Text = $title
    $ui.PageSub.Text = $subtitle
    $ui.Output.Text = $content
    $ui.Status.Text = "STATUS • READY"
}
function Page-Dashboard {
    if (-not $script:data) { $script:data = Get-Scan }
    $d = $script:data
    $text = @"
=== TraceX | SYSTEM ===
PC:                 $($d.Computer)
Gebruiker:          $($d.User)
Windows:            $($d.OS)
Laatst opgestart:   $($d.Boot)
Tool gestart:       $($d.Time)

=== SCAN OVERVIEW ===
Actieve processen:  $($d.Processes.Count)
Java-processen:     $($d.JavaCount)
Minecraft map:      $(if ($d.MinecraftFound) {'Gevonden'} else {'Niet gevonden'})

[OK] Alleen lokale, read-only informatie.
"@
    Render-Page "TraceX Dashboard" "Systeemoverzicht en scanstatus." $text
}
function Page-System {
    if (-not $script:data) { $script:data = Get-Scan }
    $d = $script:data
    Render-Page "Systeeminformatie" "Lokale Windows- en gebruikersgegevens." @"
=== Systeem ===
PC:                 $($d.Computer)
Gebruiker:          $($d.User)
Windows:            $($d.OS)
Laatst opgestart:   $($d.Boot)
Scan tijd:          $($d.Time)

Geen wijzigingen aangebracht.
"@
}
function Page-Processes {
    if (-not $script:data) { $script:data = Get-Scan }
    $lines = $script:data.Processes | Select-Object -First 100 ProcessName,Id |
        Format-Table -AutoSize | Out-String
    Render-Page "Draaiende processen" "Naam en PID van lokale processen (maximaal 100 weergegeven)." @"
Java-processen actief: $($script:data.JavaCount)

$lines
"@
}
function Page-Minecraft {
    if (-not $script:data) { $script:data = Get-Scan }
    $exists = if ($script:data.MinecraftFound) { "Map gevonden" } else { "Map niet gevonden" }
    Render-Page "Minecraft" "Controle van de standaard Minecraft-map." @"
Map:
$($script:data.MinecraftPath)

Status: $exists

TraceX leest alleen het bestaan van de map uit.
"@
}
function Refresh-Scan {
    $ui.Status.Text = "STATUS • SCANNING..."
    $window.Dispatcher.Invoke([Action]{}, [Windows.Threading.DispatcherPriority]::Background)
    $script:data = Get-Scan
    Page-Dashboard
    $ui.Status.Text = "STATUS • SCAN COMPLETE"
}

$ui.DashBtn.Add_Click({ Page-Dashboard })
$ui.SystemBtn.Add_Click({ Page-System })
$ui.ProcBtn.Add_Click({ Page-Processes })
$ui.MinecraftBtn.Add_Click({ Page-Minecraft })
$ui.ScanBtn.Add_Click({ Refresh-Scan })
$ui.RefreshBtn.Add_Click({ Refresh-Scan })
$ui.ExitBtn.Add_Click({ $window.Close() })

Page-Dashboard
[void]$window.ShowDialog()
'''
with open("/mnt/data/TraceX.ps1", "w", encoding="utf-8-sig") as f:
    f.write(script)
print("Created TraceX.ps1")
