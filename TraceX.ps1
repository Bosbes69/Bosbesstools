#requires -Version 5.1
<#
    TraceX - Screenshare tool met menu
    - Alleen-lezen: wijzigt of verwijdert niets
    - Stuurt niets over het netwerk
    - Rapport wordt lokaal opgeslagen (bureaublad) en alleen als je dat kiest
    Draai als Administrator voor Prefetch, BAM en Event Logs.
#>

$ErrorActionPreference = 'SilentlyContinue'
$Host.UI.RawUI.WindowTitle = 'TraceX'

# ================= Instellingen =================
$Version  = '1.0'
$DaysBack = 7

$Keywords = @(
    'vape','meteor','wurst','impact','liquidbounce','aristois','futureclient',
    'novoline','rise','sigma','astolfo','azura','entropy','drip','slinky',
    'autoclicker','auto-clicker','killaura','aimassist','triggerbot',#requires -Version 5.1
<#
    TraceX - screenshare tool (GUI)
    - Eigen scans: alleen-lezen, draaien in het venster, niets wordt verstuurd
    - Tool-launcher: downloadt bekende forensische tools van hun eigen bronnen
    - Geen verborgen code, geen Defender-uitsluitingen, geen remote scripts
    Start PowerShell als Administrator voor Prefetch, BAM en Event Logs.
#>

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml
Add-Type -AssemblyName System.IO.Compression.FileSystem
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ErrorActionPreference = 'SilentlyContinue'

# ===================== Instellingen =====================
$script:Version  = '1.0'
$script:DaysBack = 7
$script:ToolsDir = Join-Path $env:USERPROFILE 'Downloads\TraceX_Tools'

$script:Keywords = @(
    'vape','meteor','wurst','impact','liquidbounce','aristois','futureclient',
    'novoline','rise','sigma','astolfo','azura','entropy','drip','slinky',
    'autoclicker','auto-clicker','killaura','aimassist','triggerbot',
    'xray','freecam','cheatengine','injector','dllinject','jnic','ghostclient'
)
$script:WeakKeywords  = @('rise','sigma','drip','impact','entropy','xray')
$script:JarTerms      = @('killaura','aimassist','autoclicker','triggerbot','reach','velocity','scaffold','nofall','antiknockback','hitbox')
$script:CheatDomains  = @('vape.gg','meteorclient.com','liquidbounce.net','wurstclient.net','aristois.net','novoline.wtf','rise.today')
$script:CheckServices = [ordered]@{
    'SysMain'  = 'Prefetch/Superfetch'
    'EventLog' = 'Windows Event Log'
    'DPS'      = 'Diagnostic Policy Service'
    'PcaSvc'   = 'Program Compatibility Assistant'
    'bam'      = 'Background Activity Moderator'
}

# ===================== State =====================
$script:Score    = 0
$script:Findings = New-Object System.Collections.Generic.List[string]
$script:Log      = New-Object System.Collections.Generic.List[string]
$script:Busy     = $false
$script:Category = 'Scanner'
$script:isAdmin  = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)

$script:Colors = @{
    Cyan='#22D3EE'; Yellow='#FACC15'; Green='#4ADE80'; Gray='#9CA3AF'
    DarkGray='#6B7280'; Red='#F87171'; Magenta='#C084FC'; White='#E5E7EB'
}

# ===================== XAML =====================
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Width="1200" Height="760" MinWidth="1200" MinHeight="760"
        WindowStartupLocation="CenterScreen" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" ResizeMode="CanMinimize" FontFamily="Segoe UI">
  <Window.Resources>
    <Style x:Key="CardBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="#121A33" BorderBrush="#1E2A4A" BorderThickness="1" CornerRadius="10">
            <ContentPresenter/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="Bd" Property="BorderBrush" Value="#22D3EE"/>
              <Setter TargetName="Bd" Property="Background" Value="#16224A"/>
            </Trigger>
            <Trigger Property="IsPressed" Value="True">
              <Setter TargetName="Bd" Property="Background" Value="#0E1730"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
    <Style x:Key="NavBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Height" Value="38"/>
      <Setter Property="Margin" Value="0,0,0,3"/>
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="Foreground" Value="#9CA3AF"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="8">
            <ContentPresenter HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="Bd" Property="Opacity" Value="0.8"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
    <Style x:Key="GhostBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Height" Value="32"/>
      <Setter Property="Margin" Value="0,0,0,4"/>
      <Setter Property="Foreground" Value="#9CA3AF"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="Transparent" BorderBrush="#1E2A4A" BorderThickness="1" CornerRadius="8">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="Bd" Property="BorderBrush" Value="#22D3EE"/>
              <Setter Property="Foreground" Value="#22D3EE"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
    <Style x:Key="TitleBtn" TargetType="Button">
      <Setter Property="Width" Value="42"/><Setter Property="Height" Value="38"/>
      <Setter Property="Foreground" Value="#9CA3AF"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Bd" Background="Transparent">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="Bd" Property="Background" Value="#1E2A4A"/>
              <Setter Property="Foreground" Value="#22D3EE"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
  </Window.Resources>

  <Border Background="#0B1020" BorderBrush="#1E2A4A" BorderThickness="1" CornerRadius="12">
    <Grid>
      <Grid.RowDefinitions><RowDefinition Height="40"/><RowDefinition Height="*"/></Grid.RowDefinitions>

      <!-- Titelbalk -->
      <Border x:Name="TitleBar" Grid.Row="0" Background="#0E1530" CornerRadius="12,12,0,0">
        <Grid Margin="16,0,0,0">
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
            <TextBlock Text="&lt;/&gt;" FontFamily="Consolas" FontWeight="Bold" Foreground="#22D3EE" FontSize="14"/>
            <TextBlock Text="  TraceX" FontWeight="SemiBold" Foreground="#E5E7EB" FontSize="13"/>
            <TextBlock x:Name="VerText" Text="" Foreground="#6B7280" FontSize="11" Margin="8,2,0,0"/>
          </StackPanel>
          <StackPanel Grid.Column="1" Orientation="Horizontal">
            <Button x:Name="MinBtn"   Style="{StaticResource TitleBtn}" Content="&#x2013;"/>
            <Button x:Name="CloseBtn" Style="{StaticResource TitleBtn}" Content="&#x2715;"/>
          </StackPanel>
        </Grid>
      </Border>

      <Grid Grid.Row="1">
        <Grid.ColumnDefinitions><ColumnDefinition Width="215"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>

        <!-- Zijbalk -->
        <Border Grid.Column="0" Background="#0E1530" BorderBrush="#1E2A4A" BorderThickness="0,0,1,0" CornerRadius="0,0,0,12">
          <Grid Margin="12,16,12,14">
            <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
            <StackPanel Grid.Row="0" Margin="6,0,0,18">
              <TextBlock Text="TraceX" FontSize="26" FontWeight="Bold" Foreground="#22D3EE"/>
              <TextBlock Text="screenshare scanner" FontSize="11" Foreground="#6B7280" Margin="2,0,0,0"/>
            </StackPanel>
            <StackPanel x:Name="NavPanel" Grid.Row="1"/>
            <StackPanel Grid.Row="2">
              <Border x:Name="AdminPill" CornerRadius="6" Padding="8,5" Margin="0,0,0,10" Background="#2A1620">
                <TextBlock x:Name="AdminText" FontSize="11" Foreground="#F87171" TextWrapping="Wrap"/>
              </Border>
              <Button x:Name="SaveBtn"   Style="{StaticResource GhostBtn}" Content="Rapport opslaan"/>
              <Button x:Name="ClearBtn"  Style="{StaticResource GhostBtn}" Content="Log wissen"/>
              <Button x:Name="ResetBtn"  Style="{StaticResource GhostBtn}" Content="Score resetten"/>
              <Button x:Name="FolderBtn" Style="{StaticResource GhostBtn}" Content="Open tools-map"/>
            </StackPanel>
          </Grid>
        </Border>

        <!-- Hoofdpaneel -->
        <Grid Grid.Column="1" Margin="20,16,20,16">
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/><RowDefinition Height="14"/><RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/><RowDefinition Height="200"/>
          </Grid.RowDefinitions>

          <!-- Kop -->
          <Grid Grid.Row="0">
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/><ColumnDefinition Width="260"/><ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <StackPanel VerticalAlignment="Center">
              <TextBlock x:Name="CatTitle" FontSize="22" FontWeight="SemiBold" Foreground="#E5E7EB"/>
              <TextBlock x:Name="CatSub" FontSize="11" Foreground="#6B7280" Margin="0,2,0,0"/>
            </StackPanel>
            <Border Grid.Column="1" Background="#121A33" BorderBrush="#1E2A4A" BorderThickness="1" CornerRadius="8" Margin="0,0,12,0" Height="38">
              <Grid>
                <TextBlock x:Name="SearchHint" Text="Zoeken...  (Ctrl+F)" Foreground="#6B7280" FontSize="12" VerticalAlignment="Center" Margin="12,0,0,0" IsHitTestVisible="False"/>
                <TextBox x:Name="SearchBox" Background="Transparent" Foreground="#E5E7EB" CaretBrush="#22D3EE" BorderThickness="0" FontSize="12" VerticalContentAlignment="Center" Padding="10,0"/>
              </Grid>
            </Border>
            <Border Grid.Column="2" Background="#121A33" BorderBrush="#1E2A4A" BorderThickness="1" CornerRadius="8" Padding="14,0" Height="38">
              <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                <TextBlock Text="Score " Foreground="#6B7280" FontSize="12" VerticalAlignment="Center"/>
                <TextBlock x:Name="ScoreText" Text="0" FontSize="16" FontWeight="Bold" Foreground="#4ADE80" VerticalAlignment="Center"/>
                <TextBlock x:Name="VerdictText" Text="  LAAG" FontSize="11" FontWeight="SemiBold" Foreground="#4ADE80" VerticalAlignment="Center"/>
              </StackPanel>
            </Border>
          </Grid>

          <!-- Tegels -->
          <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
            <WrapPanel x:Name="Cards"/>
          </ScrollViewer>
          <TextBlock x:Name="NoResults" Grid.Row="2" Text="Niets gevonden." Foreground="#6B7280" FontSize="13"
                     HorizontalAlignment="Center" VerticalAlignment="Center" Visibility="Collapsed"/>

          <!-- Voortgang -->
          <StackPanel x:Name="ProgPanel" Grid.Row="3" Margin="0,10,0,0" Visibility="Collapsed">
            <TextBlock x:Name="ProgText" Foreground="#9CA3AF" FontSize="11" FontFamily="Consolas" Margin="0,0,0,4"/>
            <ProgressBar x:Name="Prog" Height="5" Minimum="0" Maximum="100" Foreground="#22D3EE" Background="#121A33" BorderThickness="0"/>
          </StackPanel>

          <!-- Log -->
          <Border Grid.Row="4" Background="#070B16" BorderBrush="#1E2A4A" BorderThickness="1" CornerRadius="8" Margin="0,10,0,0" Padding="10,8">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
              <TextBlock Text="ACTIVITEIT" FontSize="9" FontWeight="Bold" Foreground="#4B5563" FontFamily="Consolas" Margin="0,0,0,4"/>
              <RichTextBox x:Name="LogBox" Grid.Row="1" Background="Transparent" BorderThickness="0" IsReadOnly="True"
                           FontFamily="Consolas" FontSize="11.5" Foreground="#9CA3AF" VerticalScrollBarVisibility="Auto"/>
            </Grid>
          </Border>
        </Grid>
      </Grid>
    </Grid>
  </Border>
</Window>
'@

$script:W = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
foreach ($n in 'TitleBar','VerText','MinBtn','CloseBtn','NavPanel','AdminPill','AdminText','SaveBtn','ClearBtn','ResetBtn','FolderBtn',
               'CatTitle','CatSub','SearchHint','SearchBox','ScoreText','VerdictText','Cards','NoResults','ProgPanel','ProgText','Prog','LogBox') {
    Set-Variable -Name "U_$n" -Value $script:W.FindName($n) -Scope Script
}

# ===================== UI-hulpfuncties =====================
function Pump {
    $script:W.Dispatcher.Invoke([Windows.Threading.DispatcherPriority]::Background, [Action]{}) | Out-Null
}
function Br([string]$hex) {
    $b = New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color][Windows.Media.ColorConverter]::ConvertFromString($hex))
    return $b
}
function Out-Line([string]$Text, [string]$Color = 'Gray') {
    $script:Log.Add($Text)
    $p = New-Object Windows.Documents.Paragraph
    $p.Margin = New-Object Windows.Thickness(0)
    $hex = $script:Colors[$Color]; if (-not $hex) { $hex = '#9CA3AF' }
    $r = New-Object Windows.Documents.Run($Text)
    $r.Foreground = Br $hex
    $p.Inlines.Add($r)
    $script:U_LogBox.Document.Blocks.Add($p)
    $script:U_LogBox.ScrollToEnd()
    Pump
}
function Set-Progress([double]$Pct, [string]$Text) {
    $script:U_ProgPanel.Visibility = 'Visible'
    $script:U_Prog.Value = $Pct
    $script:U_ProgText.Text = $Text
}
function Hide-Progress { $script:U_ProgPanel.Visibility = 'Collapsed'; $script:U_Prog.Value = 0 }

function Update-ScoreUI {
    $s = $script:Score
    if     ($s -ge 10) { $v = 'HOOG';   $c = '#F87171' }
    elseif ($s -ge 4)  { $v = 'MIDDEL'; $c = '#FACC15' }
    else               { $v = 'LAAG';   $c = '#4ADE80' }
    $script:U_ScoreText.Text = "$s"
    $script:U_ScoreText.Foreground   = Br $c
    $script:U_VerdictText.Text       = "  $v"
    $script:U_VerdictText.Foreground = Br $c
}

# ===================== Scan-hulpfuncties =====================
function Header([string]$Title) { Out-Line ''; Out-Line ("=== {0} ===" -f $Title) 'Cyan' }
function Flag([string]$Text, [int]$Weight = 1) {
    $script:Score += $Weight
    $script:Findings.Add($Text)
    Out-Line ("[!] (+{0}) {1}" -f $Weight, $Text) 'Yellow'
    Update-ScoreUI
}
function Ok([string]$Text)   { Out-Line ("[ok] {0}" -f $Text) 'Green' }
function Info([string]$Text) { Out-Line ("[i]  {0}" -f $Text) 'Gray' }

function Match-Keyword([string]$Text) {
    if (-not $Text) { return $null }
    foreach ($k in $script:Keywords) { if ($Text -match [regex]::Escape($k)) { return $k } }
    return $null
}
function Weight-For([string]$Keyword, [int]$Strong = 3) {
    if ($script:WeakKeywords -contains $Keyword) { return 1 }
    return $Strong
}
function Need-Admin([string]$What) {
    if (-not $script:isAdmin) { Info ("{0}: overgeslagen (start PowerShell als Administrator)" -f $What); return $false }
    return $true
}
function Get-McRoots {
    @("$env:APPDATA\.minecraft","$env:APPDATA\.tlauncher","$env:APPDATA\PrismLauncher","$env:APPDATA\ModrinthApp",
      "$env:APPDATA\.lunarclient","$env:USERPROFILE\.lunarclient","$env:APPDATA\.feather") | Where-Object { Test-Path $_ }
}

# ===================== Eigen scans =====================
function Scan-System {
    Header 'Systeem'
    $os = Get-CimInstance Win32_OperatingSystem
    $boot = $os.LastBootUpTime
    Info ("PC: {0} | Gebruiker: {1}" -f $env:COMPUTERNAME, $env:USERNAME)
    Info ("Windows: {0}" -f $os.Caption)
    Info ("Laatst opgestart: {0}" -f $boot)
    Info ("Tool gestart: {0}" -f (Get-Date))
    Info ("Admin: {0}" -f $script:isAdmin)
    if (((Get-Date) - $boot).TotalMinutes -lt 30) { Flag 'PC is minder dan 30 minuten geleden herstart' 1 }
}

function Scan-Processes {
    Header 'Draaiende processen'
    $procs = Get-Process | Select-Object Name, Id, Path, MainWindowTitle
    $hit = $false
    foreach ($p in $procs) {
        $k = Match-Keyword ("{0} {1} {2}" -f $p.Name, $p.Path, $p.MainWindowTitle)
        if ($k) { $hit = $true; Flag ("Proces '{0}' (PID {1}) matcht '{2}'  {3}" -f $p.Name, $p.Id, $k, $p.Path) (Weight-For $k 4) }
    }
    if (-not $hit) { Ok 'Geen verdachte processen gevonden' }
    Info ("Java-processen actief: {0}" -f @($procs | Where-Object { $_.Name -match '^javaw?$' }).Count)
}

function Scan-Minecraft {
    Header 'Minecraft mappen'
    $roots = Get-McRoots
    if (-not $roots) { Info 'Geen standaard Minecraft-mappen gevonden'; return }
    foreach ($root in $roots) {
        Info ("Map: {0}" -f $root)
        foreach ($j in (Get-ChildItem $root -Recurse -Include *.jar -ErrorAction SilentlyContinue)) {
            $k = Match-Keyword $j.Name
            if ($k) { Flag ("Jar met verdachte naam: {0} (matcht '{1}')" -f $j.FullName, $k) (Weight-For $k 4) }
        }
        $versions = Join-Path $root 'versions'
        if (Test-Path $versions) {
            Get-ChildItem $versions -Directory | ForEach-Object {
                $k = Match-Keyword $_.Name
                if ($k) { Flag ("Verdachte versie-map: {0}" -f $_.Name) (Weight-For $k 3) }
            }
        }
        $modsDir = Join-Path $root 'mods'
        if (Test-Path $modsDir) {
            foreach ($m in (Get-ChildItem $modsDir -Filter *.jar)) {
                if ($m.LastWriteTime -gt (Get-Date).AddHours(-2)) {
                    Flag ("Mod in de laatste 2 uur aangepast: {0} ({1})" -f $m.Name, $m.LastWriteTime) 1
                }
                try {
                    $zip = [IO.Compression.ZipFile]::OpenRead($m.FullName)
                    $hits = @($zip.Entries | Where-Object {
                        $n = $_.FullName.ToLower()
                        $script:JarTerms | Where-Object { $n -match [regex]::Escape($_) }
                    } | Select-Object -First 3)
                    $zip.Dispose()
                    foreach ($h in $hits) { Flag ("In {0} zit '{1}'" -f $m.Name, $h.FullName) 3 }
                } catch { }
            }
        }
        $logFile = Join-Path $root 'logs\latest.log'
        if (Test-Path $logFile) {
            $pattern = ($script:Keywords | ForEach-Object { [regex]::Escape($_) }) -join '|'
            foreach ($l in (Select-String -Path $logFile -Pattern $pattern | Select-Object -First 5)) {
                $t = $l.Line.Trim()
                Flag ("latest.log regel {0}: {1}" -f $l.LineNumber, $t.Substring(0, [Math]::Min(120, $t.Length))) 1
            }
        }
    }
}

function Scan-ModHashes {
    Header 'Mod hashes (SHA256)'
    $any = $false
    foreach ($root in (Get-McRoots)) {
        $modsDir = Join-Path $root 'mods'
        if (-not (Test-Path $modsDir)) { continue }
        Info ("Map: {0}" -f $modsDir)
        foreach ($m in (Get-ChildItem $modsDir -Filter *.jar)) {
            $any = $true
            $h = (Get-FileHash $m.FullName -Algorithm SHA256).Hash
            Info ("{0} | {1} KB | {2} | {3}" -f $m.Name, [math]::Round($m.Length/1KB), $m.LastWriteTime.ToString('yyyy-MM-dd HH:mm'), $h)
        }
    }
    if (-not $any) { Info 'Geen mods gevonden' }
}

function Scan-RecentFiles {
    Header ("Recente bestanden (laatste {0} dagen)" -f $script:DaysBack)
    $dirs = @("$env:USERPROFILE\Downloads","$env:USERPROFILE\Desktop","$env:TEMP") | Where-Object { Test-Path $_ }
    $since = (Get-Date).AddDays(-$script:DaysBack)
    $found = $false
    foreach ($d in $dirs) {
        Info ("Scannen: {0}" -f $d)
        Get-ChildItem $d -Recurse -File -Include *.exe,*.jar,*.dll,*.zip,*.rar,*.7z -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -gt $since -and $_.FullName -notlike "$($script:ToolsDir)*" } |
            ForEach-Object {
                $k = Match-Keyword $_.Name
                if ($k) { $found = $true; Flag ("Recent bestand: {0} (matcht '{1}')" -f $_.FullName, $k) (Weight-For $k 3) }
            }
    }
    if (-not $found) { Ok 'Geen verdachte recente bestanden' }
}

function Scan-RecentLnk {
    Header 'Windows Recent'
    $dir = "$env:APPDATA\Microsoft\Windows\Recent"
    if (-not (Test-Path $dir)) { Info 'Recent-map niet gevonden'; return }
    $found = $false
    Get-ChildItem $dir -Filter *.lnk | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-$script:DaysBack) } | ForEach-Object {
        $k = Match-Keyword $_.Name
        if ($k) { $found = $true; Flag ("Recent geopend: {0} ({1})" -f $_.Name, $_.LastWriteTime) (Weight-For $k 2) }
    }
    if (-not $found) { Ok 'Geen verdachte recent geopende items' }
}

function Scan-Prefetch {
    Header 'Prefetch'
    if (-not (Need-Admin 'Prefetch')) { return }
    if (-not (Test-Path 'C:\Windows\Prefetch')) { Info 'Prefetch-map ontbreekt'; return }
    $pf = Get-ChildItem 'C:\Windows\Prefetch' -Filter *.pf
    Info ("Prefetch-bestanden: {0}" -f @($pf).Count)
    if (@($pf).Count -lt 20) { Flag 'Opvallend weinig Prefetch-bestanden (mogelijk gewist)' 3 }
    $hit = $false
    foreach ($f in $pf) {
        $k = Match-Keyword $f.Name
        if ($k) { $hit = $true; Flag ("Prefetch: {0} (laatst {1})" -f $f.Name, $f.LastWriteTime) (Weight-For $k 3) }
    }
    if (-not $hit) { Ok 'Geen verdachte Prefetch-items' }
}

function Scan-BAM {
    Header 'BAM (uitgevoerde programma''s)'
    if (-not (Need-Admin 'BAM')) { return }
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings'
    if (-not (Test-Path $base)) { Info 'BAM-sleutel niet gevonden'; return }
    $hit = $false; $count = 0
    foreach ($sid in (Get-ChildItem $base)) {
        $props = Get-ItemProperty $sid.PSPath
        foreach ($n in $props.PSObject.Properties) {
            if ($n.Name -notmatch '^\\Device|^[A-Z]:\\') { continue }
            $count++
            $when = $null
            if ($n.Value -is [byte[]] -and $n.Value.Length -ge 8) { $when = [datetime]::FromFileTime([BitConverter]::ToInt64($n.Value, 0)) }
            $k = Match-Keyword $n.Name
            if ($k) { $hit = $true; Flag ("BAM: {0} (laatst {1})" -f $n.Name, $when) (Weight-For $k 4) }
        }
    }
    Info ("BAM-items bekeken: {0}" -f $count)
    if (-not $hit) { Ok 'Geen verdachte BAM-items' }
}

function Scan-Dns {
    Header 'DNS-cache'
    $cache = Get-DnsClientCache
    if (-not $cache) { Info 'DNS-cache is leeg of niet leesbaar'; return }
    Info ("Items in DNS-cache: {0}" -f @($cache).Count)
    $hit = $false
    foreach ($e in $cache) {
        foreach ($d in $script:CheatDomains) {
            if ($e.Entry -like "*$d") { $hit = $true; Flag ("DNS-cache bevat {0}" -f $e.Entry) 3; break }
        }
    }
    if (-not $hit) { Ok 'Geen bekende cheat-domeinen in DNS-cache' }
}

function Scan-RecycleBin {
    Header 'Prullenbak'
    try {
        $shell = New-Object -ComObject Shell.Application
        $items = @($shell.NameSpace(0xA).Items())
        Info ("Items in prullenbak: {0}" -f $items.Count)
        foreach ($i in $items) {
            $k = Match-Keyword $i.Name
            if ($k) { Flag ("Prullenbak bevat '{0}' (matcht '{1}')" -f $i.Name, $k) (Weight-For $k 2) }
            $del = $i.ExtendedProperty('System.Recycle.DateDeleted')
            if ($del -and $del -gt (Get-Date).AddHours(-1)) { Flag ("Zojuist verwijderd: {0} ({1})" -f $i.Name, $del) 2 }
        }
    } catch { Info 'Prullenbak kon niet worden gelezen' }
}

function Scan-Services {
    Header 'Services'
    foreach ($name in $script:CheckServices.Keys) {
        $svc = Get-Service -Name $name
        if (-not $svc) { Info ("{0} ({1}): niet aanwezig" -f $name, $script:CheckServices[$name]); continue }
        if ($svc.Status -ne 'Running') { Flag ("Service {0} ({1}) staat op {2}" -f $name, $script:CheckServices[$name], $svc.Status) 2 }
        else { Ok ("{0} draait" -f $name) }
    }
}

function Scan-EventLogs {
    Header 'Event Logs'
    if (-not (Need-Admin 'Event Logs')) { return }
    $start = (Get-Date).AddDays(-$script:DaysBack)
    $a = Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=1102; StartTime=$start } -MaxEvents 5
    $b = Get-WinEvent -FilterHashtable @{ LogName='System';   Id=104;  StartTime=$start } -MaxEvents 5
    $any = $false
    foreach ($e in (@($a) + @($b))) { if ($e) { $any = $true; Flag ("Event log gewist op {0} (Event {1})" -f $e.TimeCreated, $e.Id) 4 } }
    if (-not $any) { Ok 'Geen gewiste logs in de afgelopen dagen' }
}

function Scan-Programs {
    Header 'Geinstalleerde programma''s'
    $keys = @('HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*')
    $apps = Get-ItemProperty $keys | Where-Object { $_.DisplayName }
    Info ("Geinstalleerde programma's: {0}" -f @($apps).Count)
    $hit = $false
    foreach ($a in $apps) {
        $k = Match-Keyword $a.DisplayName
        if ($k) { $hit = $true; Flag ("Programma geinstalleerd: {0} (matcht '{1}')" -f $a.DisplayName, $k) (Weight-For $k 3) }
    }
    if (-not $hit) { Ok 'Geen verdachte programma''s' }
}

function Scan-Usb {
    Header 'USB-geschiedenis'
    $devs = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR\*\*' | Where-Object { $_.FriendlyName }
    if (-not $devs) { Info 'Geen USB-opslag in de geschiedenis (of geen toegang)'; return }
    foreach ($d in $devs) { Info ("USB-opslag: {0}" -f $d.FriendlyName) }
}

function Show-Verdict {
    Header 'Uitslag'
    $s = $script:Score
    if     ($s -ge 10) { $v = 'HOOG: meerdere sterke aanwijzingen, handmatige controle nodig'; $c = 'Red' }
    elseif ($s -ge 4)  { $v = 'MIDDEL: een paar verdachte punten, kijk ze na';                 $c = 'Yellow' }
    else               { $v = 'LAAG: weinig tot niets gevonden';                              $c = 'Green' }
    Out-Line ("Score: {0}  ->  {1}" -f $s, $v) $c
    Out-Line 'Dit zijn aanwijzingen, geen bewijs. Controleer altijd handmatig.' 'DarkGray'
    Update-ScoreUI
}

function Show-Findings {
    Header 'Alle bevindingen'
    if ($script:Findings.Count -eq 0) { Ok 'Nog geen bevindingen'; return }
    $i = 1
    foreach ($f in $script:Findings) { Out-Line ("{0,2}. {1}" -f $i, $f) 'Yellow'; $i++ }
    Show-Verdict
}

function Scan-All {
    Scan-System; Scan-Processes; Scan-Minecraft; Scan-RecentFiles; Scan-RecentLnk
    Scan-Prefetch; Scan-BAM; Scan-Dns; Scan-RecycleBin; Scan-Services
    Scan-EventLogs; Scan-Programs; Scan-Usb
    Show-Verdict
}

# ===================== Tool-data =====================
function New-Tool($Name, $Desc, $Cat, $Type, $Url, [bool]$Admin = $false) {
    [pscustomobject]@{ Kind='Tool'; Name=$Name; Desc=$Desc; Cat=$Cat; Type=$Type; URL=$Url; Admin=$Admin; Action=$null }
}
function New-Scan($Name, $Desc, [scriptblock]$Action, [bool]$Admin = $false) {
    [pscustomobject]@{ Kind='Scan'; Name=$Name; Desc=$Desc; Cat='Scanner'; Type='Scan'; URL=$null; Admin=$Admin; Action=$Action }
}

$zim = 'https://download.ericzimmermanstools.com/net/'
$nir = 'https://www.nirsoft.net/utils/'

$script:Items = @(
    New-Scan 'Volledige scan'        'Draait alle eigen scans na elkaar'                { Scan-All }
    New-Scan 'Processen'             'Draaiende programma''s met verdachte namen'       { Scan-Processes; Show-Verdict }
    New-Scan 'Minecraft'             'Mods, jars, versies, latest.log'                  { Scan-Minecraft; Show-Verdict }
    New-Scan 'Mod hashes'            'SHA256 van alle mods'                             { Scan-ModHashes }
    New-Scan 'Recente bestanden'     'Downloads, Bureaublad en Temp'                    { Scan-RecentFiles; Show-Verdict }
    New-Scan 'Windows Recent'        'Recent geopende bestanden'                        { Scan-RecentLnk; Show-Verdict }
    New-Scan 'Prefetch'              'Uitgevoerde programma''s en gewiste Prefetch'     { Scan-Prefetch; Show-Verdict } $true
    New-Scan 'BAM'                   'Programma''s met laatste uitvoertijd'             { Scan-BAM; Show-Verdict } $true
    New-Scan 'DNS-cache'             'Bekende cheat-websites'                           { Scan-Dns; Show-Verdict }
    New-Scan 'Prullenbak'            'Verdachte of net verwijderde bestanden'           { Scan-RecycleBin; Show-Verdict }
    New-Scan 'Services'              'SysMain, EventLog, DPS, PcaSvc, BAM'              { Scan-Services; Show-Verdict }
    New-Scan 'Event Logs'            'Zijn de logs recent gewist?'                      { Scan-EventLogs; Show-Verdict } $true
    New-Scan 'Programma''s'          'Geinstalleerde software'                          { Scan-Programs; Show-Verdict }
    New-Scan 'USB-geschiedenis'      'Eerder aangesloten USB-opslag'                    { Scan-Usb }
    New-Scan 'Systeeminfo'           'PC, Windows, opstarttijd'                         { Scan-System; Show-Verdict }
    New-Scan 'Bevindingen'           'Alles wat tot nu toe is gevonden'                 { Show-Findings }

    New-Tool 'PrefetchView'        'Leest Prefetch-bestanden uit'            'Uitvoering' 'GitHub' 'https://github.com/Orbdiff/PrefetchView'
    New-Tool 'BAMReveal'           'Parseert het BAM-artefact'               'Uitvoering' 'GitHub' 'https://github.com/Orbdiff/BAMReveal'
    New-Tool 'BAM-parser'          'BAM-uitvoergeschiedenis'                 'Uitvoering' 'GitHub' 'https://github.com/spokwn/BAM-parser'
    New-Tool 'UserAssistView'      'UserAssist uit het register'             'Uitvoering' 'GitHub' 'https://github.com/Orbdiff/UserAssistView'
    New-Tool 'ActivitiesCache'     'ActivitiesCache-uitvoergeschiedenis'     'Uitvoering' 'GitHub' 'https://github.com/spokwn/ActivitiesCache-execution'
    New-Tool 'pcasvc-executed'     'PCA-service uitvoerrecords'              'Uitvoering' 'GitHub' 'https://github.com/spokwn/pcasvc-executed'
    New-Tool 'PathsParser'         'Paden van uitgevoerde programma''s'      'Uitvoering' 'GitHub' 'https://github.com/spokwn/PathsParser'
    New-Tool 'prefetch-parser'     'Parseert Windows Prefetch'               'Uitvoering' 'GitHub' 'https://github.com/spokwn/prefetch-parser'
    New-Tool 'PECmd'               'Prefetch via commandline'                'Uitvoering' 'Web' ($zim + 'PECmd.zip')
    New-Tool 'AmcacheParser'       'Amcache-uitvoerrecords'                  'Uitvoering' 'Web' ($zim + 'AmcacheParser.zip')
    New-Tool 'WinPrefetchView'     'Prefetch-details (NirSoft)'              'Uitvoering' 'Web' ($nir + 'winprefetchview.zip')
    New-Tool 'ExecutedProgramsList' 'Programma''s uit diverse bronnen'       'Uitvoering' 'Web' ($nir + 'executedprogramslist.zip')

    New-Tool 'JournalParser'       'NTFS USN-journal'                        'Bestandssysteem' 'GitHub' 'https://github.com/Orbdiff/JournalParser'
    New-Tool 'JournalTrace'        'Bestandsactiviteit via USN'              'Bestandssysteem' 'GitHub' 'https://github.com/spokwn/JournalTrace'
    New-Tool 'CheckDeletedUSN'     'USN-tijd vs opstarttijd'                 'Bestandssysteem' 'GitHub' 'https://github.com/Orbdiff/CheckDeletedUSN'
    New-Tool 'MFTECmd'             'MFT, USN, LogFile, Boot'                 'Bestandssysteem' 'Web' ($zim + 'MFTECmd.zip')
    New-Tool 'MFT-HardLink'        'Hard links in de MFT'                    'Bestandssysteem' 'Web' 'https://github.com/Orbdiff/MFT-HardLink/releases/download/v1.2/HardLink.exe'
    New-Tool 'AlternateStreamView' 'Verborgen NTFS-streams'                  'Bestandssysteem' 'Web' ($nir + 'alternatestreamview.zip')
    New-Tool 'NTFS Parser'         'MFT, Bitlocker, USN'                     'Bestandssysteem' 'GitHub' 'https://github.com/thewhiteninja/ntfstool'
    New-Tool 'Everything'          'Razendsnel zoeken op bestandsnaam'       'Bestandssysteem' 'Link' 'https://www.voidtools.com/downloads/'

    New-Tool 'JARParser'           'Jar-Prefetch en DcomLaunch-strings'      'Minecraft' 'GitHub' 'https://github.com/Orbdiff/JARParser'
    New-Tool 'InjGen'              'JNI/JVMTI-injecties in geheugen'         'Minecraft' 'GitHub' 'https://github.com/Orbdiff/InjGen'
    New-Tool 'Jarabel'             'Zoekt .jar-bestanden met checks'         'Minecraft' 'GitHub' 'https://github.com/nay-cat/Jarabel'
    New-Tool 'Recaf'               'Java bytecode editor (Java nodig)'       'Minecraft' 'Web' 'https://github.com/Col-E/Recaf/releases/download/2.21.14/recaf-2.21.14-J8-jar-with-dependencies.jar'
    New-Tool 'Luyten'              'Java decompiler met GUI'                 'Minecraft' 'GitHub' 'https://github.com/deathmarine/Luyten'
    New-Tool 'AltDetector'         'Minecraft- en Discord-accounts op de pc' 'Minecraft' 'Web' 'https://github.com/praiselily/AltDetector/releases/latest/download/AltDetector.exe'

    New-Tool 'RegScanner'          'Zoekt waarden in het register'           'Register en logs' 'Web' ($nir + 'regscanner.zip')
    New-Tool 'RegistryExplorer'    'Registry-hives bekijken'                 'Register en logs' 'Web' ($zim + 'RegistryExplorer.zip')
    New-Tool 'ShellBagsExplorer'   'ShellBags-artefacten'                    'Register en logs' 'Web' ($zim + 'ShellBagsExplorer.zip')
    New-Tool 'ShellBagsView'       'Toegang tot mappen (NirSoft)'            'Register en logs' 'Web' ($nir + 'shellbagsview.zip')
    New-Tool 'BamDeletedKeys'      'Verwijderde BAM-sleutels'                'Register en logs' 'GitHub' 'https://github.com/spokwn/BamDeletedKeys'
    New-Tool 'DPS-Analyzer'        'Analyseert DPS-geheugen'                 'Register en logs' 'GitHub' 'https://github.com/Orbdiff/DPS-Analyzer' $true
    New-Tool 'FullEventLogView'    'Alle Windows-eventlogs'                  'Register en logs' 'Web' ($nir + 'fulleventlogview.zip')
    New-Tool 'MSC Event Viewer'    'Eventlog-viewer voor SS'                 'Register en logs' 'Web' 'https://github.com/piespeas/MSC-Event-Viewer/releases/download/BETA/Event.Viewer.MSC.exe'
    New-Tool 'Hayabusa'            'Snelle forensische tijdlijn'             'Register en logs' 'Web' 'https://github.com/Yamato-Security/hayabusa/releases/download/v4.1.0/hayabusa-4.1.0-win-x64.zip'

    New-Tool 'System Informer'     'Proces- en kernel-inspectie'             'Analyse' 'Link' 'https://www.systeminformer.com/canary'
    New-Tool 'DIE-engine'          'Bestandstype, packer, compiler'          'Analyse' 'Web' 'https://github.com/horsicq/DIE-engine/releases/download/3.10/die_win64_portable_3.10_x64.zip'
    New-Tool 'bstrings'            'Strings zoeken met regex'                'Analyse' 'Web' ($zim + 'bstrings.zip')
    New-Tool 'StringsParser'       'Strings, YARA en signaturen'             'Analyse' 'GitHub' 'https://github.com/Orbdiff/StringsParser'
    New-Tool 'HxD'                 'Hex-editor met schijf en RAM'            'Analyse' 'Link' 'https://mh-nexus.de/en/hxd/'
    New-Tool 'TimelineExplorer'    'CSV-tijdlijnen bekijken'                 'Analyse' 'Web' ($zim + 'TimelineExplorer.zip')

    New-Tool 'BrowserDownloadsView' 'Download-geschiedenis van browsers'     'Activiteit' 'Web' ($nir + 'browserdownloadsview.zip')
    New-Tool 'LastActivityView'    'Tijdlijn van recente acties'             'Activiteit' 'Web' ($nir + 'lastactivityview.zip')
    New-Tool 'ComputerActivityView' 'Tijdlijn van pc-activiteit'             'Activiteit' 'Link' 'https://www.nirsoft.net/utils/computer_activity_view.html'
    New-Tool 'JumpListsView'       'Recente en vaste bestanden'              'Activiteit' 'Web' ($nir + 'jumplistsview.zip')
    New-Tool 'JumpListExplorer'    'Jump List-artefacten'                    'Activiteit' 'Web' ($zim + 'JumpListExplorer.zip')
    New-Tool 'JLECmd'              'Jump Lists via commandline'              'Activiteit' 'Web' ($zim + 'JLECmd.zip')
    New-Tool 'OpenSaveFilesView'   'Bestanden uit open/opslaan-dialogen'     'Activiteit' 'Web' ($nir + 'opensavefilesview.zip')
    New-Tool 'NetworkUsageView'    'Netwerkgebruik per proces'               'Activiteit' 'Web' ($nir + 'networkusageview.zip')
    New-Tool 'SrumECmd'            'SRUM-database'                           'Activiteit' 'Web' ($zim + 'SrumECmd.zip')
    New-Tool 'TaskSchedulerView'   'Geplande taken en geschiedenis'          'Activiteit' 'Web' ($nir + 'taskschedulerview.zip')
    New-Tool 'USBDeview'           'Alle ooit aangesloten USB-apparaten'     'Activiteit' 'Web' ($nir + 'usbdeview.zip')
    New-Tool 'USBDetector'         'USB-apparaatgeschiedenis'                'Activiteit' 'GitHub' 'https://github.com/Orbdiff/USBDetector'
)

$script:Categories = [ordered]@{
    'Scanner'          = 'Eigen scans. Alleen-lezen, resultaten verschijnen hieronder.'
    'Uitvoering'       = 'Wat is er uitgevoerd op deze pc?'
    'Bestandssysteem'  = 'USN-journal, MFT en bestandsactiviteit.'
    'Minecraft'        = 'Jars, injecties en accounts.'
    'Register en logs' = 'Register, BAM en Windows-eventlogs.'
    'Analyse'          = 'Strings, hex en bestandsanalyse.'
    'Activiteit'       = 'Browser, USB, netwerk en tijdlijnen.'
}

# ===================== Downloaden =====================
function Format-Size([double]$B) {
    if ($B -ge 1GB) { return '{0:N1} GB' -f ($B/1GB) }
    if ($B -ge 1MB) { return '{0:N1} MB' -f ($B/1MB) }
    if ($B -ge 1KB) { return '{0:N0} KB' -f ($B/1KB) }
    return '{0:N0} B' -f $B
}

# Zoekt de nieuwste release zonder de GitHub API (die heeft een limiet van 60 per uur)
function Resolve-GhAsset([string]$Owner, [string]$Repo) {
    $ua = 'TraceX'
    $tag = $null
    try {
        $req = [Net.HttpWebRequest]::Create("https://github.com/$Owner/$Repo/releases/latest")
        $req.AllowAutoRedirect = $false; $req.Method = 'HEAD'; $req.UserAgent = $ua
        $resp = $req.GetResponse(); $loc = $resp.Headers['Location']; $resp.Close()
        if ($loc -match '/([^/]+)/([^/]+)/releases/tag/([^/?#]+)') { $Owner = $Matches[1]; $Repo = $Matches[2]; $tag = $Matches[3] }
    } catch { }

    $urls = @()
    if ($tag) {
        try {
            $html = (Invoke-WebRequest -Uri "https://github.com/$Owner/$Repo/releases/expanded_assets/$tag" -UseBasicParsing -UserAgent $ua -ErrorAction Stop).Content
            $urls = @([regex]::Matches($html, 'href="(/[^"]+/releases/download/[^"]+)"') | ForEach-Object { 'https://github.com' + [Net.WebUtility]::HtmlDecode($_.Groups[1].Value) })
        } catch { }
    }
    if ($urls.Count -eq 0) {
        $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Owner/$Repo/releases/latest" -Headers @{ 'User-Agent' = $ua } -ErrorAction Stop
        $urls = @($rel.assets | ForEach-Object { $_.browser_download_url })
    }

    $best = $null; $bestScore = [int]::MinValue
    foreach ($u in $urls) {
        $n = [Uri]::UnescapeDataString(($u -split '/')[-1])
        if ($n -notmatch '\.(zip|exe)$') { continue }
        $s = 0
        if ($n -match 'win')                        { $s += 10 }
        if ($n -match 'x64|amd64|win64|x86_64')     { $s += 5 }
        if ($n -match '\.exe$')                     { $s += 1 }
        if ($n -match 'source|src')                 { $s -= 15 }
        if ($n -match 'arm|i386|linux|darwin|mac')  { $s -= 20 }
        if ($s -gt $bestScore) { $best = @{ url = $u; name = $n }; $bestScore = $s }
    }
    if (-not $best) { throw 'Geen .exe of .zip gevonden in de nieuwste release.' }
    return $best
}

function Save-File([string]$Url, [string]$Dest, [string]$Label) {
    $req = [Net.HttpWebRequest]::Create($Url)
    $req.UserAgent = 'TraceX'; $req.AllowAutoRedirect = $true
    $resp = $req.GetResponse()
    $total = $resp.ContentLength
    $in = $resp.GetResponseStream()
    $tmp = "$Dest.part"
    $out = [IO.File]::Create($tmp)
    $buf = New-Object byte[] 262144
    $read = 0L; $sw = [Diagnostics.Stopwatch]::StartNew(); $last = 0
    try {
        while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
            $out.Write($buf, 0, $n); $read += $n
            if ($sw.ElapsedMilliseconds - $last -gt 100) {
                $last = $sw.ElapsedMilliseconds
                $pct = if ($total -gt 0) { $read * 100.0 / $total } else { 0 }
                $spd = ($read / 1MB) / [Math]::Max(0.1, $sw.Elapsed.TotalSeconds)
                Set-Progress $pct ("{0}   {1:N0}%   {2}   {3:N1} MB/s" -f $Label, $pct, (Format-Size $read), $spd)
                Pump
            }
        }
    } finally { $out.Close(); $in.Close(); $resp.Close() }
    Move-Item -LiteralPath $tmp -Destination $Dest -Force
}

function Expand-Safe([string]$Zip, [string]$Dir) {
    $root = [IO.Path]::GetFullPath($Dir).TrimEnd('\') + '\'
    $z = [IO.Compression.ZipFile]::OpenRead($Zip)
    try {
        foreach ($e in $z.Entries) {
            $target = [IO.Path]::GetFullPath([IO.Path]::Combine($Dir, $e.FullName))
            if (-not $target.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { continue }  # pad-traversal blokkeren
            if ($e.FullName.EndsWith('/') -or $e.FullName.EndsWith('\')) { [void][IO.Directory]::CreateDirectory($target); continue }
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
            [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $target, $true)
        }
    } finally { $z.Dispose() }
}

function Get-ToolDir($t) { Join-Path $script:ToolsDir (Join-Path $t.Cat $t.Name) }
function Test-ToolDownloaded($t) {
    $d = Get-ToolDir $t
    if (-not (Test-Path -LiteralPath $d)) { return $false }
    return [bool](Get-ChildItem -LiteralPath $d -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -ne '.part' } | Select-Object -First 1)
}
function Get-ToolPage($t) {
    $u = $t.URL
    if ($u -match 'github\.com/([^/]+)/([^/]+)') { return "https://github.com/$($Matches[1])/$($Matches[2])" }
    if ($u -match 'nirsoft\.net')                { return 'https://www.nirsoft.net/' }
    if ($u -match 'ericzimmermanstools\.com')    { return 'https://ericzimmerman.github.io/' }
    return $u
}

function Get-Tool-File($t) {
    # Downloadt (of hergebruikt) het bestand en geeft de map en het bestand terug
    $dir = Get-ToolDir $t
    [void](New-Item -ItemType Directory -Path $dir -Force)
    if ($t.Type -eq 'GitHub') {
        $p = ($t.URL -replace 'https://github.com/', '') -split '/'
        Out-Line ("Nieuwste release zoeken voor {0}..." -f $t.Name) 'Gray'
        $a = Resolve-GhAsset $p[0] $p[1]
        $url = $a.url; $file = $a.name
    } else { $url = $t.URL; $file = ($t.URL -split '/')[-1] }
    $dest = Join-Path $dir $file
    if (Test-Path -LiteralPath $dest) { Out-Line ("Al gedownload: {0}" -f $file) 'Green' }
    else {
        Out-Line ("Downloaden: {0}" -f $file) 'Gray'
        Save-File $url $dest $t.Name
        Out-Line ("Klaar: {0}" -f $file) 'Green'
    }
    if ($file -match '\.zip$') {
        $has = Get-ChildItem -LiteralPath $dir -Recurse -File | Where-Object { $_.FullName -ne $dest } | Select-Object -First 1
        if (-not $has) { Out-Line 'Uitpakken...' 'Gray'; Expand-Safe $dest $dir }
    }
    return @{ Dir = $dir; File = $dest }
}

function Start-Tool($t, $r) {
    $key = ($t.Name -replace '[^A-Za-z0-9]', '')
    $exe = Get-ChildItem -LiteralPath $r.Dir -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Extension -match '^\.(exe|jar|bat|cmd)$' } |
        Sort-Object @{ Expression = { if (($_.BaseName -replace '[^A-Za-z0-9]', '') -like "*$key*") { 0 } else { 1 } } },
                    @{ Expression = { if ($_.Extension -eq '.exe') { 0 } else { 1 } } }, FullName |
        Select-Object -First 1
    if (-not $exe) { Out-Line 'Niets om te starten, map wordt geopend.' 'Yellow'; Start-Process explorer.exe "`"$($r.Dir)`""; return }
    Out-Line ("Starten: {0}" -f $exe.Name) 'Cyan'
    try {
        if ($exe.Extension -eq '.jar') { Start-Process javaw -ArgumentList '-jar', "`"$($exe.FullName)`"" -WorkingDirectory $exe.DirectoryName }
        elseif ($exe.Extension -match '^\.(bat|cmd)$') { Start-Process cmd.exe -ArgumentList '/k', "`"$($exe.FullName)`"" -WorkingDirectory $exe.DirectoryName }
        elseif ($t.Admin) { Start-Process $exe.FullName -WorkingDirectory $exe.DirectoryName -Verb RunAs }
        else { Start-Process $exe.FullName -WorkingDirectory $exe.DirectoryName }
    } catch { Out-Line ("Kon niet starten: {0}" -f $_.Exception.Message) 'Red' }
}

function Invoke-Tool($t, [bool]$Launch = $true) {
    if ($t.Type -eq 'Link') { Out-Line ("Website openen: {0}" -f $t.Name) 'Cyan'; Start-Process $t.URL; return }
    try {
        $r = Get-Tool-File $t
        if ($Launch) { Start-Tool $t $r }
    } catch {
        $m = $_.Exception.Message
        Out-Line ("Fout bij {0}: {1}" -f $t.Name, $m) 'Red'
        Out-Line 'Bronpagina wordt geopend zodat je hem handmatig kunt downloaden.' 'Yellow'
        Start-Process (Get-ToolPage $t)
    }
}

# ===================== Tegels =====================
function New-Pill([string]$Text, [string]$Bg, [string]$Fg) {
    $b = New-Object Windows.Controls.Border
    $b.Background = Br $Bg; $b.CornerRadius = New-Object Windows.CornerRadius(4)
    $b.Padding = New-Object Windows.Thickness(6, 1, 6, 1); $b.Margin = New-Object Windows.Thickness(0, 0, 5, 0)
    $t = New-Object Windows.Controls.TextBlock
    $t.Text = $Text; $t.FontSize = 9; $t.FontWeight = 'Bold'; $t.Foreground = Br $Fg
    $b.Child = $t
    return $b
}

function Invoke-Card($it) {
    if ($script:Busy) { Out-Line 'Even geduld, er is nog iets bezig.' 'Yellow'; return }
    $script:Busy = $true
    try {
        if ($it.Kind -eq 'Scan') { & $it.Action } else { Invoke-Tool $it $true }
    } catch { Out-Line ("Fout: {0}" -f $_.Exception.Message) 'Red' }
    finally {
        $script:Busy = $false
        Hide-Progress
        Update-ScoreUI
        Show-Category
    }
}

function New-Card($it) {
    $kindColor = switch ($it.Type) { 'Scan' { '#22D3EE' } 'GitHub' { '#8B5CF6' } 'Web' { '#F59E0B' } default { '#64748B' } }
    $kindLabel = switch ($it.Type) { 'Scan' { 'SCAN' } 'GitHub' { 'GITHUB' } 'Web' { 'DIRECT' } default { 'LINK' } }

    $btn = New-Object Windows.Controls.Button
    $btn.Style = $script:W.FindResource('CardBtn')
    $btn.Width = 236; $btn.Height = 96; $btn.Margin = New-Object Windows.Thickness(5)
    $btn.Tag = $it

    $g = New-Object Windows.Controls.Grid
    $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = New-Object Windows.GridLength(4)
    $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = New-Object Windows.GridLength(1, 'Star')
    $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1)

    $strip = New-Object Windows.Controls.Border
    $strip.Background = Br $kindColor
    $strip.CornerRadius = New-Object Windows.CornerRadius(10, 0, 0, 10)
    $g.Children.Add($strip) | Out-Null

    $inner = New-Object Windows.Controls.Grid
    $inner.Margin = New-Object Windows.Thickness(12, 9, 10, 8)
    [Windows.Controls.Grid]::SetColumn($inner, 1)
    foreach ($h in 'Auto', '*', 'Auto') {
        $rd = New-Object Windows.Controls.RowDefinition
        $rd.Height = if ($h -eq '*') { New-Object Windows.GridLength(1, 'Star') } else { [Windows.GridLength]::Auto }
        $inner.RowDefinitions.Add($rd)
    }

    $name = New-Object Windows.Controls.TextBlock
    $name.Text = $it.Name; $name.FontSize = 13; $name.FontWeight = 'SemiBold'
    $name.Foreground = Br '#E5E7EB'; $name.TextTrimming = 'CharacterEllipsis'
    $desc = New-Object Windows.Controls.TextBlock
    $desc.Text = $it.Desc; $desc.FontSize = 10.5; $desc.Foreground = Br '#94A3B8'
    $desc.TextWrapping = 'Wrap'; $desc.TextTrimming = 'CharacterEllipsis'; $desc.Margin = New-Object Windows.Thickness(0, 3, 0, 0)
    [Windows.Controls.Grid]::SetRow($desc, 1)

    $badges = New-Object Windows.Controls.StackPanel
    $badges.Orientation = 'Horizontal'
    [Windows.Controls.Grid]::SetRow($badges, 2)
    $badges.Children.Add((New-Pill $kindLabel '#1A2547' $kindColor)) | Out-Null
    if ($it.Admin) { $badges.Children.Add((New-Pill 'ADMIN' '#3A1E1E' '#FF9B8A')) | Out-Null }
    if ($it.Kind -eq 'Tool' -and $it.Type -ne 'Link' -and (Test-ToolDownloaded $it)) {
        $badges.Children.Add((New-Pill ([string][char]0x2713 + ' GEDOWNLOAD') '#12301F' '#6EE7A0')) | Out-Null
    }

    $inner.Children.Add($name) | Out-Null
    $inner.Children.Add($desc) | Out-Null
    $inner.Children.Add($badges) | Out-Null
    $g.Children.Add($inner) | Out-Null
    $btn.Content = $g

    $btn.Add_Click({ param($s, $e) Invoke-Card $s.Tag })

    if ($it.Kind -eq 'Tool') {
        $menu = New-Object Windows.Controls.ContextMenu
        $defs = @(
            @{ T = 'Alleen downloaden'; A = { param($s, $e)
                    if ($script:Busy) { return }
                    $script:Busy = $true
                    try { Invoke-Tool $s.Tag $false } finally { $script:Busy = $false; Hide-Progress; Show-Category } } },
            @{ T = 'Open map'; A = { param($s, $e)
                    $d = Get-ToolDir $s.Tag
                    if (Test-Path -LiteralPath $d) { Start-Process explorer.exe "`"$d`"" } else { Out-Line 'Nog niet gedownload.' 'Yellow' } } },
            @{ T = 'Open bronpagina'; A = { param($s, $e) Start-Process (Get-ToolPage $s.Tag) } },
            @{ T = 'Kopieer link'; A = { param($s, $e) [Windows.Clipboard]::SetText((Get-ToolPage $s.Tag)); Out-Line 'Link gekopieerd.' 'Gray' } }
        )
        foreach ($d in $defs) {
            if ($it.Type -eq 'Link' -and $d.T -in 'Alleen downloaden', 'Open map') { continue }
            $mi = New-Object Windows.Controls.MenuItem
            $mi.Header = $d.T; $mi.Tag = $it
            $mi.Add_Click($d.A)
            $menu.Items.Add($mi) | Out-Null
        }
        $btn.ContextMenu = $menu
    }
    return $btn
}

function Show-Category {
    $q = $script:U_SearchBox.Text.Trim()
    $terms = @($q -split '\s+' | Where-Object { $_ })
    $script:U_SearchHint.Visibility = if ($script:U_SearchBox.Text.Length -gt 0) { 'Collapsed' } else { 'Visible' }

    if ($terms.Count -gt 0) {
        $list = $script:Items | Where-Object {
            $hay = "$($_.Name) $($_.Desc) $($_.Cat)"
            $ok = $true
            foreach ($t in $terms) { if ($hay.IndexOf($t, [StringComparison]::OrdinalIgnoreCase) -lt 0) { $ok = $false; break } }
            $ok
        }
        $script:U_CatTitle.Text = 'Zoekresultaten'
        $script:U_CatSub.Text   = "$(@($list).Count) resultaat/resultaten voor '$q' in alle categorieen"
    } else {
        $list = $script:Items | Where-Object { $_.Cat -eq $script:Category }
        $script:U_CatTitle.Text = $script:Category
        $script:U_CatSub.Text   = $script:Categories[$script:Category]
    }

    $script:U_Cards.Children.Clear()
    foreach ($it in $list) { $script:U_Cards.Children.Add((New-Card $it)) | Out-Null }
    $script:U_NoResults.Visibility = if (@($list).Count -eq 0) { 'Visible' } else { 'Collapsed' }

    foreach ($b in $script:U_NavPanel.Children) {
        if ($b.Tag -eq $script:Category -and $terms.Count -eq 0) { $b.Background = Br '#16224A'; $b.Foreground = Br '#22D3EE' }
        else { $b.Background = Br '#00000000'; $b.Foreground = Br '#9CA3AF' }
    }
}

# ===================== Zijbalk en events =====================
foreach ($cat in $script:Categories.Keys) {
    $nb = New-Object Windows.Controls.Button
    $nb.Style = $script:W.FindResource('NavBtn')
    $nb.Content = $cat; $nb.Tag = $cat; $nb.FontSize = 13
    $nb.Add_Click({ param($s, $e) $script:Category = $s.Tag; $script:U_SearchBox.Clear(); Show-Category })
    $script:U_NavPanel.Children.Add($nb) | Out-Null
}

$script:U_VerText.Text = "v$($script:Version)"
if ($script:isAdmin) {
    $script:U_AdminText.Text = 'Administrator: alle scans beschikbaar'
    $script:U_AdminText.Foreground = Br '#4ADE80'
    $script:U_AdminPill.Background = Br '#10281C'
} else {
    $script:U_AdminText.Text = 'Geen administrator: Prefetch, BAM en Event Logs worden overgeslagen'
}

$script:W.Add_PreviewKeyDown({
    if ($_.Key -eq [Windows.Input.Key]::F -and ([Windows.Input.Keyboard]::Modifiers -band [Windows.Input.ModifierKeys]::Control)) {
        $script:U_SearchBox.Focus() | Out-Null; $script:U_SearchBox.SelectAll(); $_.Handled = $true
    }
    if ($_.Key -eq [Windows.Input.Key]::Escape -and $script:U_SearchBox.IsKeyboardFocused) { $script:U_SearchBox.Clear(); $_.Handled = $true }
})
$script:U_TitleBar.Add_MouseLeftButtonDown({ try { $script:W.DragMove() } catch { } })
$script:U_MinBtn.Add_Click({ $script:W.WindowState = 'Minimized' })
$script:U_CloseBtn.Add_Click({ $script:W.Close() })
$script:U_SearchBox.Add_TextChanged({ Show-Category })

$script:U_SaveBtn.Add_Click({
    $path = Join-Path ([Environment]::GetFolderPath('Desktop')) ("TraceX_Report_{0}.txt" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
    try { $script:Log | Out-File -FilePath $path -Encoding utf8; Out-Line ("Rapport opgeslagen: {0}" -f $path) 'Cyan' }
    catch { Out-Line 'Kon het rapport niet opslaan' 'Red' }
})
$script:U_ClearBtn.Add_Click({ $script:U_LogBox.Document.Blocks.Clear(); $script:Log.Clear() })
$script:U_ResetBtn.Add_Click({
    $script:Score = 0; $script:Findings.Clear(); Update-ScoreUI
    Out-Line 'Score en bevindingen zijn gereset.' 'Green'
})
$script:U_FolderBtn.Add_Click({
    [void](New-Item -ItemType Directory -Path $script:ToolsDir -Force)
    Start-Process explorer.exe "`"$($script:ToolsDir)`""
})

# ===================== Start =====================
Out-Line 'TraceX gestart. Alleen-lezen: er wordt niets verwijderd of verstuurd.' 'Cyan'
Out-Line ("Gedownloade tools komen in: {0}" -f $script:ToolsDir) 'DarkGray'
Out-Line 'Tip: linksklik start een tool, rechtsklik geeft meer opties.' 'DarkGray'
Update-ScoreUI
Show-Category
[void]$script:W.ShowDialog()

    'xray','freecam','cheatengine','injector','dllinject','jnic','ghostclient'
)
# Woorden die vaak per ongeluk matchen: tellen minder zwaar
$WeakKeywords = @('rise','sigma','drip','impact','entropy','xray')

# Termen die binnen een .jar op een cheat wijzen (klassenamen/paden)
$JarTerms = @('killaura','aimassist','autoclicker','triggerbot','reach','velocity','scaffold','nofall','antiknockback','esp','hitbox')

$CheatDomains = @('vape.gg','meteorclient.com','liquidbounce.net','wurstclient.net','aristois.net','novoline.wtf','rise.today')

$CheckServices = [ordered]@{
    'SysMain'  = 'Prefetch/Superfetch'
    'EventLog' = 'Windows Event Log'
    'DPS'      = 'Diagnostic Policy Service'
    'PcaSvc'   = 'Program Compatibility Assistant'
    'bam'      = 'Background Activity Moderator'
}

# ================= State =================
$script:Score    = 0
$script:Findings = New-Object System.Collections.Generic.List[string]
$script:Log      = New-Object System.Collections.Generic.List[string]
$script:isAdmin  = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)

# ================= Hulpfuncties =================
function Out-Line([string]$Text, [string]$Color = 'Gray') {
    Write-Host $Text -ForegroundColor $Color
    $script:Log.Add($Text)
}
function Header([string]$Title) {
    Out-Line ''
    Out-Line ("=== {0} ===" -f $Title) 'Cyan'
}
function Flag([string]$Text, [int]$Weight = 1) {
    $script:Score += $Weight
    $script:Findings.Add($Text)
    Out-Line ("[!] (+{0}) {1}" -f $Weight, $Text) 'Yellow'
}
function Ok([string]$Text)   { Out-Line ("[ok] {0}" -f $Text) 'Green' }
function Info([string]$Text) { Out-Line ("[i]  {0}" -f $Text) 'Gray' }

function Match-Keyword([string]$Text) {
    if (-not $Text) { return $null }
    foreach ($k in $Keywords) {
        if ($Text -match [regex]::Escape($k)) { return $k }
    }
    return $null
}
function Weight-For([string]$Keyword, [int]$Strong = 3) {
    if ($WeakKeywords -contains $Keyword) { return 1 }
    return $Strong
}
function Need-Admin([string]$What) {
    if (-not $script:isAdmin) {
        Info ("{0}: overgeslagen (start TraceX als Administrator)" -f $What)
        return $false
    }
    return $true
}
function Get-McRoots {
    @(
        "$env:APPDATA\.minecraft",
        "$env:APPDATA\.tlauncher",
        "$env:APPDATA\PrismLauncher",
        "$env:APPDATA\ModrinthApp",
        "$env:APPDATA\.lunarclient",
        "$env:USERPROFILE\.lunarclient",
        "$env:APPDATA\.feather"
    ) | Where-Object { Test-Path $_ }
}

# ================= Scan-modules =================
function Scan-System {
    Header 'Systeem'
    $os   = Get-CimInstance Win32_OperatingSystem
    $boot = $os.LastBootUpTime
    Info ("PC: {0} | Gebruiker: {1}" -f $env:COMPUTERNAME, $env:USERNAME)
    Info ("Windows: {0}" -f $os.Caption)
    Info ("Laatst opgestart: {0}" -f $boot)
    Info ("Tool gestart: {0}" -f (Get-Date))
    Info ("Admin: {0}" -f $script:isAdmin)
    if (((Get-Date) - $boot).TotalMinutes -lt 30) {
        Flag 'PC is minder dan 30 minuten geleden herstart' 1
    }
}

function Scan-Processes {
    Header 'Draaiende processen'
    $procs = Get-Process | Select-Object Name, Id, Path, MainWindowTitle
    $hit = $false
    foreach ($p in $procs) {
        $k = Match-Keyword ("{0} {1} {2}" -f $p.Name, $p.Path, $p.MainWindowTitle)
        if ($k) {
            $hit = $true
            Flag ("Proces '{0}' (PID {1}) matcht '{2}'  {3}" -f $p.Name, $p.Id, $k, $p.Path) (Weight-For $k 4)
        }
    }
    if (-not $hit) { Ok 'Geen verdachte processen gevonden' }
    Info ("Java-processen actief: {0}" -f @($procs | Where-Object { $_.Name -match '^javaw?$' }).Count)
}

function Scan-Minecraft {
    Header 'Minecraft mappen'
    $roots = Get-McRoots
    if (-not $roots) { Info 'Geen standaard Minecraft-mappen gevonden'; return }
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    foreach ($root in $roots) {
        Info ("Map: {0}" -f $root)

        foreach ($j in (Get-ChildItem $root -Recurse -Include *.jar -ErrorAction SilentlyContinue)) {
            $k = Match-Keyword $j.Name
            if ($k) { Flag ("Jar met verdachte naam: {0} (matcht '{1}')" -f $j.FullName, $k) (Weight-For $k 4) }
        }

        $versions = Join-Path $root 'versions'
        if (Test-Path $versions) {
            Get-ChildItem $versions -Directory | ForEach-Object {
                $k = Match-Keyword $_.Name
                if ($k) { Flag ("Verdachte versie-map: {0}" -f $_.Name) (Weight-For $k 3) }
            }
        }

        $modsDir = Join-Path $root 'mods'
        if (Test-Path $modsDir) {
            foreach ($m in (Get-ChildItem $modsDir -Filter *.jar)) {
                if ($m.LastWriteTime -gt (Get-Date).AddHours(-2)) {
                    Flag ("Mod in de laatste 2 uur aangepast: {0} ({1})" -f $m.Name, $m.LastWriteTime) 1
                }
                # Kijk in de jar naar verdachte klassenamen
                try {
                    $zip = [IO.Compression.ZipFile]::OpenRead($m.FullName)
                    $hits = @($zip.Entries | Where-Object {
                        $n = $_.FullName.ToLower()
                        $JarTerms | Where-Object { $n -match [regex]::Escape($_) }
                    } | Select-Object -First 3)
                    $zip.Dispose()
                    foreach ($h in $hits) {
                        Flag ("In {0} zit '{1}'" -f $m.Name, $h.FullName) 3
                    }
                } catch { }
            }
        }

        $logFile = Join-Path $root 'logs\latest.log'
        if (Test-Path $logFile) {
            $pattern = ($Keywords | ForEach-Object { [regex]::Escape($_) }) -join '|'
            $logHits = Select-String -Path $logFile -Pattern $pattern | Select-Object -First 5
            foreach ($l in $logHits) {
                $t = $l.Line.Trim()
                Flag ("latest.log regel {0}: {1}" -f $l.LineNumber, $t.Substring(0, [Math]::Min(120, $t.Length))) 1
            }
        }
    }
}

function Scan-ModHashes {
    Header 'Mod hashes (SHA256)'
    $any = $false
    foreach ($root in (Get-McRoots)) {
        $modsDir = Join-Path $root 'mods'
        if (-not (Test-Path $modsDir)) { continue }
        Info ("Map: {0}" -f $modsDir)
        foreach ($m in (Get-ChildItem $modsDir -Filter *.jar)) {
            $any = $true
            $h = (Get-FileHash $m.FullName -Algorithm SHA256).Hash
            Info ("{0} | {1} KB | {2} | {3}" -f $m.Name, [math]::Round($m.Length/1KB), $m.LastWriteTime.ToString('yyyy-MM-dd HH:mm'), $h)
        }
    }
    if (-not $any) { Info 'Geen mods gevonden' }
}

function Scan-RecentFiles {
    Header ("Recente bestanden (laatste {0} dagen)" -f $DaysBack)
    $dirs = @("$env:USERPROFILE\Downloads","$env:USERPROFILE\Desktop","$env:TEMP") | Where-Object { Test-Path $_ }
    $since = (Get-Date).AddDays(-$DaysBack)
    $found = $false
    foreach ($d in $dirs) {
        Get-ChildItem $d -Recurse -File -Include *.exe,*.jar,*.dll,*.zip,*.rar,*.7z -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -gt $since } |
            ForEach-Object {
                $k = Match-Keyword $_.Name
                if ($k) { $found = $true; Flag ("Recent bestand: {0} (matcht '{1}')" -f $_.FullName, $k) (Weight-For $k 3) }
            }
    }
    if (-not $found) { Ok 'Geen verdachte recente bestanden' }
}

function Scan-RecentLnk {
    Header 'Windows Recent (snelkoppelingen)'
    $dir = "$env:APPDATA\Microsoft\Windows\Recent"
    if (-not (Test-Path $dir)) { Info 'Recent-map niet gevonden'; return }
    $found = $false
    Get-ChildItem $dir -Filter *.lnk | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-$DaysBack) } | ForEach-Object {
        $k = Match-Keyword $_.Name
        if ($k) { $found = $true; Flag ("Recent geopend: {0} ({1})" -f $_.Name, $_.LastWriteTime) (Weight-For $k 2) }
    }
    if (-not $found) { Ok 'Geen verdachte recent geopende items' }
}

function Scan-Prefetch {
    Header 'Prefetch'
    if (-not (Need-Admin 'Prefetch')) { return }
    if (-not (Test-Path 'C:\Windows\Prefetch')) { Info 'Prefetch-map ontbreekt'; return }
    $pf = Get-ChildItem 'C:\Windows\Prefetch' -Filter *.pf
    Info ("Prefetch-bestanden: {0}" -f @($pf).Count)
    if (@($pf).Count -lt 20) { Flag 'Opvallend weinig Prefetch-bestanden (mogelijk gewist)' 3 }
    $hit = $false
    foreach ($f in $pf) {
        $k = Match-Keyword $f.Name
        if ($k) { $hit = $true; Flag ("Prefetch: {0} (laatst {1})" -f $f.Name, $f.LastWriteTime) (Weight-For $k 3) }
    }
    if (-not $hit) { Ok 'Geen verdachte Prefetch-items' }
}

function Scan-BAM {
    Header 'BAM (programma-uitvoergeschiedenis)'
    if (-not (Need-Admin 'BAM')) { return }
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings'
    if (-not (Test-Path $base)) { Info 'BAM-sleutel niet gevonden'; return }
    $hit = $false; $count = 0
    foreach ($sid in (Get-ChildItem $base)) {
        $props = Get-ItemProperty $sid.PSPath
        foreach ($n in $props.PSObject.Properties) {
            if ($n.Name -notmatch '^\\Device|^[A-Z]:\\') { continue }
            $count++
            $when = $null
            if ($n.Value -is [byte[]] -and $n.Value.Length -ge 8) {
                $when = [datetime]::FromFileTime([BitConverter]::ToInt64($n.Value, 0))
            }
            $k = Match-Keyword $n.Name
            if ($k) { $hit = $true; Flag ("BAM: {0} (laatst {1})" -f $n.Name, $when) (Weight-For $k 4) }
        }
    }
    Info ("BAM-items bekeken: {0}" -f $count)
    if (-not $hit) { Ok 'Geen verdachte BAM-items' }
}

function Scan-Dns {
    Header 'DNS-cache'
    $cache = Get-DnsClientCache
    if (-not $cache) { Info 'DNS-cache is leeg of niet leesbaar'; return }
    Info ("Items in DNS-cache: {0}" -f @($cache).Count)
    $hit = $false
    foreach ($e in $cache) {
        $name = $e.Entry
        foreach ($d in $CheatDomains) {
            if ($name -like "*$d") { $hit = $true; Flag ("DNS-cache bevat {0}" -f $name) 3; break }
        }
    }
    if (-not $hit) { Ok 'Geen bekende cheat-domeinen in DNS-cache' }
}

function Scan-RecycleBin {
    Header 'Prullenbak'
    try {
        $shell = New-Object -ComObject Shell.Application
        $items = @($shell.NameSpace(0xA).Items())
        Info ("Items in prullenbak: {0}" -f $items.Count)
        foreach ($i in $items) {
            $k = Match-Keyword $i.Name
            if ($k) { Flag ("Prullenbak bevat '{0}' (matcht '{1}')" -f $i.Name, $k) (Weight-For $k 2) }
            $del = $i.ExtendedProperty('System.Recycle.DateDeleted')
            if ($del -and $del -gt (Get-Date).AddHours(-1)) {
                Flag ("Zojuist verwijderd: {0} ({1})" -f $i.Name, $del) 2
            }
        }
    } catch { Info 'Prullenbak kon niet worden gelezen' }
}

function Scan-Services {
    Header 'Services'
    foreach ($name in $CheckServices.Keys) {
        $svc = Get-Service -Name $name
        if (-not $svc) { Info ("{0} ({1}): niet aanwezig" -f $name, $CheckServices[$name]); continue }
        if ($svc.Status -ne 'Running') {
            Flag ("Service {0} ({1}) staat op {2}" -f $name, $CheckServices[$name], $svc.Status) 2
        } else { Ok ("{0} draait" -f $name) }
    }
}

function Scan-EventLogs {
    Header 'Event Logs'
    if (-not (Need-Admin 'Event Logs')) { return }
    $start = (Get-Date).AddDays(-$DaysBack)
    $a = Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=1102; StartTime=$start } -MaxEvents 5
    $b = Get-WinEvent -FilterHashtable @{ LogName='System';   Id=104;  StartTime=$start } -MaxEvents 5
    $any = $false
    foreach ($e in (@($a) + @($b))) {
        if ($e) { $any = $true; Flag ("Event log gewist op {0} (Event {1})" -f $e.TimeCreated, $e.Id) 4 }
    }
    if (-not $any) { Ok 'Geen gewiste logs in de afgelopen dagen' }
}

function Scan-Programs {
    Header 'Geinstalleerde programma''s'
    $keys = @(
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $apps = Get-ItemProperty $keys | Where-Object { $_.DisplayName }
    Info ("Geinstalleerde programma's: {0}" -f @($apps).Count)
    $hit = $false
    foreach ($a in $apps) {
        $k = Match-Keyword $a.DisplayName
        if ($k) { $hit = $true; Flag ("Programma geinstalleerd: {0} (matcht '{1}')" -f $a.DisplayName, $k) (Weight-For $k 3) }
    }
    if (-not $hit) { Ok 'Geen verdachte programma''s' }
}

function Scan-Usb {
    Header 'USB-geschiedenis'
    $devs = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR\*\*' | Where-Object { $_.FriendlyName }
    if (-not $devs) { Info 'Geen USB-opslag in de geschiedenis (of geen toegang)'; return }
    foreach ($d in $devs) { Info ("USB-opslag: {0}" -f $d.FriendlyName) }
}

function Scan-All {
    Scan-System; Scan-Processes; Scan-Minecraft; Scan-RecentFiles; Scan-RecentLnk
    Scan-Prefetch; Scan-BAM; Scan-Dns; Scan-RecycleBin; Scan-Services
    Scan-EventLogs; Scan-Programs; Scan-Usb
    Show-Verdict
}

# ================= Uitslag & rapport =================
function Show-Verdict {
    Header 'Uitslag'
    $s = $script:Score
    if     ($s -ge 10) { $v = 'HOOG: meerdere sterke aanwijzingen, handmatige controle nodig'; $c = 'Red' }
    elseif ($s -ge 4)  { $v = 'MIDDEL: een paar verdachte punten, kijk ze na';                 $c = 'Yellow' }
    else               { $v = 'LAAG: weinig tot niets gevonden';                              $c = 'Green' }
    Out-Line ("Score: {0}  ->  {1}" -f $s, $v) $c
    Out-Line 'Dit zijn aanwijzingen, geen bewijs. Controleer altijd handmatig.' 'DarkGray'
}

function Show-Findings {
    Header 'Alle bevindingen tot nu toe'
    if ($script:Findings.Count -eq 0) { Ok 'Nog geen bevindingen'; return }
    $i = 1
    foreach ($f in $script:Findings) { Out-Line ("{0,2}. {1}" -f $i, $f) 'Yellow'; $i++ }
    Show-Verdict
}

function Save-Report {
    $path = Join-Path ([Environment]::GetFolderPath('Desktop')) ("TraceX_Report_{0}.txt" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
    try {
        $script:Log | Out-File -FilePath $path -Encoding utf8
        Write-Host ("Rapport opgeslagen: {0}" -f $path) -ForegroundColor Cyan
    } catch { Write-Host 'Kon het rapport niet opslaan' -ForegroundColor Red }
}

function Reset-State {
    $script:Score = 0
    $script:Findings.Clear()
    $script:Log.Clear()
    Write-Host 'Score en log zijn gereset.' -ForegroundColor Green
}

# ================= Menu =================
function Show-Banner {
    Clear-Host
    Write-Host ' _____                     __  __' -ForegroundColor Cyan
    Write-Host '|_   _| __ __ _  ___ ___  \ \/ /' -ForegroundColor Cyan
    Write-Host '  | || ''__/ _` |/ __/ _ \  \  / ' -ForegroundColor Cyan
    Write-Host '  | || | | (_| | (_|  __/  /  \ ' -ForegroundColor Cyan
    Write-Host '  |_||_|  \__,_|\___\___| /_/\_\' -ForegroundColor Cyan
    Write-Host ("        screenshare scanner  |  v{0}" -f $Version) -ForegroundColor DarkGray
    Write-Host '  Alleen-lezen. Er wordt niets verwijderd of verstuurd.' -ForegroundColor DarkGray
    Write-Host ''
    $adm = if ($script:isAdmin) { 'Ja' } else { 'Nee (sommige scans overgeslagen)' }
    $col = if ($script:isAdmin) { 'Green' } else { 'Red' }
    Write-Host ("  Admin: {0}" -f $adm) -ForegroundColor $col
    Write-Host ("  Score: {0}   Bevindingen: {1}" -f $script:Score, $script:Findings.Count) -ForegroundColor Yellow
    Write-Host ''
}

function Show-Menu {
    Show-Banner
    Write-Host '  [1]  Volledige scan (alles)'              -ForegroundColor White
    Write-Host '  ----------------------------------------' -ForegroundColor DarkGray
    Write-Host '  [2]  Processen'
    Write-Host '  [3]  Minecraft mappen / mods / logs'
    Write-Host '  [4]  Mod hashes (SHA256)'
    Write-Host '  [5]  Recente bestanden (Downloads/Desktop/Temp)'
    Write-Host '  [6]  Windows Recent (geopende bestanden)'
    Write-Host '  [7]  Prefetch'
    Write-Host '  [8]  BAM (uitgevoerde programma''s)'
    Write-Host '  [9]  DNS-cache'
    Write-Host '  [10] Prullenbak'
    Write-Host '  [11] Services'
    Write-Host '  [12] Event Logs'
    Write-Host '  [13] Geinstalleerde programma''s'
    Write-Host '  [14] USB-geschiedenis'
    Write-Host '  [15] Systeeminfo'
    Write-Host '  ----------------------------------------' -ForegroundColor DarkGray
    Write-Host '  [F]  Bevindingen en uitslag bekijken'
    Write-Host '  [S]  Rapport opslaan'
    Write-Host '  [R]  Reset score en log'
    Write-Host '  [0]  Afsluiten'
    Write-Host ''
}

while ($true) {
    Show-Menu
    $choice = (Read-Host '  Kies een optie').Trim().ToUpper()
    Write-Host ''
    switch ($choice) {
        '1'  { Scan-All }
        '2'  { Scan-Processes }
        '3'  { Scan-Minecraft }
        '4'  { Scan-ModHashes }
        '5'  { Scan-RecentFiles }
        '6'  { Scan-RecentLnk }
        '7'  { Scan-Prefetch }
        '8'  { Scan-BAM }
        '9'  { Scan-Dns }
        '10' { Scan-RecycleBin }
        '11' { Scan-Services }
        '12' { Scan-EventLogs }
        '13' { Scan-Programs }
        '14' { Scan-Usb }
        '15' { Scan-System }
        'F'  { Show-Findings }
        'S'  { Save-Report }
        'R'  { Reset-State }
        '0'  { Write-Host 'Tot ziens.' -ForegroundColor Cyan; return }
        default { Write-Host '  Ongeldige keuze.' -ForegroundColor Red }
    }
    Write-Host ''
    Read-Host '  Druk op Enter om terug te gaan naar het menu' | Out-Null
}
