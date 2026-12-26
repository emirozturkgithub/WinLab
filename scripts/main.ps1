# Yerleşik + Özel (Custom) ayarları birleştir ve Sessiz CLI modunu GUI yüklenmeden önce kontrol et
$sync.BuiltInTweaks = @($sync.configs.tweaks)
if (Get-Command Get-CustomTweaksList -ErrorAction SilentlyContinue) {
    $customInit = @(Get-CustomTweaksList)
    if ($customInit.Count -gt 0) {
        $sync.configs.tweaks = @($sync.BuiltInTweaks) + @($customInit)
    }
}

if ($sync.CliOptions -and $sync.CliOptions.Silent) {
    $cliCode = Invoke-SilentCliMode `
        -ProfilePath $sync.CliOptions.Profile `
        -Mode $sync.CliOptions.Mode `
        -DryRun:$sync.CliOptions.DryRun `
        -NoRestorePoint:$sync.CliOptions.NoRestorePoint
    exit $cliCode
}

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName System.Windows.Forms

[xml]$xamlDoc = $inputXML
$reader = New-Object System.Xml.XmlNodeReader $xamlDoc
$sync.Window = [Windows.Markup.XamlReader]::Load($reader)

if (Get-Command Set-WindowAppIcon -ErrorAction SilentlyContinue) {
    Set-WindowAppIcon -Window $sync.Window -RegisterGlobalHandler
}

$xamlDoc.SelectNodes("//*[@Name]") | ForEach-Object {
    $sync[$_.Name] = $sync.Window.FindName($_.Name)
}

function Get-SystemInfoSummary {
    $osInfo    = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $gpuObj    = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Select-Object -First 1
    $procCount = (Get-Process -ErrorAction SilentlyContinue).Count
    $totalRam  = if ($osInfo) { [math]::Round($osInfo.TotalVisibleMemorySize / 1MB, 1) } else { "?" }
    $usedRam   = if ($osInfo) { [math]::Round(($osInfo.TotalVisibleMemorySize - $osInfo.FreePhysicalMemory) / 1MB, 1) } else { "?" }
    $buildNum  = if ($osInfo) { "Build $($osInfo.BuildNumber)" } else { "Windows" }
    $gpuStr    = if ($gpuObj) { $gpuObj.Name } else { "GPU Yok" }
    return "$buildNum`nProcess: $procCount  ·  RAM: $usedRam/$totalRam GB`n$gpuStr"
}

$appVerStr = if ($sync.configs -and $sync.configs['update'] -and $sync.configs['update'].currentVersion) {
    [string]$sync.configs['update'].currentVersion
} else {
    [string]$sync.BuildDate
}
$sync.VersionText.Text = "v$appVerStr"
$sync.VersionText.ToolTip = "WinLab v$appVerStr · Derleme: $($sync.BuildDate)"
$sync.SystemInfoText.Text = Get-SystemInfoSummary

$tierOrder  = @{ "Low" = 1; "Medium" = 2; "High" = 3; "Ultra" = 4; "Özel" = 99 }
$sync.TierOrder = $tierOrder
$tierColors = @{ "Low" = "#4ADE80"; "Medium" = "#60A5FA"; "High" = "#FBBF24"; "Ultra" = "#F87171"; "Özel" = "#C084FC" }
$brushConv  = New-Object System.Windows.Media.BrushConverter

$sync.TweakRows           = @{}
$sync.CategoryButtons     = @{}
$sync.ActiveCategory      = "Gizlilik"
$sync.ActiveFilter        = "All"
$sync.ActivePreset        = ""
$sync.SuppressCountUpdate = $false
$sync.InVisibilityUpdate  = $false
$sync.CurrentTheme        = "Dark"
$sync.CurrentLang         = "TR"
$sync.RowNormalBg         = "#242424"
$sync.RowHoverBg          = "#2A2A2A"
$sync.RowBorderBg         = "#2E2E2E"
$sync.NavHoverBg          = "#1E1E1E"
$sync.NavActiveBg         = "#242424"
$sync.AccentHex           = "#60CDFF"
$sync.ThemePal            = @{ WinBg="#1C1C1C"; SideBg="#141414"; Border="#262626"; RowBg="#242424"; RowHover="#2A2A2A"; RowBd="#2E2E2E"; NavHover="#1E1E1E"; NavAct="#242424"; Text="#F3F3F3"; Sub="#9A9A9A"; BarBg="#141414"; PresetActBg="#2C2C2C"; LogFg="#CFCFCF"; LabelTR="Tema: Dark"; LabelEN="Theme: Dark" }

$sync.FavoritesFile = Join-Path $sync.LogDir "favorites.json"
$sync.PrefsFile     = Join-Path $sync.LogDir "prefs.json"
$sync.Favorites     = New-Object 'System.Collections.Generic.HashSet[string]'
if (Test-Path -LiteralPath $sync.FavoritesFile) {
    try {
        $favLoaded = Get-Content -LiteralPath $sync.FavoritesFile -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($fid in @($favLoaded)) { if ($fid) { [void]$sync.Favorites.Add([string]$fid) } }
    } catch {}
}
function Save-FavoritesList {
    try {
        [void][System.IO.Directory]::CreateDirectory($sync.LogDir)
        ConvertTo-Json -InputObject @($sync.Favorites) | Set-Content -LiteralPath $sync.FavoritesFile -Encoding UTF8
    } catch {}
}
function Save-AppPrefs {
    try {
        [void][System.IO.Directory]::CreateDirectory($sync.LogDir)
        @{ theme = $sync.CurrentTheme; lang = $sync.CurrentLang } | ConvertTo-Json | Set-Content -LiteralPath $sync.PrefsFile -Encoding UTF8
    } catch {}
}
if (Test-Path -LiteralPath $sync.PrefsFile) {
    try {
        $p = Get-Content -LiteralPath $sync.PrefsFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($p.theme) { $sync.CurrentTheme = [string]$p.theme }
        if ($p.lang)  { $sync.CurrentLang  = [string]$p.lang }
    } catch {}
}
function Get-TweakImpactTags($TweakObj) {
    $tags = New-Object System.Collections.ArrayList
    $id = "$($TweakObj.id)".ToLower()
    $tab = "$($TweakObj.tab)"
    if ($tab -in @("GPU", "Oyun & Ses", "Güç & İşlemci") -or $id -match 'fps|gpu|game|latency|timer|hags|mpo|vrr|shader|mouse|keyboard|network|nagle|tcp|ping|priority|turbo|parking|idle|directx') { [void]$tags.Add("FPS") }
    if ($tab -in @("Servisler", "Uygulamalar", "Performans", "Görevler") -or $id -match 'ram|mem|svchost|sysmain|superfetch|background|startup|prefetch|widget|copilot|edge|chrome|teams|cortana') { [void]$tags.Add("RAM") }
    if ($tab -in @("Disk & Bellek", "Bakım") -or $id -match 'disk|ssd|trim|ntfs|temp|cache|hiber|pagefile|compact|storage|index|wsearch|winsxs|clean|log|dump|vss') { [void]$tags.Add("Disk") }
    if ($tab -in @("Gizlilik", "Tarayıcılar") -or $id -match 'priv|telemetr|diag|ad-|ads|track|feedback|cortana|recall|copilot|location|camera|mic|biometric|spotlight|bing|etw|ceip|wer') { [void]$tags.Add("Gizlilik") }
    return @($tags)
}

function Update-CategoryToggleLabel {
    $visTotal = 0
    $visChecked = 0
    foreach ($r in $sync.TweakRows.Values) {
        if ($r.Border.Visibility -eq [System.Windows.Visibility]::Visible) {
            $visTotal++
            if ($r.CheckBox.IsChecked) { $visChecked++ }
        }
    }
    if ($visTotal -eq 0) {
        $sync.ToggleCategoryBtn.Visibility = [System.Windows.Visibility]::Collapsed
        return
    }
    $sync.ToggleCategoryBtn.Visibility = [System.Windows.Visibility]::Visible
    $isEn = ($sync.CurrentLang -eq "EN")
    $sync.ToggleCategoryBtn.Content = if ($visChecked -eq $visTotal) {
        if ($isEn) { "Deselect All" } else { "Seçimi Kaldır" }
    } else {
        if ($isEn) { "Select All" } else { "Tümünü Seç" }
    }
}

function Update-SelectedCount {
    if ($sync.SuppressCountUpdate) { return }

    $totalSel = 0
    $catTotal = @{}
    $catSel   = @{}
    foreach ($catName in $sync.CategoryButtons.Keys) {
        $catTotal[$catName] = 0
        $catSel[$catName]   = 0
    }

    foreach ($r in $sync.TweakRows.Values) {
        $t = $r.Tab
        if ($catTotal.ContainsKey($t)) { $catTotal[$t]++ }
        if ($r.CheckBox.IsChecked) {
            $totalSel++
            if ($catSel.ContainsKey($t)) { $catSel[$t]++ }
        }
    }

    $selWord = if ($sync.CurrentLang -eq "EN") { "selected" } else { "seçili" }
    $sync.SelectedCountText.Text = "$totalSel / $($sync.TweakCheckboxes.Count) $selWord"

    $accentBrush = $brushConv.ConvertFromString($sync.AccentHex)
    $mutedBrush  = $brushConv.ConvertFromString($(if ($sync.CurrentTheme -eq "Light") { "#6B7280" } else { "#6E6E6E" }))
    foreach ($catName in $sync.CategoryButtons.Keys) {
        $cntLbl = $sync.CategoryButtons[$catName].CountLabel
        if ($catSel[$catName] -gt 0) {
            $cntLbl.Text       = "$($catSel[$catName])/$($catTotal[$catName])"
            $cntLbl.Foreground = $accentBrush
        } else {
            $cntLbl.Text       = "$($catTotal[$catName])"
            $cntLbl.Foreground = $mutedBrush
        }
    }

    if ($sync.ActiveFilter -eq "Selected" -and (-not $sync.InVisibilityUpdate)) {
        Update-TweakVisibility -KeepScroll
    } else {
        Update-CategoryToggleLabel
    }
}

function Update-StatusFilterCounts {
    $appliedCnt = 0
    $partialCnt = 0
    foreach ($r in $sync.TweakRows.Values) {
        if ($r.Status -eq "Applied") { $appliedCnt++ }
        elseif ($r.Status -eq "Partial") { $partialCnt++ }
    }
    $isEn = ($sync.CurrentLang -eq "EN")
    if ($sync.FilterAppliedBtn) {
        $lblA = if ($isEn) { "Active" } else { "Aktif" }
        $sync.FilterAppliedBtn.Content = "$lblA ($appliedCnt)"
    }
    if ($sync.FilterPartialBtn) {
        $lblP = if ($isEn) { "Partial" } else { "Kısmi" }
        $sync.FilterPartialBtn.Content = "$lblP ($partialCnt)"
    }
}

function Update-TweakVisibility {
    param([switch]$KeepScroll)
    $sync.InVisibilityUpdate = $true
    try {
    $query = $sync.SearchBox.Text.Trim().ToLower()
    $isSearching = -not [string]::IsNullOrEmpty($query)
    $visibleCount = 0

    foreach ($entry in $sync.TweakRows.Values) {
        $matchesScope = if ($isSearching) {
            $entry.SearchText.Contains($query)
        } elseif ($sync.ActiveFilter -ne "All") {
            $true
        } else {
            $entry.Tab -eq $sync.ActiveCategory
        }

        $matchesFilter = switch ($sync.ActiveFilter) {
            "Selected" { [bool]$entry.CheckBox.IsChecked }
            "Default"  { $entry.Status -eq "Default" -or $entry.Status -eq "Partial" -or $entry.Status -eq "" }
            "Fav"      { $sync.Favorites.Contains($entry.Id) }
            "Applied"  { $entry.Status -eq "Applied" }
            "Partial"  { $entry.Status -eq "Partial" }
            "FPS"      { $entry.ImpactTags -contains "FPS" }
            "RAM"      { $entry.ImpactTags -contains "RAM" }
            "Disk"     { $entry.ImpactTags -contains "Disk" }
            "Priv"     { $entry.ImpactTags -contains "Gizlilik" }
            default    { $true }
        }

        $show = $matchesScope -and $matchesFilter
        if ($show) {
            $visibleCount++
            $entry.Border.Visibility = [System.Windows.Visibility]::Visible
        } else {
            $entry.Border.Visibility = [System.Windows.Visibility]::Collapsed
        }
    }

    $isEn = ($sync.CurrentLang -eq "EN")
    if ($isSearching) {
        $lbl = if ($isEn) { "Search" } else { "Arama" }
        $sync.ActiveCategoryTitle.Text = "${lbl}: `"$($sync.SearchBox.Text.Trim())`" ($visibleCount)"
    } elseif ($sync.ActiveFilter -eq "Selected") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "Selected Tweaks ($visibleCount)" } else { "Seçili Ayarlar ($visibleCount)" }
    } elseif ($sync.ActiveFilter -eq "Default") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "Not Applied ($visibleCount)" } else { "Uygulanmamış Ayarlar ($visibleCount)" }
    } elseif ($sync.ActiveFilter -eq "Fav") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "★ Favorites ($visibleCount)" } else { "★ Favori Ayarlarım ($visibleCount)" }
    } elseif ($sync.ActiveFilter -eq "Applied") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "Active Tweaks ($visibleCount)" } else { "Aktif Ayarlar ($visibleCount)" }
    } elseif ($sync.ActiveFilter -eq "Partial") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "Partial Tweaks ($visibleCount)" } else { "Kısmi Ayarlar ($visibleCount)" }
    } elseif ($sync.ActiveFilter -eq "FPS") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "Impact: FPS & Latency ($visibleCount)" } else { "Etki: FPS & Gecikme ($visibleCount)" }
    } elseif ($sync.ActiveFilter -eq "RAM") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "Impact: RAM & Background ($visibleCount)" } else { "Etki: RAM & Bellek ($visibleCount)" }
    } elseif ($sync.ActiveFilter -eq "Disk") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "Impact: Disk & Storage ($visibleCount)" } else { "Etki: Disk & Depolama ($visibleCount)" }
    } elseif ($sync.ActiveFilter -eq "Priv") {
        $sync.ActiveCategoryTitle.Text = if ($isEn) { "Impact: Privacy & Telemetry ($visibleCount)" } else { "Etki: Gizlilik & Telemetri ($visibleCount)" }
    } else {
        $sync.ActiveCategoryTitle.Text = $sync.ActiveCategory
    }

    $sync.EmptyStateText.Visibility = if ($visibleCount -eq 0) {
        [System.Windows.Visibility]::Visible
    } else {
        [System.Windows.Visibility]::Collapsed
    }

    Update-CategoryToggleLabel
    if (-not $KeepScroll) { $sync.MainScroll.ScrollToTop() }
    } finally {
        $sync.InVisibilityUpdate = $false
    }
}

function Set-ActiveFilterVisual([string]$FilterName) {
    $sync.ActiveFilter = $FilterName
    $fMap = @{
        "All"      = $sync.FilterAllBtn
        "Selected" = $sync.FilterSelectedBtn
        "Default"  = $sync.FilterDefaultBtn
        "Fav"      = $sync.FilterFavBtn
        "Applied"  = $sync.FilterAppliedBtn
        "Partial"  = $sync.FilterPartialBtn
        "FPS"      = $sync.FilterFpsBtn
        "RAM"      = $sync.FilterRamBtn
        "Disk"     = $sync.FilterDiskBtn
        "Priv"     = $sync.FilterPrivBtn
    }
    $isLight  = ($sync.CurrentTheme -eq "Light")
    $activeBg = if ($isLight) { "#DDE3EA" } else { "#2C2C2C" }
    $activeFg = if ($isLight) { "#111827" } else { "#FFFFFF" }
    $idleFg   = if ($isLight) { "#4B5563" } else { "#B8B8B8" }
    $favIdle  = if ($isLight) { "#B45309" } else { "#FBBF24" }
    $appIdle  = if ($isLight) { "#15803D" } else { "#4ADE80" }
    $parIdle  = if ($isLight) { "#B45309" } else { "#FBBF24" }
    foreach ($k in $fMap.Keys) {
        if (-not $fMap[$k]) { continue }
        if ($k -eq $FilterName) {
            $fMap[$k].Background = $brushConv.ConvertFromString($activeBg)
            $fMap[$k].Foreground = $brushConv.ConvertFromString($activeFg)
        } else {
            $fMap[$k].Background = [System.Windows.Media.Brushes]::Transparent
            $fgHex = switch ($k) {
                "Fav"     { $favIdle }
                "Applied" { $appIdle }
                "Partial" { $parIdle }
                default   { $idleFg }
            }
            $fMap[$k].Foreground = $brushConv.ConvertFromString($fgHex)
        }
    }
    Update-TweakVisibility
}

function Select-Category([string]$TabName) {
    $sync.ActiveCategory = $TabName
    if (-not [string]::IsNullOrEmpty($sync.SearchBox.Text)) {
        $sync.SearchBox.Text = ""
    }
    if ($sync.ActiveFilter -ne "All") {
        Set-ActiveFilterVisual "All"
    }

    $pal = $sync.ThemePal
    foreach ($k in $sync.CategoryButtons.Keys) {
        $item = $sync.CategoryButtons[$k]
        if ($k -eq $TabName) {
            $item.Container.Background = $brushConv.ConvertFromString($pal.NavAct)
            $item.Indicator.Visibility = [System.Windows.Visibility]::Visible
            $item.Label.Foreground     = $brushConv.ConvertFromString($pal.Text)
            $item.Label.FontWeight     = "SemiBold"
        } else {
            $item.Container.Background = [System.Windows.Media.Brushes]::Transparent
            $item.Indicator.Visibility = [System.Windows.Visibility]::Collapsed
            $item.Label.Foreground     = $brushConv.ConvertFromString($pal.Sub)
            $item.Label.FontWeight     = "Normal"
        }
    }
    Update-TweakVisibility
}

function Show-TweakDetailsDialog($TweakObj) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("Modül: $($TweakObj.name)")
    [void]$sb.AppendLine("ID: $($TweakObj.id)  |  Kategori: $($TweakObj.tab)  |  Seviye: $($TweakObj.tier)")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine($TweakObj.description)
    if ($TweakObj.registry -and $TweakObj.registry.Count -gt 0) {
        [void]$sb.AppendLine("`n--- Registry ($($TweakObj.registry.Count)) ---")
        foreach ($r in $TweakObj.registry) { [void]$sb.AppendLine("$($r.path)\$($r.name) = $($r.applyValue) (Geri Al: $($r.undoValue))") }
    }
    if ($TweakObj.services -and $TweakObj.services.Count -gt 0) {
        [void]$sb.AppendLine("`n--- Servisler ($($TweakObj.services.Count)) ---")
        foreach ($s in $TweakObj.services) {
            $ap = if ($s.applyStartupType) { $s.applyStartupType } else { $s.applyStartup }
            $un = if ($s.undoStartupType) { $s.undoStartupType } else { $s.undoStartup }
            [void]$sb.AppendLine("$($s.name): $ap (Geri Al: $un)")
        }
    }
    if ($TweakObj.scheduledTasks -and $TweakObj.scheduledTasks.Count -gt 0) {
        [void]$sb.AppendLine("`n--- Zamanlanmış Görevler ($($TweakObj.scheduledTasks.Count)) ---")
        foreach ($t in $TweakObj.scheduledTasks) { [void]$sb.AppendLine("$($t.taskPath)$($t.taskName)") }
    }
    if ($TweakObj.appx -and $TweakObj.appx.Count -gt 0) {
        [void]$sb.AppendLine("`n--- AppX Paketleri ---")
        [void]$sb.AppendLine(($TweakObj.appx -join ", "))
    }
    if ($TweakObj.commands -and $TweakObj.commands.Count -gt 0) {
        [void]$sb.AppendLine("`n--- Komutlar ---")
        foreach ($c in $TweakObj.commands) { [void]$sb.AppendLine($c.apply) }
    }
    if ($TweakObj.psCommands -and $TweakObj.psCommands.Count -gt 0) {
        [void]$sb.AppendLine("`n--- PowerShell Modülü ---")
        foreach ($p in $TweakObj.psCommands) { [void]$sb.AppendLine($p.apply) }
    }
    [System.Windows.MessageBox]::Show($sb.ToString(), "WinLab — Teknik Detay", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
}

function Select-AndFocusTweak {
    param([Parameter(Mandatory)][string]$TweakId)
    if (-not $sync.TweakRows.ContainsKey($TweakId)) { return }
    $row = $sync.TweakRows[$TweakId]
    if (-not [string]::IsNullOrEmpty($sync.SearchBox.Text)) {
        $sync.SearchBox.Text = ""
    }
    if ($sync.ActiveFilter -ne "All") {
        Set-ActiveFilterVisual "All"
    }
    Select-Category $row.Tab
    $sync.MainScroll.UpdateLayout()
    try { $row.Border.BringIntoView() } catch { }

    $hlBorder = $row.Border
    $hlBorder.BorderBrush     = $brushConv.ConvertFromString($sync.AccentHex)
    $hlBorder.BorderThickness = New-Object System.Windows.Thickness(2)

    $hlTimer = New-Object System.Windows.Threading.DispatcherTimer
    $hlTimer.Interval = [TimeSpan]::FromMilliseconds(1500)
    $hlTimer.Add_Tick({
        $hlTimer.Stop()
        try {
            $hlBorder.BorderBrush     = $brushConv.ConvertFromString($sync.RowBorderBg)
            $hlBorder.BorderThickness = New-Object System.Windows.Thickness(1)
        } catch { }
    }.GetNewClosure())
    $hlTimer.Start()
}

function Ensure-CategoryNavItem {
    param([Parameter(Mandatory)][string]$TabName)
    if ($sync.CategoryButtons.ContainsKey($TabName)) { return }

    $pal = $sync.ThemePal
    $navBorder = New-Object System.Windows.Controls.Border
    $navBorder.CornerRadius = New-Object System.Windows.CornerRadius(6)
    $navBorder.Background   = [System.Windows.Media.Brushes]::Transparent
    $navBorder.Margin       = New-Object System.Windows.Thickness(0, 0, 0, 2)
    $navBorder.Padding      = New-Object System.Windows.Thickness(0, 7, 10, 7)
    $navBorder.Cursor       = [System.Windows.Input.Cursors]::Hand

    $navGrid = New-Object System.Windows.Controls.Grid
    $cInd = New-Object System.Windows.Controls.ColumnDefinition; $cInd.Width = New-Object System.Windows.GridLength(12)
    $cLbl = New-Object System.Windows.Controls.ColumnDefinition; $cLbl.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
    $cCnt = New-Object System.Windows.Controls.ColumnDefinition; $cCnt.Width = [System.Windows.GridLength]::Auto
    [void]$navGrid.ColumnDefinitions.Add($cInd)
    [void]$navGrid.ColumnDefinitions.Add($cLbl)
    [void]$navGrid.ColumnDefinitions.Add($cCnt)

    $indicator = New-Object System.Windows.Controls.Border
    $indicator.Width               = 3
    $indicator.Height              = 15
    $indicator.CornerRadius        = New-Object System.Windows.CornerRadius(2)
    $indicator.Background          = $brushConv.ConvertFromString($sync.AccentHex)
    $indicator.HorizontalAlignment = "Left"
    $indicator.VerticalAlignment   = "Center"
    $indicator.Visibility          = [System.Windows.Visibility]::Collapsed
    [System.Windows.Controls.Grid]::SetColumn($indicator, 0)
    [void]$navGrid.Children.Add($indicator)

    $navLbl = New-Object System.Windows.Controls.TextBlock
    $navLbl.Text              = $TabName
    $navLbl.FontSize          = 12.5
    $navLbl.Foreground        = $brushConv.ConvertFromString($pal.Sub)
    $navLbl.VerticalAlignment = "Center"
    [System.Windows.Controls.Grid]::SetColumn($navLbl, 1)
    [void]$navGrid.Children.Add($navLbl)

    $navCnt = New-Object System.Windows.Controls.TextBlock
    $navCnt.Text              = "0"
    $navCnt.FontSize          = 11
    $navCnt.Foreground        = $brushConv.ConvertFromString("#6E6E6E")
    $navCnt.VerticalAlignment = "Center"
    [System.Windows.Controls.Grid]::SetColumn($navCnt, 2)
    [void]$navGrid.Children.Add($navCnt)

    $navBorder.Child = $navGrid

    $capturedTab = $TabName
    $navBorder.Add_MouseLeftButtonUp({ Select-Category $capturedTab }.GetNewClosure())
    $navBorder.Add_MouseEnter({
        if ($sync.ActiveCategory -ne $capturedTab) {
            $sync.CategoryButtons[$capturedTab].Container.Background = $brushConv.ConvertFromString($sync.NavHoverBg)
        }
    }.GetNewClosure())
    $navBorder.Add_MouseLeave({
        if ($sync.ActiveCategory -ne $capturedTab) {
            $sync.CategoryButtons[$capturedTab].Container.Background = [System.Windows.Media.Brushes]::Transparent
        }
    }.GetNewClosure())

    [void]$sync.CategoryNavPanel.Children.Add($navBorder)
    $sync.CategoryButtons[$TabName] = @{ Container = $navBorder; Indicator = $indicator; Label = $navLbl; CountLabel = $navCnt }
}

function Add-TweakRowUI {
    param([Parameter(Mandatory)]$Tweak)
    if ($null -eq $Tweak -or [string]::IsNullOrWhiteSpace("$($Tweak.id)")) { return }
    $twKey = [string]$Tweak.id
    if ($sync.TweakRows.ContainsKey($twKey)) { return }

    $tabName = if ($Tweak.tab) { [string]$Tweak.tab } else { "Özel Ayarlar" }
    Ensure-CategoryNavItem -TabName $tabName

    $pal = $sync.ThemePal
    $row = New-Object System.Windows.Controls.Border
    $row.Background      = $brushConv.ConvertFromString($sync.RowNormalBg)
    $row.CornerRadius    = New-Object System.Windows.CornerRadius(6)
    $row.Padding         = New-Object System.Windows.Thickness(14, 11, 14, 11)
    $row.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 6)
    $row.BorderBrush     = $brushConv.ConvertFromString($sync.RowBorderBg)
    $row.BorderThickness = New-Object System.Windows.Thickness(1)
    $row.ToolTip         = "Sağ tık: Teknik detayları incele veya tek başına uygula / geri al"

    $capturedRow   = $row
    $capturedTweak = $Tweak
    $row.Add_MouseEnter({ $capturedRow.Background = $brushConv.ConvertFromString($sync.RowHoverBg) }.GetNewClosure())
    $row.Add_MouseLeave({ $capturedRow.Background = $brushConv.ConvertFromString($sync.RowNormalBg) }.GetNewClosure())

    $ctx = New-Object System.Windows.Controls.ContextMenu
    $miInfo = New-Object System.Windows.Controls.MenuItem; $miInfo.Header = "Teknik Detayları İncele (Registry / Komut)"
    $miInfo.Add_Click({ Show-TweakDetailsDialog $capturedTweak }.GetNewClosure())
    $miApply = New-Object System.Windows.Controls.MenuItem; $miApply.Header = "Sadece Bunu Uygula"
    $miApply.Add_Click({ Start-DebloatWorker -Mode "Apply" -SingleTweak $capturedTweak }.GetNewClosure())
    $miUndo = New-Object System.Windows.Controls.MenuItem; $miUndo.Header = "Sadece Bunu Geri Al"
    $miUndo.Add_Click({ Start-DebloatWorker -Mode "Undo" -SingleTweak $capturedTweak }.GetNewClosure())
    [void]$ctx.Items.Add($miInfo)
    [void]$ctx.Items.Add((New-Object System.Windows.Controls.Separator))
    [void]$ctx.Items.Add($miApply)
    [void]$ctx.Items.Add($miUndo)
    $row.ContextMenu = $ctx

    $grid = New-Object System.Windows.Controls.Grid
    $col1 = New-Object System.Windows.Controls.ColumnDefinition; $col1.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
    $col2 = New-Object System.Windows.Controls.ColumnDefinition; $col2.Width = [System.Windows.GridLength]::Auto
    [void]$grid.ColumnDefinitions.Add($col1)
    [void]$grid.ColumnDefinitions.Add($col2)

    $textStack = New-Object System.Windows.Controls.StackPanel
    $textStack.Margin = New-Object System.Windows.Thickness(0, 0, 14, 0)

    $titleTxt = New-Object System.Windows.Controls.TextBlock
    $titleTxt.Text         = $Tweak.name
    $titleTxt.Foreground   = $brushConv.ConvertFromString($pal.Text)
    $titleTxt.FontSize     = 13
    $titleTxt.FontWeight   = "Medium"
    $titleTxt.TextWrapping = "Wrap"
    $titleTxt.LineHeight   = 19

    $descTxt = New-Object System.Windows.Controls.TextBlock
    $descTxt.Text         = $Tweak.description
    $descTxt.Foreground   = $brushConv.ConvertFromString($pal.Sub)
    $descTxt.FontSize     = 11.5
    $descTxt.TextWrapping = "Wrap"
    $descTxt.LineHeight   = 16.5
    $descTxt.Margin       = New-Object System.Windows.Thickness(0, 3, 0, 0)

    [void]$textStack.Children.Add($titleTxt)
    [void]$textStack.Children.Add($descTxt)

    # Donanım & Stabilite Uyarı Etiketi (SSD, Laptop, Masaüstü, Eski Sistem, Stabilite)
    $warnText = ""
    $warnFg   = "#FBBF24"
    $warnBg   = "#2B2212"
    $warnBd   = "#54401C"
    $twId     = "$($Tweak.id)"

    if ($twId -match 'vbs|hvci|spectre|meltdown') {
        $warnText = "⚠ Stabilite / Güvenlik: Çekirdek korumasını kapatır; bazı anti-cheat sistemleri (Vanguard/FaceIT) veya Windows güvenliği etkilenebilir."
        $warnFg = "#F87171"; $warnBg = "#2D1717"; $warnBd = "#5A2626"
    } elseif ($twId -match 'smartscreen|defender') {
        $warnText = "⚠ Güvenlik Uyarısı: Kötü amaçlı dosya ve bulut korumasını azaltır; yalnızca ne indirdiğini bilen kullanıcılar açmalıdır."
        $warnFg = "#F87171"; $warnBg = "#2D1717"; $warnBd = "#5A2626"
    } elseif ($twId -match 'bcd|hpet|dynamictick|tscsync|paging-executive|largesystemcache|csrss|kernel|tdr-delay') {
        $warnText = "⚠ Stabilite Uyarısı: Çekirdek zamanlayıcı/bellek ayarına dokunur; nadir donanımlarda takılma veya kararsızlık yapabilir."
        $warnFg = "#F87171"; $warnBg = "#2D1717"; $warnBd = "#5A2626"
    } elseif ($twId -match 'edge-full-uninstall') {
        $warnText = "⚠ Stabilite / Uygulama: Microsoft Edge'i sistemden kaldırır (WebView2 korunur); Edge kullanıyorsanız seçmeyin."
        $warnFg = "#F87171"; $warnBg = "#2D1717"; $warnBd = "#5A2626"
    } elseif ($twId -match 'wsearch') {
        $warnText = "⚠ Stabilite / Kullanım: Windows dosya aramasını kapatır; Başlat veya Gezgin aramasını sık kullanıyorsanız seçmeyin."
        $warnFg = "#F87171"; $warnBg = "#2D1717"; $warnBd = "#5A2626"
    } elseif ($twId -match 'idle-disable|cstates|min-cpu-100|ultimate-power|turbo-boost|perfepp|core-parking|tstates|power-throttling|wifi-max|pcie-aspm|usb-suspend|modern-standby|hdd-sleep') {
        $warnText = "⚠ Laptop Uyarısı: Güç tasarrufu ve uyku modlarını kapatır; laptopta pil ömrünü ciddi azaltır ve ısınmayı artırır (Masaüstü için uygundur)."
        $warnFg = "#FBBF24"; $warnBg = "#2B2212"; $warnBd = "#54401C"
    } elseif ($twId -match 'hiber|fast-startup|fastboot') {
        $warnText = "⚠ Laptop & Masaüstü: Hazırda bekletme/Hızlı başlatma davranışını değiştirir; laptop kapağı kapatınca pilde uykuyu etkileyebilir."
        $warnFg = "#FBBF24"; $warnBg = "#2B2212"; $warnBd = "#54401C"
    } elseif ($twId -match 'sysmain|superfetch|prefetch|trim|ntfs|reserved-storage|compactos|indexing|ndu') {
        $warnText = "ℹ SSD & Modern Sistem: NVMe/SSD disklerde hız ve ömür için etkilidir; eski mekanik HDD kullanıyorsanız açılış ve program yüklemesi yavaşlayabilir."
        $warnFg = "#38BDF8"; $warnBg = "#132430"; $warnBd = "#22485E"
    } elseif ($twId -match 'hybrid|pcore|ecore|hetero') {
        $warnText = "ℹ Modern Sistem: 12. nesil+ Intel veya hibrit çekirdekli modern işlemciler içindir; eski nesil işlemcilerde fark yaratmaz."
        $warnFg = "#38BDF8"; $warnBg = "#132430"; $warnBd = "#22485E"
    } elseif ($twId -match 'hags|mpo|vrr|flip-model|overlay|preemption|msi-mode|ulps|shader|dpst|large-pages|powermizer|pstate') {
        $warnText = "⚠ Eski Sistem / GPU: Modern ekran kartları (RTX/GTX 16xx, RX 5000+) içindir; eski GPU veya sürücülerde ekran titremesi/çökme yapabilir."
        $warnFg = "#FB923C"; $warnBg = "#2C1E12"; $warnBd = "#593A1E"
    } elseif ($twId -match 'memory-compression|svchost') {
        $warnText = "⚠ Eski Sistem / Düşük RAM: 16 GB+ RAM'li modern PC'ler içindir; 8 GB veya altı RAM'li eski sistemlerde bellek dolmasına yol açabilir."
        $warnFg = "#FB923C"; $warnBg = "#2C1E12"; $warnBd = "#593A1E"
    } elseif ($twId -match 'print|spooler|fax|xps') {
        $warnText = "ℹ Masaüstü / Ofis: Yazıcı, tarayıcı veya PDF'e Yazdır kullanıyorsanız seçmeyin; yazdırma servisleri kapanır."
        $warnFg = "#C084FC"; $warnBg = "#251830"; $warnBd = "#4A2D61"
    } elseif ($twId -match 'bluetooth') {
        $warnText = "ℹ Donanım Uyarısı: Bluetooth kulaklık, mouse, klavye veya oyun kolu kullanıyorsanız bunu seçmeyin."
        $warnFg = "#C084FC"; $warnBg = "#251830"; $warnBd = "#4A2D61"
    } elseif ($twId -match 'biometric|hello|sensor') {
        $warnText = "ℹ Masaüstü / Laptop: Masaüstünde güvenlidir; laptopta parmak izi veya yüz tanıma (Windows Hello) kullanıyorsanız seçmeyin."
        $warnFg = "#C084FC"; $warnBg = "#251830"; $warnBd = "#4A2D61"
    } elseif ($twId -match 'xbox|gamebar|onedrive|phone-link|yourphone|hyperv|rdp|remote-desktop') {
        $warnText = "ℹ Kullanım Uyarısı: İlgili Microsoft/Xbox/OneDrive/Uzak Masaüstü özelliğini aktif kullanıyorsanız bunu seçmeyin."
        $warnFg = "#C084FC"; $warnBg = "#251830"; $warnBd = "#4A2D61"
    } elseif ($Tweak.tier -eq "Ultra") {
        $warnText = "⚠ Stabilite / İleri Düzey: Derin sistem değişikliği içerir; uygulamadan önce geri yükleme noktası açık tutulmalıdır."
        $warnFg = "#F87171"; $warnBg = "#2D1717"; $warnBd = "#5A2626"
    }

    if ($warnText) {
        $wBorder = New-Object System.Windows.Controls.Border
        $wBorder.Background      = $brushConv.ConvertFromString($warnBg)
        $wBorder.BorderBrush     = $brushConv.ConvertFromString($warnBd)
        $wBorder.BorderThickness = New-Object System.Windows.Thickness(1)
        $wBorder.CornerRadius    = New-Object System.Windows.CornerRadius(4)
        $wBorder.Padding         = New-Object System.Windows.Thickness(8, 4, 8, 4)
        $wBorder.Margin          = New-Object System.Windows.Thickness(0, 6, 0, 0)

        $wTxt = New-Object System.Windows.Controls.TextBlock
        $wTxt.Text         = $warnText
        $wTxt.Foreground   = $brushConv.ConvertFromString($warnFg)
        $wTxt.FontSize     = 11
        $wTxt.TextWrapping = "Wrap"
        $wTxt.LineHeight   = 15.5
        $wBorder.Child     = $wTxt
        [void]$textStack.Children.Add($wBorder)
    }

    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.IsChecked                  = $false
    $cb.HorizontalAlignment        = "Stretch"
    $cb.HorizontalContentAlignment = "Stretch"
    $cb.Content = $textStack
    $cb.Tag     = $Tweak.tier
    $cb.Add_Checked({ Update-SelectedCount })
    $cb.Add_Unchecked({ Update-SelectedCount })
    [System.Windows.Controls.Grid]::SetColumn($cb, 0)
    [void]$grid.Children.Add($cb)

    $rightPanel = New-Object System.Windows.Controls.StackPanel
    $rightPanel.Orientation       = "Horizontal"
    $rightPanel.VerticalAlignment = "Center"

    # Durum Rozeti (Scan/Apply sonrası açılır)
    $stBorder = New-Object System.Windows.Controls.Border
    $stBorder.CornerRadius = New-Object System.Windows.CornerRadius(4)
    $stBorder.Background   = $brushConv.ConvertFromString("#2A2A2A")
    $stBorder.Padding      = New-Object System.Windows.Thickness(7, 2, 7, 2)
    $stBorder.Margin       = New-Object System.Windows.Thickness(0, 0, 6, 0)
    $stBorder.Visibility   = [System.Windows.Visibility]::Collapsed

    $stTxt = New-Object System.Windows.Controls.TextBlock
    $stTxt.Text       = "Varsayılan"
    $stTxt.FontSize   = 10.5
    $stTxt.FontWeight = "Medium"
    $stTxt.Foreground = $brushConv.ConvertFromString("#9E9E9E")
    $stBorder.Child   = $stTxt
    [void]$rightPanel.Children.Add($stBorder)

    # Risk & Geri Alınabilirlik Rozeti (Yeşil / Sarı / Kırmızı)
    $riskInfo = Get-TweakRiskInfo -Tweak $Tweak -ThemeName $sync.CurrentTheme
    $riskBorder = New-Object System.Windows.Controls.Border
    $riskBorder.CornerRadius    = New-Object System.Windows.CornerRadius(4)
    $riskBorder.Background      = $brushConv.ConvertFromString($riskInfo.Bg)
    $riskBorder.BorderBrush     = $brushConv.ConvertFromString($riskInfo.Bd)
    $riskBorder.BorderThickness = New-Object System.Windows.Thickness(1)
    $riskBorder.Padding         = New-Object System.Windows.Thickness(6, 2, 6, 2)
    $riskBorder.Margin          = New-Object System.Windows.Thickness(0, 0, 6, 0)
    $riskBorder.ToolTip         = if ($sync.CurrentLang -eq "EN") { $riskInfo.TooltipEN } else { $riskInfo.TooltipTR }

    $riskTxt = New-Object System.Windows.Controls.TextBlock
    $riskTxt.Text       = if ($sync.CurrentLang -eq "EN") { $riskInfo.LabelEN } else { $riskInfo.LabelTR }
    $riskTxt.FontSize   = 10
    $riskTxt.FontWeight = "SemiBold"
    $riskTxt.Foreground = $brushConv.ConvertFromString($riskInfo.Fg)
    $riskBorder.Child   = $riskTxt
    [void]$rightPanel.Children.Add($riskBorder)

    $isFavInit = $sync.Favorites.Contains($twKey)
    $favBtn = New-Object System.Windows.Controls.Button
    $favBtn.Content         = if ($isFavInit) { "★" } else { "☆" }
    $favBtn.FontSize        = 13.5
    $favBtn.Background      = [System.Windows.Media.Brushes]::Transparent
    $favBtn.BorderThickness = New-Object System.Windows.Thickness(0)
    $favBtn.Foreground      = if ($isFavInit) { $brushConv.ConvertFromString("#FBBF24") } else { $brushConv.ConvertFromString("#5C5C5C") }
    $favBtn.Cursor          = [System.Windows.Input.Cursors]::Hand
    $favBtn.Padding         = New-Object System.Windows.Thickness(4, 0, 6, 0)
    $favBtn.Margin          = New-Object System.Windows.Thickness(0, 0, 4, 0)
    $favBtn.ToolTip         = "Favorilere ekle / çıkar"
    $capturedFavId  = $twKey
    $capturedFavBtn = $favBtn
    $favBtn.Add_Click({
        if ($sync.Favorites.Contains($capturedFavId)) {
            [void]$sync.Favorites.Remove($capturedFavId)
            $capturedFavBtn.Content = "☆"
            $capturedFavBtn.Foreground = $brushConv.ConvertFromString("#5C5C5C")
        } else {
            [void]$sync.Favorites.Add($capturedFavId)
            $capturedFavBtn.Content = "★"
            $capturedFavBtn.Foreground = $brushConv.ConvertFromString("#FBBF24")
        }
        Save-FavoritesList
        if ($sync.ActiveFilter -eq "Fav") { Update-TweakVisibility }
    }.GetNewClosure())
    [void]$rightPanel.Children.Add($favBtn)

    $tierWrap = New-Object System.Windows.Controls.StackPanel
    $tierWrap.Orientation       = "Horizontal"
    $tierWrap.VerticalAlignment = "Center"
    $tierWrap.MinWidth          = 56

    $dotColor = if ($tierColors.ContainsKey($Tweak.tier)) { $tierColors[$Tweak.tier] } else { "#9CA3AF" }
    $dot = New-Object System.Windows.Shapes.Ellipse
    $dot.Width             = 6
    $dot.Height            = 6
    $dot.Fill              = $brushConv.ConvertFromString($dotColor)
    $dot.Margin            = New-Object System.Windows.Thickness(0, 0, 6, 0)
    $dot.VerticalAlignment = "Center"

    $tierLbl = New-Object System.Windows.Controls.TextBlock
    $tierLbl.Text              = $Tweak.tier
    $tierLbl.FontSize          = 11
    $tierLbl.Foreground        = $brushConv.ConvertFromString("#8C8C8C")
    $tierLbl.VerticalAlignment = "Center"

    [void]$tierWrap.Children.Add($dot)
    [void]$tierWrap.Children.Add($tierLbl)
    [void]$rightPanel.Children.Add($tierWrap)

    [System.Windows.Controls.Grid]::SetColumn($rightPanel, 1)
    [void]$grid.Children.Add($rightPanel)

    $row.Child = $grid
    [void]$sync.TweakListPanel.Children.Add($row)

    $impactTags = Get-TweakImpactTags $Tweak
    $isCustomFlag = ($Tweak.PSObject.Properties.Name -contains "isCustom") -and [bool]$Tweak.isCustom
    $sync.TweakCheckboxes[$twKey] = $cb
    $sync.StatusBadges[$twKey]    = @{ Border = $stBorder; Text = $stTxt }
    $sync.TweakRows[$twKey]       = @{
        Id         = $twKey
        TweakObj   = $Tweak
        Border     = $row
        CheckBox   = $cb
        TitleTxt   = $titleTxt
        DescTxt    = $descTxt
        RiskBorder = $riskBorder
        RiskText   = $riskTxt
        RiskLevel  = $riskInfo.Level
        RiskInfo   = $riskInfo
        IsCustom   = $isCustomFlag
        Tab        = $tabName
        Status     = ""
        ImpactTags = $impactTags
        SearchText = "$($Tweak.name) $($Tweak.description) $warnText $($Tweak.tier) $tabName $($riskInfo.LabelTR) $($riskInfo.LabelEN) $($impactTags -join ' ')".ToLower()
    }
}

function Sync-CustomTweaksToUI {
    $freshCustom = @(Get-CustomTweaksList)
    $sync.configs.tweaks = @($sync.BuiltInTweaks) + @($freshCustom)

    # Eski özel ayar satırlarını temizle (seçili olanların durumunu koru)
    $prevChecked = @{}
    $oldCustomIds = @($sync.TweakRows.Keys | Where-Object { $sync.TweakRows[$_].IsCustom })
    foreach ($oid in $oldCustomIds) {
        $oldRow = $sync.TweakRows[$oid]
        $prevChecked[$oid] = [bool]$oldRow.CheckBox.IsChecked
        try { $sync.TweakListPanel.Children.Remove($oldRow.Border) } catch { }
        $sync.TweakRows.Remove($oid)
        $sync.TweakCheckboxes.Remove($oid)
        $sync.StatusBadges.Remove($oid)
    }

    # Güncel özel ayarları yeniden ekle
    foreach ($ct in $freshCustom) {
        Add-TweakRowUI -Tweak $ct
        if ($prevChecked.ContainsKey([string]$ct.id) -and $prevChecked[[string]$ct.id]) {
            $sync.TweakCheckboxes[[string]$ct.id].IsChecked = $true
        }
    }

    # "Özel Ayarlar" sekmesi tamamen boşaldıysa kenar çubuğundan kaldır
    if ($sync.CategoryButtons.ContainsKey("Özel Ayarlar")) {
        $hasAnyInCustomTab = $false
        foreach ($r in $sync.TweakRows.Values) {
            if ($r.Tab -eq "Özel Ayarlar") { $hasAnyInCustomTab = $true; break }
        }
        if (-not $hasAnyInCustomTab) {
            try { $sync.CategoryNavPanel.Children.Remove($sync.CategoryButtons["Özel Ayarlar"].Container) } catch { }
            $sync.CategoryButtons.Remove("Özel Ayarlar")
            if ($sync.ActiveCategory -eq "Özel Ayarlar") { Select-Category "Gizlilik" }
        }
    }

    Update-SelectedCount
    Update-TweakVisibility -KeepScroll
}

$tabOrder = @("Gizlilik", "GPU", "Oyun & Ses", "Güç & İşlemci", "Performans", "Disk & Bellek", "Tarayıcılar", "Uygulamalar", "Servisler", "Sistem & Güvenlik", "Arayüz", "Ağ & Güncelleme", "Görevler", "Bakım", "Özel Ayarlar")

foreach ($tabName in $tabOrder) {
    $tabTweaks = @($sync.configs.tweaks | Where-Object { $_.tab -eq $tabName } | Sort-Object { if ($tierOrder.ContainsKey($_.tier)) { $tierOrder[$_.tier] } else { 50 } })
    if ($tabTweaks.Count -eq 0) { continue }
    Ensure-CategoryNavItem -TabName $tabName
    foreach ($tweak in $tabTweaks) {
        Add-TweakRowUI -Tweak $tweak
    }
}
# Herhangi bir yeni özel kategori adı varsa onu da ekle
foreach ($tweak in @($sync.configs.tweaks)) {
    if (-not $sync.TweakRows.ContainsKey([string]$tweak.id)) {
        Add-TweakRowUI -Tweak $tweak
    }
}

$sync.SearchBox.Add_TextChanged({
    $empty = [string]::IsNullOrEmpty($sync.SearchBox.Text)
    $sync.SearchPlaceholder.Visibility = if ($empty) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
    $sync.ClearSearchBtn.Visibility    = if ($empty) { [System.Windows.Visibility]::Collapsed } else { [System.Windows.Visibility]::Visible }
    Update-TweakVisibility
})

$sync.ClearSearchBtn.Add_Click({
    $sync.SearchBox.Text = ""
    $sync.SearchBox.Focus()
})

$sync.ToggleCategoryBtn.Add_Click({
    $visRows = @($sync.TweakRows.Values | Where-Object { $_.Border.Visibility -eq [System.Windows.Visibility]::Visible })
    $allChecked = (@($visRows | Where-Object { $_.CheckBox.IsChecked }).Count -eq $visRows.Count)
    $targetState = -not $allChecked
    $sync.SuppressCountUpdate = $true
    try {
        foreach ($r in $visRows) { $r.CheckBox.IsChecked = $targetState }
    } finally {
        $sync.SuppressCountUpdate = $false
    }
    Update-SelectedCount
})

$sync.FilterAllBtn.Add_Click({ Set-ActiveFilterVisual "All" })
$sync.FilterSelectedBtn.Add_Click({ Set-ActiveFilterVisual "Selected" })
$sync.FilterDefaultBtn.Add_Click({ Set-ActiveFilterVisual "Default" })
$sync.FilterFavBtn.Add_Click({ Set-ActiveFilterVisual "Fav" })
if ($sync.FilterAppliedBtn) { $sync.FilterAppliedBtn.Add_Click({ Set-ActiveFilterVisual "Applied" }) }
if ($sync.FilterPartialBtn) { $sync.FilterPartialBtn.Add_Click({ Set-ActiveFilterVisual "Partial" }) }
$sync.FilterFpsBtn.Add_Click({ Set-ActiveFilterVisual "FPS" })
$sync.FilterRamBtn.Add_Click({ Set-ActiveFilterVisual "RAM" })
$sync.FilterDiskBtn.Add_Click({ Set-ActiveFilterVisual "Disk" })
$sync.FilterPrivBtn.Add_Click({ Set-ActiveFilterVisual "Priv" })

function Apply-AppTheme([string]$ThemeName) {
    $sync.CurrentTheme = $ThemeName
    $accent = "#60CDFF"
    if ($ThemeName -eq "Accent") {
        try {
            $dwm = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "AccentColor" -ErrorAction SilentlyContinue
            if ($dwm -and $dwm.AccentColor) {
                $abgr = [uint32]$dwm.AccentColor
                $r = $abgr -band 0xFF
                $g = ($abgr -shr 8) -band 0xFF
                $b = ($abgr -shr 16) -band 0xFF
                $accent = ("#{0:X2}{1:X2}{2:X2}" -f $r, $g, $b)
            }
        } catch {}
    }
    $sync.AccentHex = $accent

    $pal = switch ($ThemeName) {
        "AMOLED" { @{ WinBg="#000000"; SideBg="#060606"; Border="#1A1A1A"; RowBg="#0E0E0E"; RowHover="#171717"; RowBd="#1E1E1E"; NavHover="#121212"; NavAct="#1A1A1A"; Text="#F5F5F5"; Sub="#9A9A9A"; BarBg="#080808"; PresetActBg="#222222"; LogFg="#CFCFCF"; LabelTR="Tema: AMOLED"; LabelEN="Theme: AMOLED" } }
        "Light"  { @{ WinBg="#F3F4F6"; SideBg="#EAECEF"; Border="#D1D5DB"; RowBg="#FFFFFF"; RowHover="#F8FAFC"; RowBd="#E5E7EB"; NavHover="#E2E6EC"; NavAct="#DCE3EC"; Text="#111827"; Sub="#4B5563"; BarBg="#FFFFFF"; PresetActBg="#DDE3EA"; LogFg="#1F2937"; LabelTR="Tema: Açık"; LabelEN="Theme: Light" } }
        "Accent" { @{ WinBg="#181818"; SideBg="#111111"; Border="#262626"; RowBg="#212121"; RowHover="#282828"; RowBd="#2E2E2E"; NavHover="#1D1D1D"; NavAct="#252525"; Text="#F5F5F5"; Sub="#9A9A9A"; BarBg="#121212"; PresetActBg="#2C2C2C"; LogFg="#CFCFCF"; LabelTR="Tema: Vurgu"; LabelEN="Theme: Accent" } }
        default  { @{ WinBg="#1C1C1C"; SideBg="#141414"; Border="#262626"; RowBg="#242424"; RowHover="#2A2A2A"; RowBd="#2E2E2E"; NavHover="#1E1E1E"; NavAct="#242424"; Text="#F3F3F3"; Sub="#9A9A9A"; BarBg="#141414"; PresetActBg="#2C2C2C"; LogFg="#CFCFCF"; LabelTR="Tema: Dark"; LabelEN="Theme: Dark" } }
    }
    $sync.ThemePal    = $pal
    $sync.RowNormalBg = $pal.RowBg
    $sync.RowHoverBg  = $pal.RowHover
    $sync.RowBorderBg = $pal.RowBd
    $sync.NavHoverBg  = $pal.NavHover
    $sync.NavActiveBg = $pal.NavAct

    $sync.Window.Background              = $brushConv.ConvertFromString($pal.WinBg)
    $sync.Window.Foreground              = $brushConv.ConvertFromString($pal.Text)
    $sync.SidebarBorder.Background       = $brushConv.ConvertFromString($pal.SideBg)
    $sync.SidebarBorder.BorderBrush      = $brushConv.ConvertFromString($pal.Border)
    $sync.TopHeaderBorder.BorderBrush    = $brushConv.ConvertFromString($pal.Border)
    $sync.FooterGrid.Background          = $brushConv.ConvertFromString($pal.SideBg)
    $sync.LogDrawer.Background           = $brushConv.ConvertFromString($pal.SideBg)
    $sync.LogBox.Foreground              = $brushConv.ConvertFromString($pal.LogFg)
    $sync.PresetBarBorder.Background     = $brushConv.ConvertFromString($pal.BarBg)
    $sync.FilterBarBorder.Background     = $brushConv.ConvertFromString($pal.BarBg)
    $sync.ImpactBarBorder.Background     = $brushConv.ConvertFromString($pal.BarBg)
    $sync.SearchBoxBorder.Background     = $brushConv.ConvertFromString($pal.BarBg)
    $sync.SearchBox.Foreground           = $brushConv.ConvertFromString($pal.Text)
    $sync.AppTitleText.Foreground        = $brushConv.ConvertFromString($pal.Text)
    $sync.ActiveCategoryTitle.Foreground = $brushConv.ConvertFromString($pal.Text)
    if ($sync.SystemInfoText)    { $sync.SystemInfoText.Foreground    = $brushConv.ConvertFromString($pal.Sub) }
    if ($sync.SelectedCountText) { $sync.SelectedCountText.Foreground = $brushConv.ConvertFromString($pal.Sub) }
    if ($sync.StatusLineText)    { $sync.StatusLineText.Foreground    = $brushConv.ConvertFromString($pal.Sub) }
    $sync.ThemeCycleBtn.Content          = if ($sync.CurrentLang -eq "EN") { $pal.LabelEN } else { $pal.LabelTR }
    $sync.WPFApplyTweaks.Background      = $brushConv.ConvertFromString($accent)
    $sync.ProgressBar.Foreground         = $brushConv.ConvertFromString($accent)

    foreach ($r in $sync.TweakRows.Values) {
        $r.Border.Background  = $brushConv.ConvertFromString($pal.RowBg)
        $r.Border.BorderBrush = $brushConv.ConvertFromString($pal.RowBd)
        $r.TitleTxt.Foreground = $brushConv.ConvertFromString($pal.Text)
        $r.DescTxt.Foreground  = $brushConv.ConvertFromString($pal.Sub)
        if ($r.RiskBorder -and $r.RiskText -and $r.RiskLevel) {
            $rp = Get-TweakRiskPalette -Level $r.RiskLevel -ThemeName $ThemeName
            $r.RiskBorder.Background  = $brushConv.ConvertFromString($rp.Bg)
            $r.RiskBorder.BorderBrush = $brushConv.ConvertFromString($rp.Bd)
            $r.RiskText.Foreground    = $brushConv.ConvertFromString($rp.Fg)
        }
    }
    if ($sync.HwAdvisorCard) {
        $isL = ($ThemeName -eq "Light")
        $sync.HwAdvisorCard.Background  = $brushConv.ConvertFromString($(if ($isL) { "#EFF6FF" } else { "#182229" }))
        $sync.HwAdvisorCard.BorderBrush = $brushConv.ConvertFromString($(if ($isL) { "#BFDBFE" } else { "#264556" }))
        if ($sync.HwAdvisorTitle)    { $sync.HwAdvisorTitle.Foreground    = $brushConv.ConvertFromString($pal.Text) }
        if ($sync.HwAdvisorSubtitle) { $sync.HwAdvisorSubtitle.Foreground = $brushConv.ConvertFromString($(if ($isL) { "#1E40AF" } else { "#9FB8C7" })) }
        if ($sync.HwDetailBox) {
            $sync.HwDetailBox.Background  = $brushConv.ConvertFromString($(if ($isL) { "#FFFFFF" } else { "#11181D" }))
            $sync.HwDetailBox.BorderBrush = $brushConv.ConvertFromString($(if ($isL) { "#DBEAFE" } else { "#223947" }))
        }
        if ($sync.HwDetailHint) { $sync.HwDetailHint.Foreground = $brushConv.ConvertFromString($pal.Sub) }
    }
    foreach ($k in $sync.CategoryButtons.Keys) {
        $sync.CategoryButtons[$k].Indicator.Background = $brushConv.ConvertFromString($accent)
        if ($k -eq $sync.ActiveCategory) {
            $sync.CategoryButtons[$k].Container.Background = $brushConv.ConvertFromString($pal.NavAct)
            $sync.CategoryButtons[$k].Label.Foreground     = $brushConv.ConvertFromString($pal.Text)
        } else {
            $sync.CategoryButtons[$k].Label.Foreground     = $brushConv.ConvertFromString($pal.Sub)
        }
    }
    if (Get-Command Set-ActiveFilterVisual -ErrorAction SilentlyContinue) { Set-ActiveFilterVisual $sync.ActiveFilter }
    if (Get-Command Set-ActivePresetVisual -ErrorAction SilentlyContinue) { Set-ActivePresetVisual $sync.ActivePreset }
    Update-SelectedCount
    Save-AppPrefs
}

function Apply-UiLanguage([string]$Lang) {
    $sync.CurrentLang = $Lang
    $en = ($Lang -eq "EN")
    $sync.LangToggleBtn.Content           = $Lang
    $sync.UpdateCheckBtn.Content          = if ($en) { "Update" } else { "Sürüm" }
    if ($sync.WPFAbout) {
        $sync.WPFAbout.Content            = if ($en) { "About" } else { "Hakkında" }
        $sync.WPFAbout.ToolTip            = if ($en) { "About WinLab, developer info and disclaimer" } else { "WinLab hakkında, geliştirici bilgisi ve sorumluluk reddi" }
    }
    $sync.WPFSmartWizard.Content          = if ($en) { "Smart Setup Wizard" } else { "Akıllı Kurulum Sihirbazı" }
    $sync.WPFAppxManager.Content          = if ($en) { "AppX Remover" } else { "AppX Silici" }
    $sync.WPFStartupManager.Content       = if ($en) { "Startup" } else { "Başlangıç" }
    $sync.WPFServiceManager.Content       = if ($en) { "Services" } else { "Servisler" }
    $sync.WPFDiskCleaner.Content          = if ($en) { "Super Cleaner" } else { "Temizleyici" }
    $sync.WPFTaskManager.Content          = if ($en) { "Tasks" } else { "Görevler" }
    $sync.WPFRamBooster.Content           = if ($en) { "RAM Boost" } else { "RAM Boşalt" }
    $sync.WPFUpdateManager.Content        = if ($en) { "Win Update" } else { "Win Update" }
    $sync.WPFOptionalFeatures.Content     = if ($en) { "Features" } else { "Bileşen Sil" }
    $sync.WPFDiagnosticsHub.Content       = if ($en) { "Diagnostics" } else { "Teşhis" }
    $sync.WPFPrivacyNetHub.Content        = if ($en) { "Security" } else { "Güvenlik" }
    $sync.WPFRepairStudio.Content         = if ($en) { "Repair" } else { "Kurtarma" }
    $sync.WPFGamingHub.Content            = if ($en) { "Gaming & Redist" } else { "Oyuncu & Redist" }
    if ($sync.WPFSetupDriverHub)     { $sync.WPFSetupDriverHub.Content     = if ($en) { "Setup & Drivers" } else { "Kurulum & Sürücü" } }
    if ($sync.WPFIsoStudio)          { $sync.WPFIsoStudio.Content          = if ($en) { "ISO Studio" } else { "ISO Stüdyosu" } }
    if ($sync.WPFTimeMachine)        { $sync.WPFTimeMachine.Content        = if ($en) { "Time Mach." } else { "Zaman Mak." } }
    if ($sync.WPFDriftGuard)         { $sync.WPFDriftGuard.Content         = if ($en) { "Drift Guard" } else { "Drift Guard" } }
    if ($sync.WPFCustomTweakBuilder) { $sync.WPFCustomTweakBuilder.Content = if ($en) { "+ Custom" } else { "+ Özel Ayar" } }
    if ($sync.HwAdvisorTitle)        { $sync.HwAdvisorTitle.Text           = if ($en) { "Hardware-Tailored Recommendation Score" } else { "Donanıma Özel Öneri Skoru" } }
    if ($sync.HwDetailHint)          { $sync.HwDetailHint.Text             = if ($en) { "Priority tweaks still missing on your hardware (click any chip to jump):" } else { "Senin sistemin için eksik kalan öncelikli ayarlar (tıklayıp doğrudan ayara atlayabilirsin):" } }
    foreach ($r in $sync.TweakRows.Values) {
        if ($r.RiskText -and $r.RiskInfo) {
            $r.RiskText.Text      = if ($en) { $r.RiskInfo.LabelEN } else { $r.RiskInfo.LabelTR }
            $r.RiskBorder.ToolTip = if ($en) { $r.RiskInfo.TooltipEN } else { $r.RiskInfo.TooltipTR }
        }
    }
    $sync.WPFScanSystem.Content           = if ($en) { "Scan System" } else { "Sistemi Tara" }
    $sync.ExportConfigBtn.Content         = if ($en) { "Export" } else { "Kaydet" }
    $sync.ImportConfigBtn.Content         = if ($en) { "Import" } else { "Yükle" }
    $sync.OpenBackupsBtn.Content          = if ($en) { "Backups" } else { "Yedekler" }
    $sync.SearchPlaceholder.Text          = if ($en) { "Search all tweaks..." } else { "Tüm ayarlarda ara..." }
    $sync.FilterAllBtn.Content            = if ($en) { "All" } else { "Tümü" }
    $sync.FilterSelectedBtn.Content       = if ($en) { "Selected" } else { "Seçili" }
    $sync.FilterDefaultBtn.Content        = if ($en) { "Pending" } else { "Uygulanmamış" }
    $sync.FilterFavBtn.Content            = if ($en) { "★ Favs" } else { "★ Favori" }
    Update-StatusFilterCounts
    $sync.FilterPrivBtn.Content           = if ($en) { "Privacy" } else { "Gizlilik" }
    $sync.ClearAllBtn.Content             = if ($en) { "Clear" } else { "Temizle" }
    $sync.CreateRestorePointCheck.Content = if ($en) { "Restore point" } else { "Geri yükleme noktası" }
    $sync.DryRunCheck.Content             = if ($en) { "Dry run" } else { "Simülasyon" }
    $sync.RestartExplorerCheck.Content    = if ($en) { "Restart Explorer" } else { "Explorer yenile" }
    $sync.ToggleLogBtn.Content            = if ($en) { "Log" } else { "Günlük" }
    $sync.PreviewDiffBtn.Content          = if ($en) { "Preview (Diff)" } else { "Önizle (Diff)" }
    $sync.WPFUndoTweaks.Content           = if ($en) { "Undo" } else { "Geri Al" }
    $sync.WPFApplyTweaks.Content          = if ($en) { "Apply Selected" } else { "Seçilenleri Uygula" }
    $sync.EmptyStateText.Text             = if ($en) { "No tweaks match this filter." } else { "Bu filtreyle eşleşen ayar bulunamadı." }
    if ($sync.PresetRecommendedTxt) { $sync.PresetRecommendedTxt.Text = if ($en) { "Recommended" } else { "Önerilen" } }
    if ($sync.PresetGamerTxt)       { $sync.PresetGamerTxt.Text       = if ($en) { "Gamer" } else { "Oyuncu" } }
    if ($sync.PresetPrivacyTxt)     { $sync.PresetPrivacyTxt.Text     = if ($en) { "Privacy" } else { "Gizlilik" } }
    if ($sync.ThemePal) { $sync.ThemeCycleBtn.Content = if ($en) { $sync.ThemePal.LabelEN } else { $sync.ThemePal.LabelTR } }
    Save-AppPrefs
    Update-SelectedCount
    Update-TweakVisibility -KeepScroll
}

$sync.ThemeCycleBtn.Add_Click({
    $order = @("Dark", "AMOLED", "Light", "Accent")
    $idx = [array]::IndexOf($order, $sync.CurrentTheme)
    $next = $order[($idx + 1) % $order.Count]
    Apply-AppTheme $next
    Write-DebloatLog -Level "INFO" -Message "Tema değiştirildi: $next"
})

$sync.LangToggleBtn.Add_Click({
    $next = if ($sync.CurrentLang -eq "TR") { "EN" } else { "TR" }
    Apply-UiLanguage $next
    Write-DebloatLog -Level "INFO" -Message "Arayüz dili: $next"
})

$sync.UpdateCheckBtn.Add_Click({
    Start-AppUpdateCheck
})

function Show-PreApplyDiffModal {
    param(
        [ValidateSet("Apply", "Undo")]
        [string]$InitialMode = "Apply"
    )
    $selected = @($sync.configs.tweaks | Where-Object { $sync.TweakCheckboxes[$_.id] -and $sync.TweakCheckboxes[$_.id].IsChecked })
    if ($selected.Count -eq 0) {
        [System.Windows.MessageBox]::Show("Önizleme için önce en az 1 ayar seçin.", "Önizle (Diff)", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        return
    }

    $pal = $sync.ThemePal
    if (-not $pal) { $pal = @{ WinBg = "#181818"; SideBg = "#121212"; Border = "#2E2E2E"; RowBg = "#242424"; Text = "#F3F3F3"; Sub = "#9A9A9A"; LogFg = "#E5E5E5" } }
    $accent  = if ($sync.AccentHex) { $sync.AccentHex } else { "#60CDFF" }
    $isLight = ($sync.CurrentTheme -eq "Light")
    $boxBg   = if ($isLight) { "#FFFFFF" } else { "#101010" }
    $btnBg   = if ($isLight) { "#E5E7EB" } else { "#2A2A2A" }
    $btnBd   = if ($isLight) { "#CBD5E1" } else { "#3A3A3A" }

    $dx = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="Canlı Değer Önizleme (Diff) — Mevcut -> Yeni" Height="650" Width="920" MinHeight="520" MinWidth="760"
        WindowStartupLocation="CenterOwner" Background="$($pal.WinBg)" Foreground="$($pal.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI" TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
            <StackPanel DockPanel.Dock="Left">
                <TextBlock Text="Gerçek Değer Önizlemeli Değişiklik Raporu (Canlı Diff)" FontSize="17" FontWeight="SemiBold" Foreground="$accent"/>
                <TextBlock Name="DiffSub" Text="Canlı Registry ve Servis değerleri arka planda okunuyor..." FontSize="12" Foreground="$($pal.Sub)" Margin="0,3,0,0"/>
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                <Button Name="DiffModeApplyBtn" Content="Uygula (Apply)" Padding="11,5" Margin="0,0,6,0" Background="$btnBg" Foreground="$($pal.Text)" BorderBrush="$accent" BorderThickness="1.5" Cursor="Hand"/>
                <Button Name="DiffModeUndoBtn" Content="Geri Al (Undo)" Padding="11,5" Background="$btnBg" Foreground="$($pal.Text)" BorderBrush="$btnBd" BorderThickness="1" Cursor="Hand"/>
            </StackPanel>
        </DockPanel>
        <DockPanel Grid.Row="1" Margin="0,0,0,8" LastChildFill="False">
            <CheckBox Name="DiffOnlyChangedChk" DockPanel.Dock="Left" Content="Yalnızca değeri değişecek satırları göster" IsChecked="False" Foreground="$($pal.Sub)" FontSize="12" VerticalAlignment="Center"/>
            <TextBlock Name="DiffLegendTxt" DockPanel.Dock="Right" Text="[DEĞİŞECEK] = Canlı sistemde farklı  ·  [AYNI] = Zaten hedef değerde" FontSize="11" Foreground="$($pal.Sub)" VerticalAlignment="Center"/>
        </DockPanel>
        <TextBox Name="DiffBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                 Background="$boxBg" Foreground="$($pal.LogFg)" BorderBrush="$($pal.Border)" BorderThickness="1" Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"
                 Text="Seçili $($selected.Count) modülün canlı Registry / Servis değerleri okunuyor..."/>
        <DockPanel Grid.Row="3" Margin="0,12,0,0" LastChildFill="False">
            <Button Name="CopyDiffBtn" DockPanel.Dock="Left" Content="Panoya Kopyala" Padding="14,7" Background="$btnBg" Foreground="$($pal.Text)" BorderBrush="$btnBd" Cursor="Hand"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button Name="CloseDiffBtn" Content="Kapat" Padding="16,7" Margin="0,0,8,0" Background="$btnBg" Foreground="$($pal.Text)" BorderBrush="$btnBd" Cursor="Hand"/>
                <Button Name="ApplyFromDiffBtn" Content="Onayla ve Şimdi Uygula" Padding="16,7" Background="$accent" Foreground="#0A0A0A" FontWeight="SemiBold" BorderThickness="0" Cursor="Hand"/>
            </StackPanel>
        </DockPanel>
    </Grid>
</Window>
"@
    [xml]$dDoc = $dx
    $dWin = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $dDoc))
    $dWin.Owner = $sync.Window
    if (Get-Command Set-WindowAppIcon -ErrorAction SilentlyContinue) {
        Set-WindowAppIcon -Window $dWin
    }
    $diffBox    = $dWin.FindName("DiffBox")
    $diffSub    = $dWin.FindName("DiffSub")
    $btnApplyM  = $dWin.FindName("DiffModeApplyBtn")
    $btnUndoM   = $dWin.FindName("DiffModeUndoBtn")
    $onlyChgChk = $dWin.FindName("DiffOnlyChangedChk")
    $actionBtn  = $dWin.FindName("ApplyFromDiffBtn")
    $bc         = New-Object System.Windows.Media.BrushConverter

    $dState = @{ Mode = $InitialMode; LoadSeq = 0 }

    $updateModeUI = {
        if ($dState.Mode -eq "Apply") {
            $btnApplyM.BorderBrush     = $bc.ConvertFromString($accent)
            $btnApplyM.BorderThickness = New-Object System.Windows.Thickness(1.5)
            $btnUndoM.BorderBrush      = $bc.ConvertFromString($btnBd)
            $btnUndoM.BorderThickness  = New-Object System.Windows.Thickness(1)
            $actionBtn.Content         = "Onayla ve Şimdi Uygula"
        } else {
            $btnUndoM.BorderBrush      = $bc.ConvertFromString($accent)
            $btnUndoM.BorderThickness  = New-Object System.Windows.Thickness(1.5)
            $btnApplyM.BorderBrush     = $bc.ConvertFromString($btnBd)
            $btnApplyM.BorderThickness = New-Object System.Windows.Thickness(1)
            $actionBtn.Content         = "Onayla ve Geri Al"
        }
    }

    $loadDiffAsync = {
        $dState.LoadSeq++
        $seq = $dState.LoadSeq
        $modeNow = $dState.Mode
        $onlyChanged = [bool]$onlyChgChk.IsChecked
        $diffSub.Text = "Canlı sistem değerleri okunuyor ($modeNow modu)..."
        $diffBox.Text = "Seçili $($selected.Count) modül için canlı Registry, Servis ve Görev değerleri taranıyor..."

        Invoke-UiAsyncTask -OwnerWindow $dWin -RawOutput -Variables @{
            Selected    = $selected
            ModeNow     = $modeNow
            OnlyChanged = $onlyChanged
            Seq         = $seq
        } -WorkScript {
            if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
                New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT -ErrorAction SilentlyContinue | Out-Null
            }

            $sb = New-Object System.Text.StringBuilder
            $modeTitle = if ($ModeNow -eq "Apply") { "UYGULAMA (APPLY)" } else { "GERİ ALMA (UNDO)" }
            [void]$sb.AppendLine("=== CANLI DEĞER ÖNİZLEME (DIFF) — $modeTitle ===")
            [void]$sb.AppendLine("Seçili Modül: $($Selected.Count)  |  Tarih: $(Get-Date -Format 'dd.MM.yyyy HH:mm:ss')")
            [void]$sb.AppendLine("Tüm 'Mevcut' değerler bilgisayarınızın canlı kayıt defteri, servis ve görevlerinden okundu.")
            [void]$sb.AppendLine("")

            $regCount = 0; $svcCount = 0; $tskCount = 0; $cmdCount = 0; $chgCount = 0; $sameCount = 0
            $startCodeMap = @{ 0 = "Boot"; 1 = "System"; 2 = "Automatic"; 3 = "Manual"; 4 = "Disabled" }

            foreach ($tw in $Selected) {
                $twBuf = New-Object System.Text.StringBuilder
                $twLines = 0

                if ($tw.registry) {
                    foreach ($r in $tw.registry) {
                        $regCount++
                        $curExists = $false
                        $curVal = "(Yok)"
                        try {
                            if (Test-Path -LiteralPath $r.path) {
                                if ([string]::IsNullOrEmpty("$($r.name)")) {
                                    $curExists = $true
                                    $curVal = "(Anahtar Var)"
                                } else {
                                    $prop = Get-ItemProperty -LiteralPath $r.path -ErrorAction SilentlyContinue
                                    if ($null -ne $prop -and ($prop.PSObject.Properties.Name -contains $r.name)) {
                                        $curExists = $true
                                        $curVal = "$($prop.($r.name))"
                                    }
                                }
                            }
                        } catch { }

                        $targetDisp = ""
                        $isSame = $false
                        if ($ModeNow -eq "Apply") {
                            $targetDisp = "$($r.applyValue) [$($r.type)]"
                            if ($curExists) {
                                $cmpTarget = "$($r.applyValue)"
                                if ($r.type -eq "DWord") {
                                    try {
                                        $nVal = [int64]$r.applyValue
                                        if ($nVal -gt 2147483647) {
                                            $cmpTarget = "$([System.BitConverter]::ToInt32([System.BitConverter]::GetBytes([uint32]$nVal), 0))"
                                        }
                                    } catch { }
                                }
                                $isSame = ($curVal -eq $cmpTarget)
                            }
                        } else {
                            $delKey = ($r.PSObject.Properties.Name -contains "deleteKeyOnUndo") -and [bool]$r.deleteKeyOnUndo
                            $delVal = ($r.PSObject.Properties.Name -contains "deleteOnUndo") -and [bool]$r.deleteOnUndo
                            if ($delKey) {
                                $targetDisp = "(Anahtar Silinecek)"
                                $isSame = (-not $curExists)
                            } elseif ($delVal) {
                                $targetDisp = "(Değer Silinecek)"
                                $isSame = (-not $curExists)
                            } else {
                                $targetDisp = "$($r.undoValue) [$($r.type)]"
                                $isSame = ($curExists -and ($curVal -eq "$($r.undoValue)"))
                            }
                        }

                        if ($isSame) { $sameCount++ } else { $chgCount++ }
                        if ($OnlyChanged -and $isSame) { continue }
                        $tag = if ($isSame) { "[AYNI]" } else { "[DEĞİŞECEK]" }
                        [void]$twBuf.AppendLine("    [REG] $tag $($r.path)\$($r.name)")
                        [void]$twBuf.AppendLine("          Mevcut: $curVal   ->   Yeni: $targetDisp")
                        $twLines++
                    }
                }

                if ($tw.services) {
                    foreach ($s in $tw.services) {
                        $svcCount++
                        $curMode = "(Bulunamadı)"
                        $curRun  = ""
                        try {
                            $svcReg = "HKLM:\SYSTEM\CurrentControlSet\Services\$($s.name)"
                            if (Test-Path -LiteralPath $svcReg) {
                                $stNum = (Get-ItemProperty -LiteralPath $svcReg -Name "Start" -ErrorAction SilentlyContinue).Start
                                if ($null -ne $stNum -and $startCodeMap.ContainsKey([int]$stNum)) {
                                    $curMode = $startCodeMap[[int]$stNum]
                                } else {
                                    $curMode = "Start=$stNum"
                                }
                            }
                            $so = Get-Service -Name $s.name -ErrorAction SilentlyContinue
                            if ($so) { $curRun = " ($($so.Status))" }
                        } catch { }

                        $targetSvc = if ($ModeNow -eq "Apply") {
                            if ($s.applyStartupType) { "$($s.applyStartupType)" } else { "$($s.applyStartup)" }
                        } else {
                            if ($s.undoStartupType) { "$($s.undoStartupType)" } else { "$($s.undoStartup)" }
                        }

                        $isSame = ($curMode -eq $targetSvc)
                        if ($isSame) { $sameCount++ } else { $chgCount++ }
                        if ($OnlyChanged -and $isSame) { continue }
                        $tag = if ($isSame) { "[AYNI]" } else { "[DEĞİŞECEK]" }
                        [void]$twBuf.AppendLine("    [SVC] $tag $($s.name)")
                        [void]$twBuf.AppendLine("          Mevcut: ${curMode}${curRun}   ->   Yeni: $targetSvc")
                        $twLines++
                    }
                }

                if ($tw.scheduledTasks) {
                    foreach ($t in $tw.scheduledTasks) {
                        $tskCount++
                        $curState = "(Bulunamadı)"
                        try {
                            $to = Get-ScheduledTask -TaskPath $t.taskPath -TaskName $t.taskName -ErrorAction SilentlyContinue
                            if ($to) { $curState = "$($to.State)" }
                        } catch { }
                        $targetTask = if ($ModeNow -eq "Apply") { "Disabled" } else { "Ready (Enabled)" }
                        $isSame = if ($ModeNow -eq "Apply") { $curState -eq "Disabled" } else { $curState -eq "Ready" }
                        if ($isSame) { $sameCount++ } else { $chgCount++ }
                        if ($OnlyChanged -and $isSame) { continue }
                        $tag = if ($isSame) { "[AYNI]" } else { "[DEĞİŞECEK]" }
                        [void]$twBuf.AppendLine("    [TASK] $tag $($t.taskPath)$($t.taskName)")
                        [void]$twBuf.AppendLine("           Mevcut: $curState   ->   Yeni: $targetTask")
                        $twLines++
                    }
                }

                if ($tw.appx -and $tw.appx.Count -gt 0) {
                    $chgCount++
                    if ($ModeNow -eq "Apply") {
                        [void]$twBuf.AppendLine("    [APPX] Kaldırılacak: $($tw.appx -join ', ')")
                    } else {
                        [void]$twBuf.AppendLine("    [APPX] Not: Kaldırılan Store paketleri Microsoft Store'dan manuel yeniden kurulur.")
                    }
                    $twLines++
                }

                if ($tw.commands) {
                    foreach ($c in $tw.commands) {
                        $cmdCount++; $chgCount++
                        $cmdStr = if ($ModeNow -eq "Apply") { $c.apply } else { $c.undo }
                        if (-not $cmdStr) { $cmdStr = "(Geri alma komutu tanımlı değil)" }
                        [void]$twBuf.AppendLine("    [CMD] $cmdStr")
                        $twLines++
                    }
                }

                if ($tw.psCommands) {
                    foreach ($p in $tw.psCommands) {
                        $cmdCount++; $chgCount++
                        $psStr = if ($ModeNow -eq "Apply") { $p.apply } else { $p.undo }
                        if (-not $psStr) { $psStr = "(Geri alma betiği tanımlı değil)" }
                        [void]$twBuf.AppendLine("    [PS] $psStr")
                        $twLines++
                    }
                }

                if ($twLines -gt 0) {
                    [void]$sb.AppendLine("■ [$($tw.tab) / $($tw.tier)] $($tw.name) ($($tw.id))")
                    [void]$sb.Append($twBuf.ToString())
                    [void]$sb.AppendLine("")
                }
            }

            if ($OnlyChanged -and $chgCount -eq 0) {
                [void]$sb.AppendLine("Tüm seçili ayarlar zaten hedef değerde ([DEĞİŞECEK] satır yok).")
            }
            [void]$sb.AppendLine("--- ÖZET: $chgCount Değişecek · $sameCount Zaten Aynı | ($regCount REG · $svcCount SVC · $tskCount TASK · $cmdCount CMD) ---")

            return [PSCustomObject]@{
                Seq  = $Seq
                Body = $sb.ToString()
                Sub  = "$($Selected.Count) modül · $chgCount değişecek, $sameCount aynı ($regCount REG · $svcCount SVC · $tskCount TASK · $cmdCount CMD)"
            }
        } -OnCompleted {
            param($res, $err)
            if ($res -and $res.Seq -eq $dState.LoadSeq) {
                $diffBox.Text = $res.Body
                $diffSub.Text = $res.Sub
            } elseif ($err) {
                $diffBox.Text = "Önizleme oluşturulamadı: $err"
                $diffSub.Text = "Hata oluştu"
            }
        }
    }

    $btnApplyM.Add_Click({
        if ($dState.Mode -ne "Apply") { $dState.Mode = "Apply"; & $updateModeUI; & $loadDiffAsync }
    })
    $btnUndoM.Add_Click({
        if ($dState.Mode -ne "Undo") { $dState.Mode = "Undo"; & $updateModeUI; & $loadDiffAsync }
    })
    $onlyChgChk.Add_Checked({ & $loadDiffAsync })
    $onlyChgChk.Add_Unchecked({ & $loadDiffAsync })

    $dWin.FindName("CopyDiffBtn").Add_Click({
        try { [System.Windows.Clipboard]::SetText($diffBox.Text) } catch {
            Write-DebloatLog -Level "WARN" -Message "Panoya kopyalanamadı: $($_.Exception.Message)"
        }
    })
    $dWin.FindName("CloseDiffBtn").Add_Click({ $dWin.Close() })
    $actionBtn.Add_Click({
        $chosenMode = $dState.Mode
        $dWin.Close()
        Start-DebloatWorker -Mode $chosenMode
    })

    & $updateModeUI
    $dWin.Add_ContentRendered({ & $loadDiffAsync })
    [void]$dWin.ShowDialog()
}

$sync.PreviewDiffBtn.Add_Click({ Show-PreApplyDiffModal -InitialMode "Apply" })

# DONANIMA ÖZEL ÖNERİ SKORU MOTORU (Asenkron)
$sync.HwAdvisorDismissed = $false
$sync.HwMissingIds       = @()

function Start-HardwareAdvisorScan {
    if ($sync.HwAdvisorDismissed -or (-not $sync.HwAdvisorCard)) { return }
    $allTweaks = @($sync.configs.tweaks)
    $testFnDef = (Get-Item "function:Test-DebloatTweakStatus" -ErrorAction SilentlyContinue).Definition

    Invoke-UiAsyncTask -OwnerWindow $sync.Window -RawOutput -Variables @{
        AllTweaks = $allTweaks
        TestFnDef = $testFnDef
    } -WorkScript {
        if ($TestFnDef) { Set-Item -Path "function:Test-DebloatTweakStatus" -Value $TestFnDef }
        if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
            New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT -ErrorAction SilentlyContinue | Out-Null
        }

        # 1) Laptop / Masaüstü tespiti
        $hasBatt = ($null -ne (Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1))
        $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
        $isLaptop = $hasBatt
        if (-not $isLaptop -and $cs -and $cs.PCSystemType -eq 2) { $isLaptop = $true }
        if (-not $isLaptop) {
            try {
                $enc = Get-CimInstance Win32_SystemEnclosure -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($enc -and $enc.ChassisTypes) {
                    foreach ($ct in @($enc.ChassisTypes)) {
                        if ($ct -in @(8, 9, 10, 11, 14, 30, 31, 32)) { $isLaptop = $true; break }
                    }
                }
            } catch { }
        }

        # 2) RAM boyutu (GB)
        $ramGB = if ($cs -and $cs.TotalPhysicalMemory) { [int][math]::Round($cs.TotalPhysicalMemory / 1GB) } else { 16 }

        # 3) Disk türü (NVMe / SSD / HDD)
        $diskType = "SSD"
        try {
            $pDisks = @(Get-CimInstance -Namespace "root\Microsoft\Windows\Storage" -ClassName "MSFT_PhysicalDisk" -ErrorAction Stop)
            if ($pDisks.Count -gt 0) {
                $hasNvme = $false; $hasSsd = $false; $hasHdd = $false
                foreach ($d in $pDisks) {
                    if ($d.BusType -eq 17) { $hasNvme = $true }
                    elseif ($d.MediaType -eq 4) { $hasSsd = $true }
                    elseif ($d.MediaType -eq 3) { $hasHdd = $true }
                }
                if ($hasNvme) { $diskType = "NVMe SSD" }
                elseif ($hasSsd) { $diskType = "SSD" }
                elseif ($hasHdd) { $diskType = "HDD" }
            }
        }
        catch {
            try {
                $dd = @(Get-CimInstance Win32_DiskDrive -ErrorAction SilentlyContinue)
                $ddTxt = (($dd | ForEach-Object { "$($_.Model) $($_.InterfaceType)" }) -join " ").ToUpper()
                if ($ddTxt -match "NVME") { $diskType = "NVMe SSD" }
                elseif ($ddTxt -match "SSD|SOLID STATE") { $diskType = "SSD" }
                else { $diskType = "HDD" }
            } catch { }
        }

        # 4) GPU markaları
        $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
        $gpuText = ($gpus -join " ").ToUpper()
        $hasNvidia = ($gpuText -match "NVIDIA|GEFORCE|RTX|GTX")
        $hasAmd    = ($gpuText -match "AMD|RADEON")
        $hasIntel  = ($gpuText -match "INTEL")

        # Donanıma özel doğrulanmış ve canlı ölçülebilir öneri ID listesi
        $recIds = New-Object System.Collections.ArrayList
        foreach ($baseId in @("priv-telemetry-core", "priv-advertising-id", "debloat-bing-search-web-full", "debloat-win11-ads-tips-full", "net-delivery-optimization", "perf-startup-delay")) {
            [void]$recIds.Add($baseId)
        }
        if ($diskType -match "SSD") {
            foreach ($dId in @("disk-boot-optimize-off", "disk-prefetch-superfetch-reg", "svc-sysmain")) { [void]$recIds.Add($dId) }
        } else {
            foreach ($hId in @("disk-clear-pagefile-off", "disk-storage-sense-off", "disk-ntfs-encrypt-paging-off")) { [void]$recIds.Add($hId) }
        }
        if ($ramGB -le 8) {
            foreach ($rId in @("debloat-v2-sys-background-apps-global-nuke", "svc-manual-trim", "disk-ndu-ram-leak", "svc-diagnostic-pack")) { [void]$recIds.Add($rId) }
        } elseif ($ramGB -ge 16) {
            foreach ($rId in @("svc-svchost-merge", "perf-kernel-in-ram", "perf-large-system-cache-off")) { [void]$recIds.Add($rId) }
        }
        if ($isLaptop) {
            foreach ($lId in @("cpu-modern-standby-net", "net-wu-active-hours", "perf-game-dvr-mode")) { [void]$recIds.Add($lId) }
        } else {
            foreach ($pId in @("perf-power-throttling", "perf-mmcss-gaming", "svc-geolocation-sensors")) { [void]$recIds.Add($pId) }
        }
        if ($hasNvidia) {
            [void]$recIds.Add("gpu-nvidia-telemetry")
            [void]$recIds.Add("gpu-nvidia-telemetry-reg-off")
        }
        if ($hasAmd) { [void]$recIds.Add("gpu-amd-ulps") }
        if ($hasIntel) { [void]$recIds.Add("gpu-intel-telemetry") }
        [void]$recIds.Add("gpu-windowed-opt")

        $byId = @{}
        foreach ($tw in $AllTweaks) { if ($tw -and $tw.id) { $byId[[string]$tw.id] = $tw } }

        $earned  = 0.0
        $checked = 0
        $missingList = New-Object System.Collections.ArrayList
        $seen = New-Object 'System.Collections.Generic.HashSet[string]'

        foreach ($rid in $recIds) {
            if (-not $seen.Add($rid)) { continue }
            if (-not $byId.ContainsKey($rid)) { continue }
            $twObj = $byId[$rid]
            $st = Test-DebloatTweakStatus -Tweak $twObj
            if ($st -eq "Action") { continue }
            $checked++
            if ($st -eq "Applied") {
                $earned += 1.0
            } elseif ($st -eq "Partial") {
                $earned += 0.5
                [void]$missingList.Add([PSCustomObject]@{ Id = $rid; Name = [string]$twObj.name; Tab = [string]$twObj.tab; Status = $st })
            } else {
                [void]$missingList.Add([PSCustomObject]@{ Id = $rid; Name = [string]$twObj.name; Tab = [string]$twObj.tab; Status = $st })
            }
        }

        $score = if ($checked -gt 0) { [int][math]::Round(($earned / $checked) * 100) } else { 100 }
        $gpuLabel = @(if ($hasNvidia) { "NVIDIA" }; if ($hasAmd) { "AMD" }; if ($hasIntel) { "Intel" }) -join "+"
        if (-not $gpuLabel) { $gpuLabel = "GPU" }

        return [PSCustomObject]@{
            IsLaptop   = $isLaptop
            RamGB      = $ramGB
            DiskType   = $diskType
            GpuLabel   = $gpuLabel
            HasNvidia  = $hasNvidia
            HasAmd     = $hasAmd
            HasIntel   = $hasIntel
            Score      = $score
            TotalCount = $checked
            Missing    = @($missingList)
        }
    } -OnCompleted {
        param($res, $err)
        if ($err -or (-not $res) -or $sync.HwAdvisorDismissed) { return }

        $sync.HardwareCache = @{
            HasNvidia = $res.HasNvidia
            HasAmd    = $res.HasAmd
            HasIntel  = $res.HasIntel
            IsLaptop  = $res.IsLaptop
            RamGB     = $res.RamGB
            DiskType  = $res.DiskType
        }

        $sync.HwMissingIds = @($res.Missing | ForEach-Object { [string]$_.Id })
        $isEn = ($sync.CurrentLang -eq "EN")
        $formLbl = if ($res.IsLaptop) { if ($isEn) { "Laptop" } else { "Laptop" } } else { if ($isEn) { "Desktop" } else { "Masaüstü" } }
        $ramTier = if ($res.RamGB -le 8) { "$($res.RamGB) GB RAM (Düşük)" } elseif ($res.RamGB -ge 16) { "$($res.RamGB) GB RAM (Yüksek)" } else { "$($res.RamGB) GB RAM" }

        $sync.HwScoreText.Text = "$($res.Score)/100"
        $scoreLevel = if ($res.Score -ge 80) { "Green" } elseif ($res.Score -ge 50) { "Yellow" } else { "Red" }
        $sp = Get-TweakRiskPalette -Level $scoreLevel -ThemeName $sync.CurrentTheme
        $sync.HwScoreBadge.Background  = $brushConv.ConvertFromString($sp.Bg)
        $sync.HwScoreBadge.BorderBrush = $brushConv.ConvertFromString($sp.Bd)
        $sync.HwScoreText.Foreground   = $brushConv.ConvertFromString($sp.Fg)

        $missCnt = $sync.HwMissingIds.Count
        if ($missCnt -eq 0) {
            $sync.HwAdvisorSubtitle.Text = "$formLbl · $ramTier · $($res.DiskType) · $($res.GpuLabel) — Harika! Tüm donanım önerileri uygulanmış."
            $sync.HwSelectMissingBtn.Visibility = [System.Windows.Visibility]::Collapsed
            $sync.HwToggleDetailBtn.Visibility  = [System.Windows.Visibility]::Collapsed
            $sync.HwDetailBox.Visibility        = [System.Windows.Visibility]::Collapsed
        } else {
            $sync.HwAdvisorSubtitle.Text = "$formLbl · $ramTier · $($res.DiskType) · $($res.GpuLabel) — Sistemin için $missCnt öncelikli ayar eksik."
            $sync.HwSelectMissingBtn.Content    = if ($isEn) { "Select Missing ($missCnt)" } else { "Önerilen Eksikleri Seç ($missCnt)" }
            $sync.HwSelectMissingBtn.Visibility = [System.Windows.Visibility]::Visible
            $sync.HwToggleDetailBtn.Visibility  = [System.Windows.Visibility]::Visible
        }

        $sync.HwMissingWrap.Children.Clear()
        $chipBg = $brushConv.ConvertFromString($(if ($sync.CurrentTheme -eq "Light") { "#EEF2FF" } else { "#1C2933" }))
        $chipBd = $brushConv.ConvertFromString($(if ($sync.CurrentTheme -eq "Light") { "#C7D2FE" } else { "#2D4759" }))
        $chipFg = $brushConv.ConvertFromString($(if ($sync.CurrentTheme -eq "Light") { "#1E3A8A" } else { "#BAE6FD" }))

        foreach ($m in $res.Missing) {
            $chipBtn = New-Object System.Windows.Controls.Button
            $chipBtn.Content         = "$($m.Name)"
            $chipBtn.FontSize        = 11
            $chipBtn.Padding         = New-Object System.Windows.Thickness(8, 3, 8, 3)
            $chipBtn.Margin          = New-Object System.Windows.Thickness(0, 0, 6, 5)
            $chipBtn.Background      = $chipBg
            $chipBtn.BorderBrush     = $chipBd
            $chipBtn.BorderThickness = New-Object System.Windows.Thickness(1)
            $chipBtn.Foreground      = $chipFg
            $chipBtn.Cursor          = [System.Windows.Input.Cursors]::Hand
            $chipBtn.ToolTip         = "$($m.Tab) — Tıklayıp bu ayara doğrudan atla"
            $capId = [string]$m.Id
            $chipBtn.Add_Click({ Select-AndFocusTweak -TweakId $capId }.GetNewClosure())
            [void]$sync.HwMissingWrap.Children.Add($chipBtn)
        }

        $sync.HwAdvisorCard.Visibility = [System.Windows.Visibility]::Visible
    }
}

if ($sync.HwSelectMissingBtn) {
    $sync.HwSelectMissingBtn.Add_Click({
        if (-not $sync.HwMissingIds -or $sync.HwMissingIds.Count -eq 0) { return }
        $picked = 0
        $sync.SuppressCountUpdate = $true
        try {
            foreach ($id in $sync.HwMissingIds) {
                if ($sync.TweakCheckboxes.ContainsKey($id)) {
                    $sync.TweakCheckboxes[$id].IsChecked = $true
                    $picked++
                }
            }
        } finally {
            $sync.SuppressCountUpdate = $false
        }
        Update-SelectedCount
        Write-DebloatLog -Level "OK" -Message "Donanıma özel $picked eksik öncelikli ayar seçildi."
    })
}
if ($sync.HwToggleDetailBtn) {
    $sync.HwToggleDetailBtn.Add_Click({
        $vis = ($sync.HwDetailBox.Visibility -eq [System.Windows.Visibility]::Visible)
        $sync.HwDetailBox.Visibility = if ($vis) { [System.Windows.Visibility]::Collapsed } else { [System.Windows.Visibility]::Visible }
        $sync.HwToggleDetailBtn.Content = if ($vis) { "Detay ▾" } else { "Detay ▴" }
    })
}
if ($sync.HwDismissBtn) {
    $sync.HwDismissBtn.Add_Click({
        $sync.HwAdvisorDismissed = $true
        $sync.HwAdvisorCard.Visibility = [System.Windows.Visibility]::Collapsed
    })
}

$presetButtons = @{
    "Recommended" = $sync.PresetRecommendedBtn
    "Low"         = $sync.PresetLowBtn
    "Medium"      = $sync.PresetMediumBtn
    "High"        = $sync.PresetHighBtn
    "Ultra"       = $sync.PresetUltraBtn
    "Gamer"       = $sync.PresetGamerBtn
    "Privacy"     = $sync.PresetPrivacyBtn
}

function Set-ActivePresetVisual([string]$ActiveName) {
    $sync.ActivePreset = $ActiveName
    $pal = $sync.ThemePal
    $idleFg = if ($sync.CurrentTheme -eq "Light") { "#374151" } else { "#C8C8C8" }
    $recIdleFg = if ($sync.CurrentTheme -eq "Light") { "#15803D" } else { "#4ADE80" }
    foreach ($k in $presetButtons.Keys) {
        if ($k -eq $ActiveName) {
            $presetButtons[$k].Background = $brushConv.ConvertFromString($pal.PresetActBg)
            $presetButtons[$k].Foreground = $brushConv.ConvertFromString($pal.Text)
        } else {
            $presetButtons[$k].Background = [System.Windows.Media.Brushes]::Transparent
            $presetButtons[$k].Foreground = $brushConv.ConvertFromString($(if ($k -eq "Recommended") { $recIdleFg } else { $idleFg }))
        }
    }
}

function Select-DebloatTier([string]$MaxTier) {
    $limit = $tierOrder[$MaxTier]
    $sync.SuppressCountUpdate = $true
    try {
        foreach ($cb in $sync.TweakCheckboxes.Values) {
            $tOrd = if ($tierOrder.ContainsKey($cb.Tag)) { $tierOrder[$cb.Tag] } else { 99 }
            $cb.IsChecked = ($tOrd -le $limit)
        }
    } finally {
        $sync.SuppressCountUpdate = $false
    }
    Set-ActivePresetVisual $MaxTier
    Update-SelectedCount
    if ($MaxTier -eq "Ultra") {
        Write-DebloatLog -Level "WARN" -Message "Ultra profili seçildi ('Özel' etiketli kişisel tercih/bakım ayarları hariç tüm derin ayarlar işaretlendi)."
    } else {
        Write-DebloatLog -Level "INFO" -Message "$MaxTier profili seçildi."
    }
}

function Select-GamerProfile {
    if (-not $sync.HardwareCache) {
        $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
        $gpuText = ($gpus -join " ").ToUpper()
        $sync.HardwareCache = @{
            HasNvidia = ($gpuText -match "NVIDIA|GEFORCE|RTX|GTX")
            HasAmd    = ($gpuText -match "AMD|RADEON")
            HasIntel  = ($gpuText -match "INTEL")
            IsLaptop  = ($null -ne (Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1))
        }
    }
    $hasNvidia = $sync.HardwareCache.HasNvidia
    $hasAmd    = $sync.HardwareCache.HasAmd
    $hasIntel  = $sync.HardwareCache.HasIntel
    $isLaptop  = $sync.HardwareCache.IsLaptop

    $gamerTabs = @("Gizlilik", "GPU", "Oyun & Ses", "Güç & İşlemci", "Performans", "Disk & Bellek", "Ağ & Güncelleme", "Görevler")
    $sync.SuppressCountUpdate = $true
    try {
        foreach ($tw in $sync.configs.tweaks) {
            $cb = $sync.TweakCheckboxes[$tw.id]
            if (-not $cb) { continue }
            $tOrd = if ($tierOrder.ContainsKey($tw.tier)) { $tierOrder[$tw.tier] } else { 99 }
            $pick = ($tOrd -le 3) -and ($gamerTabs -contains $tw.tab -or $tw.id -eq "svc-svchost-merge")

            # Donanıma göre yanlış marka GPU ayarlarını ele
            if ($pick -and $tw.tab -eq "GPU") {
                if ($tw.id -match "nvidia" -and (-not $hasNvidia)) { $pick = $false }
                if ($tw.id -match "amd"    -and (-not $hasAmd))    { $pick = $false }
                if ($tw.id -match "intel"  -and (-not $hasIntel))  { $pick = $false }
            }
            # Laptop'ta pil tüketen aşırı güç kilitlerini atla
            if ($pick -and $isLaptop -and $tw.id -match "idle-disable|cstates|min-cpu-100|min-state-100|ultimate-power|core-parking|epp-zero|idle-demote|boost-aggressive|pcie-aspm|pci-express-link-state|wifi-max|hiber") { $pick = $false }

            $cb.IsChecked = $pick
        }
    } finally {
        $sync.SuppressCountUpdate = $false
    }
    Set-ActivePresetVisual "Gamer"
    Update-SelectedCount
    $gpuLabel = @(if ($hasNvidia) { "NVIDIA" }; if ($hasAmd) { "AMD" }; if ($hasIntel) { "Intel" }) -join "+"
    if (-not $gpuLabel) { $gpuLabel = "Genel" }
    $devLabel = if ($isLaptop) { "Laptop (Pil Korumalı)" } else { "Masaüstü" }
    Write-DebloatLog -Level "OK" -Message "Akıllı Oyuncu Profili seçildi -> Algılanan: $gpuLabel · $devLabel"
}

function Select-PrivacyProfile {
    $sync.SuppressCountUpdate = $true
    try {
        foreach ($tw in $sync.configs.tweaks) {
            $cb = $sync.TweakCheckboxes[$tw.id]
            if (-not $cb) { continue }
            $tOrd = if ($tierOrder.ContainsKey($tw.tier)) { $tierOrder[$tw.tier] } else { 99 }
            $pick = ($tOrd -le 3) -and (
                $tw.tab -eq "Gizlilik" -or
                $tw.tab -eq "Tarayıcılar" -or
                $tw.tab -eq "Görevler" -or
                ($tw.tab -eq "Sistem & Güvenlik" -and $tw.id -match "etw|telemetr|defender-sample|spotlight|compat")
            )
            $cb.IsChecked = $pick
        }
    } finally {
        $sync.SuppressCountUpdate = $false
    }
    Set-ActivePresetVisual "Privacy"
    Update-SelectedCount
    Write-DebloatLog -Level "OK" -Message "Akıllı Gizlilik Profili seçildi (Gizlilik + Tarayıcılar + Telemetri Görevleri)."
}

function Select-RecommendedProfile {
    if (-not $sync.HardwareCache) {
        $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
        $gpuText = ($gpus -join " ").ToUpper()
        $sync.HardwareCache = @{
            HasNvidia = ($gpuText -match "NVIDIA|GEFORCE|RTX|GTX")
            HasAmd    = ($gpuText -match "AMD|RADEON")
            HasIntel  = ($gpuText -match "INTEL")
            IsLaptop  = ($null -ne (Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1))
        }
    }
    $isLaptop = $sync.HardwareCache.IsLaptop

    $safeTabs = @("Gizlilik", "Performans", "Tarayıcılar", "Uygulamalar", "Arayüz", "Görevler", "Bakım", "Sistem & Güvenlik")
    $excludeRegex = 'xbox|gamebar|gamedvr|game-dvr|store|msstore|edge-full-uninstall|edge-update-services|edge-pdf-hijack|edge-debloat|edge-chrome-updaters|keyboard-mouse-queue|thirdparty-sponsored|sponsored-games|onedrive|print|spooler|fax|xps|bluetooth|wsearch|biometric|hello|sensor|phone-link|yourphone|cross-?device|hyperv|rdp|remote-desktop|defender|smartscreen|vbs|hvci|spectre|meltdown|bcd|hpet|dynamictick|tscsync|paging-executive|largesystemcache|memory-compression|sysmain|superfetch|hiber|fast-startup|fastboot|compactos|reserved-storage|dism-|ultimate-power|idle-disable|cstates|min-cpu-100|min-state-100|turbo-boost|core-parking|pcie-aspm|usb-suspend|modern-standby|ipv6|nagle|wu-disable|windowsupdate|uac-'

    $sync.SuppressCountUpdate = $true
    $picked = 0
    try {
        foreach ($tw in $sync.configs.tweaks) {
            $cb = $sync.TweakCheckboxes[$tw.id]
            if (-not $cb) { continue }
            $tOrd = if ($tierOrder.ContainsKey($tw.tier)) { $tierOrder[$tw.tier] } else { 99 }

            $pick = ($tOrd -le 2) -and ($safeTabs -contains $tw.tab) -and ($tw.id -notmatch $excludeRegex)
            if ($pick -and $isLaptop -and ($tw.id -match 'power|sleep|throttling|wifi-max|hdd-sleep')) { $pick = $false }

            $cb.IsChecked = $pick
            if ($pick) { $picked++ }
        }
    } finally {
        $sync.SuppressCountUpdate = $false
    }
    Set-ActivePresetVisual "Recommended"
    Update-SelectedCount
    $devTag = if ($isLaptop) { "Laptop (Pil Korumalı)" } else { "Masaüstü" }
    Write-DebloatLog -Level "OK" -Message "Hazır Önerilen Profil seçildi ($picked stabil ayar · $devTag). Store, Yazıcı, Bluetooth, Arama, Defender, OneDrive ve Edge korundu."
}

$sync.PresetRecommendedBtn.Add_Click({ Select-RecommendedProfile })
$sync.PresetLowBtn.Add_Click({ Select-DebloatTier "Low" })
$sync.PresetMediumBtn.Add_Click({ Select-DebloatTier "Medium" })
$sync.PresetHighBtn.Add_Click({ Select-DebloatTier "High" })
$sync.PresetUltraBtn.Add_Click({ Select-DebloatTier "Ultra" })
$sync.PresetGamerBtn.Add_Click({ Select-GamerProfile })
$sync.PresetPrivacyBtn.Add_Click({ Select-PrivacyProfile })

$sync.ClearAllBtn.Add_Click({
    $sync.SuppressCountUpdate = $true
    try {
        foreach ($cb in $sync.TweakCheckboxes.Values) { $cb.IsChecked = $false }
    } finally {
        $sync.SuppressCountUpdate = $false
    }
    Set-ActivePresetVisual ""
    Update-SelectedCount
    Write-DebloatLog -Level "INFO" -Message "Tüm seçimler temizlendi."
})

$sync.OpenBackupsBtn.Add_Click({
    try {
        if (-not (Test-Path -LiteralPath $sync.LogDir)) { New-Item -ItemType Directory -Path $sync.LogDir -Force | Out-Null }
        Start-Process explorer.exe -ArgumentList "`"$($sync.LogDir)`""
    } catch { Write-DebloatLog -Level "WARN" -Message "Yedek klasörü açılamadı: $($_.Exception.Message)" }
})

$sync.ToggleLogBtn.Add_Click({
    $sync.LogDrawer.Visibility = if ($sync.LogDrawer.Visibility -eq [System.Windows.Visibility]::Visible) {
        [System.Windows.Visibility]::Collapsed
    } else {
        [System.Windows.Visibility]::Visible
    }
})

$sync.CloseLogBtn.Add_Click({
    $sync.LogDrawer.Visibility = [System.Windows.Visibility]::Collapsed
})

$sync.ClearLogBtn.Add_Click({
    $sync.LogBox.Clear()
    $sync.StatusLineText.Text = "Günlük temizlendi"
})

$sync.OpenLogFileBtn.Add_Click({
    if ($sync.LogFile -and (Test-Path -LiteralPath $sync.LogFile)) {
        try { Start-Process notepad.exe -ArgumentList "`"$($sync.LogFile)`"" } catch { Write-DebloatLog -Level "WARN" -Message "Günlük açılamadı: $($_.Exception.Message)" }
    } else {
        Write-DebloatLog -Level "INFO" -Message "Henüz oluşturulmuş bir günlük dosyası yok."
    }
})

$sync.CancelBtn.Add_Click({
    $sync.CancelRequested = $true
    Write-DebloatLog -Level "WARN" -Message "İptal isteği gönderildi..."
})

$sync.Window.Add_PreviewKeyDown({
    param($sender, $e)
    if ($e.Key -eq [System.Windows.Input.Key]::K -and ([System.Windows.Input.Keyboard]::Modifiers -eq [System.Windows.Input.ModifierKeys]::Control)) {
        $e.Handled = $true
        if (Get-Command Invoke-WPFCommandPalette -ErrorAction SilentlyContinue) {
            Invoke-WPFCommandPalette
        }
    } elseif ($e.Key -eq [System.Windows.Input.Key]::F -and ([System.Windows.Input.Keyboard]::Modifiers -eq [System.Windows.Input.ModifierKeys]::Control)) {
        $sync.SearchBox.Focus()
        $sync.SearchBox.SelectAll()
        $e.Handled = $true
    } elseif ($e.Key -eq [System.Windows.Input.Key]::Escape -and (-not [string]::IsNullOrEmpty($sync.SearchBox.Text))) {
        $sync.SearchBox.Text = ""
        $e.Handled = $true
    } elseif ($e.Key -eq [System.Windows.Input.Key]::F5 -and $sync.WPFScanSystem.IsEnabled) {
        Invoke-WPFScanSystem
        $e.Handled = $true
    }
})

$sync.ExportConfigBtn.Add_Click({
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "JSON Profil (*.json)|*.json"
    $dlg.FileName = "debloat-profilim.json"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $ids = @($sync.TweakCheckboxes.Keys | Where-Object { $sync.TweakCheckboxes[$_].IsChecked })
            ConvertTo-Json -InputObject @($ids) | Set-Content -LiteralPath $dlg.FileName -Encoding UTF8
            Write-DebloatLog -Level "OK" -Message "Profil kaydedildi ($($ids.Count) ayar)."
        } catch {
            Write-DebloatLog -Level "ERROR" -Message "Profil kaydedilemedi: $($_.Exception.Message)"
        }
    }
})

$sync.ImportConfigBtn.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = "JSON Profil (*.json)|*.json"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $ids = @(Resolve-DebloatProfileIds -ProfilePath $dlg.FileName)
            $sync.SuppressCountUpdate = $true
            $matched = 0
            try {
                foreach ($k in $sync.TweakCheckboxes.Keys) {
                    $chk = ($ids -contains $k)
                    $sync.TweakCheckboxes[$k].IsChecked = $chk
                    if ($chk) { $matched++ }
                }
            } finally {
                $sync.SuppressCountUpdate = $false
            }
            Set-ActivePresetVisual ""
            Update-SelectedCount
            Write-DebloatLog -Level "OK" -Message "Profil yüklendi ($matched ayar seçildi): $([System.IO.Path]::GetFileName($dlg.FileName))"
        } catch { Write-DebloatLog -Level "ERROR" -Message "Profil okunamadı: $($_.Exception.Message)" }
    }
})

foreach ($key in @($sync.Keys)) {
    if ($key -like "WPF*" -and $sync[$key] -is [System.Windows.Controls.Button]) {
        $handlerName = "Invoke-$key"
        if (Get-Command $handlerName -ErrorAction SilentlyContinue) {
            $btnName = $handlerName
            $sync[$key].Add_Click({
                try {
                    & $btnName
                } catch {
                    Write-DebloatLog -Level "ERROR" -Message "Arayüz işlemi hatası ($btnName): $($_.Exception.Message)"
                }
            }.GetNewClosure())
        }
    }
}

# Arka plan runspace loglarını UI thread üzerinde güvenle boşaltan kuyruk ve zamanlayıcı
$sync.LogQueue = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'
$sync.LogTimer = New-Object System.Windows.Threading.DispatcherTimer
$sync.LogTimer.Interval = [TimeSpan]::FromMilliseconds(120)
$sync.LogTimer.Add_Tick({
    if (-not $sync.LogBox -or $sync.Window.Dispatcher.HasShutdownStarted) { return }
    $sbLog = $null
    $lastMsg = $null
    $item = $null
    while ($sync.LogQueue.TryDequeue([ref]$item)) {
        if ($null -eq $sbLog) { $sbLog = New-Object System.Text.StringBuilder }
        [void]$sbLog.AppendLine($item.Line)
        $lastMsg = $item.Msg
    }
    if ($null -ne $sbLog) {
        try {
            $sync.LogBox.AppendText($sbLog.ToString())
            $sync.LogBox.ScrollToEnd()
            if ($sync.StatusLineText -and $null -ne $lastMsg) {
                $sync.StatusLineText.Text = $lastMsg
            }
        } catch { }
    }
})
$sync.LogTimer.Start()

$sync.Window.Dispatcher.Add_UnhandledException({
    param($s, $e)
    $e.Handled = $true
    try {
        Write-DebloatLog -Level "ERROR" -Message "Beklenmeyen arayüz hatası: $($e.Exception.Message)"
    } catch { }
})

$sync.Window.Add_Closing({
    param($s, $e)
    if ($sync.IsWorkerRunning) {
        $ans = [System.Windows.MessageBox]::Show(
            "Arka planda aktif bir işlem veya sistem taraması devam ediyor. İptal edip kapatmak istiyor musunuz?",
            "WinLab — İşlem Devam Ediyor",
            [System.Windows.MessageBoxButton]::YesNo,
            [System.Windows.MessageBoxImage]::Warning
        )
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) {
            $e.Cancel = $true
            return
        }
    }
    $sync.CancelRequested = $true
    if ($sync.LogTimer) { try { $sync.LogTimer.Stop() } catch { } }
    if ($sync.LastWorkerPS) {
        try { $sync.LastWorkerPS.BeginStop($null, $null) | Out-Null } catch { }
        try { $sync.LastWorkerPS.Dispose() } catch { }
    }
    if ($sync.LastWorkerRS) { try { $sync.LastWorkerRS.Close(); $sync.LastWorkerRS.Dispose() } catch { } }
    if ($sync.LastScanPS) {
        try { $sync.LastScanPS.BeginStop($null, $null) | Out-Null } catch { }
        try { $sync.LastScanPS.Dispose() } catch { }
    }
    if ($sync.LastScanRS) { try { $sync.LastScanRS.Close(); $sync.LastScanRS.Dispose() } catch { } }
})

$sync.Window.Add_ContentRendered({
    Start-HardwareAdvisorScan
    if ($sync.CliOptions -and (-not [string]::IsNullOrWhiteSpace($sync.CliOptions.Profile))) {
        try {
            $cliIds = @(Resolve-DebloatProfileIds -ProfilePath $sync.CliOptions.Profile)
            if ($cliIds.Count -gt 0) {
                $sync.SuppressCountUpdate = $true
                $cliMatched = 0
                try {
                    foreach ($k in $sync.TweakCheckboxes.Keys) {
                        $chk = ($cliIds -contains $k)
                        $sync.TweakCheckboxes[$k].IsChecked = $chk
                        if ($chk) { $cliMatched++ }
                    }
                } finally {
                    $sync.SuppressCountUpdate = $false
                }
                Set-ActivePresetVisual ""
                Update-SelectedCount
                Write-DebloatLog -Level "OK" -Message "CLI -Profile otomatik seçildi ($cliMatched ayar): $($sync.CliOptions.Profile)"
            }
        } catch {
            Write-DebloatLog -Level "WARN" -Message "CLI -Profile yüklenemedi: $($_.Exception.Message)"
        }
    }
})

if ($sync.CurrentTheme -ne "Dark") { Apply-AppTheme $sync.CurrentTheme }
if ($sync.CurrentLang -ne "TR")   { Apply-UiLanguage $sync.CurrentLang }
Set-ActiveFilterVisual "All"
Select-Category "Gizlilik"
Update-SelectedCount

if (Get-Command Show-WinLabStartupDisclaimer -ErrorAction SilentlyContinue) {
    $disclaimerAccepted = Show-WinLabStartupDisclaimer
    if (-not $disclaimerAccepted) {
        Write-DebloatLog -Level "INFO" -Message "Deneme sürümü / sorumluluk reddi onaylanmadı; uygulama kapatılıyor."
        try { if ($sync.LogTimer) { $sync.LogTimer.Stop() } } catch { }
        try { $sync.Window.Close() } catch { }
        exit 0
    }
}

Write-DebloatLog -Level "INFO" -Message "Hazır ($($sync.TweakCheckboxes.Count) ayar, $($sync.CategoryButtons.Count) kategori). Ctrl+K ile Komut Paletini açabilir veya 'Sistemi Tara'ya tıklayabilirsiniz."
[void]$sync.Window.ShowDialog()
