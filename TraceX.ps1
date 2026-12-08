# TraceX GUI - original blue/white WPF app
# Recommended launcher starts this script in STA mode.
$ErrorActionPreference = 'Stop'
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    Write-Host "TraceX needs STA. Start with: powershell.exe -STA -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    Read-Host "Press Enter to close"
    exit
}
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Width="1040" Height="680" MinWidth="850" MinHeight="560"
        WindowStartupLocation="CenterScreen" Background="#081323" Foreground="#F3F8FF"
        FontFamily="Segoe UI" WindowStyle="SingleBorderWindow">
  <Window.Resources>
    <Style x:Key="NavButton" TargetType="Button">
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="Foreground" Value="#BFD2E8"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="15,12"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="navBg" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="navBg" Property="Background" Value="#1B3555"/>
                <Setter Property="Foreground" Value="White"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="BlueButton" TargetType="Button">
      <Setter Property="Background" Value="#2387F5"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="14,9"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="btnBg" Background="{TemplateBinding Background}" CornerRadius="7" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="btnBg" Property="Background" Value="#4AA0FF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="btnBg" Property="Opacity" Value="0.75"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="225"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Border Grid.Column="0" Background="#0C1A2C" BorderBrush="#1B2C44" BorderThickness="0,0,1,0">
      <DockPanel Margin="16">
        <StackPanel DockPanel.Dock="Top">
          <StackPanel Orientation="Horizontal" Margin="4,12,0,28">
            <Border Width="40" Height="40" CornerRadius="10" Background="#2387F5">
              <TextBlock Text="TX" FontSize="18" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <StackPanel Margin="11,0,0,0" VerticalAlignment="Center">
              <TextBlock Text="TraceX" FontSize="23" FontWeight="Bold"/>
              <TextBlock Text="BLUE / WHITE" FontSize="10" Foreground="#78A8D8"/>
            </StackPanel>
          </StackPanel>
          <TextBlock Text="MENU" FontSize="10" FontWeight="Bold" Foreground="#6687AC" Margin="8,0,0,8"/>
          <Button x:Name="NavDashboard" Style="{StaticResource NavButton}" Content="Dashboard" Background="#17365B" Foreground="White"/>
          <Button x:Name="NavTools" Style="{StaticResource NavButton}" Content="Tools"/>
          <Button x:Name="NavActivity" Style="{StaticResource NavButton}" Content="Activity"/>
          <Button x:Name="NavSettings" Style="{StaticResource NavButton}" Content="Settings"/>
        </StackPanel>
        <Border DockPanel.Dock="Bottom" Background="#12243A" CornerRadius="9" Padding="12">
          <StackPanel>
            <TextBlock Text="TRACEX LOCAL" FontSize="10" FontWeight="Bold" Foreground="#78B9F7"/>
            <TextBlock Text="Independent desktop UI" FontSize="11" Margin="0,5,0,0" Foreground="#C5D8EF"/>
          </StackPanel>
        </Border>
      </DockPanel>
    </Border>
    <Grid Grid.Column="1" Margin="27,21,27,19">
      <Grid.RowDefinitions><RowDefinition Height="58"/><RowDefinition Height="*"/><RowDefinition Height="27"/></Grid.RowDefinitions>
      <TextBlock x:Name="PageTitle" Text="Dashboard" FontSize="26" FontWeight="Bold" VerticalAlignment="Center"/>
      <Grid Grid.Row="1">
        <ScrollViewer x:Name="PageDashboard" VerticalScrollBarVisibility="Auto">
          <StackPanel>
            <Border Background="#122944" CornerRadius="15" Padding="24" Margin="0,6,0,17">
              <StackPanel>
                <TextBlock Text="WELCOME TO TRACEX" FontSize="11" FontWeight="Bold" Foreground="#6BB9FF"/>
                <TextBlock Text="Your own control center." FontSize="28" FontWeight="Bold" Margin="0,8,0,5"/>
                <TextBlock Text="A fresh desktop interface in your own blue and white identity." Foreground="#AFC6E1" FontSize="14"/>
                <Button x:Name="OpenTools" Content="Open tools" Style="{StaticResource BlueButton}" HorizontalAlignment="Left" Margin="0,17,0,0"/>
              </StackPanel>
            </Border>
            <UniformGrid Columns="3">
              <Border Background="#101F33" CornerRadius="10" Padding="15" Margin="0,0,9,0">
                <StackPanel><TextBlock Text="STATUS" Foreground="#7695B9" FontSize="10"/><TextBlock Text="Ready" FontSize="22" FontWeight="SemiBold" Margin="0,7,0,0"/><TextBlock Text="App running" Foreground="#73BFFF" FontSize="11"/></StackPanel>
              </Border>
              <Border Background="#101F33" CornerRadius="10" Padding="15" Margin="0,0,9,0">
                <StackPanel><TextBlock Text="THEME" Foreground="#7695B9" FontSize="10"/><TextBlock Text="Ocean Blue" FontSize="19" FontWeight="SemiBold" Margin="0,7,0,0"/><TextBlock Text="Blue and white" Foreground="#73BFFF" FontSize="11"/></StackPanel>
              </Border>
              <Border Background="#101F33" CornerRadius="10" Padding="15">
                <StackPanel><TextBlock Text="VERSION" Foreground="#7695B9" FontSize="10"/><TextBlock Text="1.0" FontSize="22" FontWeight="SemiBold" Margin="0,7,0,0"/><TextBlock Text="TraceX original" Foreground="#73BFFF" FontSize="11"/></StackPanel>
              </Border>
            </UniformGrid>
          </StackPanel>
        </ScrollViewer>
        <ScrollViewer x:Name="PageTools" Visibility="Collapsed" VerticalScrollBarVisibility="Auto">
          <StackPanel>
            <TextBlock Text="Choose a local tool" Foreground="#AFC6E1" Margin="0,0,0,15"/>
            <Border Background="#101F33" CornerRadius="10" Padding="18" Margin="0,0,0,12">
              <StackPanel><TextBlock Text="System information" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Read basic PC, Windows, CPU and memory information." Foreground="#94AECC" Margin="0,6,0,12"/><Button x:Name="BtnSystem" Content="View system info" Style="{StaticResource BlueButton}" HorizontalAlignment="Left"/></StackPanel>
            </Border>
            <Border Background="#101F33" CornerRadius="10" Padding="18" Margin="0,0,0,12">
              <StackPanel><TextBlock Text="Network overview" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="View adapter status and local IP configuration." Foreground="#94AECC" Margin="0,6,0,12"/><Button x:Name="BtnNetwork" Content="View network" Style="{StaticResource BlueButton}" HorizontalAlignment="Left"/></StackPanel>
            </Border>
            <Border Background="#101F33" CornerRadius="10" Padding="18">
              <StackPanel><TextBlock Text="Process viewer" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="See running processes and their memory use." Foreground="#94AECC" Margin="0,6,0,12"/><Button x:Name="BtnProcesses" Content="View processes" Style="{StaticResource BlueButton}" HorizontalAlignment="Left"/></StackPanel>
            </Border>
          </StackPanel>
        </ScrollViewer>
        <Grid x:Name="PageActivity" Visibility="Collapsed">
          <Grid.RowDefinitions><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <ListBox x:Name="ActivityList" Background="#101F33" Foreground="#D9E8FA" BorderBrush="#263D5D" Padding="9"/>
          <Button x:Name="ClearActivity" Grid.Row="1" Content="Clear activity" Style="{StaticResource BlueButton}" HorizontalAlignment="Left" Margin="0,10,0,0"/>
        </Grid>
        <ScrollViewer x:Name="PageSettings" Visibility="Collapsed">
          <StackPanel>
            <Border Background="#101F33" CornerRadius="10" Padding="18">
              <StackPanel>
                <TextBlock Text="Interface settings" FontSize="17" FontWeight="SemiBold" Margin="0,0,0,14"/>
                <CheckBox x:Name="CheckAnimation" Content="Enable smooth page transitions" IsChecked="True" Foreground="#D9E8FA" Margin="0,3,0,14"/>
                <CheckBox x:Name="CheckCompact" Content="Use compact menu labels" IsChecked="False" Foreground="#D9E8FA" Margin="0,3,0,14"/>
                <Button x:Name="ApplySettings" Content="Apply settings" Style="{StaticResource BlueButton}" HorizontalAlignment="Left"/>
              </StackPanel>
            </Border>
            <Border Background="#101F33" CornerRadius="10" Padding="18" Margin="0,13,0,0">
              <StackPanel><TextBlock Text="About TraceX" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Original local app interface. No remote payload is run by the UI." Foreground="#94AECC" Margin="0,8,0,0" TextWrapping="Wrap"/></StackPanel>
            </Border>
          </StackPanel>
        </ScrollViewer>
      </Grid>
      <Grid Grid.Row="2">
        <TextBlock Text="TRACEX  |  DESKTOP" FontSize="10" Foreground="#5F7D9F" VerticalAlignment="Center"/>
        <TextBlock x:Name="StatusText" Text="Ready" FontSize="10" Foreground="#78B9F7" HorizontalAlignment="Right" VerticalAlignment="Center"/>
      </Grid>
    </Grid>
  </Grid>
</Window>
'@

try {
    $reader = New-Object System.Xml.XmlNodeReader $xaml
    $window = [System.Windows.Markup.XamlReader]::Load($reader)
} catch {
    [System.Windows.MessageBox]::Show("TraceX UI failed to load:`n$($_.Exception.Message)", "TraceX error") | Out-Null
    throw
}

function C([string]$name) { $window.FindName($name) }
$script:traceLog = New-Object System.Collections.ObjectModel.ObservableCollection[string]
(C 'ActivityList').ItemsSource = $script:traceLog

function Log([string]$message) {
    $script:traceLog.Add(("{0} - {1}" -f (Get-Date -Format "HH:mm:ss"), $message))
    (C 'StatusText').Text = $message
}

function GoPage([string]$page) {
    foreach ($n in @('PageDashboard','PageTools','PageActivity','PageSettings')) { (C $n).Visibility = 'Collapsed' }
    switch ($page) {
        'Dashboard' { (C 'PageDashboard').Visibility = 'Visible' }
        'Tools' { (C 'PageTools').Visibility = 'Visible' }
        'Activity' { (C 'PageActivity').Visibility = 'Visible' }
        'Settings' { (C 'PageSettings').Visibility = 'Visible' }
    }
    (C 'PageTitle').Text = $page
    Log "Opened $page"
    if ((C 'CheckAnimation').IsChecked -eq $true) {
        $fade = New-Object System.Windows.Media.Animation.DoubleAnimation
        $fade.From = 0.65; $fade.To = 1.0
        $fade.Duration = [System.Windows.Duration]::new([TimeSpan]::FromMilliseconds(160))
        $window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $fade)
    }
}

foreach ($item in @(
    @{Name='NavDashboard'; Page='Dashboard'},
    @{Name='NavTools'; Page='Tools'},
    @{Name='NavActivity'; Page='Activity'},
    @{Name='NavSettings'; Page='Settings'},
    @{Name='OpenTools'; Page='Tools'}
)) {
    $button = C $item.Name
    $destination = $item.Page
    $button.Add_Click({ GoPage $destination }.GetNewClosure())
}

(C 'BtnSystem').Add_Click({
    try {
        $os = Get-CimInstance Win32_OperatingSystem
        $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
        $pc = Get-CimInstance Win32_ComputerSystem
        $info = "PC: $env:COMPUTERNAME`nWindows: $($os.Caption) $($os.Version)`nCPU: $($cpu.Name)`nMemory: $([math]::Round($pc.TotalPhysicalMemory / 1GB, 1)) GB`nPowerShell: $($PSVersionTable.PSVersion)"
    } catch { $info = "Unable to retrieve some system details.`n$($_.Exception.Message)" }
    Log 'Viewed system information'
    [System.Windows.MessageBox]::Show($info, 'TraceX - System information') | Out-Null
})
(C 'BtnNetwork').Add_Click({
    try {
        $net = Get-NetAdapter | Select-Object Name, Status, LinkSpeed | Format-Table -AutoSize | Out-String
        $ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -ne '127.0.0.1' } | Select-Object InterfaceAlias, IPAddress | Format-Table -AutoSize | Out-String)
        $result = "$net`nIPv4 addresses:`n$ip"
    } catch { $result = "Network details could not be read.`n$($_.Exception.Message)" }
    Log 'Viewed network overview'
    [System.Windows.MessageBox]::Show($result, 'TraceX - Network') | Out-Null
})
(C 'BtnProcesses').Add_Click({
    $processes = Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 18 ProcessName, Id, @{Name='Memory MB';Expression={[math]::Round($_.WorkingSet64 / 1MB, 1)}} | Format-Table -AutoSize | Out-String
    Log 'Viewed process list'
    [System.Windows.MessageBox]::Show($processes, 'TraceX - Processes') | Out-Null
})
(C 'ClearActivity').Add_Click({ $script:traceLog.Clear(); Log 'Activity cleared' })
(C 'ApplySettings').Add_Click({
    if ((C 'CheckCompact').IsChecked -eq $true) {
        (C 'NavDashboard').Content = 'Home'
        (C 'NavTools').Content = 'Tools'
        (C 'NavActivity').Content = 'Log'
        (C 'NavSettings').Content = 'Config'
    } else {
        (C 'NavDashboard').Content = 'Dashboard'
        (C 'NavTools').Content = 'Tools'
        (C 'NavActivity').Content = 'Activity'
        (C 'NavSettings').Content = 'Settings'
    }
    Log 'Settings applied'
})
$window.Add_ContentRendered({
    $fadeIn = New-Object System.Windows.Media.Animation.DoubleAnimation
    $fadeIn.From = 0.0; $fadeIn.To = 1.0
    $fadeIn.Duration = [System.Windows.Duration]::new([TimeSpan]::FromMilliseconds(260))
    $window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $fadeIn)
})
Log 'TraceX started'
$null = $window.ShowDialog()
