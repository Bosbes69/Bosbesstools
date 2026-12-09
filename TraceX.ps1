# TraceX - local read-only diagnostics launcher
# Windows PowerShell 5.1 / WPF. No remote scripts are downloaded or executed.
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

$ErrorActionPreference = 'Stop'
$Root = Join-Path $env:LOCALAPPDATA 'TraceX'
$LogDir = Join-Path $Root 'Logs'
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

$Categories = @(
    [pscustomobject]@{ Name='OrbDiff'; Desc='Lokale Windows- en bestandssysteemcontroles'; Source='https://github.com/Orbdiff' }
    [pscustomobject]@{ Name='Spokwn'; Desc='Systeemactiviteit en lokale logcontroles'; Source='https://github.com/spokwn' }
    [pscustomobject]@{ Name='Tonynoh'; Desc='Lokale applicatie- en Java-controles'; Source='https://github.com/MeowTonynoh' }
    [pscustomobject]@{ Name='PraiseLily'; Desc='Services, netwerk en Windows-configuratie'; Source='https://github.com/praiselily' }
    [pscustomobject]@{ Name='RedLotus'; Desc='Windows-beveiligings- en integriteitsinformatie'; Source='https://github.com/RedLotus' }
    [pscustomobject]@{ Name='DetectAC'; Desc='Algemene lokale diagnose'; Source='https://detect.ac' }
    [pscustomobject]@{ Name='NirSoft'; Desc='Windows-hulpprogramma’s en systeeminformatie'; Source='https://www.nirsoft.net/' }
    [pscustomobject]@{ Name='Eric Zimmerman'; Desc='Forensische bestandsanalyse-informatie'; Source='https://ericzimmerman.github.io/' }
    [pscustomobject]@{ Name='Scripts'; Desc='Veilige, ingebouwde PowerShell-diagnoseopdrachten'; Source='https://learn.microsoft.com/powershell/' }
    [pscustomobject]@{ Name='Dependencies'; Desc='Benodigde Windows-onderdelen controleren'; Source='https://learn.microsoft.com/windows/' }
    [pscustomobject]@{ Name='Others'; Desc='Overige ingebouwde Windows-diagnose'; Source='https://learn.microsoft.com/powershell/' }
)

$Tools = @(
    [pscustomobject]@{ Category='OrbDiff'; Name='Systeeminformatie'; Description='Toont Windows-versie, pc-naam en opstarttijd.'; Command='systeminfo' }
    [pscustomobject]@{ Category='OrbDiff'; Name='Schijfstatus'; Description='Toont lokale schijven en vrije ruimte.'; Command='Get-Volume | Format-Table DriveLetter,FileSystemLabel,FileSystem,Size,SizeRemaining -AutoSize' }
    [pscustomobject]@{ Category='OrbDiff'; Name='Omgevingsvariabelen'; Description='Toont algemene omgevingsvariabelen van deze Windows-gebruiker.'; Command='Get-ChildItem Env: | Sort-Object Name | Format-Table -AutoSize' }

    [pscustomobject]@{ Category='Spokwn'; Name='Recente Windows-fouten'; Description='Toont recente foutmeldingen uit het Windows-logboek.'; Command='Get-WinEvent -FilterHashtable @{LogName="System"; Level=2} -MaxEvents 30 | Format-List TimeCreated,Id,ProviderName,Message' }
    [pscustomobject]@{ Category='Spokwn'; Name='Actieve services'; Description='Toont services die momenteel draaien.'; Command='Get-Service | Where-Object Status -eq "Running" | Sort-Object DisplayName | Format-Table Status,Name,DisplayName -AutoSize' }
    [pscustomobject]@{ Category='Spokwn'; Name='Opstarttijd'; Description='Toont wanneer Windows voor het laatst is gestart.'; Command='(Get-CimInstance Win32_OperatingSystem).LastBootUpTime' }

    [pscustomobject]@{ Category='Tonynoh'; Name='Java-installaties'; Description='Zoekt naar beschikbare Java-versies.'; Command='where.exe java; java -version' }
    [pscustomobject]@{ Category='Tonynoh'; Name='Minecraft-map'; Description='Controleert alleen of de standaard Minecraft-map bestaat.'; Command='$p=Join-Path $env:APPDATA ".minecraft"; if(Test-Path $p){Get-Item $p | Select-Object FullName,CreationTime,LastWriteTime}else{"Minecraft-map niet gevonden"}' }
    [pscustomobject]@{ Category='Tonynoh'; Name='Java-processen'; Description='Toont actieve Java-processen, zonder geheugendumps te maken.'; Command='Get-Process java,javaw -ErrorAction SilentlyContinue | Select-Object Id,ProcessName,StartTime,CPU' }

    [pscustomobject]@{ Category='PraiseLily'; Name='Netwerkconfiguratie'; Description='Toont netwerkadapters en IP-configuratie.'; Command='Get-NetIPConfiguration | Format-List InterfaceAlias,IPv4Address,IPv4DefaultGateway,DNSServer' }
    [pscustomobject]@{ Category='PraiseLily'; Name='Firewallstatus'; Description='Toont de status van Windows Firewall-profielen.'; Command='Get-NetFirewallProfile | Format-Table Name,Enabled,DefaultInboundAction,DefaultOutboundAction -AutoSize' }
    [pscustomobject]@{ Category='PraiseLily'; Name='Windows-services'; Description='Zoekt services met een foutstatus of die gestopt zijn.'; Command='Get-Service | Where-Object Status -eq "Stopped" | Select-Object -First 50 Status,Name,DisplayName | Format-Table -AutoSize' }

    [pscustomobject]@{ Category='RedLotus'; Name='Defenderstatus'; Description='Toont de status van Microsoft Defender.'; Command='Get-MpComputerStatus | Select-Object AntivirusEnabled,RealTimeProtectionEnabled,AntispywareEnabled,AntivirusSignatureLastUpdated | Format-List' }
    [pscustomobject]@{ Category='RedLotus'; Name='Windows-update'; Description='Toont Windows-versie en buildnummer.'; Command='Get-ComputerInfo | Select-Object WindowsProductName,WindowsVersion,OsBuildNumber,OsArchitecture | Format-List' }

    [pscustomobject]@{ Category='DetectAC'; Name='Actieve processen'; Description='Toont actieve processen met naam, ID en geheugengebruik.'; Command='Get-Process | Sort-Object CPU -Descending | Select-Object -First 40 ProcessName,Id,CPU,WorkingSet64 | Format-Table -AutoSize' }
    [pscustomobject]@{ Category='DetectAC'; Name='Geïnstalleerde programma’s'; Description='Toont programma’s uit de standaard Windows uninstall-registersleutels.'; Command='$keys="HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*","HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"; Get-ItemProperty $keys -ErrorAction SilentlyContinue | Where-Object DisplayName | Select-Object DisplayName,DisplayVersion,Publisher | Sort-Object DisplayName | Format-Table -AutoSize' }

    [pscustomobject]@{ Category='NirSoft'; Name='USB-apparaten'; Description='Toont USB-apparaten die Windows momenteel registreert.'; Command='Get-PnpDevice -PresentOnly | Where-Object InstanceId -Like "USB*" | Select-Object Status,Class,FriendlyName | Format-Table -AutoSize' }
    [pscustomobject]@{ Category='NirSoft'; Name='Netwerkadapters'; Description='Toont netwerkadapters die Windows herkent.'; Command='Get-NetAdapter | Format-Table Name,InterfaceDescription,Status,LinkSpeed -AutoSize' }

    [pscustomobject]@{ Category='Eric Zimmerman'; Name='Bestands-hashes'; Description='Bereken SHA256-hashes van een bestand dat je zelf kiest.'; Command='Write-Host "Gebruik: Get-FileHash -Algorithm SHA256 -LiteralPath <bestandspad>" -ForegroundColor Cyan' }
    [pscustomobject]@{ Category='Eric Zimmerman'; Name='Bestandseigenschappen'; Description='Laat je zelf een bestand kiezen en toont de basisgegevens.'; Command='Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.OpenFileDialog; if($d.ShowDialog() -eq "OK"){Get-Item -LiteralPath $d.FileName | Format-List FullName,Length,CreationTime,LastWriteTime,LastAccessTime,Attributes}' }

    [pscustomobject]@{ Category='Scripts'; Name='PowerShell-uitvoering'; Description='Toont de PowerShell-versie en huidige sessie-informatie.'; Command='$PSVersionTable | Format-List; Get-Location' }
    [pscustomobject]@{ Category='Scripts'; Name='Windows-omgeving'; Description='Toont basisinformatie over de huidige Windows-omgeving.'; Command='Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber,OSArchitecture,LastBootUpTime | Format-List' }

    [pscustomobject]@{ Category='Dependencies'; Name='PowerShell-versie'; Description='Controleert welke PowerShell-versie actief is.'; Command='$PSVersionTable | Format-List' }
    [pscustomobject]@{ Category='Dependencies'; Name='.NET-versies'; Description='Toont geïnstalleerde .NET runtimes.'; Command='dotnet --list-runtimes' }
    [pscustomobject]@{ Category='Dependencies'; Name='Windows-onderdelen'; Description='Controleert of veelgebruikte Windows-opdrachten beschikbaar zijn.'; Command='Get-Command powershell.exe,cmd.exe,systeminfo.exe,ipconfig.exe,dotnet.exe -ErrorAction SilentlyContinue | Select-Object Name,Source | Format-Table -AutoSize' }

    [pscustomobject]@{ Category='Others'; Name='Taakbeheer-processen'; Description='Opent de Windows Taakbeheer-app.'; Command='Start-Process taskmgr.exe' }
    [pscustomobject]@{ Category='Others'; Name='Apparaatbeheer'; Description='Opent Windows Apparaatbeheer.'; Command='Start-Process devmgmt.msc' }
    [pscustomobject]@{ Category='Others'; Name='Systeeminformatie'; Description='Opent het ingebouwde Windows-venster Systeeminformatie.'; Command='Start-Process msinfo32.exe' }
)

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="TraceX" Height="760" Width="1180" MinHeight="650" MinWidth="980"
        WindowStartupLocation="CenterScreen" Background="#080D18" Foreground="#F4F7FF"
        FontFamily="Segoe UI">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Foreground" Value="#F4F7FF"/>
      <Setter Property="Background" Value="#14243D"/>
      <Setter Property="BorderBrush" Value="#24466F"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="12,9"/>
      <Setter Property="Margin" Value="4"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FontSize" Value="13"/>
    </Style>
    <Style TargetType="ListBoxItem">
      <Setter Property="Foreground" Value="#DCE8FA"/>
      <Setter Property="Padding" Value="12,11"/>
      <Setter Property="Margin" Value="4,2"/>
      <Setter Property="Background" Value="#101B2D"/>
    </Style>
  </Window.Resources>
  <Grid Margin="18">
    <Grid.RowDefinitions><RowDefinition Height="76"/><RowDefinition Height="*"/><RowDefinition Height="32"/></Grid.RowDefinitions>
    <Border Grid.Row="0" Background="#0E192B" CornerRadius="14" BorderBrush="#1E3D63" BorderThickness="1" Padding="18">
      <DockPanel>
        <StackPanel Orientation="Horizontal" DockPanel.Dock="Left" VerticalAlignment="Center">
          <Border Width="42" Height="42" CornerRadius="10" Background="#1677F2" Margin="0,0,13,0">
            <TextBlock x:Name="LogoX" Text="X" FontSize="29" FontWeight="Bold" Foreground="White" HorizontalAlignment="Center" VerticalAlignment="Center" RenderTransformOrigin="0.5,0.5"><TextBlock.RenderTransform><RotateTransform Angle="0"/></TextBlock.RenderTransform></TextBlock>
          </Border>
          <StackPanel VerticalAlignment="Center">
            <TextBlock Text="TraceX" FontSize="24" FontWeight="Bold" Foreground="#FFFFFF"/>
            <TextBlock Text="TOOLS • LOCAL DIAGNOSTICS" FontSize="10" Foreground="#6FAEFF" FontWeight="SemiBold"/>
          </StackPanel>
        </StackPanel>
        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
          <TextBox x:Name="SearchBox" Width="245" Height="34" Padding="9,6" Background="#0A1322" Foreground="White" BorderBrush="#24466F" BorderThickness="1" FontSize="13" VerticalContentAlignment="Center"/>
          <Button x:Name="RefreshButton" Content="Vernieuwen" Width="110"/>
          <Button x:Name="FolderButton" Content="Tools-map" Width="100"/>
        </StackPanel>
      </DockPanel>
    </Border>
    <Grid Grid.Row="1" Margin="0,16,0,12">
      <Grid.ColumnDefinitions><ColumnDefinition Width="235"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
      <Border Grid.Column="0" Background="#0D1727" CornerRadius="14" BorderBrush="#1A3557" BorderThickness="1" Padding="10">
        <DockPanel>
          <TextBlock DockPanel.Dock="Top" Text="CATEGORIEËN" Foreground="#6FAEFF" FontSize="11" FontWeight="Bold" Margin="10,8,0,12"/>
          <ListBox x:Name="CategoryList" Background="Transparent" BorderThickness="0"/>
        </DockPanel>
      </Border>
      <Border Grid.Column="1" Background="#0D1727" CornerRadius="14" BorderBrush="#1A3557" BorderThickness="1" Margin="14,0,0,0" Padding="20">
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <DockPanel Grid.Row="0">
            <StackPanel>
              <TextBlock x:Name="CategoryTitle" Text="Kies een categorie" FontSize="24" FontWeight="Bold"/>
              <TextBlock x:Name="CategoryDescription" Text="Selecteer links een categorie om de tools te bekijken." Foreground="#8FA7C8" Margin="0,5,0,0"/>
            </StackPanel>
            <Button x:Name="SourceButton" Content="Bron openen ↗" Width="125" Height="36" DockPanel.Dock="Right" VerticalAlignment="Center"/>
          </DockPanel>
          <Separator Grid.Row="1" Background="#203A5C" Margin="0,16,0,12"/>
          <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Auto">
            <ItemsControl x:Name="ToolList">
              <ItemsControl.ItemTemplate>
                <DataTemplate>
                  <Border Background="#101E32" BorderBrush="#1D3C61" BorderThickness="1" CornerRadius="10" Padding="14" Margin="0,0,0,10">
                    <Grid>
                      <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                      <StackPanel>
                        <TextBlock Text="{Binding Name}" FontSize="15" FontWeight="SemiBold" Foreground="#FFFFFF"/>
                        <TextBlock Text="{Binding Description}" FontSize="12" Foreground="#91A9C9" TextWrapping="Wrap" Margin="0,5,15,0"/>
                      </StackPanel>
                      <Button Grid.Column="1" Content="Open in PowerShell" Tag="{Binding Command}" Padding="14,8" VerticalAlignment="Center"/>
                    </Grid>
                  </Border>
                </DataTemplate>
              </ItemsControl.ItemTemplate>
            </ItemsControl>
          </ScrollViewer>
          <TextBlock Grid.Row="3" Text="TraceX voert alleen ingebouwde, lokale diagnoseopdrachten uit. Externe scripts worden niet automatisch uitgevoerd." Foreground="#7189A9" FontSize="11" Margin="0,12,0,0" TextWrapping="Wrap"/>
        </Grid>
      </Border>
    </Grid>
    <DockPanel Grid.Row="2">
      <TextBlock Text="TraceX • Blue / White Edition" Foreground="#587393" FontSize="11" VerticalAlignment="Center"/>
      <TextBlock Text="Read-only mode" Foreground="#69B7FF" FontSize="11" HorizontalAlignment="Right" DockPanel.Dock="Right" VerticalAlignment="Center"/>
    </DockPanel>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$Window = [Windows.Markup.XamlReader]::Load($reader)
$CategoryList = $Window.FindName('CategoryList')
$ToolList = $Window.FindName('ToolList')
$CategoryTitle = $Window.FindName('CategoryTitle')
$CategoryDescription = $Window.FindName('CategoryDescription')
$SearchBox = $Window.FindName('SearchBox')
$SourceButton = $Window.FindName('SourceButton')
$LogoX = $Window.FindName('LogoX')

foreach ($cat in $Categories) {
    [void]$CategoryList.Items.Add($cat.Name)
}
$CategoryList.SelectedIndex = 0

function Update-Tools {
    $selected = [string]$CategoryList.SelectedItem
    $cat = $Categories | Where-Object Name -eq $selected | Select-Object -First 1
    if (-not $cat) { return }
    $CategoryTitle.Text = $cat.Name
    $CategoryDescription.Text = $cat.Desc
    $SourceButton.Tag = $cat.Source
    $query = [string]$SearchBox.Text
    $items = @($Tools | Where-Object { $_.Category -eq $selected -and ($_.Name -like "*$query*" -or $_.Description -like "*$query*") })
    $ToolList.ItemsSource = $null
    $ToolList.ItemsSource = $items
}

$CategoryList.Add_SelectionChanged({ Update-Tools })
$SearchBox.Add_TextChanged({ Update-Tools })
$SourceButton.Add_Click({
    $url = [string]$SourceButton.Tag
    if ($url -match '^https://') { Start-Process $url }
})
$Window.AddHandler([System.Windows.Controls.Button]::ClickEvent, [System.Windows.RoutedEventHandler]{
    param($sender, $eventArgs)
    $button = $eventArgs.OriginalSource
    if ($button -is [System.Windows.Controls.Button] -and $button.Tag -is [string] -and $button.Tag.Length -gt 0) {
        $command = [string]$button.Tag
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
        $args = "-NoLogo -NoProfile -NoExit -EncodedCommand $encoded"
        Start-Process -FilePath 'powershell.exe' -ArgumentList $args -WindowStyle Normal
        $eventArgs.Handled = $true
    }
})
$Window.FindName('RefreshButton').Add_Click({ Update-Tools })
$Window.FindName('FolderButton').Add_Click({ Start-Process explorer.exe $Root })
Update-Tools
$spin = New-Object System.Windows.Media.Animation.DoubleAnimation
$spin.From = -8
$spin.To = 8
$spin.Duration = [TimeSpan]::FromSeconds(2.4)
$spin.AutoReverse = $true
$spin.RepeatBehavior = [System.Windows.Media.Animation.RepeatBehavior]::Forever
$LogoX.RenderTransform.BeginAnimation([System.Windows.Media.RotateTransform]::AngleProperty, $spin)
[void]$Window.ShowDialog()
