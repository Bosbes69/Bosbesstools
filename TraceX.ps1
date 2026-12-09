script = r'''# TraceX - standalone Windows launcher (blue/white)
# Save as TraceX.ps1, then run:
# powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\TraceX.ps1

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Height="620" Width="900" MinHeight="560" MinWidth="800"
        WindowStartupLocation="CenterScreen" Background="#07111F" Foreground="#F3F8FF">
  <Window.Resources>
    <Style x:Key="NavButton" TargetType="Button">
      <Setter Property="Background" Value="#102640"/><Setter Property="Foreground" Value="#EAF4FF"/>
      <Setter Property="BorderBrush" Value="#247BEE"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="14,11"/><Setter Property="Margin" Value="0,5,0,0"/>
      <Setter Property="FontSize" Value="14"/><Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Cursor" Value="Hand"/>
    </Style>
    <Style x:Key="ActionButton" TargetType="Button">
      <Setter Property="Background" Value="#12365C"/><Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderBrush" Value="#398FFF"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="14,12"/><Setter Property="Margin" Value="6"/>
      <Setter Property="FontSize" Value="13"/><Setter Property="Cursor" Value="Hand"/>
    </Style>
  </Window.Resources>
  <Grid Margin="24">
    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
    <DockPanel Grid.Row="0" Margin="0,0,0,18">
      <StackPanel Orientation="Horizontal" DockPanel.Dock="Left">
        <TextBlock x:Name="Logo" Text="X" FontSize="50" FontWeight="Bold" Foreground="#55A5FF" Width="72"
                   RenderTransformOrigin="0.5,0.5">
          <TextBlock.RenderTransform><RotateTransform x:Name="LogoRotate"/></TextBlock.RenderTransform>
        </TextBlock>
        <StackPanel VerticalAlignment="Center">
          <TextBlock Text="TraceX" FontSize="29" FontWeight="Bold"/>
          <TextBlock Text="PERSONAL WINDOWS TOOL HUB" FontSize="11" Foreground="#78B8FF"/>
        </StackPanel>
      </StackPanel>
      <TextBlock DockPanel.Dock="Right" Text="LOCAL • USER-CONTROLLED" Foreground="#74B8FF"
                 VerticalAlignment="Center" HorizontalAlignment="Right"/>
    </DockPanel>
    <Grid Grid.Row="1">
      <Grid.ColumnDefinitions><ColumnDefinition Width="205"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
      <StackPanel Grid.Column="0">
        <TextBlock Text="MENU" Foreground="#79B9FF" FontSize="11" Margin="0,0,0,5"/>
        <Button x:Name="Dashboard" Style="{StaticResource NavButton}" Content="⌂  Dashboard"/>
        <Button x:Name="Apps" Style="{StaticResource NavButton}" Content="▦  Apps &amp; Programs"/>
        <Button x:Name="Windows" Style="{StaticResource NavButton}" Content="⚙  Windows tools"/>
        <Button x:Name="Network" Style="{StaticResource NavButton}" Content="⌁  Network"/>
        <Button x:Name="Share" Style="{StaticResource NavButton}" Content="▣  Screen sharing"/>
        <Button x:Name="Settings" Style="{StaticResource NavButton}" Content="☷  About / Settings"/>
      </StackPanel>
      <Border Grid.Column="1" Margin="20,0,0,0" Background="#0C1C30" BorderBrush="#1D4B7D"
              BorderThickness="1" CornerRadius="14" Padding="22">
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <StackPanel>
            <TextBlock x:Name="Heading" Text="TraceX Dashboard" FontSize="24" FontWeight="SemiBold"/>
            <TextBlock x:Name="Description" Text="Choose a category on the left. TraceX opens tools locally when you click them."
                       Foreground="#BBD4F1" TextWrapping="Wrap" Margin="0,9,0,15"/>
          </StackPanel>
          <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
            <WrapPanel x:Name="Actions" />
          </ScrollViewer>
          <Border Grid.Row="2" Background="#102943" CornerRadius="8" Padding="10" Margin="0,12,0,0">
            <TextBlock x:Name="Status" Text="STATUS  •  READY" Foreground="#75B9FF" FontWeight="Bold" FontSize="12"/>
          </Border>
        </Grid>
      </Border>
    </Grid>
    <TextBlock Grid.Row="2" Text="TraceX v1.0  |  Independent local launcher" Foreground="#56799F" FontSize="11" Margin="0,15,0,0"/>
  </Grid>
</Window>
"@

$window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$names = @("LogoRotate","Heading","Description","Actions","Status","Dashboard","Apps","Windows","Network","Share","Settings")
$ui = @{}
foreach ($n in $names) { $ui[$n] = $window.FindName($n) }

# Calm, looping logo animation
$anim = New-Object System.Windows.Media.Animation.DoubleAnimation
$anim.From = -6; $anim.To = 6
$anim.Duration = [TimeSpan]::FromSeconds(2.4)
$anim.AutoReverse = $true
$anim.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever
$ui.LogoRotate.BeginAnimation([Windows.Media.RotateTransform]::AngleProperty, $anim)

function Set-TraceXPage([string]$title, [string]$description, [array]$items) {
    $ui.Heading.Text = $title
    $ui.Description.Text = $description
    $ui.Actions.Children.Clear()
    foreach ($item in $items) {
        $button = New-Object System.Windows.Controls.Button
        $button.Content = $item.Label
        $button.Style = $window.FindResource("ActionButton")
        $button.Width = 190
        $button.Height = 62
        $target = $item.Target
        $args = $item.Args
        $button.Add_Click({
            try {
                if ($target -eq "url") { Start-Process $args }
                elseif ($target -eq "shell") { Start-Process "explorer.exe" -ArgumentList $args }
                elseif ($target -eq "cmd") { Start-Process "cmd.exe" -ArgumentList "/k $args" }
                elseif ($target -eq "powershell") { Start-Process "powershell.exe" -ArgumentList "-NoProfile" }
                elseif ($target -eq "quickassist") { Start-Process "quickassist.exe" }
                $ui.Status.Text = "STATUS  •  OPENED: $($item.Label)"
            } catch {
                $ui.Status.Text = "STATUS  •  COULD NOT OPEN: $($item.Label)"
                [System.Windows.MessageBox]::Show("Windows kon dit onderdeel niet openen.`n$($_.Exception.Message)","TraceX")
            }
        }.GetNewClosure())
        $ui.Actions.Children.Add($button) | Out-Null
    }
    $ui.Status.Text = "STATUS  •  READY"
}

$dashboardItems = @(
 @{Label="Notepad";Target="shell";Args="notepad.exe"},
 @{Label="Task Manager";Target="shell";Args="taskmgr.exe"},
 @{Label="File Explorer";Target="shell";Args="."},
 @{Label="Calculator";Target="shell";Args="calc.exe"},
 @{Label="Paint";Target="shell";Args="mspaint.exe"}
)
$appItems = @(
 @{Label="Discord (website)";Target="url";Args="https://discord.com/app"},
 @{Label="GitHub";Target="url";Args="https://github.com"},
 @{Label="YouTube";Target="url";Args="https://youtube.com"},
 @{Label="Notepad";Target="shell";Args="notepad.exe"},
 @{Label="PowerShell";Target="powershell";Args=""}
)
$winItems = @(
 @{Label="System Information";Target="shell";Args="msinfo32.exe"},
 @{Label="Event Viewer";Target="shell";Args="eventvwr.msc"},
 @{Label="Device Manager";Target="shell";Args="devmgmt.msc"},
 @{Label="Services";Target="shell";Args="services.msc"},
 @{Label="Control Panel";Target="shell";Args="control.exe"},
 @{Label="Settings";Target="shell";Args="ms-settings:"}
)
$networkItems = @(
 @{Label="Show IP configuration";Target="cmd";Args="ipconfig"},
 @{Label="DNS cache (view)";Target="cmd";Args="ipconfig /displaydns"},
 @{Label="Network connections";Target="shell";Args="ncpa.cpl"},
 @{Label="Windows Firewall";Target="shell";Args="wf.msc"}
)
$shareItems = @(
 @{Label="Open Quick Assist";Target="quickassist";Args=""},
 @{Label="Screen sharing info";Target="url";Args="https://support.microsoft.com/windows"}
)
$settingsItems = @(
 @{Label="TraceX information";Target="url";Args="https://learn.microsoft.com/powershell/"},
 @{Label="Open this script folder";Target="shell";Args="."}
)

$ui.Dashboard.Add_Click({ Set-TraceXPage "TraceX Dashboard" "Quick access to everyday Windows programs." $dashboardItems })
$ui.Apps.Add_Click({ Set-TraceXPage "Apps & Programs" "Launch common apps and trusted websites." $appItems })
$ui.Windows.Add_Click({ Set-TraceXPage "Windows tools" "Built-in Windows administration utilities." $winItems })
$ui.Network.Add_Click({ Set-TraceXPage "Network" "View local network information and Windows network settings." $networkItems })
$ui.Share.Add_Click({ Set-TraceXPage "Screen sharing" "Use Windows Quick Assist for visible, consent-based assistance. TraceX does not secretly capture or transmit your screen." $shareItems })
$ui.Settings.Add_Click({ Set-TraceXPage "About TraceX" "TraceX is an independent local launcher. Buttons run only when you click them; no remote script is downloaded or auto-executed." $settingsItems })

Set-TraceXPage "TraceX Dashboard" "Quick access to everyday Windows programs." $dashboardItems
[void]$window.ShowDialog()
'''
with open("/mnt/data/TraceX.ps1", "w", encoding="utf-8-sig") as f:
    f.write(script)
print("TraceX.ps1 is ready.")
