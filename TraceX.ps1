# TraceX - PowerShell WPF utility hub
# Windows PowerShell 5.1+ | No CMD menu | No remote script execution

$ErrorActionPreference = 'Stop'

if ($PSVersionTable.PSVersion.Major -lt 5) {
    [System.Windows.Forms.MessageBox]::Show("TraceX requires Windows PowerShell 5.1 or newer.", "TraceX")
    exit
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$script:Tools = @(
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
    [pscustomobject]@{ Name='Microsoft Sysinternals'; Category='Downloads'; Description='Microsoft collection of Windows troubleshooting utilities.'; Kind='Web'; Target='https://learn.microsoft.com/en-us/sysinternals/'; Tag='MICROSOFT' },

    # Official GitHub projects - opens repository pages; does not run downloaded code.
    [pscustomobject]@{ Name='Microsoft PowerToys'; Category='GitHub'; Description='Windows productivity utilities and workflow helpers.'; Kind='Web'; Target='https://github.com/microsoft/PowerToys'; Tag='GITHUB' },
    [pscustomobject]@{ Name='Windows Terminal'; Category='GitHub'; Description='Modern terminal for CMD, PowerShell and other shells.'; Kind='Web'; Target='https://github.com/microsoft/terminal'; Tag='GITHUB' },
    [pscustomobject]@{ Name='PowerShell'; Category='GitHub'; Description='Official open-source PowerShell project.'; Kind='Web'; Target='https://github.com/PowerShell/PowerShell'; Tag='GITHUB' },
    [pscustomobject]@{ Name='WinGet CLI'; Category='GitHub'; Description='Windows Package Manager client source repository.'; Kind='Web'; Target='https://github.com/microsoft/winget-cli'; Tag='GITHUB' },
    [pscustomobject]@{ Name='PSReadLine'; Category='GitHub'; Description='PowerShell command-line editing and history.'; Kind='Web'; Target='https://github.com/PowerShell/PSReadLine'; Tag='GITHUB' },
    [pscustomobject]@{ Name='Visual Studio Code'; Category='GitHub'; Description='Official source repository for Visual Studio Code.'; Kind='Web'; Target='https://github.com/microsoft/vscode'; Tag='GITHUB' },
    [pscustomobject]@{ Name='Windows Community Toolkit'; Category='GitHub'; Description='Open-source components for Windows developers.'; Kind='Web'; Target='https://github.com/CommunityToolkit/Windows'; Tag='GITHUB' },
    [pscustomobject]@{ Name='Sysinternals'; Category='GitHub'; Description='Microsoft Windows troubleshooting and diagnostic tools.'; Kind='Web'; Target='https://github.com/microsoft/Sysinternals'; Tag='GITHUB' },

    # Read-only CMD and PowerShell diagnostics.
    [pscustomobject]@{ Name='IP Configuration'; Category='CMD & PowerShell'; Description='Show network adapters and IP configuration.'; Kind='CMD'; Target='ipconfig /all'; Tag='CMD' },
    [pscustomobject]@{ Name='System Information'; Category='CMD & PowerShell'; Description='Display Windows and hardware information.'; Kind='CMD'; Target='systeminfo'; Tag='CMD' },
    [pscustomobject]@{ Name='Computer Name'; Category='CMD & PowerShell'; Description='Display this computer name.'; Kind='CMD'; Target='hostname'; Tag='CMD' },
    [pscustomobject]@{ Name='Current User'; Category='CMD & PowerShell'; Description='Display the current Windows account.'; Kind='CMD'; Target='whoami'; Tag='CMD' },
    [pscustomobject]@{ Name='Running Processes'; Category='CMD & PowerShell'; Description='List currently running processes.'; Kind='CMD'; Target='tasklist'; Tag='CMD' },
    [pscustomobject]@{ Name='Network Connections'; Category='CMD & PowerShell'; Description='Show active network connections and listening ports.'; Kind='CMD'; Target='netstat -ano'; Tag='CMD' },
    [pscustomobject]@{ Name='PowerShell System Info'; Category='CMD & PowerShell'; Description='Show Windows product and architecture details.'; Kind='PowerShell'; Target='Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsArchitecture'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Top Processes'; Category='CMD & PowerShell'; Description='List processes by reported CPU time.'; Kind='PowerShell'; Target='Get-Process | Sort-Object CPU -Descending | Select-Object -First 20'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Windows Services'; Category='CMD & PowerShell'; Description='List Windows services and their status.'; Kind='PowerShell'; Target='Get-Service | Sort-Object Status, DisplayName | Format-Table -AutoSize'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Disk Volumes'; Category='CMD & PowerShell'; Description='Show disk volumes and available space.'; Kind='PowerShell'; Target='Get-Volume | Format-Table DriveLetter, FileSystemLabel, SizeRemaining, Size -AutoSize'; Tag='POWERSHELL' },
    [pscustomobject]@{ Name='Network Adapters'; Category='CMD & PowerShell'; Description='Show network adapters and link status.'; Kind='PowerShell'; Target='Get-NetAdapter | Format-Table Name, Status, LinkSpeed -AutoSize'; Tag='POWERSHELL' }
)

$script:Categories = @('All Tools','Windows','Diagnostics','CMD & PowerShell','GitHub','Downloads')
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
              <TextBlock Text="Local tools and official links" Foreground="#87A8C6" FontSize="9" Margin="0,5,0,0"/>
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
            <TextBlock x:Name="PageSubtitle" Text="Quick access to Windows utilities and trusted project websites."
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
                Start-Process -FilePath $Tool.Target
                Write-TraceLog "Opened project website: $($Tool.Name)"
            }
            'CMD' {
                $cmdExe = Join-Path $env:WINDIR 'System32\cmd.exe'
                Start-Process -FilePath $cmdExe -ArgumentList @('/k', $Tool.Target)
                Write-TraceLog "Opened CMD diagnostic: $($Tool.Name)"
            }
            'PowerShell' {
                $hostExe = (Get-Process -Id $PID).Path
                $encodedCommand = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes([string]$Tool.Target))
                Start-Process -FilePath $hostExe -ArgumentList @('-NoLogo','-NoExit','-EncodedCommand',$encodedCommand)
                Write-TraceLog "Opened PowerShell diagnostic: $($Tool.Name)"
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
    $button.Content = if ($Tool.Kind -eq 'Web') { 'Open GitHub' } elseif ($Tool.Kind -eq 'CMD' -or $Tool.Kind -eq 'PowerShell') { 'Open terminal' } else { 'Open tool' }
    $button.Style = $Window.FindResource('OpenButton')
    $button.Tag = $Tool
    $button.Add_Click({
        param($sender, $eventArgs)
        Open-TraceTool $sender.Tag
    })
    [void]$footer.Children.Add($button)

    $hint = New-Object Windows.Controls.TextBlock
    $hint.Text = if ($Tool.Kind -eq 'Web') { 'Project page' } elseif ($Tool.Kind -eq 'CMD') { 'CMD window' } elseif ($Tool.Kind -eq 'PowerShell') { 'PowerShell window' } else { 'Windows utility' }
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
        'All Tools' { 'Quick access to Windows utilities and trusted project websites.' }
        'Windows' { 'Built-in Windows tools for everyday system checks.' }
        'Diagnostics' { 'View system information and troubleshoot Windows.' }
        'CMD & PowerShell' { 'Open read-only Windows diagnostics in a separate terminal.' }
        'GitHub' { 'Browse official open-source Windows projects on GitHub.' }
        'Downloads' { 'Open official project websites. Review downloads before installing.' }
    }
    Render-Tools
}

foreach ($category in $script:Categories) {
    $navButton = New-Object Windows.Controls.Button
    $navButton.Content = switch ($category) {
        'All Tools' { '▦   All Tools' }
        'Windows' { '▣   Windows' }
        'Diagnostics' { '⌁   Diagnostics' }
        'CMD & PowerShell' { '>_   CMD & PowerShell' }
        'GitHub' { '⌘   GitHub Projects' }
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
    Write-TraceLog "This menu opens Windows utilities, read-only terminal diagnostics and official project pages."
    Write-TraceLog "Review third-party code before downloading or running it."
    Render-Tools
})

Set-Category 'All Tools'
[void]$Window.ShowDialog()
