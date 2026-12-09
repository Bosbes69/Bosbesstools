script = r'''# TraceX - Blue/White PowerShell Menu
# Run: powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\TraceX.ps1
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Height="520" Width="760" WindowStartupLocation="CenterScreen"
        Background="#080F1D" Foreground="#F4F8FF" ResizeMode="CanMinimize">
  <Window.Resources>
    <Style x:Key="MenuButton" TargetType="Button">
      <Setter Property="Background" Value="#102744"/>
      <Setter Property="Foreground" Value="#F4F8FF"/>
      <Setter Property="BorderBrush" Value="#287BFF"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="18,12"/>
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="Margin" Value="0,7,0,0"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Cursor" Value="Hand"/>
    </Style>
  </Window.Resources>
  <Grid Margin="28">
    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
    <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,22">
      <TextBlock x:Name="Logo" Text="X" FontSize="54" FontWeight="Bold" Foreground="#4EA1FF" Width="82"
                 VerticalAlignment="Center" RenderTransformOrigin="0.5,0.5">
        <TextBlock.RenderTransform><RotateTransform x:Name="LogoRotation" Angle="0"/></TextBlock.RenderTransform>
      </TextBlock>
      <StackPanel VerticalAlignment="Center">
        <TextBlock Text="TraceX" FontSize="30" FontWeight="Bold" Foreground="White"/>
        <TextBlock Text="BLUE • WHITE  /  LOCAL TOOL MENU" FontSize="11" Foreground="#79B8FF" />
      </StackPanel>
    </StackPanel>
    <Grid Grid.Row="1">
      <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
      <StackPanel Grid.Column="0">
        <TextBlock Text="NAVIGATION" Foreground="#79B8FF" FontSize="11" Margin="0,0,0,8"/>
        <Button x:Name="HomeBtn" Style="{StaticResource MenuButton}" Content="⌂   Dashboard"/>
        <Button x:Name="SystemBtn" Style="{StaticResource MenuButton}" Content="▣   System overview"/>
        <Button x:Name="LogsBtn" Style="{StaticResource MenuButton}" Content="▤   Event Viewer"/>
        <Button x:Name="TerminalBtn" Style="{StaticResource MenuButton}" Content="›_   PowerShell"/>
        <Button x:Name="ExitBtn" Style="{StaticResource MenuButton}" Content="×   Exit"/>
      </StackPanel>
      <Border Grid.Column="1" Margin="22,0,0,0" Background="#0D1B30" BorderBrush="#1E4F87" BorderThickness="1" CornerRadius="12" Padding="24">
        <StackPanel>
          <TextBlock x:Name="PanelTitle" Text="Welcome to TraceX" FontSize="24" FontWeight="SemiBold"/>
          <TextBlock x:Name="PanelBody" TextWrapping="Wrap" Margin="0,14,0,0" FontSize="14" Foreground="#BBD4F4"
                     Text="Select an option from the navigation. TraceX runs local Windows utilities and does not download or execute remote scripts."/>
          <Border Background="#102744" CornerRadius="8" Padding="12" Margin="0,26,0,0">
            <TextBlock Text="STATUS  •  READY" Foreground="#6DB2FF" FontSize="12" FontWeight="Bold"/>
          </Border>
        </StackPanel>
      </Border>
    </Grid>
    <TextBlock Grid.Row="2" Text="TraceX  |  Independent interface  |  v1.0" Foreground="#5F82AA" FontSize="11" Margin="0,20,0,0"/>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
foreach ($name in @("LogoRotation","PanelTitle","PanelBody","HomeBtn","SystemBtn","LogsBtn","TerminalBtn","ExitBtn")) {
  Set-Variable -Name $name -Value $window.FindName($name)
}

# Subtle, looping X animation
$spin = New-Object System.Windows.Media.Animation.DoubleAnimation
$spin.From = -7; $spin.To = 7
$spin.Duration = [TimeSpan]::FromSeconds(2.2)
$spin.AutoReverse = $true
$spin.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever
$LogoRotation.BeginAnimation([Windows.Media.RotateTransform]::AngleProperty, $spin)

$HomeBtn.Add_Click({
  $PanelTitle.Text = "Welcome to TraceX"
  $PanelBody.Text = "Your custom blue-and-white menu is ready. Choose a local Windows utility from the left."
})
$SystemBtn.Add_Click({
  $PanelTitle.Text = "System overview"
  $PanelBody.Text = "Opening Windows system information (msinfo32)."
  Start-Process "msinfo32.exe"
})
$LogsBtn.Add_Click({
  $PanelTitle.Text = "Event Viewer"
  $PanelBody.Text = "Opening the built-in Windows Event Viewer."
  Start-Process "eventvwr.msc"
})
$TerminalBtn.Add_Click({
  $PanelTitle.Text = "PowerShell"
  $PanelBody.Text = "Opening a separate PowerShell window."
  Start-Process "powershell.exe" -ArgumentList "-NoProfile"
})
$ExitBtn.Add_Click({ $window.Close() })

[void]$window.ShowDialog()
'''
path = "/mnt/data/TraceX.ps1"
with open(path, "w", encoding="utf-8-sig") as f:
    f.write(script)
print(path)
