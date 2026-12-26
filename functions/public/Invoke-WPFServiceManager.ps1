function Invoke-WPFServiceManager {
    $protectedSvcRegex = '^(RpcSs|RpcEptMapper|DcomLaunch|LSM|SamSs|Power|PlugPlay|BrokerInfrastructure|SystemEventsBroker|CoreMessagingRegistrar|EventLog|EventSystem|BFE|mpssvc|Dhcp|Dnscache|nsi|NlaSvc|Netman|netprofm|LanmanWorkstation|LanmanServer|AudioSrv|AudioEndpointBuilder|MMCSS|ProfSvc|UserManager|Schedule|CryptSvc|WinDefend|SecurityHealthService|Sense|WdNisSvc|Winmgmt|Themes|FontCache|StateRepository|Appinfo|gpsvc|VaultSvc|KeyIso|TimeBrokerSvc|Wcmsvc|WlanSvc|WwanSvc|AppXSvc|TokenBroker|TrustedInstaller|sppsvc|VSS|TextInputManagementService|DsmSvc|DeviceInstall|DispBrokerDesktopSvc|StorSvc|WinHttpAutoProxySvc|NcbService|NVDisplay\.ContainerLocalSystem|AMD External Events Utility)$'

    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Canlı Servis Yöneticisi"
        Width="820" Height="580" MinWidth="680" MinHeight="480"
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
            <TextBlock Text="Canlı Windows Servis Yöneticisi" FontSize="18" FontWeight="SemiBold" Foreground="#FFFFFF"/>
            <TextBlock Text="Kritik sistem, ağ, ses ve önyükleme servisleri otomatik koruma altındadır. Gereksiz arka plan servislerini Manuel veya Devre Dışı yaparak işlem sayısını düşürebilirsiniz."
                       FontSize="12" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,4,0,0"/>
        </StackPanel>

        <DockPanel Grid.Row="1" Margin="0,0,0,10">
            <TextBox Name="SvcSearch" DockPanel.Dock="Left" Width="220" Height="30" Padding="8,4"
                     Background="#141414" Foreground="#F3F3F3" BorderBrush="#333333" BorderThickness="1"
                     VerticalContentAlignment="Center"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <CheckBox Name="SvcRunningOnly" Content="Sadece Çalışanlar" IsChecked="True" Foreground="#C8C8C8"
                          VerticalAlignment="Center" Margin="0,0,10,0" FontSize="12"/>
                <Button Name="SvcSortBtn" Content="Sırala: Önerilen" Padding="9,5" Margin="0,0,6,0"
                        Background="#282828" Foreground="#FBBF24" BorderBrush="#3A3A3A" Cursor="Hand"
                        ToolTip="Sıralama değiştir: Önerilen Üstte / A-Z Alfabetik / Çalışanlar Üstte / Seçili Üstte"/>
                <Button Name="SvcRefresh" Content="Yenile" Padding="9,5"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
            </StackPanel>
            <TextBlock Name="SvcCountTxt" Text="Yükleniyor..." Foreground="#8A8A8A" FontSize="12"
                       VerticalAlignment="Center" Margin="10,0,0,0"/>
        </DockPanel>

        <Border Grid.Row="2" Background="#141414" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6">
            <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="8">
                <StackPanel Name="SvcListPanel"/>
            </ScrollViewer>
        </Border>

        <DockPanel Grid.Row="3" Margin="0,12,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                <Button Name="SvcAutoBtn" Content="Otomatik" Padding="11,7" Margin="0,0,6,0"
                        Background="#282828" Foreground="#4ADE80" BorderBrush="#3A3A3A" Cursor="Hand"/>
                <Button Name="SvcManualBtn" Content="Manuel Yap" Padding="11,7" Margin="0,0,6,0"
                        Background="#282828" Foreground="#60CDFF" BorderBrush="#3A3A3A" Cursor="Hand"/>
                <Button Name="SvcDisableBtn" Content="Devre Dışı" Padding="11,7" Margin="0,0,8,0"
                        Background="#C42B1C" Foreground="#FFFFFF" BorderThickness="0" FontWeight="SemiBold" Cursor="Hand"/>
                <Button Name="SvcCloseBtn" Content="Kapat" Padding="12,7"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
            </StackPanel>
            <TextBlock Name="SvcStatusTxt" Text="Öneri: Emin olmadığınız servisleri önce 'Manuel Yap' ile test edin."
                       Foreground="#888888" FontSize="11.5" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $searchBox  = $dlg.FindName("SvcSearch")
    $runOnlyCb  = $dlg.FindName("SvcRunningOnly")
    $listPanel  = $dlg.FindName("SvcListPanel")
    $countTxt   = $dlg.FindName("SvcCountTxt")
    $statusTxt  = $dlg.FindName("SvcStatusTxt")
    $sortBtn    = $dlg.FindName("SvcSortBtn")
    $refreshBtn = $dlg.FindName("SvcRefresh")
    $autoBtn    = $dlg.FindName("SvcAutoBtn")
    $manualBtn  = $dlg.FindName("SvcManualBtn")
    $disableBtn = $dlg.FindName("SvcDisableBtn")
    $closeBtn   = $dlg.FindName("SvcCloseBtn")

    $brushConv = New-Object System.Windows.Media.BrushConverter
    $recSvcRegex = '^(DiagTrack|dmwappushservice|SysMain|MapsBroker|Fax|RetailDemo|RemoteRegistry|WerSvc|WMPNetworkSvc|PcaSvc|wisvc|edgeupdate|edgeupdatem|gupdate|gupdatem|AdobeARMservice|TabletInputService|SEMgrSvc|WalletService|PhoneSvc|SCardSvr)$'
    $state = @{ Items = @(); SortMode = "Recommended" }

    $applySvcSort = {
        $ordered = switch ($state.SortMode) {
            "AZ"       { $state.Items | Sort-Object { $_.Display } }
            "Running"  { $state.Items | Sort-Object @{ Expression = { if ($_.Status -eq "Running") { 0 } else { 1 } } }, @{ Expression = { $_.Display } } }
            "Selected" { $state.Items | Sort-Object @{ Expression = { if ($_.CheckBox.IsChecked) { 0 } else { 1 } } }, @{ Expression = { $_.Display } } }
            default    { $state.Items | Sort-Object @{ Expression = { if ($_.IsRec) { 0 } else { 1 } } }, @{ Expression = { if ($_.Status -eq "Running") { 0 } else { 1 } } }, @{ Expression = { $_.Display } } }
        }
        $listPanel.Children.Clear()
        foreach ($it in @($ordered)) { [void]$listPanel.Children.Add($it.Border) }
    }

    $filterList = {
        $q = $searchBox.Text.Trim().ToLower()
        $onlyRun = [bool]$runOnlyCb.IsChecked
        $vis = 0
        foreach ($it in $state.Items) {
            $okRun = (-not $onlyRun) -or ($it.Status -eq "Running")
            $okTxt = [string]::IsNullOrEmpty($q) -or $it.Search.Contains($q)
            if ($okRun -and $okTxt) {
                $it.Border.Visibility = [System.Windows.Visibility]::Visible
                $vis++
            } else {
                $it.Border.Visibility = [System.Windows.Visibility]::Collapsed
            }
        }
        $countTxt.Text = "$vis / $($state.Items.Count) servis"
    }

    $loadServices = {
        $listPanel.Children.Clear()
        $state.Items = @()
        $countTxt.Text = "Taranıyor..."
        $autoBtn.IsEnabled = $false; $manualBtn.IsEnabled = $false; $disableBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $refreshBtn -StatusLabel $statusTxt -BusyText "Windows servisleri arka planda taranıyor..." -RawOutput -Variables @{ ProtectedSvcRegex = $protectedSvcRegex } -WorkScript {
            $svcs = @(Get-CimInstance Win32_Service -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -notmatch $ProtectedSvcRegex } |
                Sort-Object State, DisplayName |
                ForEach-Object { [PSCustomObject]@{ Name = $_.Name; DisplayName = $_.DisplayName; State = $_.State; StartMode = $_.StartMode } })
            return ,$svcs
        } -OnCompleted {
            param($res, $err)
            $autoBtn.IsEnabled = $true; $manualBtn.IsEnabled = $true; $disableBtn.IsEnabled = $true
            $listPanel.Children.Clear()
            $state.Items = @()
            if ($err -and (-not $res)) {
                $statusTxt.Text = "Servis tarama hatası: $err"
                return
            }
            foreach ($s in @($res)) {
                $isRec = ($s.Name -match $recSvcRegex)
                $b = New-Object System.Windows.Controls.Border
                $b.Background      = $brushConv.ConvertFromString("#222222")
                $b.CornerRadius    = New-Object System.Windows.CornerRadius(5)
                $b.Padding         = New-Object System.Windows.Thickness(10, 6, 10, 6)
                $b.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 4)
                $b.BorderBrush     = $brushConv.ConvertFromString("#2E2E2E")
                $b.BorderThickness = New-Object System.Windows.Thickness(1)

                $g = New-Object System.Windows.Controls.Grid
                $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = [System.Windows.GridLength]::Auto
                [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)

                $sp = New-Object System.Windows.Controls.StackPanel
                $t1 = New-Object System.Windows.Controls.TextBlock
                $stLabel = if ($s.State -eq "Running") { "Çalışıyor" } else { "Durduruldu" }
                $t1.Text         = "$($s.DisplayName)   [$($s.Name)]"
                $t1.Foreground   = $brushConv.ConvertFromString("#F3F3F3")
                $t1.FontSize     = 12.5
                $t1.FontWeight   = "Medium"
                $t1.TextWrapping = "Wrap"

                $t2 = New-Object System.Windows.Controls.TextBlock
                $t2.Text         = "Durum: $stLabel  ·  Başlangıç: $($s.StartMode)"
                $t2.Foreground   = if ($s.State -eq "Running") { $brushConv.ConvertFromString("#4ADE80") } else { $brushConv.ConvertFromString("#8A8A8A") }
                $t2.FontSize     = 11
                $t2.TextWrapping = "Wrap"
                $t2.Margin       = New-Object System.Windows.Thickness(0, 2, 0, 0)

                [void]$sp.Children.Add($t1)
                [void]$sp.Children.Add($t2)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.HorizontalAlignment        = "Stretch"
                $cb.HorizontalContentAlignment = "Stretch"
                $cb.Content = $sp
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
                $state.Items += @{
                    Border   = $b
                    CheckBox = $cb
                    Name     = $s.Name
                    Display  = $s.DisplayName
                    Status   = $s.State
                    IsRec    = $isRec
                    Search   = "$($s.DisplayName) $($s.Name) $($s.StartMode)".ToLower()
                }
            }
            & $applySvcSort
            & $filterList
            $statusTxt.Text = "Öneri: Emin olmadığınız servisleri önce 'Manuel Yap' ile test edin."
        }
    }

    $applyMode = {
        param([string]$TargetMode)
        $chosen = @($state.Items | Where-Object { $_.CheckBox.IsChecked })
        if ($chosen.Count -eq 0) { $statusTxt.Text = "Önce en az bir servis seçin."; return }
        $hiddenCnt = @($chosen | Where-Object { $_.Border.Visibility -ne [System.Windows.Visibility]::Visible }).Count
        if ($hiddenCnt -gt 0 -or $TargetMode -eq "Disabled") {
            $extra = if ($hiddenCnt -gt 0) { "`n(Dikkat: Seçiminizde aktif filtre nedeniyle gizli kalan $hiddenCnt servis de bulunuyor!)" } else { "" }
            $ans = [System.Windows.MessageBox]::Show("Seçili $($chosen.Count) servis '$TargetMode' moduna alınacak.$extra`n`nDevam edilsin mi?", "Servis Değişikliği Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
            if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        }
        $svcNames = @($chosen | ForEach-Object { $_.Name })
        $autoBtn.IsEnabled = $false; $manualBtn.IsEnabled = $false; $disableBtn.IsEnabled = $false; $refreshBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -StatusLabel $statusTxt -BusyText "Seçili $($svcNames.Count) servis '$TargetMode' yapılıyor..." -RawOutput -Variables @{ SvcNames = $svcNames; TargetMode = $TargetMode } -WorkScript {
            $startMap = @{ "Automatic" = 2; "Manual" = 3; "Disabled" = 4 }
            $ok = 0; $logs = @()
            foreach ($name in $SvcNames) {
                try {
                    try { Set-Service -Name $name -StartupType $TargetMode -ErrorAction Stop }
                    catch {
                        $rp = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
                        if (Test-Path -LiteralPath $rp) { Set-ItemProperty -LiteralPath $rp -Name "Start" -Value $startMap[$TargetMode] -Type DWord -Force }
                    }
                    if ($TargetMode -eq "Disabled") { Stop-Service -Name $name -Force -ErrorAction SilentlyContinue }
                    $logs += @{ Level = "OK"; Msg = "Servis Yöneticisi: $name -> $TargetMode" }
                    $ok++
                } catch {
                    $logs += @{ Level = "WARN"; Msg = "Servis değiştirilemedi ($name): $($_.Exception.Message)" }
                }
            }
            return [PSCustomObject]@{ Ok = $ok; Logs = $logs }
        } -OnCompleted {
            param($res, $err)
            $autoBtn.IsEnabled = $true; $manualBtn.IsEnabled = $true; $disableBtn.IsEnabled = $true; $refreshBtn.IsEnabled = $true
            if ($res) {
                foreach ($lg in @($res.Logs)) { Write-DebloatLog -Level $lg.Level -Message $lg.Msg }
                $statusTxt.Text = "$($res.Ok) servis '$TargetMode' olarak güncellendi."
                & $loadServices
            } else {
                $statusTxt.Text = "Servis güncelleme hatası: $err"
            }
        }
    }

    $sortBtn.Add_Click({
        $modes = @("Recommended", "AZ", "Running", "Selected")
        $labels = @{ "Recommended" = "Sırala: Önerilen"; "AZ" = "Sırala: A-Z"; "Running" = "Sırala: Çalışanlar"; "Selected" = "Sırala: Seçili" }
        $idx = [array]::IndexOf($modes, $state.SortMode)
        $state.SortMode = $modes[($idx + 1) % $modes.Count]
        $sortBtn.Content = $labels[$state.SortMode]
        & $applySvcSort
    })
    $dlg.Add_ContentRendered({ & $loadServices })
    $searchBox.Add_TextChanged({ & $filterList })
    $runOnlyCb.Add_Checked({ & $filterList })
    $runOnlyCb.Add_Unchecked({ & $filterList })
    $refreshBtn.Add_Click({ & $loadServices })
    $autoBtn.Add_Click({ & $applyMode "Automatic" })
    $manualBtn.Add_Click({ & $applyMode "Manual" })
    $disableBtn.Add_Click({ & $applyMode "Disabled" })
    $closeBtn.Add_Click({ $dlg.Close() })

    [void]$dlg.ShowDialog()
}
