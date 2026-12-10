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
    $button.Content = if ($Tool.Kind -eq 'Web') { 'Open GitHub' } elseif ($Tool.Kind -eq 'Shell') { 'Open terminal' } else { 'Open tool' }
    $button.Style = $Window.FindResource('OpenButton')
    $button.Tag = $Tool
    $button.Add_Click({
        param($sender, $eventArgs)
        Open-TraceTool $sender.Tag
    })
    [void]$footer.Children.Add($button)

    $hint = New-Object Windows.Controls.TextBlock
    $hint.Text = if ($Tool.Kind -eq 'Web') { 'Project page' } elseif ($Tool.Kind -eq 'Shell') { $Tool.Shell + ' window' } else { 'Windows utility' }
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
        'CMD & PowerShell' { 'Open read-only Windows diagnostics in a separate terminal window.' }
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
    Write-TraceLog "This menu opens Windows utilities, read-only terminal checks and official project pages."
    Write-TraceLog "Review third-party code before downloading or running it."
    Render-Tools
})

Set-Category 'All Tools'
[void]$Window.ShowDialog()
