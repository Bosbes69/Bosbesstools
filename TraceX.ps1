# TraceX - redesigned menu (PowerShell WPF)
# Safe local UI: does not download or execute remote scripts.

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Width="1040" Height="680" MinWidth="850" MinHeight="560"
        WindowStartupLocation="CenterScreen" Background="#07111F"
        Foreground="#F4F8FF" FontFamily="Segoe UI">
  <Window.Resources>
    <Style x:Key="MenuButton" TargetType="Button">
      <Setter Property="Foreground" Value="#BFD8F5"/>
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="15,13"/>
      <Setter Property="Margin" Value="0,4"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Surface" Background="{TemplateBinding Background}" CornerRadius="10">
              <ContentPresenter Margin="{TemplateBinding Padding}"
                               HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"
                               VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Surface" Property="Background" Value="#17385C"/>
                <Setter Property="Foreground" Value="#FFFFFF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Surface" Property="Opacity" Value="0.72"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="PrimaryButton" TargetType="Button">
      <Setter Property="Background" Value="#1686E8"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="16,10"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Surface" Background="{TemplateBinding Background}" CornerRadius="9">
              <ContentPresenter Margin="{TemplateBinding Padding}" HorizontalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Surface" Property="Background" Value="#43AEFF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Surface" Property="Opacity" Value="0.75"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="245"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <!-- Navigation -->
    <Border Grid.Column="0" Background="#0B1A2D" BorderBrush="#183654" BorderThickness="0,0,1,0">
      <Grid Margin="20">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="2,6,0,28">
          <TextBlock Text="TraceX" FontSize="31" FontWeight="Bold" Foreground="#5AB8FF"/>
          <TextBlock Text="BLUE • WHITE • CUSTOM" FontSize="9"
                     Foreground="#7196BC" Margin="2,3,0,0"/>
        </StackPanel>
        <StackPanel Grid.Row="1">
          <TextBlock Text="WORKSPACE" FontSize="10" FontWeight="Bold" Foreground="#5C7FA5"
                     Margin="8,0,0,9"/>
          <Button x:Name="NavHome" Content="⌂   Dashboard" Style="{StaticResource MenuButton}"/>
          <Button x:Name="NavTools" Content="▦   Tools" Style="{StaticResource MenuButton}"/>
          <Button x:Name="NavActivity" Content="◷   Activity" Style="{StaticResource MenuButton}"/>
          <TextBlock Text="PREFERENCES" FontSize="10" FontWeight="Bold" Foreground="#5C7FA5"
                     Margin="8,22,0,9"/>
          <Button x:Name="NavSettings" Content="⚙   Settings" Style="{StaticResource MenuButton}"/>
          <Button x:Name="NavAbout" Content="ⓘ   About TraceX" Style="{StaticResource MenuButton}"/>
        </StackPanel>
        <Border Grid.Row="2" Background="#102943" BorderBrush="#1D4267" BorderThickness="1"
                CornerRadius="11" Padding="12">
          <StackPanel>
            <TextBlock Text="●  SYSTEM READY" Foreground="#66D7B0" FontSize="10" FontWeight="Bold"/>
            <TextBlock Text="TraceX UI Edition" Foreground="#86A9CC" FontSize="11" Margin="0,5,0,0"/>
          </StackPanel>
        </Border>
      </Grid>
    </Border>

    <!-- Content area -->
    <Grid Grid.Column="1" Margin="32,27,32,24">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
        <RowDefinition Height="Auto"/>
      </Grid.RowDefinitions>

      <Grid Grid.Row="0" Margin="0,0,0,24">
        <StackPanel>
          <TextBlock x:Name="HeaderTitle" Text="Dashboard" FontSize="27" FontWeight="SemiBold"/>
          <TextBlock x:Name="HeaderDescription" Text="Your TraceX workspace"
                     Foreground="#83A5C9" Margin="0,5,0,0"/>
        </StackPanel>
        <Border HorizontalAlignment="Right" VerticalAlignment="Top" Background="#10243B"
                BorderBrush="#20466B" BorderThickness="1" CornerRadius="20" Padding="12,7">
          <TextBlock Text="TRACEX  /  LOCAL" Foreground="#72C4FF" FontSize="10" FontWeight="Bold"/>
        </Border>
      </Grid>

      <Grid Grid.Row="1">
        <StackPanel x:Name="PageHome">
          <Border Background="#10243B" BorderBrush="#20476E" BorderThickness="1"
                  CornerRadius="16" Padding="25" Margin="0,0,0,17">
            <StackPanel>
              <TextBlock Text="WELCOME BACK" Foreground="#63BFFF" FontSize="11" FontWeight="Bold"/>
              <TextBlock Text="A workspace built around TraceX." FontSize="25"
                         FontWeight="SemiBold" Margin="0,9,0,8"/>
              <TextBlock Text="Original blue-and-white interface • smooth page transitions • custom navigation"
                         Foreground="#A5C0DD" TextWrapping="Wrap"/>
            </StackPanel>
          </Border>
          <UniformGrid Columns="2" Margin="0,0,0,18">
            <Border Background="#0F2035" CornerRadius="12" Padding="17" Margin="0,0,9,0">
              <StackPanel>
                <TextBlock Text="APP STATUS" Foreground="#7398BD" FontSize="10"/>
                <TextBlock Text="Online" Foreground="#67D7B1" FontSize="22" Margin="0,5,0,0"/>
              </StackPanel>
            </Border>
            <Border Background="#0F2035" CornerRadius="12" Padding="17" Margin="9,0,0,0">
              <StackPanel>
                <TextBlock Text="VERSION" Foreground="#7398BD" FontSize="10"/>
                <TextBlock Text="1.0 • UI" FontSize="22" Margin="0,5,0,0"/>
              </StackPanel>
            </Border>
          </UniformGrid>
          <TextBlock Text="Quick launch" FontSize="16" FontWeight="SemiBold" Margin="0,0,0,10"/>
          <WrapPanel>
            <Button x:Name="QuickNotepad" Content="Open Notepad" Style="{StaticResource PrimaryButton}" Margin="0,0,10,8"/>
            <Button x:Name="QuickCalc" Content="Open Calculator" Style="{StaticResource PrimaryButton}" Margin="0,0,10,8"/>
            <Button x:Name="QuickInfo" Content="System information" Style="{StaticResource PrimaryButton}" Margin="0,0,0,8"/>
          </WrapPanel>
          <TextBlock x:Name="ResultText" Foreground="#77C7FF" TextWrapping="Wrap" Margin="0,12,0,0"/>
        </StackPanel>

        <StackPanel x:Name="PageTools" Visibility="Collapsed">
          <TextBlock Text="Tools" FontSize="22" FontWeight="SemiBold" Margin="0,0,0,9"/>
          <TextBlock Text="Quick access to trusted local Windows utilities."
                     Foreground="#9DB9D8" TextWrapping="Wrap" Margin="0,0,0,18"/>
          <Button x:Name="ToolsNotepad" Content="Launch Notepad" Style="{StaticResource PrimaryButton}"
                  HorizontalAlignment="Left" Margin="0,0,0,10"/>
          <Button x:Name="ToolsCalc" Content="Launch Calculator" Style="{StaticResource PrimaryButton}"
                  HorizontalAlignment="Left"/>
        </StackPanel>

        <StackPanel x:Name="PageActivity" Visibility="Collapsed">
          <TextBlock Text="Activity" FontSize="22" FontWeight="SemiBold" Margin="0,0,0,10"/>
          <Border Background="#10243B" CornerRadius="12" Padding="18">
            <TextBlock Text="TraceX started • Interface loaded • Navigation ready"
                       Foreground="#A5C0DD" TextWrapping="Wrap"/>
          </Border>
        </StackPanel>

        <StackPanel x:Name="PageSettings" Visibility="Collapsed">
          <TextBlock Text="Settings" FontSize="22" FontWeight="SemiBold" Margin="0,0,0,10"/>
          <Border Background="#10243B" CornerRadius="12" Padding="18">
            <StackPanel>
              <TextBlock Text="Appearance" FontWeight="SemiBold"/>
              <TextBlock Text="Navy background · Ice white text · TraceX blue accent"
                         Foreground="#9DB9D8" Margin="0,7,0,0"/>
              <TextBlock Text="Transitions: Fade-in on navigation"
                         Foreground="#65BFFF" Margin="0,14,0,0"/>
            </StackPanel>
          </Border>
        </StackPanel>

        <StackPanel x:Name="PageAbout" Visibility="Collapsed">
          <TextBlock Text="About TraceX" FontSize="22" FontWeight="SemiBold" Margin="0,0,0,10"/>
          <Border Background="#10243B" CornerRadius="12" Padding="18">
            <TextBlock Text="TraceX is an original custom interface, created with PowerShell and WPF. It is not CheesySSTool."
                       Foreground="#A5C0DD" TextWrapping="Wrap"/>
          </Border>
        </StackPanel>
      </Grid>

      <TextBlock Grid.Row="2" Text="TraceX  •  Custom Interface" Foreground="#55799F"
                 FontSize="10" HorizontalAlignment="Right" Margin="0,17,0,0"/>
    </Grid>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
try {
    $window = [Windows.Markup.XamlReader]::Load($reader)
}
catch {
    Write-Host "TraceX kon het venster niet laden: $($_.Exception.Message)" -ForegroundColor Red
    throw
}

function Find-Control([string]$name) { $window.FindName($name) }

$pages = @{
  Dashboard = Find-Control 'PageHome'
  Tools     = Find-Control 'PageTools'
  Activity  = Find-Control 'PageActivity'
  Settings  = Find-Control 'PageSettings'
  About     = Find-Control 'PageAbout'
}
$title = Find-Control 'HeaderTitle'
$desc = Find-Control 'HeaderDescription'

function Navigate([string]$name, [string]$subtitle) {
  foreach ($page in $pages.Values) { $page.Visibility = 'Collapsed' }
  $target = $pages[$name]
  $target.Visibility = 'Visible'
  $title.Text = $name
  $desc.Text = $subtitle

  # Animated fade when changing menu pages
  $target.Opacity = 0
  $fade = New-Object Windows.Media.Animation.DoubleAnimation
  $fade.From = 0.0
  $fade.To = 1.0
  $fade.Duration = [TimeSpan]::FromMilliseconds(240)
  $target.BeginAnimation([Windows.UIElement]::OpacityProperty, $fade)
}

(Find-Control 'NavHome').Add_Click({ Navigate 'Dashboard' 'Your TraceX workspace' })
(Find-Control 'NavTools').Add_Click({ Navigate 'Tools' 'Local utility shortcuts' })
(Find-Control 'NavActivity').Add_Click({ Navigate 'Activity' 'Recent interface activity' })
(Find-Control 'NavSettings').Add_Click({ Navigate 'Settings' 'Customize the interface' })
(Find-Control 'NavAbout').Add_Click({ Navigate 'About' 'About this TraceX build' })

$notepad = { Start-Process notepad.exe }
$calc = { Start-Process calc.exe }
(Find-Control 'QuickNotepad').Add_Click($notepad)
(Find-Control 'ToolsNotepad').Add_Click($notepad)
(Find-Control 'QuickCalc').Add_Click($calc)
(Find-Control 'ToolsCalc').Add_Click($calc)

(Find-Control 'QuickInfo').Add_Click({
  $os = Get-CimInstance Win32_OperatingSystem
  $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
  (Find-Control 'ResultText').Text = "OS: $($os.Caption)`nDevice: $env:COMPUTERNAME`nProcessor: $($cpu.Name)"
})

[void]$window.ShowDialog()
