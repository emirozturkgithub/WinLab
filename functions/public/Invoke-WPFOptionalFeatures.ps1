function Invoke-WPFOptionalFeatures {
    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Windows Bileşen &amp; Özellik Silici (DISM)"
        Width="780" Height="590" MinWidth="660" MinHeight="480"
        WindowStartupLocation="CenterOwner" Background="#1A1A1A" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="Windows Bileşen &amp; Özellik Silici (DISM)" FontSize="18" FontWeight="SemiBold" Foreground="#FFFFFF"/>
            <TextBlock Text="Sistemde kurulu gereksiz Windows Yeteneklerini (Capability) ve İsteğe Bağlı Özellikleri (Optional Feature) canlı tarar ve DISM ile kaldırır. Çekirdek sistem, .NET ve DirectPlay bileşenleri otomatik korunur."
                       FontSize="12" Foreground="#9A9A9A" TextWrapping="Wrap" LineHeight="17" Margin="0,4,0,0"/>
        </StackPanel>

        <DockPanel Grid.Row="1" Margin="0,0,0,10" LastChildFill="False">
            <Border DockPanel.Dock="Left" Background="#141414" BorderBrush="#333333" BorderThickness="1" CornerRadius="6" Width="280" Height="32">
                <TextBox Name="FeatSearchBox" Background="Transparent" Foreground="#F3F3F3" CaretBrush="#60CDFF"
                         BorderThickness="0" FontSize="12.5" Padding="10,0" VerticalContentAlignment="Center"
                         ToolTip="Bileşen adına göre filtrele"/>
            </Border>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                <Button Name="FeatSortBtn" Content="Sırala: Önerilen" Padding="10,6" Margin="0,0,6,0"
                        Background="#282828" Foreground="#FBBF24" BorderBrush="#3A3A3A" Cursor="Hand" FontSize="11.5"
                        ToolTip="Sıralama değiştir: Önerilen Üstte / A-Z Alfabetik / Seçili Üstte"/>
                <Button Name="FeatSelectBloatBtn" Content="Önerilenleri Seç" Padding="10,6" Margin="0,0,6,0"
                        Background="#282828" Foreground="#60CDFF" BorderBrush="#3A3A3A" Cursor="Hand" FontSize="11.5"/>
                <Button Name="FeatClearSelBtn" Content="Temizle" Padding="9,6" Margin="0,0,6,0"
                        Background="#282828" Foreground="#D0D0D0" BorderBrush="#3A3A3A" Cursor="Hand" FontSize="11.5"/>
                <Button Name="FeatRefreshBtn" Content="Yenile" Padding="9,6"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand" FontSize="11.5"/>
            </StackPanel>
        </DockPanel>

        <Border Grid.Row="2" Background="#141414" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6">
            <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="10">
                <StackPanel Name="FeatListPanel"/>
            </ScrollViewer>
        </Border>

        <DockPanel Grid.Row="3" Margin="0,12,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                <Button Name="FeatCloseBtn" Content="Kapat" Padding="14,7" Margin="0,0,8,0"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
                <Button Name="FeatRemoveBtn" Content="Seçilenleri Kaldır" Padding="16,7"
                        Background="#3B1D1D" Foreground="#FCA5A5" BorderBrush="#6B2B2B" FontWeight="SemiBold" Cursor="Hand"/>
            </StackPanel>
            <TextBlock Name="FeatStatusTxt" Text="Bileşenler taranıyor..." Foreground="#60CDFF" FontSize="12" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $searchBox      = $dlg.FindName("FeatSearchBox")
    $listPanel      = $dlg.FindName("FeatListPanel")
    $statusTxt      = $dlg.FindName("FeatStatusTxt")
    $sortBtn        = $dlg.FindName("FeatSortBtn")
    $selectBloatBtn = $dlg.FindName("FeatSelectBloatBtn")
    $clearSelBtn    = $dlg.FindName("FeatClearSelBtn")
    $refreshBtn     = $dlg.FindName("FeatRefreshBtn")
    $removeBtn      = $dlg.FindName("FeatRemoveBtn")
    $closeBtn       = $dlg.FindName("FeatCloseBtn")

    $brushConv = New-Object System.Windows.Media.BrushConverter

    # Kritik sistem, dil, .NET, DirectPlay, PowerShell, WSL, Defender, OpenSSH ve Windows Hello paketlerini koru
    $protectedRegex = 'Language\.Basic|Language\.Fonts|NetFx|DirectPlay|PowerShell|Windows\.Client\.Core|Browser\.WebView|OneCoreUAP|WMI|MSIX|VBSCRIPT|Print\.Management|Graphics\.Tools|DirectX|Hello\.Face|MediaPlayback|OpenSSH\.Client|Windows-Defender|VirtualMachinePlatform|Microsoft-Windows-Subsystem-Linux'
    # Bilinen gereksiz Windows bileşenleri (tek tıkla seçim için)
    $knownBloatRegex = 'StepsRecorder|MathRecognizer|QuickAssist|WordPad|InternetExplorer|Media\.WindowsMediaPlayer|XPS|WorkFolders|FaxServices|Recall|Printing-Foundation-InternetPrinting|SMB1Protocol|TFTP|TelnetClient|App\.Support\.QuickAssist|OneCoreUAP\.OneSync'

    $state = @{ Rows = @(); SortMode = "Recommended" }

    $applySort = {
        $ordered = switch ($state.SortMode) {
            "AZ"       { $state.Rows | Sort-Object { $_.Item.Name } }
            "Selected" { $state.Rows | Sort-Object @{ Expression = { if ($_.CheckBox.IsChecked) { 0 } else { 1 } } }, @{ Expression = { if ($_.Item.IsBloat) { 0 } else { 1 } } }, @{ Expression = { $_.Item.Name } } }
            default    { $state.Rows | Sort-Object @{ Expression = { if ($_.Item.IsBloat) { 0 } else { 1 } } }, @{ Expression = { $_.Item.Name } } }
        }
        $listPanel.Children.Clear()
        foreach ($r in @($ordered)) { [void]$listPanel.Children.Add($r.Border) }
    }

    $loadFeatures = {
        $listPanel.Children.Clear()
        $state.Rows = @()
        $removeBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $refreshBtn -StatusLabel $statusTxt -BusyText "DISM bileşenleri arka planda taranıyor..." -RawOutput -Variables @{ ProtectedRegex = $protectedRegex; KnownBloatRegex = $knownBloatRegex } -WorkScript {
            $items = @()
            try {
                $caps = Get-WindowsCapability -Online -ErrorAction SilentlyContinue | Where-Object {
                    $_.State -eq "Installed" -and ($_.Name -notmatch $ProtectedRegex)
                } | Sort-Object Name
                foreach ($c in $caps) {
                    $items += [PSCustomObject]@{
                        Kind    = "Capability"
                        Name    = $c.Name
                        IsBloat = ($c.Name -match $KnownBloatRegex)
                    }
                }
            } catch {}

            try {
                $feats = Get-WindowsOptionalFeature -Online -ErrorAction SilentlyContinue | Where-Object {
                    $_.State -eq "Enabled" -and ($_.FeatureName -notmatch $ProtectedRegex)
                } | Sort-Object FeatureName
                foreach ($f in $feats) {
                    $items += [PSCustomObject]@{
                        Kind    = "Feature"
                        Name    = $f.FeatureName
                        IsBloat = ($f.FeatureName -match $KnownBloatRegex)
                    }
                }
            } catch {}
            return ,$items
        } -OnCompleted {
            param($res, $err)
            $removeBtn.IsEnabled = $true
            $listPanel.Children.Clear()
            $state.Rows = @()
            if ($err -and (-not $res)) {
                $statusTxt.Text = "DISM tarama hatası: $err"
                return
            }
            foreach ($it in @($res)) {
                $b = New-Object System.Windows.Controls.Border
                $b.Background      = $brushConv.ConvertFromString("#222222")
                $b.CornerRadius    = New-Object System.Windows.CornerRadius(6)
                $b.Padding         = New-Object System.Windows.Thickness(12, 8, 12, 8)
                $b.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 5)
                $b.BorderBrush     = $brushConv.ConvertFromString("#2E2E2E")
                $b.BorderThickness = New-Object System.Windows.Thickness(1)

                $g = New-Object System.Windows.Controls.Grid
                $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = [System.Windows.GridLength]::Auto
                [void]$g.ColumnDefinitions.Add($c1)
                [void]$g.ColumnDefinitions.Add($c2)

                $lbl = New-Object System.Windows.Controls.TextBlock
                $lbl.Text         = $it.Name
                $lbl.Foreground   = $brushConv.ConvertFromString("#F3F3F3")
                $lbl.FontSize     = 12
                $lbl.TextWrapping = "Wrap"
                $lbl.Margin       = New-Object System.Windows.Thickness(0, 0, 10, 0)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.HorizontalAlignment        = "Stretch"
                $cb.HorizontalContentAlignment = "Stretch"
                $cb.Content   = $lbl
                $cb.IsChecked = $false
                [System.Windows.Controls.Grid]::SetColumn($cb, 0)
                [void]$g.Children.Add($cb)

                $rightStack = New-Object System.Windows.Controls.StackPanel
                $rightStack.Orientation = "Horizontal"
                $rightStack.VerticalAlignment = "Center"

                if ($it.IsBloat) {
                    $bloatTag = New-Object System.Windows.Controls.Border
                    $bloatTag.Background   = $brushConv.ConvertFromString("#362A14")
                    $bloatTag.CornerRadius = New-Object System.Windows.CornerRadius(4)
                    $bloatTag.Padding      = New-Object System.Windows.Thickness(6, 2, 6, 2)
                    $bloatTag.Margin       = New-Object System.Windows.Thickness(0, 0, 6, 0)
                    $bt = New-Object System.Windows.Controls.TextBlock
                    $bt.Text = "Önerilen"; $bt.FontSize = 10; $bt.Foreground = $brushConv.ConvertFromString("#FBBF24")
                    $bloatTag.Child = $bt
                    [void]$rightStack.Children.Add($bloatTag)
                }

                $kindTag = New-Object System.Windows.Controls.Border
                $kindTag.Background   = $brushConv.ConvertFromString("#1E293B")
                $kindTag.CornerRadius = New-Object System.Windows.CornerRadius(4)
                $kindTag.Padding      = New-Object System.Windows.Thickness(6, 2, 6, 2)
                $kt = New-Object System.Windows.Controls.TextBlock
                $kt.Text = if ($it.Kind -eq "Capability") { "Yetenek" } else { "Özellik" }
                $kt.FontSize = 10
                $kt.Foreground = $brushConv.ConvertFromString("#60A5FA")
                $kindTag.Child = $kt
                [void]$rightStack.Children.Add($kindTag)

                [System.Windows.Controls.Grid]::SetColumn($rightStack, 1)
                [void]$g.Children.Add($rightStack)

                $b.Child = $g
                [void]$listPanel.Children.Add($b)

                $state.Rows += @{
                    Border   = $b
                    CheckBox = $cb
                    Item     = $it
                    Search   = "$($it.Name) $($it.Kind)".ToLower()
                }
            }

            & $applySort
            $q = $searchBox.Text.Trim().ToLower()
            if (-not [string]::IsNullOrEmpty($q)) {
                foreach ($r in $state.Rows) {
                    $r.Border.Visibility = if ($r.Search.Contains($q)) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
                }
            }
            $statusTxt.Text = "Toplam $($state.Rows.Count) kaldırılabilir sistem bileşeni bulundu."
        }
    }

    $sortBtn.Add_Click({
        $modes = @("Recommended", "AZ", "Selected")
        $labels = @{ "Recommended" = "Sırala: Önerilen"; "AZ" = "Sırala: A-Z"; "Selected" = "Sırala: Seçili" }
        $idx = [array]::IndexOf($modes, $state.SortMode)
        $state.SortMode = $modes[($idx + 1) % $modes.Count]
        $sortBtn.Content = $labels[$state.SortMode]
        & $applySort
    })

    $searchBox.Add_TextChanged({
        $q = $searchBox.Text.Trim().ToLower()
        foreach ($r in $state.Rows) {
            $vis = ([string]::IsNullOrEmpty($q) -or $r.Search.Contains($q))
            $r.Border.Visibility = if ($vis) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        }
    })

    $selectBloatBtn.Add_Click({
        $cnt = 0
        foreach ($r in $state.Rows) {
            if ($r.Item.IsBloat -and $r.Border.Visibility -eq [System.Windows.Visibility]::Visible) {
                $r.CheckBox.IsChecked = $true
                $cnt++
            }
        }
        $statusTxt.Text = "$cnt önerilen gereksiz bileşen seçildi."
    })

    $clearSelBtn.Add_Click({
        foreach ($r in $state.Rows) { $r.CheckBox.IsChecked = $false }
        $statusTxt.Text = "Seçim temizlendi."
    })

    $refreshBtn.Add_Click($loadFeatures)

    $removeBtn.Add_Click({
        $selectedRows = @($state.Rows | Where-Object { $_.CheckBox.IsChecked })
        $selectedItems = @($selectedRows | ForEach-Object { $_.Item })
        if ($selectedItems.Count -eq 0) {
            [System.Windows.MessageBox]::Show("Lütfen kaldırmak istediğiniz en az bir bileşen seçin.", "Seçim Yok", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            return
        }
        $hiddenCnt = @($selectedRows | Where-Object { $_.Border.Visibility -ne [System.Windows.Visibility]::Visible }).Count
        $hiddenNote = if ($hiddenCnt -gt 0) { "`n(Dikkat: Arama filtresiyle gizlenmiş $hiddenCnt seçili bileşen de dahildir!)" } else { "" }

        $ans = [System.Windows.MessageBox]::Show(
            "Seçilen $($selectedItems.Count) Windows bileşeni DISM ile kaldırılacak.$hiddenNote`nBu işlem arka planda birkaç saniye sürebilir. Devam edilsin mi?",
            "Bileşenleri Kaldır?",
            [System.Windows.MessageBoxButton]::YesNo,
            [System.Windows.MessageBoxImage]::Warning
        )
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $refreshBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $removeBtn -StatusLabel $statusTxt -BusyText "Seçilen $($selectedItems.Count) DISM bileşeni arka planda kaldırılıyor..." -RawOutput -Variables @{ SelectedItems = $selectedItems } -WorkScript {
            $removed = 0
            $failed  = 0
            $logs    = @()
            foreach ($it in $SelectedItems) {
                try {
                    if ($it.Kind -eq "Capability") {
                        Remove-WindowsCapability -Online -Name $it.Name -ErrorAction Stop | Out-Null
                    } else {
                        Disable-WindowsOptionalFeature -Online -FeatureName $it.Name -NoRestart -ErrorAction Stop | Out-Null
                    }
                    $removed++
                    $logs += @{ Level = "OK"; Msg = "DISM Bileşen kaldırıldı ($($it.Kind)): $($it.Name)" }
                } catch {
                    $failed++
                    $logs += @{ Level = "WARN"; Msg = "DISM Bileşen kaldırılamadı ($($it.Name)): $($_.Exception.Message)" }
                }
            }
            return [PSCustomObject]@{ Removed = $removed; Failed = $failed; Logs = $logs }
        } -OnCompleted {
            param($res, $err)
            $refreshBtn.IsEnabled = $true
            if ($res) {
                foreach ($lg in @($res.Logs)) { Write-DebloatLog -Level $lg.Level -Message $lg.Msg }
                [System.Windows.MessageBox]::Show("İşlem tamamlandı.`n`nKaldırılan: $($res.Removed)`nAtlanan/Hatalı: $($res.Failed)", "Bileşen Temizliği Bitti", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
                & $loadFeatures
            } else {
                $statusTxt.Text = "Kaldırma hatası: $err"
                Write-DebloatLog -Level "ERROR" -Message "DISM kaldırma hatası: $err"
            }
        }
    })

    $closeBtn.Add_Click({ $dlg.Close() })

    $dlg.Add_ContentRendered({ & $loadFeatures })
    [void]$dlg.ShowDialog()
}
