function Invoke-WPFAppxManager {
    $protectedRegex = 'Microsoft\.WindowsStore|Microsoft\.StorePurchaseApp|Microsoft\.VCLibs|Microsoft\.NET\.|Microsoft\.UI\.Xaml|Microsoft\.Services\.Store|Microsoft\.DesktopAppInstaller|Microsoft\.SecHealthUI|Microsoft\.WindowsTerminal|Microsoft\.WindowsCalculator|Microsoft\.Windows\.Photos|Microsoft\.WindowsNotepad|Microsoft\.Paint$|Microsoft\.HEIFImageExtension|Microsoft\.VP9VideoExtensions|Microsoft\.WebMediaExtensions|Microsoft\.WebpImageExtension|Microsoft\.AV1VideoExtension|Microsoft\.RawImageExtension|Microsoft\.DirectX|Microsoft\.Win32WebViewHost|Microsoft\.AccountsControl|Microsoft\.AsyncTextService|Microsoft\.BioEnrollment|Microsoft\.CredDialogHost|Microsoft\.ECApp|Microsoft\.LockApp|Microsoft\.Windows\.CloudExperienceHost|Microsoft\.Windows\.ContentDeliveryManager|Microsoft\.Windows\.OOBENetwork|Microsoft\.Windows\.PeopleExperienceHost|Microsoft\.Windows\.PinningConfirmationDialog|Microsoft\.Windows\.Search|Microsoft\.Windows\.SecHealthUI|Microsoft\.Windows\.ShellExperienceHost|Microsoft\.Windows\.StartMenuExperienceHost|Microsoft\.Windows\.XGpuEjectDialog|Windows\.CBSPreview|Windows\.PrintDialog|windows\.immersivecontrolpanel|MicrosoftWindows\.Client\.CBS|MicrosoftWindows\.Client\.Core|MicrosoftWindows\.UndockedDevKit|NVIDIACorp\.NVIDIAControlPanel|AdvancedMicroDevices|IntelCorporation|RealtekSemiconductor'

    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Canlı AppX Paket Yöneticisi"
        Width="740" Height="560" MinWidth="620" MinHeight="460"
        WindowStartupLocation="CenterOwner" Background="#1A1A1A" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI">
    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="Canlı AppX / Mağaza Uygulaması Temizleyici" FontSize="18" FontWeight="SemiBold" Foreground="#FFFFFF"/>
            <TextBlock Text="Sistemde kurulu kaldırılabilir UWP paketlerini listeler. Windows Store, VCLibs, WebView2, Terminal ve çekirdek sistem paketleri otomatik korunur."
                       FontSize="12" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,4,0,0"/>
        </StackPanel>

        <DockPanel Grid.Row="1" Margin="0,0,0,10">
            <TextBox Name="AppxSearch" DockPanel.Dock="Left" Width="220" Height="30" Padding="8,4"
                     Background="#141414" Foreground="#F3F3F3" BorderBrush="#333333" BorderThickness="1"
                     VerticalContentAlignment="Center"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button Name="AppxSortBtn" Content="Sırala: Önerilen" Padding="9,5" Margin="0,0,6,0"
                        Background="#282828" Foreground="#FBBF24" BorderBrush="#3A3A3A" Cursor="Hand"
                        ToolTip="Sıralama değiştir: Önerilen Üstte / A-Z Alfabetik / Seçili Üstte"/>
                <Button Name="AppxSelectAll" Content="Tümünü Seç" Padding="9,5" Margin="0,0,6,0"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
                <Button Name="AppxRefresh" Content="Yenile" Padding="9,5"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
            </StackPanel>
            <TextBlock Name="AppxCountTxt" Text="Taranıyor..." Foreground="#8A8A8A" FontSize="12"
                       VerticalAlignment="Center" Margin="10,0,0,0"/>
        </DockPanel>

        <Border Grid.Row="2" Background="#141414" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6">
            <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="8">
                <StackPanel Name="AppxListPanel"/>
            </ScrollViewer>
        </Border>

        <DockPanel Grid.Row="3" Margin="0,12,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                <Button Name="AppxCloseBtn" Content="Kapat" Padding="14,7" Margin="0,0,8,0"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
                <Button Name="AppxRemoveBtn" Content="Seçilenleri Kalıcı Kaldır" Padding="14,7"
                        Background="#C42B1C" Foreground="#FFFFFF" BorderThickness="0" FontWeight="SemiBold" Cursor="Hand"/>
            </StackPanel>
            <TextBlock Name="AppxStatusTxt" Text="Kalıcı kaldırma: AllUsers + Provisioned paketler silinir."
                       Foreground="#888888" FontSize="11.5" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $searchBox  = $dlg.FindName("AppxSearch")
    $listPanel  = $dlg.FindName("AppxListPanel")
    $countTxt   = $dlg.FindName("AppxCountTxt")
    $statusTxt  = $dlg.FindName("AppxStatusTxt")
    $sortBtn    = $dlg.FindName("AppxSortBtn")
    $selAllBtn  = $dlg.FindName("AppxSelectAll")
    $refreshBtn = $dlg.FindName("AppxRefresh")
    $removeBtn  = $dlg.FindName("AppxRemoveBtn")
    $closeBtn   = $dlg.FindName("AppxCloseBtn")

    $brushConv = New-Object System.Windows.Media.BrushConverter
    $bloatAppxRegex = 'Bing|Cortana|Copilot|Clipchamp|FeedbackHub|GetHelp|Getstarted|Solitaire|People|MixedReality|Skype|Teams|Todos|YourPhone|Zune|QuickAssist|DevHome|OutlookForWindows|PowerAutomate|OneNote|Advertising|3DViewer|MixedReality|OfficeHub|Messaging|OneConnect|Wallet|SoundRecorder|Alarms|Maps'
    $state = @{ Items = @(); SortMode = "Recommended" }

    $applyAppxSort = {
        $ordered = switch ($state.SortMode) {
            "AZ"       { $state.Items | Sort-Object { $_.Name } }
            "Selected" { $state.Items | Sort-Object @{ Expression = { if ($_.CheckBox.IsChecked) { 0 } else { 1 } } }, @{ Expression = { if ($_.IsRec) { 0 } else { 1 } } }, @{ Expression = { $_.Name } } }
            default    { $state.Items | Sort-Object @{ Expression = { if ($_.IsRec) { 0 } else { 1 } } }, @{ Expression = { $_.Name } } }
        }
        $listPanel.Children.Clear()
        foreach ($it in @($ordered)) { [void]$listPanel.Children.Add($it.Border) }
    }

    $loadAppx = {
        $listPanel.Children.Clear()
        $state.Items = @()
        $removeBtn.IsEnabled = $false
        $countTxt.Text = "Taranıyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $refreshBtn -StatusLabel $statusTxt -BusyText "Kurulu AppX paketleri arka planda taranıyor..." -RawOutput -Variables @{ ProtectedRegex = $protectedRegex } -WorkScript {
            $pkgs = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue |
                Where-Object { (-not $_.IsFramework) -and (-not $_.NonRemovable) -and ($_.Name -notmatch $ProtectedRegex) } |
                Sort-Object Name -Unique |
                ForEach-Object { [PSCustomObject]@{ Name = $_.Name; Version = $_.Version } })
            return ,$pkgs
        } -OnCompleted {
            param($res, $err)
            $removeBtn.IsEnabled = $true
            $listPanel.Children.Clear()
            $state.Items = @()
            if ($err -and (-not $res)) {
                $countTxt.Text = "Tarama hatası"
                $statusTxt.Text = "AppX tarama hatası: $err"
                return
            }
            $pkgs = @($res)
            foreach ($p in $pkgs) {
                $isRec = ($p.Name -match $bloatAppxRegex)
                $b = New-Object System.Windows.Controls.Border
                $b.Background      = $brushConv.ConvertFromString("#222222")
                $b.CornerRadius    = New-Object System.Windows.CornerRadius(5)
                $b.Padding         = New-Object System.Windows.Thickness(10, 7, 10, 7)
                $b.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 5)
                $b.BorderBrush     = $brushConv.ConvertFromString("#2E2E2E")
                $b.BorderThickness = New-Object System.Windows.Thickness(1)

                $g = New-Object System.Windows.Controls.Grid
                $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = [System.Windows.GridLength]::Auto
                [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)

                $lbl = New-Object System.Windows.Controls.TextBlock
                $lbl.Text         = "$($p.Name)   (v$($p.Version))"
                $lbl.Foreground   = $brushConv.ConvertFromString("#F3F3F3")
                $lbl.FontSize     = 12.5
                $lbl.TextWrapping = "Wrap"

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.HorizontalAlignment        = "Stretch"
                $cb.HorizontalContentAlignment = "Stretch"
                $cb.Content = $lbl
                $cb.Tag     = $p
                [System.Windows.Controls.Grid]::SetColumn($cb, 0)
                [void]$g.Children.Add($cb)

                if ($isRec) {
                    $tagB = New-Object System.Windows.Controls.Border
                    $tagB.Background = $brushConv.ConvertFromString("#362A14"); $tagB.CornerRadius = New-Object System.Windows.CornerRadius(4)
                    $tagB.Padding = New-Object System.Windows.Thickness(6, 2, 6, 2); $tagB.VerticalAlignment = "Center"
                    $tagT = New-Object System.Windows.Controls.TextBlock
                    $tagT.Text = "Önerilen"; $tagT.FontSize = 10; $tagT.Foreground = $brushConv.ConvertFromString("#FBBF24")
                    $tagB.Child = $tagT
                    [System.Windows.Controls.Grid]::SetColumn($tagB, 1)
                    [void]$g.Children.Add($tagB)
                }

                $b.Child = $g
                $state.Items += @{ Border = $b; CheckBox = $cb; Name = $p.Name.ToLower(); Pkg = $p; IsRec = $isRec }
            }
            & $applyAppxSort
            $q = $searchBox.Text.Trim().ToLower()
            $vis = 0
            foreach ($it in $state.Items) {
                $show = [string]::IsNullOrEmpty($q) -or $it.Name.Contains($q)
                $it.Border.Visibility = if ($show) { $vis++; [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
            }
            $countTxt.Text = if ([string]::IsNullOrEmpty($q)) { "$($pkgs.Count) kaldırılabilir uygulama" } else { "$vis / $($pkgs.Count) gösteriliyor" }
            $selAllBtn.Content = "Tümünü Seç"
            $statusTxt.Text = "Kalıcı kaldırma: AllUsers + Provisioned paketler silinir."
        }
    }

    $sortBtn.Add_Click({
        $modes = @("Recommended", "AZ", "Selected")
        $labels = @{ "Recommended" = "Sırala: Önerilen"; "AZ" = "Sırala: A-Z"; "Selected" = "Sırala: Seçili" }
        $idx = [array]::IndexOf($modes, $state.SortMode)
        $state.SortMode = $modes[($idx + 1) % $modes.Count]
        $sortBtn.Content = $labels[$state.SortMode]
        & $applyAppxSort
    })

    $searchBox.Add_TextChanged({
        $q = $searchBox.Text.Trim().ToLower()
        $vis = 0
        foreach ($it in $state.Items) {
            $show = [string]::IsNullOrEmpty($q) -or $it.Name.Contains($q)
            $it.Border.Visibility = if ($show) { $vis++; [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        }
        $countTxt.Text = "$vis / $($state.Items.Count) gösteriliyor"
    })

    $selAllBtn.Add_Click({
        $visItems = @($state.Items | Where-Object { $_.Border.Visibility -eq [System.Windows.Visibility]::Visible })
        if ($visItems.Count -eq 0) { return }
        $allOn = (@($visItems | Where-Object { $_.CheckBox.IsChecked }).Count -eq $visItems.Count)
        foreach ($it in $visItems) { $it.CheckBox.IsChecked = (-not $allOn) }
        $selAllBtn.Content = if (-not $allOn) { "Seçimi Kaldır" } else { "Tümünü Seç" }
    })

    $refreshBtn.Add_Click({ & $loadAppx })
    $closeBtn.Add_Click({ $dlg.Close() })

    $removeBtn.Add_Click({
        $chosenRows = @($state.Items | Where-Object { $_.CheckBox.IsChecked })
        $chosenNames = @($chosenRows | ForEach-Object { $_.Pkg.Name })
        if ($chosenNames.Count -eq 0) { $statusTxt.Text = "Önce kaldırılacak en az bir uygulama seçin."; return }
        $hiddenCnt = @($chosenRows | Where-Object { $_.Border.Visibility -ne [System.Windows.Visibility]::Visible }).Count
        $hiddenNote = if ($hiddenCnt -gt 0) { "`n(Dikkat: Arama filtresiyle gizlenmiş $hiddenCnt seçili uygulama da dahildir!)" } else { "" }
        $ans = [System.Windows.MessageBox]::Show("Seçili $($chosenNames.Count) AppX paketi tüm kullanıcılardan kalıcı olarak kaldırılacak.$hiddenNote`n`nDevam edilsin mi?", "AppX Kaldırma Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $refreshBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $removeBtn -StatusLabel $statusTxt -BusyText "Seçili $($chosenNames.Count) AppX paketi arka planda kaldırılıyor..." -RawOutput -Variables @{ ChosenNames = $chosenNames } -WorkScript {
            $removed = 0
            $logs = @()
            foreach ($pkgName in $ChosenNames) {
                try {
                    Get-AppxPackage -AllUsers -Name $pkgName -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction Stop
                    Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -eq $pkgName } | ForEach-Object {
                        Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue | Out-Null
                    }
                    $logs += @{ Level = "OK"; Msg = "AppX Yöneticisi kaldırdı: $pkgName" }
                    $removed++
                } catch {
                    $logs += @{ Level = "WARN"; Msg = "Kaldırılamadı ($pkgName): $($_.Exception.Message)" }
                }
            }
            return [PSCustomObject]@{ Removed = $removed; Logs = $logs }
        } -OnCompleted {
            param($res, $err)
            $refreshBtn.IsEnabled = $true
            if ($res) {
                foreach ($lg in @($res.Logs)) { Write-DebloatLog -Level $lg.Level -Message $lg.Msg }
                $statusTxt.Text = "$($res.Removed) uygulama kalıcı olarak kaldırıldı."
                & $loadAppx
            } else {
                $statusTxt.Text = "Kaldırma hatası: $err"
                Write-DebloatLog -Level "ERROR" -Message "AppX kaldırma hatası: $err"
            }
        }
    })

    $dlg.Add_ContentRendered({ & $loadAppx })
    [void]$dlg.ShowDialog()
}
