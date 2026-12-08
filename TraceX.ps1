
# TraceX - rebuilt cleanly
# Run: powershell.exe -STA -ExecutionPolicy Bypass -File .\TraceX.ps1
# Local-only UI and harmless diagnostics. No remote code execution.

$ErrorActionPreference = 'Stop'
try {
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
} catch {
    Write-Error "TraceX requires Windows PowerShell with WPF enabled. $($_.Exception.Message)"
    exit 1
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Width="1000" Height="650" MinWidth="820" MinHeight="540"
        WindowStartupLocation="CenterScreen" Background="#081323" Foreground="#F3F8FF"
        FontFamily="Segoe UI" Opacity="0.0">
  <Window.Resources>
    <Style x:Key="Nav" TargetType="Button">
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="Foreground" Value="#BDD2EA"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="14,11"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bg" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bg" Property="Background" Value="#1B3455"/>
                <Setter Property="Foreground" Value="White"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Action" TargetType="Button">
      <Setter Property="Background" Value="#2588F5"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="13,9"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bg" Background="{TemplateBinding Background}" CornerRadius="7" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bg" Property="Background" Value="#4AA0FF"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Border Background="#0C1A2C" BorderBrush="#1B2C44" BorderThickness="0,0,1,0">
      <DockPanel Margin="16">
        <StackPanel DockPanel.Dock="Top">
          <StackPanel Orientation="Horizontal" Margin="4,12,0,28">
            <Border Width="38" Height="38" CornerRadius="10" Background="#2588F5">
              <TextBlock Text="TX" FontSize="17" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <StackPanel Margin="10,0,0,0" VerticalAlignment="Center">
              <TextBlock Text="TraceX" FontSize="22" FontWeight="Bold"/>
              <TextBlock Text="BLUE | WHITE EDITION" FontSize="9" Foreground="#7597BC"/>
            </StackPanel>
          </StackPanel>
          <TextBlock Text="NAVIGATION" FontSize="10" FontWeight="Bold" Foreground="#6886A8" Margin="8,0,0,8"/>
          <Button x:Name="BHome" Style="{StaticResource Nav}" Content="-   Dashboard" Background="#17365B" Foreground="White"/>
          <Button x:Name="BTools" Style="{StaticResource Nav}" Content="-   Tools"/>
          <Button x:Name="BLog" Style="{StaticResource Nav}" Content="-   Activity"/>
          <Button x:Name="BSettings" Style="{StaticResource Nav}" Content="-   Settings"/>
        </StackPanel>
        <Border DockPanel.Dock="Bottom" Background="#12243A" CornerRadius="9" Padding="12">
          <StackPanel>
            <TextBlock Text="TRACEX LOCAL" FontSize="10" FontWeight="Bold" Foreground="#78B9F7"/>
            <TextBlock Text="Independent interface" FontSize="11" Margin="0,5,0,0" Foreground="#C5D8EF"/>
          </StackPanel>
        </Border>
      </DockPanel>
    </Border>
    <Grid Grid.Column="1" Margin="25,20,25,18">
      <Grid.RowDefinitions><RowDefinition Height="52"/><RowDefinition Height="*"/><RowDefinition Height="25"/></Grid.RowDefinitions>
      <TextBlock x:Name="Header" Text="Dashboard" FontSize="25" FontWeight="Bold" VerticalAlignment="Center"/>
      <Grid Grid.Row="1">
        <ScrollViewer x:Name="PHome" VerticalScrollBarVisibility="Auto">
          <StackPanel>
            <Border Background="#122944" CornerRadius="14" Padding="22" Margin="0,5,0,16">
              <StackPanel>
                <TextBlock Text="WELCOME TO TRACEX" FontSize="11" FontWeight="Bold" Foreground="#6BB9FF"/>
                <TextBlock Text="Your workspace." FontSize="29" FontWeight="Bold" Margin="0,8,0,5"/>
                <TextBlock Text="A fresh interface. Your own name, your own blue." Foreground="#AFC6E1"/>
                <Button x:Name="HomeTools" Content="Open tools  >" Style="{StaticResource Action}" HorizontalAlignment="Left" Margin="0,16,0,0"/>
              </StackPanel>
            </Border>
            <UniformGrid Columns="3">
              <Border Background="#101F33" CornerRadius="10" Padding="15" Margin="0,0,9,0"><StackPanel><TextBlock Text="STATUS" Foreground="#7695B9" FontSize="10"/><TextBlock Text="Ready" FontSize="22" FontWeight="SemiBold" Margin="0,7,0,0"/><TextBlock Text="Local session" Foreground="#73BFFF" FontSize="11"/></StackPanel></Border>
              <Border Background="#101F33" CornerRadius="10" Padding="15" Margin="0,0,9,0"><StackPanel><TextBlock Text="THEME" Foreground="#7695B9" FontSize="10"/><TextBlock Text="Ocean" FontSize="22" FontWeight="SemiBold" Margin="0,7,0,0"/><TextBlock Text="Blue & white" Foreground="#73BFFF" FontSize="11"/></StackPanel></Border>
              <Border Background="#101F33" CornerRadius="10" Padding="15"><StackPanel><TextBlock Text="VERSION" Foreground="#7695B9" FontSize="10"/><TextBlock Text="1.0" FontSize="22" FontWeight="SemiBold" Margin="0,7,0,0"/><TextBlock Text="TraceX original" Foreground="#73BFFF" FontSize="11"/></StackPanel></Border>
            </UniformGrid>
          </StackPanel>
        </ScrollViewer>
        <ScrollViewer x:Name="PTools" Visibility="Collapsed">
          <StackPanel>
            <TextBlock Text="Local utilities   no system changes" Foreground="#AFC6E1" Margin="0,0,0,14"/>
            <Border Background="#101F33" CornerRadius="10" Padding="18" Margin="0,0,0,12">
              <StackPanel><TextBlock Text="System information" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Read basic Windows and computer details." Foreground="#94AECC" Margin="0,6,0,12"/><Button x:Name="SysInfo" Content="View information" Style="{StaticResource Action}" HorizontalAlignment="Left"/></StackPanel>
            </Border>
            <Border Background="#101F33" CornerRadius="10" Padding="18">
              <StackPanel><TextBlock Text="Network adapters" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Show adapter name and connection state." Foreground="#94AECC" Margin="0,6,0,12"/><Button x:Name="NetInfo" Content="View adapters" Style="{StaticResource Action}" HorizontalAlignment="Left"/></StackPanel>
            </Border>
          </StackPanel>
        </ScrollViewer>
        <Grid x:Name="PLog" Visibility="Collapsed">
          <Grid.RowDefinitions><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <ListBox x:Name="LogList" Background="#101F33" Foreground="#D9E8FA" BorderBrush="#263D5D" Padding="8"/>
          <Button x:Name="ClearLog" Grid.Row="1" Content="Clear log" Style="{StaticResource Action}" HorizontalAlignment="Left" Margin="0,10,0,0"/>
        </Grid>
        <StackPanel x:Name="PSettings" Visibility="Collapsed">
          <Border Background="#101F33" CornerRadius="10" Padding="18">
            <StackPanel>
              <TextBlock Text="Appearance" FontSize="17" FontWeight="SemiBold" Margin="0,0,0,14"/>
              <CheckBox x:Name="AnimCheck" Content="Smooth page fade animation" IsChecked="True" Foreground="#D9E8FA" Margin="0,3,0,14"/>
              <CheckBox x:Name="CompactCheck" Content="Compact navigation labels" IsChecked="False" Foreground="#D9E8FA" Margin="0,3,0,14"/>
              <Button x:Name="ApplySettings" Content="Apply settings" Style="{StaticResource Action}" HorizontalAlignment="Left"/>
            </StackPanel>
          </Border>
        </StackPanel>
      </Grid>
      <Grid Grid.Row="2">
        <TextBlock Text="TRACEX | RUNNING LOCALLY" FontSize="10" Foreground="#5F7D9F" VerticalAlignment="Center"/>
        <TextBlock x:Name="Status" Text="Ready" FontSize="10" Foreground="#78B9F7" HorizontalAlignment="Right" VerticalAlignment="Center"/>
      </Grid>
    </Grid>
  </Grid>
</Window>
'@

try {
    $reader = New-Object System.Xml.XmlNodeReader $xaml
    $win = [System.Windows.Markup.XamlReader]::Load($reader)
} catch {
    [System.Windows.MessageBox]::Show("UI/XAML load error:`n$($_.Exception.Message)", "TraceX startup error") | Out-Null
    throw
}

function Get-Control([string]$name) { $win.FindName($name) }
$script:logItems = New-Object System.Collections.ObjectModel.ObservableCollection[string]
$log = Get-Control 'LogList'
$log.ItemsSource = $script:logItems
function Write-TraceLog([string]$msg) {
    $script:logItems.Add(("{0}  {1}" -f (Get-Date -Format 'HH:mm:ss'), $msg))
    (Get-Control 'Status').Text = $msg
}
Write-TraceLog 'TraceX started'

function Set-TracePage([string]$page) {
    foreach ($n in 'PHome','PTools','PLog','PSettings') { (Get-Control $n).Visibility = 'Collapsed' }
    switch ($page) {
        'Dashboard' { (Get-Control 'PHome').Visibility='Visible' }
        'Tools' { (Get-Control 'PTools').Visibility='Visible' }
        'Activity' { (Get-Control 'PLog').Visibility='Visible' }
        'Settings' { (Get-Control 'PSettings').Visibility='Visible' }
    }
    (Get-Control 'Header').Text = $page
    Write-TraceLog "Opened $page"
    if ((Get-Control 'AnimCheck').IsChecked -eq $true) {
        $a = New-Object System.Windows.Media.Animation.DoubleAnimation
        $a.From = 0.55; $a.To = 1.0
        $a.Duration = [System.Windows.Duration]::new([TimeSpan]::FromMilliseconds(160))
        $win.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $a)
    }
}
foreach ($pair in @(
    @('BHome','Dashboard'), @('BTools','Tools'), @('BLog','Activity'), @('BSettings','Settings'), @('HomeTools','Tools')
)) {
    $btn = Get-Control $pair[0]; $dest = $pair[1]
    $btn.Add_Click({ Set-TracePage $dest }.GetNewClosure())
}
(Get-Control 'SysInfo').Add_Click({
    $msg = "Computer: $env:COMPUTERNAME`nWindows: $([Environment]::OSVersion.VersionString)`nPowerShell: $($PSVersionTable.PSVersion)"
    Write-TraceLog 'Viewed system information'
    [System.Windows.MessageBox]::Show($msg, 'TraceX | System information') | Out-Null
})
(Get-Control 'NetInfo').Add_Click({
    $text = 'Adapter information is unavailable.'
    try {
        $text = (Get-NetAdapter -ErrorAction Stop | Select-Object Name,Status,LinkSpeed | Format-Table -AutoSize | Out-String)
    } catch { $text = "Could not read adapters: $($_.Exception.Message)" }
    Write-TraceLog 'Viewed network adapter status'
    [System.Windows.MessageBox]::Show($text, 'TraceX | Network') | Out-Null
})
(Get-Control 'ClearLog').Add_Click({ $script:logItems.Clear(); Write-TraceLog 'Log cleared' })
(Get-Control 'ApplySettings').Add_Click({
    if ((Get-Control 'CompactCheck').IsChecked -eq $true) {
        (Get-Control 'BHome').Content='H  Home'; (Get-Control 'BTools').Content='-  Tools'
        (Get-Control 'BLog').Content='-  Log'; (Get-Control 'BSettings').Content='-  Config'
    } else {
        (Get-Control 'BHome').Content='-   Dashboard'; (Get-Control 'BTools').Content='-   Tools'
        (Get-Control 'BLog').Content='-   Activity'; (Get-Control 'BSettings').Content='-   Settings'
    }
    Write-TraceLog 'Settings applied'
})
$win.Add_ContentRendered({
    if ((Get-Control 'AnimCheck').IsChecked -eq $true) {
        $fade = New-Object System.Windows.Media.Animation.DoubleAnimation
        $fade.From = 0.0; $fade.To = 1.0
        $fade.Duration = [System.Windows.Duration]::new([TimeSpan]::FromMilliseconds(320))
        $win.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $fade)
    } else { $win.Opacity = 1.0 }
})
$null = $win.ShowDialog()
