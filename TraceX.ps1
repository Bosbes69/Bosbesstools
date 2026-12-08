# TraceX - original blue/white WPF UI
# Safe interface prototype: no remote script execution, downloads, or Defender changes.

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Height="650" Width="1000"
        WindowStartupLocation="CenterScreen"
        Background="#080F1D" Foreground="#F3F8FF"
        FontFamily="Segoe UI" ResizeMode="CanResize">
  <Window.Resources>
    <Style x:Key="NavButton" TargetType="Button">
      <Setter Property="Background" Value="#13243B"/>
      <Setter Property="Foreground" Value="#DCEBFF"/>
      <Setter Property="BorderBrush" Value="#213D60"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="16,12"/>
      <Setter Property="Margin" Value="0,5,0,5"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}"
                    BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}"
                    CornerRadius="10">
              <ContentPresenter Margin="{TemplateBinding Padding}"
                               HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#1B3B63"/>
                <Setter TargetName="bd" Property="BorderBrush" Value="#55B9FF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="bd" Property="Opacity" Value="0.75"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="ActionButton" TargetType="Button">
      <Setter Property="Background" Value="#1677D2"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="14,9"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="8">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"
                               Margin="{TemplateBinding Padding}"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="Background" Value="#35A5FF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="b" Property="Opacity" Value="0.7"/>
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
    <Border Grid.Column="0" Background="#0D192B" BorderBrush="#1B3452" BorderThickness="0,0,1,0">
      <DockPanel Margin="18">
        <StackPanel DockPanel.Dock="Top">
          <TextBlock Text="TraceX" FontSize="29" FontWeight="Bold" Foreground="#65BEFF"/>
          <TextBlock Text="SYSTEM TOOLKIT" FontSize="10" CharacterSpacing="2"
                     Foreground="#7898BB" Margin="2,2,0,26"/>
          <Button x:Name="DashboardNav" Content="◈   Dashboard" Style="{StaticResource NavButton}"/>
          <Button x:Name="ToolsNav" Content="▦   Tools" Style="{StaticResource NavButton}"/>
          <Button x:Name="SettingsNav" Content="⚙   Settings" Style="{StaticResource NavButton}"/>
          <Button x:Name="AboutNav" Content="ⓘ   About TraceX" Style="{StaticResource NavButton}"/>
        </StackPanel>
        <Border DockPanel.Dock="Bottom" Background="#12243A" CornerRadius="9" Padding="12">
          <StackPanel>
            <TextBlock Text="TRACE X / LOCAL" Foreground="#65BEFF" FontSize="10" FontWeight="Bold"/>
            <TextBlock Text="Interface preview" Foreground="#8DA9C8" FontSize="11" Margin="0,4,0,0"/>
          </StackPanel>
        </Border>
      </DockPanel>
    </Border>

    <!-- Main content -->
    <Grid Grid.Column="1" Margin="30">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
        <RowDefinition Height="Auto"/>
      </Grid.RowDefinitions>
      <StackPanel Grid.Row="0" Margin="0,0,0,24">
        <TextBlock x:Name="PageTitle" Text="Dashboard" FontSize="28" FontWeight="SemiBold"/>
        <TextBlock x:Name="PageSubtitle" Text="Welcome to your TraceX workspace."
                   Foreground="#8DA9C8" Margin="0,6,0,0"/>
      </StackPanel>

      <Grid Grid.Row="1">
        <Grid x:Name="DashboardPage">
          <StackPanel>
            <Border Background="#10243B" BorderBrush="#23486D" BorderThickness="1"
                    CornerRadius="14" Padding="24" Margin="0,0,0,16">
              <StackPanel>
                <TextBlock Text="TRACE X" Foreground="#65BEFF" FontSize="12" FontWeight="Bold"/>
                <TextBlock Text="Your workspace. Your rules." FontSize="25" FontWeight="SemiBold"
                           Margin="0,8,0,8"/>
                <TextBlock Text="A clean, custom blue-and-white interface with smooth navigation."
                           Foreground="#A8C0DC" TextWrapping="Wrap"/>
              </StackPanel>
            </Border>
            <UniformGrid Columns="2">
              <Border Background="#102039" CornerRadius="12" Padding="18" Margin="0,0,10,10">
                <StackPanel>
                  <TextBlock Text="STATUS" Foreground="#7FA5CB" FontSize="10"/>
                  <TextBlock Text="Ready" Foreground="#71D6B0" FontSize="22" Margin="0,6,0,0"/>
                </StackPanel>
              </Border>
              <Border Background="#102039" CornerRadius="12" Padding="18" Margin="0,0,0,10">
                <StackPanel>
                  <TextBlock Text="BUILD" Foreground="#7FA5CB" FontSize="10"/>
                  <TextBlock Text="TraceX 1.0" FontSize="22" Margin="0,6,0,0"/>
                </StackPanel>
              </Border>
            </UniformGrid>
            <TextBlock Text="Quick action" FontSize="16" FontWeight="SemiBold" Margin="0,10,0,10"/>
            <Button x:Name="SystemInfoButton" Content="Show basic system information"
                    Style="{StaticResource ActionButton}" HorizontalAlignment="Left"/>
            <TextBlock x:Name="StatusText" Text="" Foreground="#80BFFF" Margin="0,12,0,0"
                       TextWrapping="Wrap"/>
          </StackPanel>
        </Grid>

        <StackPanel x:Name="ToolsPage" Visibility="Collapsed">
          <TextBlock Text="Local tools" FontSize="20" FontWeight="SemiBold" Margin="0,0,0,10"/>
          <TextBlock Text="These buttons are safe UI examples. Add your own trusted, transparent local utilities here."
                     Foreground="#A8C0DC" TextWrapping="Wrap" Margin="0,0,0,18"/>
          <Button x:Name="OpenNotepadButton" Content="Open Notepad" Style="{StaticResource ActionButton}"
                  HorizontalAlignment="Left" Margin="0,0,0,10"/>
          <Button x:Name="OpenCalculatorButton" Content="Open Calculator" Style="{StaticResource ActionButton}"
                  HorizontalAlignment="Left"/>
        </StackPanel>

        <StackPanel x:Name="SettingsPage" Visibility="Collapsed">
          <TextBlock Text="Settings" FontSize="20" FontWeight="SemiBold" Margin="0,0,0,12"/>
          <TextBlock Text="TraceX uses a custom navy, blue and white palette."
                     Foreground="#A8C0DC" TextWrapping="Wrap"/>
          <TextBlock Text="Animations: enabled • Sidebar navigation: enabled"
                     Foreground="#65BEFF" Margin="0,12,0,0"/>
        </StackPanel>

        <StackPanel x:Name="AboutPage" Visibility="Collapsed">
          <TextBlock Text="About TraceX" FontSize="20" FontWeight="SemiBold" Margin="0,0,0,12"/>
          <TextBlock Text="TraceX is an original interface concept, not a rebrand of CheesySSTool."
                     Foreground="#A8C0DC" TextWrapping="Wrap"/>
          <TextBlock Text="Built with Windows PowerShell and WPF."
                     Foreground="#65BEFF" Margin="0,12,0,0"/>
        </StackPanel>
      </Grid>

      <TextBlock Grid.Row="2" Text="TraceX • Blue / White Edition" Foreground="#557495"
                 FontSize="11" HorizontalAlignment="Right" Margin="0,16,0,0"/>
    </Grid>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$names = @(
  'DashboardNav','ToolsNav','SettingsNav','AboutNav','DashboardPage',
  'ToolsPage','SettingsPage','AboutPage','PageTitle','PageSubtitle',
  'SystemInfoButton','StatusText','OpenNotepadButton','OpenCalculatorButton'
)
foreach ($name in $names) {
  Set-Variable -Name $name -Value $window.FindName($name) -Scope Script
}

function Show-Page([string]$page, [string]$title, [string]$subtitle) {
  $script:DashboardPage.Visibility = 'Collapsed'
  $script:ToolsPage.Visibility = 'Collapsed'
  $script:SettingsPage.Visibility = 'Collapsed'
  $script:AboutPage.Visibility = 'Collapsed'
  (Get-Variable -Name ($page + 'Page') -Scope Script).Value.Visibility = 'Visible'
  $script:PageTitle.Text = $title
  $script:PageSubtitle.Text = $subtitle

  # Soft fade-in animation on page change
  $target = (Get-Variable -Name ($page + 'Page') -Scope Script).Value
  $target.Opacity = 0
  $animation = New-Object System.Windows.Media.Animation.DoubleAnimation
  $animation.From = 0
  $animation.To = 1
  $animation.Duration = [TimeSpan]::FromMilliseconds(220)
  $target.BeginAnimation([Windows.UIElement]::OpacityProperty, $animation)
}

$script:DashboardNav.Add_Click({ Show-Page 'Dashboard' 'Dashboard' 'Welcome to your TraceX workspace.' })
$script:ToolsNav.Add_Click({ Show-Page 'Tools' 'Tools' 'Useful, local utilities.' })
$script:SettingsNav.Add_Click({ Show-Page 'Settings' 'Settings' 'Customize your workspace.' })
$script:AboutNav.Add_Click({ Show-Page 'About' 'About TraceX' 'The project behind the interface.' })

$script:SystemInfoButton.Add_Click({
  $os = Get-CimInstance Win32_OperatingSystem
  $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
  $script:StatusText.Text = "Windows: $($os.Caption)`nComputer: $env:COMPUTERNAME`nCPU: $($cpu.Name)"
})

$script:OpenNotepadButton.Add_Click({ Start-Process notepad.exe })
$script:OpenCalculatorButton.Add_Click({ Start-Process calc.exe })

[void]$window.ShowDialog()
