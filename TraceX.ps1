# TraceX - Blue/White WPF UI
# Start with: powershell.exe -STA -ExecutionPolicy Bypass -File .\TraceX.ps1
# Uses only built-in Windows PowerShell + WPF. No remote script execution.

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Height="700" Width="1100" MinHeight="620" MinWidth="900"
        WindowStartupLocation="CenterScreen" Background="#080F1D"
        Foreground="#F3F8FF" FontFamily="Segoe UI">
  <Window.Resources>
    <SolidColorBrush x:Key="Panel" Color="#101D31"/>
    <SolidColorBrush x:Key="Panel2" Color="#142640"/>
    <SolidColorBrush x:Key="Accent" Color="#278BFF"/>
    <Style x:Key="NavButton" TargetType="Button">
      <Setter Property="Foreground" Value="#BFD2EA"/>
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="16,12"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="9" Padding="{TemplateBinding Padding}">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="Background" Value="#1B3455"/>
                <Setter Property="Foreground" Value="White"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="b" Property="Opacity" Value="0.75"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="ActionButton" TargetType="Button">
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="Background" Value="#207FE8"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="14,9"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="Background" Value="#3999FF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="b" Property="Opacity" Value="0.75"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="235"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <!-- Sidebar -->
    <Border Grid.Column="0" Background="#0C1728" BorderBrush="#1B2B43" BorderThickness="0,0,1,0">
      <DockPanel Margin="18">
        <StackPanel DockPanel.Dock="Top">
          <StackPanel Orientation="Horizontal" Margin="4,12,0,28">
            <Border Width="38" Height="38" CornerRadius="11" Background="#207FE8">
              <TextBlock Text="TX" FontWeight="Bold" FontSize="17" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <StackPanel Margin="11,0,0,0" VerticalAlignment="Center">
              <TextBlock Text="TraceX" FontSize="22" FontWeight="Bold" Foreground="White"/>
              <TextBlock Text="CONTROL CENTER" FontSize="9" Foreground="#7292B9"/>
            </StackPanel>
          </StackPanel>
          <TextBlock Text="WORKSPACE" Foreground="#587393" FontSize="10" FontWeight="Bold" Margin="8,0,0,9"/>
          <Button x:Name="NavHome" Style="{StaticResource NavButton}" Content="◈   Dashboard" Background="#17345A" Foreground="White"/>
          <Button x:Name="NavTools" Style="{StaticResource NavButton}" Content="⌘   Tools"/>
          <Button x:Name="NavActivity" Style="{StaticResource NavButton}" Content="≋   Activity"/>
          <Button x:Name="NavSettings" Style="{StaticResource NavButton}" Content="⚙   Settings"/>
        </StackPanel>
        <Border DockPanel.Dock="Bottom" Background="#111F33" CornerRadius="10" Padding="12" Margin="0,12,0,4">
          <StackPanel>
            <TextBlock Text="TRACE X / LOCAL" Foreground="#7E9AB9" FontSize="10" FontWeight="Bold"/>
            <TextBlock Text="Safe local interface" Foreground="#D9E8FA" Margin="0,5,0,0" FontSize="12"/>
            <TextBlock Text="No cloud script execution" Foreground="#6F91B8" FontSize="10" Margin="0,3,0,0"/>
          </StackPanel>
        </Border>
      </DockPanel>
    </Border>

    <!-- Main -->
    <Grid Grid.Column="1" Margin="28,22,28,24">
      <Grid.RowDefinitions>
        <RowDefinition Height="58"/>
        <RowDefinition Height="*"/>
        <RowDefinition Height="30"/>
      </Grid.RowDefinitions>
      <Grid Grid.Row="0">
        <TextBlock x:Name="PageTitle" Text="Dashboard" FontSize="25" FontWeight="Bold" VerticalAlignment="Center"/>
        <TextBox x:Name="SearchBox" Width="230" Height="34" HorizontalAlignment="Right" VerticalAlignment="Center"
                 Background="#122239" Foreground="#D9E8FA" BorderBrush="#263D5D" Padding="10,6"
                 ToolTip="Search the current page"/>
      </Grid>

      <Grid Grid.Row="1">
        <!-- Dashboard page -->
        <ScrollViewer x:Name="HomePage" VerticalScrollBarVisibility="Auto">
          <StackPanel>
            <Border Background="#122640" CornerRadius="16" Padding="24" Margin="0,8,0,18">
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                <StackPanel>
                  <TextBlock Text="WELCOME TO TRACEX" Foreground="#67B4FF" FontSize="11" FontWeight="Bold" CharacterSpacing="1.6"/>
                  <TextBlock Text="Your workspace." FontSize="30" FontWeight="Bold" Margin="0,8,0,5"/>
                  <TextBlock Text="A clean, blue-and-white control panel built for local tools." Foreground="#A8C0DD" FontSize="14"/>
                  <Button x:Name="GoTools" Content="Explore tools  →" Style="{StaticResource ActionButton}" HorizontalAlignment="Left" Margin="0,18,0,0"/>
                </StackPanel>
                <Border Grid.Column="1" Width="100" Height="100" CornerRadius="24" Background="#1B4D83" VerticalAlignment="Center">
                  <TextBlock Text="TX" FontSize="38" FontWeight="Bold" Foreground="#D9EEFF" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                </Border>
              </Grid>
            </Border>

            <UniformGrid Columns="3" Margin="0,0,0,18">
              <Border Background="#101D31" CornerRadius="12" Padding="17" Margin="0,0,10,0">
                <StackPanel><TextBlock Text="APP STATUS" Foreground="#7898BD" FontSize="10" FontWeight="Bold"/><TextBlock Text="Ready" FontSize="22" FontWeight="SemiBold" Margin="0,8,0,0"/><TextBlock Text="Interface online" Foreground="#7DC5FF" FontSize="11"/></StackPanel>
              </Border>
              <Border Background="#101D31" CornerRadius="12" Padding="17" Margin="0,0,10,0">
                <StackPanel><TextBlock Text="MODE" Foreground="#7898BD" FontSize="10" FontWeight="Bold"/><TextBlock Text="Local" FontSize="22" FontWeight="SemiBold" Margin="0,8,0,0"/><TextBlock Text="No remote payloads" Foreground="#7DC5FF" FontSize="11"/></StackPanel>
              </Border>
              <Border Background="#101D31" CornerRadius="12" Padding="17">
                <StackPanel><TextBlock Text="THEME" Foreground="#7898BD" FontSize="10" FontWeight="Bold"/><TextBlock Text="Ocean Blue" FontSize="22" FontWeight="SemiBold" Margin="0,8,0,0"/><TextBlock Text="TraceX identity" Foreground="#7DC5FF" FontSize="11"/></StackPanel>
              </Border>
            </UniformGrid>

            <TextBlock Text="QUICK ACCESS" Foreground="#7898BD" FontSize="11" FontWeight="Bold" Margin="2,0,0,10"/>
            <UniformGrid Columns="2">
              <Border Background="#101D31" CornerRadius="12" Padding="17" Margin="0,0,10,0">
                <StackPanel><TextBlock Text="System overview" FontSize="16" FontWeight="SemiBold"/><TextBlock Text="View basic device information." Foreground="#91AACA" Margin="0,6,0,12"/><Button x:Name="SystemInfoButton" Content="Show system info" Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/></StackPanel>
              </Border>
              <Border Background="#101D31" CornerRadius="12" Padding="17">
                <StackPanel><TextBlock Text="Activity log" FontSize="16" FontWeight="SemiBold"/><TextBlock Text="See actions performed in this session." Foreground="#91AACA" Margin="0,6,0,12"/><Button x:Name="GoActivity" Content="Open activity" Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/></StackPanel>
              </Border>
            </UniformGrid>
          </StackPanel>
        </ScrollViewer>

        <!-- Tools page -->
        <ScrollViewer x:Name="ToolsPage" Visibility="Collapsed" VerticalScrollBarVisibility="Auto">
          <StackPanel x:Name="ToolsContent">
            <TextBlock Text="Built-in, read-only utilities" Foreground="#A8C0DD" Margin="0,0,0,18"/>
            <Border Background="#101D31" CornerRadius="12" Padding="20" Margin="0,0,0,12">
              <StackPanel><TextBlock Text="System information" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Displays Windows and computer details without changing system settings." Foreground="#91AACA" Margin="0,6,0,12"/><Button x:Name="ToolSystemInfo" Content="Run local check" Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/></StackPanel>
            </Border>
            <Border Background="#101D31" CornerRadius="12" Padding="20" Margin="0,0,0,12">
              <StackPanel><TextBlock Text="Network status" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Shows the current network adapter summary." Foreground="#91AACA" Margin="0,6,0,12"/><Button x:Name="NetworkButton" Content="Check adapters" Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/></StackPanel>
            </Border>
            <Border Background="#101D31" CornerRadius="12" Padding="20">
              <StackPanel><TextBlock Text="Session log" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="View or clear this app's in-memory activity log." Foreground="#91AACA" Margin="0,6,0,12"/><Button x:Name="ToolLog" Content="Open log" Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/></StackPanel>
            </Border>
          </StackPanel>
        </ScrollViewer>

        <!-- Activity page -->
        <Grid x:Name="ActivityPage" Visibility="Collapsed">
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <TextBlock Text="Actions performed during this session are listed here." Foreground="#A8C0DD" Margin="0,0,0,12"/>
          <ListBox x:Name="ActivityList" Grid.Row="1" Background="#101D31" Foreground="#D9E8FA" BorderBrush="#263D5D" Padding="10"/>
          <Button x:Name="ClearLog" Grid.Row="2" Content="Clear activity" Style="{StaticResource ActionButton}" HorizontalAlignment="Left" Margin="0,12,0,0"/>
        </Grid>

        <!-- Settings page -->
        <ScrollViewer x:Name="SettingsPage" Visibility="Collapsed">
          <StackPanel>
            <TextBlock Text="Customize your TraceX experience." Foreground="#A8C0DD" Margin="0,0,0,18"/>
            <Border Background="#101D31" CornerRadius="12" Padding="20" Margin="0,0,0,12">
              <StackPanel>
                <TextBlock Text="Interface preferences" FontSize="17" FontWeight="SemiBold" Margin="0,0,0,14"/>
                <CheckBox x:Name="AnimationsToggle" Content="Enable page transition animations" IsChecked="True" Foreground="#D9E8FA" Margin="0,4,0,12"/>
                <CheckBox x:Name="CompactToggle" Content="Compact sidebar labels" IsChecked="False" Foreground="#D9E8FA" Margin="0,4,0,12"/>
                <Button x:Name="SaveSettings" Content="Apply settings" Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/>
              </StackPanel>
            </Border>
            <Border Background="#101D31" CornerRadius="12" Padding="20">
              <StackPanel><TextBlock Text="About TraceX" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Independent UI • Blue / White • PowerShell WPF" Foreground="#91AACA" Margin="0,8,0,0"/></StackPanel>
            </Border>
          </StackPanel>
        </ScrollViewer>
      </Grid>

      <Grid Grid.Row="2">
        <TextBlock Text="TRACEX  •  LOCAL SESSION" Foreground="#587393" FontSize="10" VerticalAlignment="Center"/>
        <TextBlock x:Name="StatusText" Text="Ready" Foreground="#7DBBFA" FontSize="10" HorizontalAlignment="Right" VerticalAlignment="Center"/>
      </Grid>
    </Grid>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
try {
    $window = [Windows.Markup.XamlReader]::Load($reader)
} catch {
    [System.Windows.MessageBox]::Show("TraceX could not load its WPF interface:`n`n$($_.Exception.Message)", 'TraceX startup error', 'OK', 'Error') | Out-Null
    throw
}

$names = @(
'NavHome','NavTools','NavActivity','NavSettings','PageTitle','SearchBox',
'HomePage','ToolsPage','ActivityPage','SettingsPage','GoTools','GoActivity',
'SystemInfoButton','ToolSystemInfo','NetworkButton','ToolLog','ActivityList',
'ClearLog','AnimationsToggle','CompactToggle','SaveSettings','StatusText'
)
foreach ($name in $names) { Set-Variable -Name $name -Value $window.FindName($name) -Scope Script }

$script:log = New-Object System.Collections.ObjectModel.ObservableCollection[string]
$script:log.Add("$(Get-Date -Format HH:mm:ss)  TraceX started")
$ActivityList.ItemsSource = $script:log

function Add-TraceLog([string]$message) {
    $script:log.Add("$(Get-Date -Format HH:mm:ss)  $message")
    $StatusText.Text = $message
}

function Show-Page([string]$page) {
    $HomePage.Visibility = 'Collapsed'
    $ToolsPage.Visibility = 'Collapsed'
    $ActivityPage.Visibility = 'Collapsed'
    $SettingsPage.Visibility = 'Collapsed'
    switch ($page) {
        'Dashboard' { $HomePage.Visibility = 'Visible'; $NavHome.Background='#17345A'; $NavTools.Background='Transparent'; $NavActivity.Background='Transparent'; $NavSettings.Background='Transparent' }
        'Tools'     { $ToolsPage.Visibility = 'Visible'; $NavHome.Background='Transparent'; $NavTools.Background='#17345A'; $NavActivity.Background='Transparent'; $NavSettings.Background='Transparent' }
        'Activity'  { $ActivityPage.Visibility = 'Visible'; $NavHome.Background='Transparent'; $NavTools.Background='Transparent'; $NavActivity.Background='#17345A'; $NavSettings.Background='Transparent' }
        'Settings'  { $SettingsPage.Visibility = 'Visible'; $NavHome.Background='Transparent'; $NavTools.Background='Transparent'; $NavActivity.Background='Transparent'; $NavSettings.Background='#17345A' }
    }
    $PageTitle.Text = $page
    Add-TraceLog "Opened $page"
    if ($AnimationsToggle.IsChecked) {
        $fade = New-Object Windows.Media.Animation.DoubleAnimation
        $fade.From = 0.35; $fade.To = 1.0
        $fade.Duration = [Windows.Duration]::new([TimeSpan]::FromMilliseconds(180))
        $window.BeginAnimation([Windows.UIElement]::OpacityProperty, $fade)
    }
}

function Show-SystemInfo {
    $info = @"
Computer: $env:COMPUTERNAME
User: $env:USERNAME
Windows: $([Environment]::OSVersion.VersionString)
PowerShell: $($PSVersionTable.PSVersion)
64-bit OS: $([Environment]::Is64BitOperatingSystem)
"@
    Add-TraceLog "Read system information"
    [System.Windows.MessageBox]::Show($info, 'TraceX • System information', 'OK', 'Information') | Out-Null
}

$NavHome.Add_Click({ Show-Page 'Dashboard' })
$NavTools.Add_Click({ Show-Page 'Tools' })
$NavActivity.Add_Click({ Show-Page 'Activity' })
$NavSettings.Add_Click({ Show-Page 'Settings' })
$GoTools.Add_Click({ Show-Page 'Tools' })
$GoActivity.Add_Click({ Show-Page 'Activity' })
$SystemInfoButton.Add_Click({ Show-SystemInfo })
$ToolSystemInfo.Add_Click({ Show-SystemInfo })
$NetworkButton.Add_Click({
    $adapters = Get-NetAdapter -ErrorAction SilentlyContinue | Select-Object Name, Status, LinkSpeed | Format-Table -AutoSize | Out-String
    if ([string]::IsNullOrWhiteSpace($adapters)) { $adapters = 'Network adapter details are unavailable on this system.' }
    Add-TraceLog "Read network adapter status"
    [System.Windows.MessageBox]::Show($adapters, 'TraceX • Network status', 'OK', 'Information') | Out-Null
})
$ToolLog.Add_Click({ Show-Page 'Activity' })
$ClearLog.Add_Click({ $script:log.Clear(); Add-TraceLog 'Activity log cleared' })
$SaveSettings.Add_Click({
    if ($CompactToggle.IsChecked) {
        $NavHome.Content='⌂   Home'; $NavTools.Content='⌘   Tools'; $NavActivity.Content='≋   Log'; $NavSettings.Content='⚙   Config'
    } else {
        $NavHome.Content='◈   Dashboard'; $NavTools.Content='⌘   Tools'; $NavActivity.Content='≋   Activity'; $NavSettings.Content='⚙   Settings'
    }
    Add-TraceLog 'Settings applied'
    [System.Windows.MessageBox]::Show('Your interface settings have been applied.', 'TraceX', 'OK', 'Information') | Out-Null
})
$SearchBox.Add_TextChanged({
    $query = $SearchBox.Text.Trim().ToLowerInvariant()
    if ($ToolsPage.Visibility -eq 'Visible') {
        foreach ($child in $ToolsContent.Children) {
            if ($child -is [Windows.Controls.Border]) {
                $titleText = ''
                if ($child.Child -is [Windows.Controls.StackPanel] -and $child.Child.Children.Count -gt 0) {
                    $first = $child.Child.Children[0]
                    if ($first -is [Windows.Controls.TextBlock]) { $titleText = $first.Text.ToLowerInvariant() }
                }
                $child.Visibility = if ([string]::IsNullOrWhiteSpace($query) -or $titleText.Contains($query)) { 'Visible' } else { 'Collapsed' }
            }
        }
    }
})
$window.Add_Loaded({
    $window.Opacity = 0
    if ($AnimationsToggle.IsChecked) {
        $anim = New-Object Windows.Media.Animation.DoubleAnimation
        $anim.From = 0; $anim.To = 1
        $anim.Duration = [Windows.Duration]::new([TimeSpan]::FromMilliseconds(350))
        $window.BeginAnimation([Windows.UIElement]::OpacityProperty, $anim)
    } else { $window.Opacity = 1 }
})
$null = $window.ShowDialog()
