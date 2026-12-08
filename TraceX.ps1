Microsoft Windows [Version 10.0.26300.9974]
(c) Microsoft Corporation. Alle rechten voorbehouden.

C:\Windows\System32>powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression (Invoke-RestMethod 'https://raw.githubusercontent.com/Bosbes69/Bosbesstools/main/TraceX.ps1')"
Cannot convert value "<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="TraceX" Height="
800" Width="1180" MinHeight="650" MinWidth="980" WindowStartupLocation="CenterScreen" Background="#F4F8FF" Foreground="
#172B4D" FontFamily="Segoe UI">
 <Grid>
  <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
  <Border Grid.Column="0" Background="#FFFFFF" BorderBrush="#D7E5F8" BorderThickness="0,0,1,0">
   <DockPanel Margin="16">
    <StackPanel DockPanel.Dock="Top" Margin="4,12,4,28">
     <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
      <Border Width="34" Height="34" CornerRadius="8" Background="#1769D2" Margin="0,0,9,0">
       <TextBlock Text="X" Foreground="White" FontSize="23" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlig
nment="Center"/>
      </Border>
      <TextBlock Text="TRACEX" FontSize="27" FontWeight="Bold" Foreground="#1769D2" VerticalAlignment="Center"/>
     </StackPanel>
     <TextBlock Text="SCREENSHARE TOOLKIT" FontSize="9" Foreground="#7F91AE" Margin="2,4,0,0"/>
    </StackPanel>
    <StackPanel x:Name="NavPanel" DockPanel.Dock="Top"/>
    <StackPanel DockPanel.Dock="Bottom" Margin="4,0,4,10">
     <Border Background="#EAF2FF" CornerRadius="9" Padding="10">
      <StackPanel><TextBlock Text="TRACEX STATUS" FontSize="10" FontWeight="Bold" Foreground="#1769D2"/><TextBlock Text
="Ready to use" FontSize="12" Margin="0,5,0,0" Foreground="#243B5E"/></StackPanel>
     </Border>
     <TextBlock Text="TraceX • PowerShell Edition" Foreground="#7186A5" FontSize="10" Margin="2,12,0,0"/>
    </StackPanel>
   </DockPanel>
  </Border>
  <Grid Grid.Column="1" Margin="26,22,26,18">
   <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.R
owDefinitions>
   <Grid Grid.Row="0" Margin="0,0,0,18">
    <StackPanel><TextBlock x:Name="PageTitle" Text="Dashboard" FontSize="25" FontWeight="Bold"/><TextBlock x:Name="Page
Subtitle" Text="Welcome back to TraceX" Foreground="#607797" FontSize="12" Margin="1,4,0,0"/></StackPanel>
    <Border HorizontalAlignment="Right" Background="#EAF2FF" CornerRadius="8" Padding="12,7"><TextBlock Text="WHITE / B
LUE THEME" Foreground="#1769D2" FontSize="10" FontWeight="SemiBold"/></Border>
   </Grid>
   <Grid Grid.Row="1">
    <Grid x:Name="DashboardPage" Visibility="Visible">
     <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel>
      <Border Background="#EAF2FF" CornerRadius="14" Padding="22" Margin="0,0,0,16">
       <StackPanel><TextBlock Text="Welcome to TraceX" FontSize="22" FontWeight="Bold" Foreground="#172B4D"/><TextBlock
 Text="Your tools, organized in one place." Foreground="#536B8D" FontSize="13" Margin="0,7,0,16"/><Button x:Name="GoToo
lsButton" Content="OPEN TOOLS  →" Width="155" Height="38" HorizontalAlignment="Left" Background="#1769D2" Foreground="W
hite" BorderThickness="0" FontWeight="Bold" Cursor="Hand"/></StackPanel>
      </Border>
      <UniformGrid Columns="3" Margin="0,0,0,16">
       <Border Background="#FFFFFF" CornerRadius="10" Padding="15" Margin="0,0,10,0"><StackPanel><TextBlock Text="TOOLS
" Foreground="#607797" FontSize="10"/><TextBlock x:Name="ToolCount" Text="0" FontSize="25" FontWeight="Bold" Foreground
="#1769D2" Margin="0,5,0,0"/></StackPanel></Border>
       <Border Background="#FFFFFF" CornerRadius="10" Padding="15" Margin="0,0,10,0"><StackPanel><TextBlock Text="CATEG
ORIES" Foreground="#607797" FontSize="10"/><TextBlock x:Name="CategoryCount" Text="0" FontSize="25" FontWeight="Bold" F
oreground="#1769D2" Margin="0,5,0,0"/></StackPanel></Border>
       <Border Background="#FFFFFF" CornerRadius="10" Padding="15"><StackPanel><TextBlock Text="SESSION" Foreground="#6
07797" FontSize="10"/><TextBlock Text="Active" FontSize="25" FontWeight="Bold" Foreground="#1769D2" Margin="0,5,0,0"/><
/StackPanel></Border>
      </UniformGrid>
      <TextBlock Text="QUICK ACCESS" Foreground="#607797" FontSize="11" FontWeight="Bold" Margin="2,4,0,10"/>
      <WrapPanel>
       <Button x:Name="QuickSearchButton" Content="SEARCH TOOLS" Width="150" Height="42" Margin="0,0,10,10" Background=
"#EAF2FF" Foreground="#174477" BorderBrush="#6A9FE8" Cursor="Hand"/>
       <Button x:Name="QuickActivityButton" Content="VIEW ACTIVITY" Width="150" Height="42" Margin="0,0,10,10" Backgrou
nd="#EAF2FF" Foreground="#174477" BorderBrush="#6A9FE8" Cursor="Hand"/>
      </WrapPanel>
     </StackPanel></ScrollViewer>
    </Grid>
    <Grid x:Name="ToolsPage" Visibility="Collapsed">
     <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
     <Grid Grid.Row="0" Margin="0,0,0,12"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width=
"230"/></Grid.ColumnDefinitions><TextBlock Text="Browse the available tools by category." Foreground="#607797" Vertical
Alignment="Center"/><TextBox x:Name="SearchBox" Grid.Column="1" Height="34" Padding="10,6" Background="#F5F9FF" Foregro
und="#172B4D" BorderBrush="#A9C5EA" CaretBrush="#1769D2" VerticalContentAlignment="Center"/></Grid>
     <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto"><StackPanel x:Name="ToolGroups"/></ScrollViewer>
    </Grid>
    <Grid x:Name="ActivityPage" Visibility="Collapsed">
     <StackPanel><TextBlock Text="RECENT ACTIVITY" FontSize="13" FontWeight="Bold" Foreground="#607797" Margin="0,0,0,1
0"/><Border Background="#FFFFFF" CornerRadius="10" Padding="14"><ScrollViewer MaxHeight="540"><StackPanel x:Name="Activ
ityList"><TextBlock Text="No tools opened yet." Foreground="#607797"/></StackPanel></ScrollViewer></Border></StackPanel
>
    </Grid>
    <Grid x:Name="SettingsPage" Visibility="Collapsed">
     <StackPanel><TextBlock Text="APP SETTINGS" FontSize="13" FontWeight="Bold" Foreground="#607797" Margin="0,0,0,12"/
>
      <Border Background="#FFFFFF" CornerRadius="10" Padding="16" Margin="0,0,0,12"><DockPanel><StackPanel><TextBlock T
ext="Button animations" FontWeight="SemiBold"/><TextBlock Text="Hover highlight on tool buttons" Foreground="#607797" F
ontSize="11" Margin="0,4,0,0"/></StackPanel><CheckBox x:Name="AnimationToggle" IsChecked="True" DockPanel.Dock="Right"
VerticalAlignment="Center" Foreground="#1769D2"/></DockPanel></Border>
      <Border Background="#FFFFFF" CornerRadius="10" Padding="16"><StackPanel><TextBlock Text="About TraceX" FontWeight
="SemiBold"/><TextBlock Text="TraceX is a screen-share toolkit for reviewing system activity" Foreground="#536B8D" Font
Size="12" Margin="0,7,0,0"/><TextBlock Text="PowerShell WPF • Button grid interface" Foreground="#607797" FontSize="10"
 Margin="0,5,0,0"/></StackPanel></Border>
     </StackPanel>
    </Grid>
   </Grid>
   <DockPanel Grid.Row="2" Margin="0,14,0,0"><TextBlock x:Name="StatusText" Text="Ready" Foreground="#607797" FontSize=
"11" VerticalAlignment="Center"/><TextBlock Text="TraceX" Foreground="#607797" FontSize="11" DockPanel.Dock="Right"/></
DockPanel>
  </Grid>
 </Grid>
</Window>" to type "System.Xml.XmlDocument". Error: "x is een niet-gedeclareerd voorvoegsel. Regel 15, positie 17."
At line:93 char:1
+ [xml]$xaml = @'
+ ~~~~~~~~~~~~~~~
    + CategoryInfo          : MetadataError: (:) [], ArgumentTransformationMetadataException
    + FullyQualifiedErrorId : RuntimeException

New-Object : A constructor was not found. Cannot find an appropriate constructor for type System.Xml.XmlNodeReader.
At line:162 char:11
+ $reader = New-Object System.Xml.XmlNodeReader $xaml
+           ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (:) [New-Object], PSArgumentException
    + FullyQualifiedErrorId : CannotFindAppropriateCtor,Microsoft.PowerShell.Commands.NewObjectCommand

Multiple ambiguous overloads found for "Load" and the argument count: "1".
At line:163 char:1
+ $window = [Windows.Markup.XamlReader]::Load($reader)
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : NotSpecified: (:) [], MethodException
    + FullyQualifiedErrorId : MethodCountCouldNotFindBest

You cannot call a method on a null-valued expression.
At line:164 char:1
+ $navPanel = $window.FindName('NavPanel')
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:165 char:1
+ $groupsPanel = $window.FindName('ToolGroups')
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:166 char:1
+ $searchBox = $window.FindName('SearchBox')
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:167 char:1
+ $statusText = $window.FindName('StatusText')
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:168 char:1
+ $pages = @{
+ ~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:174 char:1
+ $activityList = $window.FindName('ActivityList')
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:198 char:5
+     [void]$navPanel.Children.Add($nav)
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:198 char:5
+     [void]$navPanel.Children.Add($nav)
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:198 char:5
+     [void]$navPanel.Children.Add($nav)
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:198 char:5
+     [void]$navPanel.Children.Add($nav)
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:243 char:1
+ $searchBox.Add_TextChanged({ Build-ToolGroups $searchBox.Text.Trim()  ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:244 char:1
+ $window.FindName('GoToolsButton').Add_Click({ Show-Page 'Tools' })
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:245 char:1
+ $window.FindName('QuickSearchButton').Add_Click({ Show-Page 'Tools';  ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:246 char:1
+ $window.FindName('QuickActivityButton').Add_Click({ Show-Page 'Activi ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:247 char:1
+ $window.FindName('ToolCount').Text = [string]$tools.Count
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:248 char:1
+ $window.FindName('CategoryCount').Text = [string](($tools.C | Sort-Ob ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:226 char:5
+     $groupsPanel.Children.Clear()
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:232 char:9
+         [void]$groupsPanel.Children.Add($header)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:235 char:9
+         [void]$groupsPanel.Children.Add($wrap)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:232 char:9
+         [void]$groupsPanel.Children.Add($header)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:235 char:9
+         [void]$groupsPanel.Children.Add($wrap)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:232 char:9
+         [void]$groupsPanel.Children.Add($header)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:235 char:9
+         [void]$groupsPanel.Children.Add($wrap)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:232 char:9
+         [void]$groupsPanel.Children.Add($header)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:235 char:9
+         [void]$groupsPanel.Children.Add($wrap)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:232 char:9
+         [void]$groupsPanel.Children.Add($header)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:235 char:9
+         [void]$groupsPanel.Children.Add($wrap)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:232 char:9
+         [void]$groupsPanel.Children.Add($header)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:235 char:9
+         [void]$groupsPanel.Children.Add($wrap)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:232 char:9
+         [void]$groupsPanel.Children.Add($header)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:235 char:9
+         [void]$groupsPanel.Children.Add($wrap)
+         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

The property 'Text' cannot be found on this object. Verify that the property exists and can be set.
At line:241 char:27
+     $statusText.Text = "$($filtered.Count) tools shown • Buttons open ...
+                           ~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : PropertyNotFound

Cannot index into a null array.
At line:179 char:5
+     $pages[$name].Visibility = 'Visible'
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : NullArray

You cannot call a method on a null-valued expression.
At line:180 char:5
+     $window.FindName('PageTitle').Text = $name
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:181 char:5
+     $window.FindName('PageSubtitle').Text = switch ($name) {
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull

You cannot call a method on a null-valued expression.
At line:251 char:1
+ [void]$window.ShowDialog()
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (:) [], RuntimeException
    + FullyQualifiedErrorId : InvokeMethodOnNull


C:\Windows\System32>
