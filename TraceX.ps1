# TraceX - PowerShell WPF utility hub
# Windows PowerShell 5.1+ | No CMD menu | No remote script execution

$ErrorActionPreference = 'Stop'

if ($PSVersionTable.PSVersion.Major -lt 5) {
    [System.Windows.Forms.MessageBox]::Show("TraceX requires Windows PowerShell 5.1 or newer.", "TraceX")
    exit
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$script:Tools = @(
    # CheeseTools project sections: informational only; no offensive actions are implemented.
    [pscustomobject]@{ Name='CheeseTools Overview'; Category='CheeseTools'; Description='Overview of the project and its purpose. Informational page only.'; Kind='Info'; Target='CheeseTools is a security-research project. Its published components include tools related to code execution and lateral movement. This TraceX tab is documentation only.'; Tag='PROJECT INFO' },
    [pscustomobject]@{ Name='CheeseExec'; Category='CheeseExec'; Description='High-level overview of the component; no command execution is available here.'; Kind='Info'; Target='CheeseExec is described as a PsExec-like command-execution component. This page is informational only. TraceX does not implement remote execution, service manipulation, or lateral movement.'; Tag='INFO ONLY' },
    [pscustomobject]@{ Name='CheesePS'; Category='CheesePS'; Description='High-level overview of the PowerShell component; no modules or commands are run.'; Kind='Info'; Target='CheesePS is a PowerShell-based research component. This page does not load modules, download files, execute code, or change security settings.'; Tag='INFO ONLY' },
    [pscustomobject]@{ Name='TikiService'; Category='TikiService'; Description='Informational section about the service-related project component.'; Kind='Info'; Target='TikiService is a named component associated with the CheeseTools project. This TraceX page is a safe description only; it does not install, create, start, stop, or delete services.'; Tag='INFO ONLY' },
    [pscustomobject]@{ Name='AmsiBypass'; Category='AmsiBypass'; Description='Learn what the name refers to without changing Windows security.'; Kind='Info'; Target='AmsiBypass refers to security-evasion research involving antimalware scanning. This TraceX page is informational only and does not bypass, disable, patch, or modify security protections.'; Tag='INFO ONLY' },

    # Original TraceX local Windows utilities and trusted project pages.
    [pscustomobject]@{ Name='Task Manager'; Category='Windows'; Description='View running apps, processes and performance.'; Kind='App'; Target='taskmgr.exe'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='System Information'; Category='Windows'; Description='View hardware, components and Windows details.'; Kind='App'; Target='msinfo32.exe'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Device Manager'; Category='Windows'; Description='View devices and their driver status.'; Kind='App'; Target='devmgmt.msc'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Event Viewer'; Category='Windows'; Description='Review Windows application and system events.'; Kind='App'; Target='eventvwr.msc'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Windows Security'; Category='Windows'; Description='Open Windows security and protection settings.'; Kind='Uri'; Target='windowsdefender:'; Tag='WINDOWS' },
    [pscustomobject]@{ Name='Resource Monitor'; Category='Diagnostics'; Description='See CPU, memory, disk and network activity.'; Kind='App'; Target='resmon.exe'; Tag='DIAGNOSTICS' },
    [pscustomobject]@{ Name='DirectX Diagnostic'; Category='Diagnostics'; Description='Check graphics, audio and DirectX information.'; Kind='App'; Target='dxdiag.exe'; Tag='DIAGNOSTICS' },
    [pscustomobject]@{ Name='Reliability Monitor'; Category='Diagnostics'; Description='Review Windows stability and error history.'; Kind='Command'; Target='perfmon.exe'; Arguments='/rel'; Tag='DIAGNOSTICS' },
    [pscustomobject]@{ Name='Everything'; Category='Downloads'; Description='Official website for the fast file-name search tool.'; Kind='Web'; Target='https://www.voidtools.com/downloads/'; Tag='OFFICIAL WEBSITE' },
    [pscustomobject]@{ Name='System Informer'; Category='Downloads'; Description='Official project page for a system monitoring utility.'; Kind='Web'; Target='https://systeminformer.com/'; Tag='OFFICIAL WEBSITE' },
    [pscustomobject]@{ Name='Microsoft Sysinternals'; Category='Downloads'; Description='Microsoft collection of Windows troubleshooting utilities.'; Kind='Web'; Target='https://learn.microsoft.com/en-us/sysinternals/'; Tag='MICROSOFT' }
)

$script:Categories = @('All Tools','CheeseTools','CheeseExec','CheesePS','TikiService','AmsiBypass','Windows','Diagnostics','Downloads')
$script:CurrentCategory = 'All Tools'

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Height="790" Width="1190" MinHeight="650" MinWidth="980"
        WindowStartupLocation="CenterScreen" Background="#07111F"
        FontFamily="Segoe UI" Foreground="#EDF6FF">
  <Window.Resources>
    <Style x:Key="NavButton" TargetType="Button">
      <Setter Property="Height" Value="43"/>
      <Setter Property="Margin" Value="0,3"/>
      <Setter Property="Padding" Value="14,0"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Foreground" Value="#A9C6E2"/>
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bg" Background="{TemplateBinding Background}" CornerRadius="8">
              <ContentPresenter Margin="{TemplateBinding Padding}" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bg" Property="Background" Value="#153653"/>
                <Setter Property="Foreground" Value="White"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="bg" Property="Opacity" Value="0.72"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="OpenButton" TargetType="Button">
      <Setter Property="Height" Value="34"/>
      <Setter Property="Width" Value="94"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="Background" Value="#147DD2"/>
      <Setter Property="BorderBrush" Value="#35B6FF"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="FontSize" Value="11"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}"
                    BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="7">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#249EF5"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="bd" Property="Opacity" Value="0.7"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>
  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="48"/>
      <RowDefinition Height="*"/>
    </Grid.RowDefinitions>
    <Border Grid.Row="0" Background="#091A2D" BorderBrush="#1D4262" BorderThickness="0,0,0,1">
      <Grid Margin="18,0">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <Border Width="25" Height="25" CornerRadius="7" Background="#1686E8">
            <TextBlock Text="X" FontSize="17" FontWeight="Bold" Foreground="White"
                       HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <TextBlock Text="  TraceX" FontSize="15" FontWeight="Bold" Foreground="#F3F8FF" VerticalAlignment="Center"/>
          <TextBlock Text="  /  WINDOWS TOOL HUB" FontSize="9" Foreground="#6D9FC6" VerticalAlignment="Center" Margin="7,2,0,0"/>
        </StackPanel>
        <StackPanel Grid.Column="1" Orientation="Horizontal" HorizontalAlignment="Right"/>
      </Grid>
    </Border>
    <Grid Grid.Row="1">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="218"/>
        <ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>
      <Border Grid.Column="0" Background="#0A1B2E" BorderBrush="#183752" BorderThickness="0,0,1,0">
        <Grid Margin="17,23,17,18">
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
          </Grid.RowDefinitions>
          <StackPanel>
            <TextBlock Text="TraceX" FontSize="29" FontWeight="Bold" Foreground="#35B6FF"/>
            <TextBlock Text="TOOLS &amp; DIAGNOSTICS" FontSize="9" Foreground="#6D94B7" Margin="2,2,0,0"/>
          </StackPanel>
          <TextBlock Grid.Row="1" Text="CATEGORIES" FontSize="10" FontWeight="Bold"
                     Foreground="#6285A5" Margin="5,30,0,10"/>
          <StackPanel x:Name="NavPanel" Grid.Row="2"/>
          <Border Grid.Row="3" Background="#102A43" CornerRadius="9" Padding="11">
            <StackPanel>
              <TextBlock Text="● READY" Foreground="#65DDB4" FontSize="10" FontWeight="Bold"/>
              <TextBlock Text="Local tools and safe project information" Foreground="#87A8C6" FontSize="9" Margin="0,5,0,0"/>
            </StackPanel>
          </Border>
        </Grid>
      </Border>
      <Grid Grid.Column="1" Margin="26,24,26,20">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="112"/>
        </Grid.RowDefinitions>
        <Grid Grid.Row="0" Margin="0,0,0,17">
          <StackPanel>
            <TextBlock x:Name="PageTitle" Text="All Tools" FontSize="27" FontWeight="Bold" Foreground="#F2F8FF"/>
            <TextBlock x:Name="PageSubtitle" Text="TraceX dashboard with project information, Windows utilities and diagnostics."
                       Foreground="#83A8C8" FontSize="12" Margin="0,5,0,0"/>
          </StackPanel>
          <Border HorizontalAlignment="Right" VerticalAlignment="Top" Background="#102942"
                  BorderBrush="#245071" BorderThickness="1" CornerRadius="15" Padding="11,6">
            <TextBlock Text="TRACEX  •  LOCAL" Foreground="#72C9FF" FontSize="9" FontWeight="Bold"/>
          </Border>
        </Grid>
        <Grid Grid.Row="1" Margin="0,0,0,14">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>
          <Border Background="#10263D" BorderBrush="#244866" BorderThickness="1" CornerRadius="8" Padding="11,0">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <TextBlock Text="⌕" Foreground="#72C9FF" FontSize="20" VerticalAlignment="Center" Margin="0,0,8,0"/>
              <TextBox x:Name="SearchBox" Grid.Column="1" Background="Transparent" Foreground="#EAF4FF"
                       CaretBrush="#35B6FF" BorderThickness="0" FontSize="13" Height="39"
                       VerticalContentAlignment="Center"/>
            </Grid>
          </Border>
          <Button x:Name="ClearButton" Grid.Column="1" Content="Clear search" Margin="9,0,0,0"
                  Padding="13,0" Height="36" Background="#10263D" Foreground="#A9C6E2"
                  BorderBrush="#244866" Cursor="Hand"/>
        </Grid>
        <Border Grid.Row="2" Background="#091827" BorderBrush="#183752" BorderThickness="1" CornerRadius="11" Padding="12">
          <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
            <WrapPanel x:Name="CardsPanel"/>
          </ScrollViewer>
        </Border>
        <Border Grid.Row="3" Background="#050D16" BorderBrush="#183752" BorderThickness="1"
                CornerRadius="9" Padding="12" Margin="0,12,0,0">
          <Grid>
            <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <TextBlock Text="ACTIVITY" Foreground="#5C86A8" FontSize="9" FontWeight="Bold"/>
            <TextBlock x:Name="CountText" Grid.Column="1" Text="0 tools" Foreground="#5C86A8" FontSize="9"/>
            <TextBox x:Name="LogBox" Grid.Row="1" Grid.ColumnSpan="2" Background="Transparent"
                     Foreground="#78C8FF" FontFamily="Consolas" FontSize="10" BorderThickness="0"
                     IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" Margin="0,6,0,0"/>
          </Grid>
        </Border>
      </Grid>
    </Grid>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$Window = [Windows.Markup.XamlReader]::Load($reader)

$NavPanel = $Window.FindName('NavPanel')
$CardsPanel = $Window.FindName('CardsPanel')
$SearchBox = $Window.FindName('SearchBox')
$LogBox = $Window.FindName('LogBox')
$PageTitle = $Window.FindName('PageTitle')
$PageSubtitle = $Window.FindName('PageSubtitle')
$CountText = $Window.FindName('CountText')

function Write-TraceLog([string]$Message) {
    $time = Get-Date -Format 'HH:mm:ss'
    $LogBox.AppendText("[$time] $Message`r`n")
    $LogBox.ScrollToEnd()
}

function Open-TraceTool($Tool) {
    try {
        switch ($Tool.Kind) {
            'Info' {
                [System.Windows.MessageBox]::Show(
                    [string]$Tool.Target,
                    [string]$Tool.Name,
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Information
                ) | Out-Null
                Write-TraceLog "Viewed information: $($Tool.Name)"
            }
            'App' {
                Start-Process -FilePath $Tool.Target
                Write-TraceLog "Opened $($Tool.Name)"
            }
            'Command' {
                Start-Process -FilePath $Tool.Target -ArgumentList $Tool.Arguments
                Write-TraceLog "Opened $($Tool.Name)"
            }
            'Uri' {
                Start-Process $Tool.Target
                Write-TraceLog "Opened $($Tool.Name)"
            }
            'Web' {
                Start-Process $Tool.Target
                Write-TraceLog "Opened official website: $($Tool.Name)"
            }
        }
    }
    catch {
        Write-TraceLog "Could not open $($Tool.Name): $($_.Exception.Message)"
        [System.Windows.MessageBox]::Show(
            "Could not open $($Tool.Name).`n`n$($_.Exception.Message)",
            'TraceX',
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Warning
        ) | Out-Null
    }
}

function New-ToolCard($Tool) {
    $card = New-Object Windows.Controls.Border
    $card.Width = 275
    $card.Height = 154
    $card.Margin = '7'
    $card.Padding = '14'
    $card.CornerRadius = '9'
    $card.Background = [Windows.Media.BrushConverter]::new().ConvertFrom('#10273D')
    $card.BorderBrush = [Windows.Media.BrushConverter]::new().ConvertFrom('#1F4B6C')
    $card.BorderThickness = '1'

    $stack = New-Object Windows.Controls.StackPanel

    $header = New-Object Windows.Controls.DockPanel
    $title = New-Object Windows.Controls.TextBlock
    $title.Text = $Tool.Name
    $title.FontSize = 14
    $title.FontWeight = 'SemiBold'
    $title.Foreground = '#F0F7FF'
    $title.TextTrimming = 'CharacterEllipsis'
    [void]$header.Children.Add($title)

    $tag = New-Object Windows.Controls.TextBlock
    $tag.Text = $Tool.Tag
    $tag.FontSize = 8
    $tag.Foreground = '#75C9FF'
    $tag.HorizontalAlignment = 'Right'
    $tag.Margin = '7,3,0,0'
    [void]$header.Children.Add($tag)
    [void]$stack.Children.Add($header)

    $description = New-Object Windows.Controls.TextBlock
    $description.Text = $Tool.Description
    $description.Foreground = '#9DB9D4'
    $description.FontSize = 10
    $description.TextWrapping = 'Wrap'
    $description.Height = 43
    $description.Margin = '0,10,0,9'
    [void]$stack.Children.Add($description)

    $footer = New-Object Windows.Controls.DockPanel
    $button = New-Object Windows.Controls.Button
    $button.Content = if ($Tool.Kind -eq 'Web') { 'Open website' } elseif ($Tool.Kind -eq 'Info') { 'Read info' } else { 'Open tool' }
    $button.Style = $Window.FindResource('OpenButton')
    $button.Tag = $Tool
    $button.Add_Click({
        param($sender, $eventArgs)
        Open-TraceTool $sender.Tag
    })
    [void]$footer.Children.Add($button)

    $hint = New-Object Windows.Controls.TextBlock
    $hint.Text = if ($Tool.Kind -eq 'Web') { 'Official source' } elseif ($Tool.Kind -eq 'Info') { 'Documentation only' } else { 'Windows utility' }
    $hint.Foreground = '#668EAF'
    $hint.FontSize = 9
    $hint.VerticalAlignment = 'Center'
    $hint.Margin = '10,0,0,0'
    [void]$footer.Children.Add($hint)
    [void]$stack.Children.Add($footer)

    $card.Child = $stack
    $card.Add_MouseEnter({
        param($sender, $eventArgs)
        $sender.BorderBrush = '#35B6FF'
        $sender.Background = '#153B5B'
    })
    $card.Add_MouseLeave({
        param($sender, $eventArgs)
        $sender.BorderBrush = '#1F4B6C'
        $sender.Background = '#10273D'
    })
    return $card
}

function Render-Tools {
    $CardsPanel.Children.Clear()
    $query = $SearchBox.Text.Trim().ToLowerInvariant()

    $visible = @($script:Tools | Where-Object {
        ($script:CurrentCategory -eq 'All Tools' -or $_.Category -eq $script:CurrentCategory) -and
        ([string]::IsNullOrWhiteSpace($query) -or
         ($_.Name + ' ' + $_.Description + ' ' + $_.Category).ToLowerInvariant().Contains($query))
    })

    $CountText.Text = "$($visible.Count) tools"
    foreach ($tool in $visible) {
        [void]$CardsPanel.Children.Add((New-ToolCard $tool))
    }

    if ($visible.Count -eq 0) {
        $empty = New-Object Windows.Controls.TextBlock
        $empty.Text = 'No tools found. Try another search.'
        $empty.Foreground = '#9DB9D4'
        $empty.Margin = '18'
        [void]$CardsPanel.Children.Add($empty)
    }
}

function Set-Category([string]$Category) {
    $script:CurrentCategory = $Category
    $PageTitle.Text = $Category
    $PageSubtitle.Text = switch ($Category) {
        'All Tools' { 'TraceX layout with CheeseTools project information and original Windows utilities.' }
        'CheeseTools' { 'Project overview. These pages are informational only.' }
        'CheeseExec' { 'Component overview only; no remote commands or service actions.' }
        'CheesePS' { 'Component overview only; no code or modules are executed.' }
        'TikiService' { 'Component overview only; no Windows services are changed.' }
        'AmsiBypass' { 'Security research overview only; Windows protections remain unchanged.' }
        'Windows' { 'Built-in Windows tools for everyday system checks.' }
        'Diagnostics' { 'View system information and troubleshoot Windows.' }
        'Downloads' { 'Open trusted utility websites. Review downloads before installing.' }
    }
    Render-Tools
}

foreach ($category in $script:Categories) {
    $navButton = New-Object Windows.Controls.Button
    $navButton.Content = switch ($category) {
        'All Tools' { '▦   All Tools' }
        'CheeseTools' { '▣   CheeseTools' }
        'CheeseExec' { '›   CheeseExec' }
        'CheesePS' { '›   CheesePS' }
        'TikiService' { '›   TikiService' }
        'AmsiBypass' { '›   AmsiBypass' }
        'Windows' { '▣   Windows' }
        'Diagnostics' { '⌁   Diagnostics' }
        'Downloads' { '⇩   Downloads' }
    }
    $navButton.Style = $Window.FindResource('NavButton')
    $navButton.Tag = $category
    $navButton.Add_Click({
        param($sender, $eventArgs)
        Set-Category ([string]$sender.Tag)
    })
    [void]$NavPanel.Children.Add($navButton)
}

$SearchBox.Add_TextChanged({ Render-Tools })
$Window.FindName('ClearButton').Add_Click({ $SearchBox.Clear() })

$Window.Add_ContentRendered({
    Write-TraceLog "TraceX ready. $($script:Tools.Count) tools loaded."
    Write-TraceLog "Informational project pages do not execute CheeseTools components."
    Write-TraceLog "Use tools only on your own device or with permission."
    Render-Tools
})

Set-Category 'All Tools'
[void]$Window.ShowDialog()
