function Invoke-WPFDriftGuard {
    $xamlStr = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Drift Guard — Windows Update Sonrası Ayar Denetimi"
        Height="660" Width="960" MinHeight="540" MinWidth="800"
        WindowStartupLocation="CenterOwner" Background="#161616" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Window.Resources>
        <Style x:Key="DgPrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#34D399"/>
            <Setter Property="Foreground" Value="#0A0A0A"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Padding" Value="16,8"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#6EE7B7"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="DgSecBtn" TargetType="Button">
            <Setter Property="Background" Value="#262626"/>
            <Setter Property="Foreground" Value="#EAEAEA"/>
            <Setter Property="BorderBrush" Value="#383838"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Padding" Value="12,7"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#323232"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>
    </Window.Resources>

    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- HEADER -->
        <DockPanel Grid.Row="0" Margin="0,0,0,12" LastChildFill="False">
            <StackPanel DockPanel.Dock="Left">
                <TextBlock Text="Drift Guard — Windows Update Sonrası Bozulan Ayarları Yakala" FontSize="18" FontWeight="SemiBold" Foreground="#34D399"/>
                <TextBlock Text="Daha önce uyguladığınız ayarları canlı sistemle karşılaştırır; Windows'un geri açtığı ayarları tek listede gösterir." FontSize="12" Foreground="#9A9A9A" Margin="0,3,0,0"/>
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                <Button Name="DgSeedBtn" Content="Aktifleri Takibe Al" Style="{StaticResource DgSecBtn}" Margin="0,0,8,0"
                        ToolTip="Mevcut sistemde zaten uygulanmış ayarları tarayıp Drift Guard geçmişine ekler"/>
                <Button Name="DgRescanBtn" Content="Yeniden Tara" Style="{StaticResource DgSecBtn}"/>
            </StackPanel>
        </DockPanel>

        <!-- SUMMARY CARDS -->
        <Grid Grid.Row="1" Margin="0,0,0,12">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="10"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="10"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="10"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <Border Grid.Column="0" Background="#121212" BorderBrush="#2A2A2A" BorderThickness="1" CornerRadius="7" Padding="12,9">
                <StackPanel>
                    <TextBlock Text="Takipteki Ayar" FontSize="11" Foreground="#9A9A9A"/>
                    <TextBlock Name="DgTotalCnt" Text="—" FontSize="20" FontWeight="Bold" Foreground="#60CDFF" Margin="0,2,0,0"/>
                </StackPanel>
            </Border>
            <Border Grid.Column="2" Background="#10241C" BorderBrush="#1E4D3B" BorderThickness="1" CornerRadius="7" Padding="12,9">
                <StackPanel>
                    <TextBlock Text="Sağlam (Aktif)" FontSize="11" Foreground="#6EE7B7"/>
                    <TextBlock Name="DgOkCnt" Text="—" FontSize="20" FontWeight="Bold" Foreground="#34D399" Margin="0,2,0,0"/>
                </StackPanel>
            </Border>
            <Border Grid.Column="4" Background="#2B1414" BorderBrush="#5C2424" BorderThickness="1" CornerRadius="7" Padding="12,9">
                <StackPanel>
                    <TextBlock Text="Bozulmuş (Drift!)" FontSize="11" Foreground="#FCA5A5"/>
                    <TextBlock Name="DgDriftCnt" Text="—" FontSize="20" FontWeight="Bold" Foreground="#F87171" Margin="0,2,0,0"/>
                </StackPanel>
            </Border>
            <Border Grid.Column="6" Background="#141C26" BorderBrush="#263B52" BorderThickness="1" CornerRadius="7" Padding="12,9">
                <StackPanel>
                    <TextBlock Text="Komut Bazlı" FontSize="11" Foreground="#93C5FD"/>
                    <TextBlock Name="DgCmdCnt" Text="—" FontSize="20" FontWeight="Bold" Foreground="#60A5FA" Margin="0,2,0,0"/>
                </StackPanel>
            </Border>
        </Grid>

        <!-- DRIFT LIST -->
        <Border Grid.Row="2" Background="#121212" BorderBrush="#2A2A2A" BorderThickness="1" CornerRadius="8" Padding="12">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>
                <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                    <TextBlock Name="DgListTitle" DockPanel.Dock="Left" Text="Bozulan / Geri Açılan Ayarlar" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" VerticalAlignment="Center"/>
                    <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                        <Button Name="DgSelectAllBtn" Content="Tümünü Seç" Style="{StaticResource DgSecBtn}" Padding="10,4" FontSize="11.5" Margin="0,0,6,0"/>
                        <Button Name="DgClearSelBtn" Content="Seçimi Temizle" Style="{StaticResource DgSecBtn}" Padding="10,4" FontSize="11.5" Margin="0,0,6,0"/>
                        <Button Name="DgUntrackBtn" Content="Takibi Bırak" Style="{StaticResource DgSecBtn}" Padding="10,4" FontSize="11.5" Foreground="#FBBF24"
                                ToolTip="Seçili ayarları artık Drift Guard geçmişinde takip etme"/>
                    </StackPanel>
                </DockPanel>
                <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <TextBlock Name="DgEmptyTxt" Text="Canlı sistem taranıyor..." Foreground="#9A9A9A" FontSize="12.5" TextWrapping="Wrap" Margin="4,18,4,0"/>
                        <StackPanel Name="DgDriftPanel"/>
                    </StackPanel>
                </ScrollViewer>
            </Grid>
        </Border>

        <!-- LIVE LOG & PROGRESS -->
        <Border Grid.Row="3" Background="#121212" BorderBrush="#262626" BorderThickness="1" CornerRadius="8" Padding="10" Margin="0,12,0,0">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="76"/>
                </Grid.RowDefinitions>
                <DockPanel Grid.Row="0" Margin="0,0,0,6" LastChildFill="False">
                    <TextBlock Name="DgStatusTxt" DockPanel.Dock="Left" Text="Hazır" FontSize="11.5" Foreground="#A8A8A8"/>
                    <TextBlock Name="DgPctTxt" DockPanel.Dock="Right" Text="" FontSize="11.5" Foreground="#34D399" FontWeight="SemiBold"/>
                </DockPanel>
                <ProgressBar Name="DgProgress" Grid.Row="1" Height="4" Minimum="0" Maximum="100" Value="0" Background="#242424" Foreground="#34D399" BorderThickness="0" Margin="0,0,0,6"/>
                <TextBox Name="DgLogBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                         Background="#0B0B0B" Foreground="#CFCFCF" BorderBrush="#222222" BorderThickness="1"
                         Padding="8,5" FontFamily="Cascadia Mono, Consolas" FontSize="11"/>
            </Grid>
        </Border>

        <!-- FOOTER -->
        <DockPanel Grid.Row="4" Margin="0,12,0,0" LastChildFill="False">
            <TextBlock Name="DgSelCountTxt" DockPanel.Dock="Left" Text="0 ayar seçili" FontSize="12" Foreground="#9A9A9A" VerticalAlignment="Center"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button Name="DgCloseBtn" Content="Kapat" Style="{StaticResource DgSecBtn}" Margin="0,0,8,0"/>
                <Button Name="DgReapplyBtn" Content="Seçilenleri Tekrar Kapat" Style="{StaticResource DgPrimaryBtn}" IsEnabled="False"/>
            </StackPanel>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$doc = $xamlStr
    $win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $doc))
    $win.Owner = $sync.Window

    $totalCntTxt = $win.FindName("DgTotalCnt")
    $okCntTxt    = $win.FindName("DgOkCnt")
    $driftCntTxt = $win.FindName("DgDriftCnt")
    $cmdCntTxt   = $win.FindName("DgCmdCnt")
    $emptyTxt    = $win.FindName("DgEmptyTxt")
    $driftPanel  = $win.FindName("DgDriftPanel")
    $statusTxt   = $win.FindName("DgStatusTxt")
    $pctTxt      = $win.FindName("DgPctTxt")
    $progressBar = $win.FindName("DgProgress")
    $logBox      = $win.FindName("DgLogBox")
    $selCountTxt = $win.FindName("DgSelCountTxt")
    $reapplyBtn  = $win.FindName("DgReapplyBtn")
    $rescanBtn   = $win.FindName("DgRescanBtn")
    $seedBtn     = $win.FindName("DgSeedBtn")
    $selectAllBtn = $win.FindName("DgSelectAllBtn")
    $clearSelBtn = $win.FindName("DgClearSelBtn")
    $untrackBtn  = $win.FindName("DgUntrackBtn")
    $closeBtn    = $win.FindName("DgCloseBtn")

    $bConv = New-Object System.Windows.Media.BrushConverter
    $dgState = @{ Busy = $false; ActivePS = $null; ActiveRS = $null; CheckRows = @() }

    $updateDgSelection = {
        $cnt = 0
        foreach ($r in $dgState.CheckRows) {
            if ($r.CheckBox.IsChecked) { $cnt++ }
        }
        $selCountTxt.Text     = "$cnt ayar seçili"
        $reapplyBtn.IsEnabled = ($cnt -gt 0) -and (-not $dgState.Busy)
        $untrackBtn.IsEnabled = ($cnt -gt 0) -and (-not $dgState.Busy)
    }

    $runDriftScan = {
        $driftPanel.Children.Clear()
        $dgState.CheckRows = @()
        & $updateDgSelection
        $emptyTxt.Visibility = [System.Windows.Visibility]::Visible
        $emptyTxt.Text       = "Daha önce uygulanan ayarlar canlı sistemle karşılaştırılıyor..."
        $statusTxt.Text      = "Drift taraması çalışıyor..."
        $totalCntTxt.Text    = "..."
        $okCntTxt.Text       = "..."
        $driftCntTxt.Text    = "..."
        $cmdCntTxt.Text      = "..."

        $historyMap = Get-AppliedHistory
        $allTweaks  = @($sync.configs.tweaks)
        $testFnDef  = (Get-Item "function:Test-DebloatTweakStatus" -ErrorAction SilentlyContinue).Definition

        Invoke-UiAsyncTask -OwnerWindow $win -TriggerButton $rescanBtn -RawOutput -Variables @{
            HistoryMap = $historyMap
            AllTweaks  = $allTweaks
            TestFnDef  = $testFnDef
        } -WorkScript {
            if ($TestFnDef) { Set-Item -Path "function:Test-DebloatTweakStatus" -Value $TestFnDef }
            if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
                New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT -ErrorAction SilentlyContinue | Out-Null
            }

            $byId = @{}
            foreach ($tw in $AllTweaks) { if ($tw -and $tw.id) { $byId[[string]$tw.id] = $tw } }

            $tracked = New-Object System.Collections.ArrayList
            foreach ($k in $HistoryMap.Keys) {
                if ($byId.ContainsKey($k)) {
                    [void]$tracked.Add([PSCustomObject]@{ Tweak = $byId[$k]; Meta = $HistoryMap[$k] })
                }
            }

            $installedAppx = @()
            $needsAppx = $false
            foreach ($it in $tracked) {
                if ($it.Tweak.appx -and $it.Tweak.appx.Count -gt 0) { $needsAppx = $true; break }
            }
            if ($needsAppx) {
                $installedAppx = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
            }

            $drifted = New-Object System.Collections.ArrayList
            $okNum   = 0
            $cmdNum  = 0

            foreach ($it in $tracked) {
                $st = Test-DebloatTweakStatus -Tweak $it.Tweak -InstalledAppxNames $installedAppx
                if ($st -eq "Applied") {
                    $okNum++
                } elseif ($st -eq "Action") {
                    $cmdNum++
                } else {
                    $appliedDisp = ""
                    if ($it.Meta.appliedAt) {
                        try { $appliedDisp = ([datetime]::Parse($it.Meta.appliedAt)).ToString("dd.MM.yyyy HH:mm") } catch { $appliedDisp = [string]$it.Meta.appliedAt }
                    }
                    [void]$drifted.Add([PSCustomObject]@{
                        Tweak       = $it.Tweak
                        Status      = $st
                        AppliedDisp = $appliedDisp
                    })
                }
            }

            return [PSCustomObject]@{
                TrackedCount = $tracked.Count
                OkCount      = $okNum
                CmdCount     = $cmdNum
                Drifted      = @($drifted)
            }
        } -OnCompleted {
            param($res, $err)
            if ($err -or (-not $res)) {
                $statusTxt.Text = "Tarama hatası: $err"
                $emptyTxt.Text  = "Drift taraması tamamlanamadı: $err"
                return
            }

            $totalCntTxt.Text = "$($res.TrackedCount)"
            $okCntTxt.Text    = "$($res.OkCount)"
            $driftCntTxt.Text = "$($res.Drifted.Count)"
            $cmdCntTxt.Text   = "$($res.CmdCount)"

            if ($res.TrackedCount -eq 0) {
                $emptyTxt.Visibility = [System.Windows.Visibility]::Visible
                $emptyTxt.Text = "Henüz takip edilen uygulanmış ayar geçmişi yok.`n• Ana pencereden ayar uyguladığınızda otomatik olarak burada takip edilir.`n• Veya sağ üstteki 'Aktifleri Takibe Al' butonuyla sisteminizde zaten aktif olan ayarları geçmişe kaydedebilirsiniz."
                $statusTxt.Text = "Geçmiş boş (0 takip edilen ayar)."
                return
            }

            if ($res.Drifted.Count -eq 0) {
                $emptyTxt.Visibility = [System.Windows.Visibility]::Visible
                $emptyTxt.Text = "Harika! Takip edilen $($res.TrackedCount) ayardan hiçbiri Windows Update veya sistem tarafından bozulmamış ($($res.OkCount) aktif, $($res.CmdCount) komut bazlı)."
                $statusTxt.Text = "Tüm takip edilen ayarlar sağlam."
                return
            }

            $emptyTxt.Visibility = [System.Windows.Visibility]::Collapsed
            $rows = New-Object System.Collections.ArrayList

            foreach ($d in $res.Drifted) {
                $tw = $d.Tweak
                $card = New-Object System.Windows.Controls.Border
                $card.Background      = $bConv.ConvertFromString("#1D1D1D")
                $card.BorderBrush     = $bConv.ConvertFromString("#3A2525")
                $card.BorderThickness = New-Object System.Windows.Thickness(1)
                $card.CornerRadius    = New-Object System.Windows.CornerRadius(6)
                $card.Padding         = New-Object System.Windows.Thickness(12, 9, 12, 9)
                $card.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 6)

                $g = New-Object System.Windows.Controls.Grid
                $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = [System.Windows.GridLength]::Auto
                [void]$g.ColumnDefinitions.Add($c0)
                [void]$g.ColumnDefinitions.Add($c1)

                $sp = New-Object System.Windows.Controls.StackPanel
                $t1 = New-Object System.Windows.Controls.TextBlock
                $t1.Text = "$($tw.name)"; $t1.FontSize = 13; $t1.FontWeight = "Medium"; $t1.Foreground = $bConv.ConvertFromString("#F3F3F3"); $t1.TextWrapping = "Wrap"
                $t2 = New-Object System.Windows.Controls.TextBlock
                $t2.Text = "$($tw.tab) · $($tw.tier) · Son Uygulama: $($d.AppliedDisp)"; $t2.FontSize = 11; $t2.Foreground = $bConv.ConvertFromString("#9A9A9A"); $t2.Margin = New-Object System.Windows.Thickness(0, 2, 0, 0)
                [void]$sp.Children.Add($t1)
                [void]$sp.Children.Add($t2)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.IsChecked = $false
                $cb.Content   = $sp
                $cb.VerticalContentAlignment = "Center"
                $cb.Add_Checked({ & $updateDgSelection })
                $cb.Add_Unchecked({ & $updateDgSelection })
                [System.Windows.Controls.Grid]::SetColumn($cb, 0)
                [void]$g.Children.Add($cb)

                $stBd = New-Object System.Windows.Controls.Border
                $stBd.CornerRadius = New-Object System.Windows.CornerRadius(4)
                $stBd.Padding      = New-Object System.Windows.Thickness(8, 3, 8, 3)
                $stBd.Margin       = New-Object System.Windows.Thickness(10, 0, 0, 0)
                $stBd.VerticalAlignment = "Center"
                $stTxt = New-Object System.Windows.Controls.TextBlock
                $stTxt.FontSize = 11; $stTxt.FontWeight = "SemiBold"
                if ($d.Status -eq "Partial") {
                    $stBd.Background = $bConv.ConvertFromString("#2E2312")
                    $stTxt.Foreground = $bConv.ConvertFromString("#FBBF24")
                    $stTxt.Text = "Kısmen Bozulmuş"
                } else {
                    $stBd.Background = $bConv.ConvertFromString("#331717")
                    $stTxt.Foreground = $bConv.ConvertFromString("#F87171")
                    $stTxt.Text = "Geri Açılmış (Drift)"
                }
                $stBd.Child = $stTxt
                [System.Windows.Controls.Grid]::SetColumn($stBd, 1)
                [void]$g.Children.Add($stBd)

                $card.Child = $g
                [void]$driftPanel.Children.Add($card)
                [void]$rows.Add(@{ CheckBox = $cb; Tweak = $tw })
            }

            $dgState.CheckRows = @($rows)
            & $updateDgSelection
            $statusTxt.Text = "$($res.Drifted.Count) bozulmuş ayar bulundu. Tekrar kapatmak istediklerinizi işaretleyin."
        }
    }

    $seedBtn.Add_Click({
        if ($dgState.Busy) { return }
        $statusTxt.Text = "Mevcut sistemdeki aktif ayarlar taranıp geçmişe ekleniyor..."
        $allTweaks = @($sync.configs.tweaks)
        $testFnDef = (Get-Item "function:Test-DebloatTweakStatus" -ErrorAction SilentlyContinue).Definition

        Invoke-UiAsyncTask -OwnerWindow $win -TriggerButton $seedBtn -RawOutput -Variables @{
            AllTweaks = $allTweaks
            TestFnDef = $testFnDef
        } -WorkScript {
            if ($TestFnDef) { Set-Item -Path "function:Test-DebloatTweakStatus" -Value $TestFnDef }
            if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
                New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT -ErrorAction SilentlyContinue | Out-Null
            }
            $installedAppx = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
            $found = New-Object System.Collections.ArrayList
            foreach ($tw in $AllTweaks) {
                $st = Test-DebloatTweakStatus -Tweak $tw -InstalledAppxNames $installedAppx
                if ($st -eq "Applied") { [void]$found.Add($tw) }
            }
            return [PSCustomObject]@{ Found = @($found) }
        } -OnCompleted {
            param($res, $err)
            if ($err -or (-not $res)) {
                $statusTxt.Text = "Takibe alma hatası: $err"
                return
            }
            if ($res.Found.Count -gt 0) {
                Update-AppliedHistory -Tweaks @($res.Found)
                Write-DebloatLog -Level "OK" -Message "Drift Guard: Sistemde aktif tespit edilen $($res.Found.Count) ayar takibe alındı."
            }
            & $runDriftScan
        }
    })

    $selectAllBtn.Add_Click({
        foreach ($r in $dgState.CheckRows) { $r.CheckBox.IsChecked = $true }
        & $updateDgSelection
    })
    $clearSelBtn.Add_Click({
        foreach ($r in $dgState.CheckRows) { $r.CheckBox.IsChecked = $false }
        & $updateDgSelection
    })
    $untrackBtn.Add_Click({
        $ids = @($dgState.CheckRows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { [string]$_.Tweak.id })
        if ($ids.Count -eq 0) { return }
        Remove-AppliedHistoryIds -Ids $ids
        Write-DebloatLog -Level "INFO" -Message "Drift Guard: $($ids.Count) ayar takipten çıkarıldı."
        & $runDriftScan
    })

    $reapplyBtn.Add_Click({
        if ($sync.IsWorkerRunning -or $dgState.Busy) {
            [System.Windows.MessageBox]::Show("Şu anda başka bir işlem çalışıyor; tamamlanmasını bekleyin.", "Drift Guard", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        $picked = @($dgState.CheckRows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Tweak })
        if ($picked.Count -eq 0) { return }

        $dgState.Busy = $true
        $sync.IsWorkerRunning = $true
        $reapplyBtn.IsEnabled = $false
        $rescanBtn.IsEnabled  = $false
        $seedBtn.IsEnabled    = $false
        $untrackBtn.IsEnabled = $false
        $progressBar.Value    = 0
        $pctTxt.Text          = "0%"
        $logBox.Clear()
        $statusTxt.Text       = "$($picked.Count) ayar yeniden uygulanıyor..."

        $rs = [runspacefactory]::CreateRunspace($Host)
        $rs.ApartmentState = "STA"
        $rs.ThreadOptions  = "ReuseThread"
        $rs.Open()
        $rs.SessionStateProxy.SetVariable("sync", $sync)
        $rs.SessionStateProxy.SetVariable("picked", $picked)
        $rs.SessionStateProxy.SetVariable("win", $win)
        $rs.SessionStateProxy.SetVariable("progressBar", $progressBar)
        $rs.SessionStateProxy.SetVariable("pctTxt", $pctTxt)
        $rs.SessionStateProxy.SetVariable("statusTxt", $statusTxt)
        $rs.SessionStateProxy.SetVariable("logBox", $logBox)
        $rs.SessionStateProxy.SetVariable("dgState", $dgState)

        foreach ($fn in @("Write-DebloatLog", "Invoke-DebloatTweak", "Test-DebloatTweakStatus", "New-DebloatRestorePoint", "Get-AppliedHistoryFilePath", "Get-AppliedHistory", "Save-AppliedHistoryMap", "Update-AppliedHistory")) {
            $ci = Get-Item "function:$fn" -ErrorAction SilentlyContinue
            if ($ci) { $rs.SessionStateProxy.InvokeProvider.Item.Set("function:$fn", $ci.Definition) }
        }

        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        $dgState.ActivePS = $ps
        $dgState.ActiveRS = $rs

        [void]$ps.AddScript({
            $logLine = {
                param([string]$Level, [string]$Msg)
                Write-DebloatLog -Level $Level -Message $Msg
                if (-not $win.Dispatcher.HasShutdownStarted) {
                    $win.Dispatcher.BeginInvoke([action]{
                        $logBox.AppendText("[$Level] $Msg`r`n")
                        $logBox.ScrollToEnd()
                    })
                }
            }
            try {
                & $logLine "INFO" "Drift Guard onarımı başladı ($($picked.Count) ayar)..."
                New-DebloatRestorePoint -SelectedTweaks $picked -Note "Drift Guard Onarımı ($($picked.Count) ayar)"
                $bc = New-Object System.Windows.Media.BrushConverter
                $total = $picked.Count
                for ($i = 0; $i -lt $total; $i++) {
                    $tw = $picked[$i]
                    & $logLine "INFO" "[$($i + 1)/$total] Tekrar uygulanıyor: $($tw.name)"
                    Invoke-DebloatTweak -Tweak $tw -Mode "Apply"
                    Update-AppliedHistory -Tweaks @($tw)

                    $st = Test-DebloatTweakStatus -Tweak $tw
                    if ($sync.Window -and (-not $sync.Window.Dispatcher.HasShutdownStarted)) {
                        try {
                            $sync.Window.Dispatcher.Invoke([action]{
                                if ($sync.TweakRows.ContainsKey($tw.id)) { $sync.TweakRows[$tw.id].Status = $st }
                                $badge = $sync.StatusBadges[$tw.id]
                                if ($badge -and $st -eq "Applied") {
                                    $badge.Border.Visibility = [System.Windows.Visibility]::Visible
                                    $badge.Text.Text         = "Aktif"
                                    $badge.Border.Background = $bc.ConvertFromString("#162B22")
                                    $badge.Text.Foreground   = $bc.ConvertFromString("#6EE7B7")
                                }
                            })
                        } catch { }
                    }

                    $p = [int]([math]::Round((($i + 1) / $total) * 100))
                    if (-not $win.Dispatcher.HasShutdownStarted) {
                        $win.Dispatcher.BeginInvoke([action]{
                            $progressBar.Value = $p
                            $pctTxt.Text       = "$p%"
                        })
                    }
                }
                & $logLine "OK" "Drift Guard: $($picked.Count) ayar tekrar kapatıldı."
            }
            catch {
                & $logLine "ERROR" "Drift Guard hatası: $($_.Exception.Message)"
            }
            finally {
                $dgState.Busy = $false
                $sync.IsWorkerRunning = $false
            }
        })

        $handle = $ps.BeginInvoke()
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(300)
        $ctx = @{ PS = $ps; RS = $rs; Handle = $handle; Timer = $timer }
        $timer.Add_Tick({
            if ($ctx.Handle.IsCompleted -or $win.Dispatcher.HasShutdownStarted) {
                $ctx.Timer.Stop()
                try { $null = $ctx.PS.EndInvoke($ctx.Handle) } catch { }
                try { $ctx.PS.Dispose() } catch { }
                try { $ctx.RS.Close(); $ctx.RS.Dispose() } catch { }
                if ($dgState.ActivePS -eq $ctx.PS) { $dgState.ActivePS = $null; $dgState.ActiveRS = $null }
                if (-not $win.Dispatcher.HasShutdownStarted) {
                    $rescanBtn.IsEnabled = $true
                    $seedBtn.IsEnabled   = $true
                    & $runDriftScan
                }
            }
        }.GetNewClosure())
        $timer.Start()
    })

    $rescanBtn.Add_Click({ & $runDriftScan })
    $closeBtn.Add_Click({ $win.Close() })

    $win.Add_Closing({
        param($s, $e)
        if ($dgState.Busy) {
            $ans = [System.Windows.MessageBox]::Show("Drift Guard uygulaması devam ediyor. Kapatmak istiyor musunuz?", "Drift Guard", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
            if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { $e.Cancel = $true; return }
        }
        if ($dgState.ActivePS) { try { $dgState.ActivePS.BeginStop($null, $null) | Out-Null; $dgState.ActivePS.Dispose() } catch { } }
        if ($dgState.ActiveRS) { try { $dgState.ActiveRS.Close(); $dgState.ActiveRS.Dispose() } catch { } }
        $dgState.Busy = $false
        $sync.IsWorkerRunning = $false
    })

    $win.Add_ContentRendered({ & $runDriftScan })
    [void]$win.ShowDialog()
}
