# TraceX ScreenShare Scanner
# PowerShell WPF interface - local, read-only diagnostics.
# Run with: powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\TraceX.ps1"

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX | ScreenShare Scanner"
        Height="650" Width="980" MinHeight="580" MinWidth="850"
        WindowStartupLocation="CenterScreen"
        Background="#071321" Foreground="#F3F8FF">
  <Window.Resources>
    <Style x:Key="NavButton" TargetType="Button">
      <Setter Property="Background" Value="#102A46"/>
      <Setter Property="Foreground" Value="#EAF4FF"/>
      <Setter Property="BorderBrush" Value="#267FEA"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="15,12"/>
      <Setter Property="Margin" Value="0,6,0,0"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Border" Background="{TemplateBinding Background}"
                    BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}"
                    CornerRadius="8" Padding="{TemplateBinding Padding}">
              <ContentPresenter VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Border" Property="Background" Value="#19416B"/>
                <Setter TargetName="Border" Property="BorderBrush" Value="#70B7FF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Border" Property="Background" Value="#20568A"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="ActionButton" TargetType="Button">
      <Setter Property="Background" Value="#1765B5"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderBrush" Value="#69B5FF"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="16,9"/>
      <Setter Property="Margin" Value="5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
  </Window.Resources>

  <Grid Margin="24">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <DockPanel Grid.Row="0" Margin="0,0,0,20">
      <StackPanel Orientation="Horizontal">
        <Border Width="62" Height="62" CornerRadius="14" Background="#102F50"
                BorderBrush="#328EF2" BorderThickness="1" Margin="0,0,14,0">
          <TextBlock x:Name="LogoX" Text="X" FontSize="43" FontWeight="Bold"
                     Foreground="#69B5FF" HorizontalAlignment="Center"
                     VerticalAlignment="Center" RenderTransformOrigin="0.5,0.5">
            <TextBlock.RenderTransform>
              <RotateTransform x:Name="XRotation"/>
            </TextBlock.RenderTransform>
          </TextBlock>
        </Border>
        <StackPanel VerticalAlignment="Center">
          <TextBlock Text="TraceX" FontSize="30" FontWeight="Bold"/>
          <TextBlock Text="SCREENSHARE SCANNER  /  VERSION 1.0"
                     FontSize="10" Foreground="#79BFFF"/>
        </StackPanel>
      </StackPanel>
      <Border DockPanel.Dock="Right" Background="#102A46" BorderBrush="#267FEA"
              BorderThickness="1" CornerRadius="15" Padding="12,7"
              VerticalAlignment="Center">
        <TextBlock Text="●  LOCAL  •  READ-ONLY" Foreground="#91C9FF"
                   FontSize="11" FontWeight="Bold"/>
      </Border>
    </DockPanel>

    <Grid Grid.Row="1">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="218"/>
        <ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>

      <StackPanel Grid.Column="0">
        <TextBlock Text="TRACE MENU" Foreground="#79BFFF" FontSize="11"
                   FontWeight="Bold" Margin="3,0,0,8"/>
        <Button x:Name="DashBtn" Style="{StaticResource NavButton}" Content="▦   Dashboard"/>
        <Button x:Name="SystemBtn" Style="{StaticResource NavButton}" Content="▣   Systeem"/>
        <Button x:Name="ProcBtn" Style="{StaticResource NavButton}" Content="≡   Processen"/>
        <Button x:Name="MinecraftBtn" Style="{StaticResource NavButton}" Content="◆   Minecraft"/>
        <Button x:Name="ScanBtn" Style="{StaticResource NavButton}" Content="⟳   Scan uitvoeren"/>
        <Button x:Name="ExitBtn" Style="{StaticResource NavButton}" Content="×   Afsluiten"/>
        <Border Background="#0C2036" BorderBrush="#1D4B78" BorderThickness="1"
                CornerRadius="9" Padding="12" Margin="0,22,0,0">
          <StackPanel>
            <TextBlock Text="TRACEX INFO" Foreground="#79BFFF"
                       FontSize="10" FontWeight="Bold"/>
            <TextBlock Text="Lokale controle. Geen bestanden verwijderen en geen gegevens uploaden."
                       Foreground="#AFC9E5" FontSize="11" TextWrapping="Wrap"
                       Margin="0,7,0,0"/>
          </StackPanel>
        </Border>
      </StackPanel>

      <Border Grid.Column="1" Margin="18,0,0,0" Background="#0C1E32"
              BorderBrush="#1D4B78" BorderThickness="1" CornerRadius="13" Padding="21">
        <Grid>
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
          </Grid.RowDefinitions>
          <StackPanel>
            <TextBlock x:Name="PageTitle" Text="TraceX Dashboard"
                       FontSize="24" FontWeight="SemiBold"/>
            <TextBlock x:Name="PageSub"
                       Text="Systeemoverzicht en scanstatus."
                       Foreground="#BBD4F1" Margin="0,7,0,16"
                       TextWrapping="Wrap"/>
          </StackPanel>
          <TextBox x:Name="Output" Grid.Row="1" IsReadOnly="True"
                   TextWrapping="Wrap" AcceptsReturn="True"
                   FontFamily="Consolas" FontSize="13"
                   Background="#071525" Foreground="#E0EEFF"
                   BorderBrush="#193E65" Padding="15"
                   VerticalScrollBarVisibility="Auto"/>
          <DockPanel Grid.Row="2" Margin="0,12,0,0">
            <TextBlock x:Name="Status" Text="STATUS  •  READY"
                       Foreground="#79BFFF" FontWeight="Bold"
                       VerticalAlignment="Center"/>
            <Button x:Name="RefreshBtn" Content="Refresh scan"
                    Style="{StaticResource ActionButton}" DockPanel.Dock="Right"/>
          </DockPanel>
        </Grid>
      </Border>
    </Grid>

    <DockPanel Grid.Row="2" Margin="0,15,0,0">
      <TextBlock Text="TraceX  |  Personal local diagnostics"
                 Foreground="#6687A9" FontSize="10"/>
      <TextBlock Text="BLUE / WHITE EDITION" Foreground="#6687A9"
                 FontSize="10" HorizontalAlignment="Right"/>
    </DockPanel>
  </Grid>
</Window>
"@

try {
    $reader = New-Object System.Xml.XmlNodeReader $xaml
    $window = [Windows.Markup.XamlReader]::Load($reader)
}
catch {
    Write-Host "TraceX kon het venster niet laden:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "Controleer of Windows PowerShell 5.1 wordt gebruikt." -ForegroundColor Yellow
    Read-Host "Druk op Enter om af te sluiten"
    exit 1
}

$names = @(
    "XRotation", "PageTitle", "PageSub", "Output", "Status",
    "DashBtn", "SystemBtn", "ProcBtn", "MinecraftBtn",
    "ScanBtn", "ExitBtn", "RefreshBtn"
)
$ui = @{}
foreach ($name in $names) {
    $ui[$name] = $window.FindName($name)
}

# Subtle, continuous X animation.
$rotation = New-Object System.Windows.Media.Animation.DoubleAnimation
$rotation.From = -9
$rotation.To = 9
$rotation.Duration = [TimeSpan]::FromSeconds(2.4)
$rotation.AutoReverse = $true
$rotation.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever
$ui.XRotation.BeginAnimation(
    [Windows.Media.RotateTransform]::AngleProperty, $rotation
)

# Soft blue glow pulse around the X logo.
$glow = New-Object System.Windows.Media.Animation.DoubleAnimation
$glow.From = 0.35
$glow.To = 1.0
$glow.Duration = [TimeSpan]::FromSeconds(1.8)
$glow.AutoReverse = $true
$glow.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever
$ui.LogoX.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $glow)

function Get-TraceXScan {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $processes = @(Get-Process -ErrorAction SilentlyContinue |
        Sort-Object ProcessName)
    $java = @(Get-Process -Name java, javaw -ErrorAction SilentlyContinue)
    $minecraftPath = Join-Path $env:APPDATA ".minecraft"

    [PSCustomObject]@{
        Computer = $env:COMPUTERNAME
        User = $env:USERNAME
        OS = if ($os) { $os.Caption } else { "Niet beschikbaar" }
        Boot = if ($os) { $os.LastBootUpTime } else { "Niet beschikbaar" }
        ScanTime = Get-Date
        Processes = $processes
        JavaCount = $java.Count
        MinecraftPath = $minecraftPath
        MinecraftFound = Test-Path -LiteralPath $minecraftPath
    }
}

$script:scanData = Get-TraceXScan

function Show-TraceXPage {
    param(
        [string]$Title,
        [string]$Subtitle,
        [string]$Content
    )
    $ui.PageTitle.Text = $Title
    $ui.PageSub.Text = $Subtitle
    $ui.Output.Text = $Content
    $ui.Status.Text = "STATUS  •  READY"
}

function Show-Dashboard {
    if (-not $script:scanData) { $script:scanData = Get-TraceXScan }
    $d = $script:scanData
    $mcStatus = if ($d.MinecraftFound) { "Gevonden" } else { "Niet gevonden" }

    $content = @"
==================== TRACEX / OVERVIEW ====================

PC-NAAM:             $($d.Computer)
GEBRUIKER:           $($d.User)
WINDOWS:             $($d.OS)
LAATSTE OPSTART:     $($d.Boot)
SCAN TIJD:           $($d.ScanTime)

======================= SCAN RESULT ========================

ACTIEVE PROCESSEN:   $($d.Processes.Count)
JAVA PROCESSEN:      $($d.JavaCount)
MINECRAFT MAP:       $mcStatus

[OK] Alleen lokale, read-only informatie.
============================================================
"@
    Show-TraceXPage "TraceX Dashboard" "Systeemoverzicht en scanstatus." $content
}

function Show-System {
    if (-not $script:scanData) { $script:scanData = Get-TraceXScan }
    $d = $script:scanData
    $content = @"
==================== SYSTEM INFORMATION ===================

PC-NAAM:             $($d.Computer)
GEBRUIKER:           $($d.User)
WINDOWS:             $($d.OS)
LAATSTE OPSTART:     $($d.Boot)
SCAN TIJD:           $($d.ScanTime)

TraceX heeft geen systeeminstellingen aangepast.
============================================================
"@
    Show-TraceXPage "Systeeminformatie" "Lokale Windows- en gebruikersgegevens." $content
}

function Show-Processes {
    if (-not $script:scanData) { $script:scanData = Get-TraceXScan }
    $lines = $script:scanData.Processes |
        Select-Object -First 100 ProcessName, Id |
        Format-Table -AutoSize | Out-String

    $content = @"
====================== RUNNING PROCESSES ==================

Java-processen actief: $($script:scanData.JavaCount)

$lines
Maximaal 100 processen worden weergegeven.
============================================================
"@
    Show-TraceXPage "Draaiende processen" "Naam en PID van lokale processen." $content
}

function Show-Minecraft {
    if (-not $script:scanData) { $script:scanData = Get-TraceXScan }
    $status = if ($script:scanData.MinecraftFound) {
        "Map gevonden"
    } else {
        "Map niet gevonden"
    }
    $content = @"
======================== MINECRAFT ========================

STANDAARD MAP:
$($script:scanData.MinecraftPath)

STATUS: $status

TraceX controleert alleen of deze map bestaat.
Er worden geen Minecraft-bestanden geopend of gewijzigd.
============================================================
"@
    Show-TraceXPage "Minecraft" "Controle van de standaard Minecraft-map." $content
}

function Invoke-TraceXScan {
    $ui.Status.Text = "STATUS  •  SCANNING..."
    $window.Dispatcher.Invoke(
        [Action]{},
        [Windows.Threading.DispatcherPriority]::Background
    )
    $script:scanData = Get-TraceXScan
    Show-Dashboard
    $ui.Status.Text = "STATUS  •  SCAN COMPLETE"
}

$ui.DashBtn.Add_Click({ Show-Dashboard })
$ui.SystemBtn.Add_Click({ Show-System })
$ui.ProcBtn.Add_Click({ Show-Processes })
$ui.MinecraftBtn.Add_Click({ Show-Minecraft })
$ui.ScanBtn.Add_Click({ Invoke-TraceXScan })
$ui.RefreshBtn.Add_Click({ Invoke-TraceXScan })
$ui.ExitBtn.Add_Click({ $window.Close() })

Show-Dashboard
[void]$window.ShowDialog()
