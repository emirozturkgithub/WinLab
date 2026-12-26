function Invoke-WPFTimeMachine {
    $xamlStr = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Zaman Makinesi — Oturum Bazlı Geri Dönüş Merkezi"
        Height="660" Width="980" MinHeight="540" MinWidth="820"
        WindowStartupLocation="CenterOwner" Background="#161616" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Window.Resources>
        <Style x:Key="TmPrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#F59E0B"/>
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
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#FBBF24"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="TmSecBtn" TargetType="Button">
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
        <Style TargetType="ListBoxItem">
            <Setter Property="Background" Value="#1E1E1E"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="Padding" Value="10,9"/>
            <Setter Property="Margin" Value="0,0,0,6"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ListBoxItem">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#272727"/></Trigger>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#2A2112"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#F59E0B"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- HEADER -->
        <DockPanel Grid.Row="0" Margin="0,0,0,14" LastChildFill="False">
            <StackPanel DockPanel.Dock="Left">
                <TextBlock Text="Zaman Makinesi — Oturum Bazlı Geri Dönüş" FontSize="18" FontWeight="SemiBold" Foreground="#F59E0B"/>
                <TextBlock Name="TmSubtitle" Text="Uygulama öncesi otomatik kaydedilen session-snapshot.json yedeklerinden tek tıkla geri dönün." FontSize="12" Foreground="#9A9A9A" Margin="0,3,0,0"/>
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                <Button Name="TmRefreshBtn" Content="Yenile" Style="{StaticResource TmSecBtn}" Margin="0,0,8,0"/>
                <Button Name="TmOpenDirBtn" Content="Yedek Klasörünü Aç" Style="{StaticResource TmSecBtn}"/>
            </StackPanel>
        </DockPanel>

        <!-- BODY -->
        <Grid Grid.Row="1">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="330"/>
                <ColumnDefinition Width="14"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>

            <!-- LEFT: SNAPSHOT LIST -->
            <Border Grid.Column="0" Background="#121212" BorderBrush="#2A2A2A" BorderThickness="1" CornerRadius="8" Padding="10">
                <DockPanel>
                    <TextBlock Name="TmListHeader" DockPanel.Dock="Top" Text="Kayıtlı Oturumlar" FontSize="12.5" FontWeight="SemiBold" Foreground="#D4D4D4" Margin="2,0,0,8"/>
                    <ListBox Name="TmSessionList" Background="Transparent" BorderThickness="0" ScrollViewer.HorizontalScrollBarVisibility="Disabled"/>
                </DockPanel>
            </Border>

            <!-- RIGHT: DETAIL PREVIEW -->
            <Border Grid.Column="2" Background="#121212" BorderBrush="#2A2A2A" BorderThickness="1" CornerRadius="8" Padding="12">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <StackPanel Grid.Row="0" Margin="0,0,0,8">
                        <TextBlock Name="TmDetailTitle" Text="Oturum Seçin" FontSize="14" FontWeight="SemiBold" Foreground="#F3F3F3"/>
                        <TextBlock Name="TmDetailMeta" Text="Soldan bir yedek oturumu seçtiğinizde geri yüklenecek Registry ve Servis kayıtları burada listelenir." FontSize="11.5" Foreground="#9A9A9A" Margin="0,3,0,0" TextWrapping="Wrap"/>
                    </StackPanel>
                    <TextBox Name="TmDetailBox" Grid.Row="1" IsReadOnly="True" TextWrapping="NoWrap"
                             VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                             Background="#0C0C0C" Foreground="#D8D8D8" BorderBrush="#262626" BorderThickness="1"
                             Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </Border>
        </Grid>

        <!-- PROGRESS + LIVE LOG -->
        <Border Grid.Row="2" Background="#121212" BorderBrush="#262626" BorderThickness="1" CornerRadius="8" Padding="10" Margin="0,12,0,0">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="86"/>
                </Grid.RowDefinitions>
                <DockPanel Grid.Row="0" Margin="0,0,0,6" LastChildFill="False">
                    <TextBlock Name="TmStatusTxt" DockPanel.Dock="Left" Text="Hazır — Oturumlar taranıyor..." FontSize="11.5" Foreground="#A8A8A8"/>
                    <TextBlock Name="TmPctTxt" DockPanel.Dock="Right" Text="" FontSize="11.5" Foreground="#F59E0B" FontWeight="SemiBold"/>
                </DockPanel>
                <ProgressBar Name="TmProgress" Grid.Row="1" Height="4" Minimum="0" Maximum="100" Value="0" Background="#242424" Foreground="#F59E0B" BorderThickness="0" Margin="0,0,0,6"/>
                <TextBox Name="TmLogBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                         Background="#0B0B0B" Foreground="#CFCFCF" BorderBrush="#222222" BorderThickness="1"
                         Padding="8,5" FontFamily="Cascadia Mono, Consolas" FontSize="11"/>
            </Grid>
        </Border>

        <!-- FOOTER -->
        <DockPanel Grid.Row="3" Margin="0,12,0,0" LastChildFill="False">
            <TextBlock DockPanel.Dock="Left" Text="Not: Geri yükleme öncesi mevcut Registry/Servis durumları bu oturumun orijinal değerlerine çevrilir." FontSize="11" Foreground="#888888" VerticalAlignment="Center"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button Name="TmCloseBtn" Content="Kapat" Style="{StaticResource TmSecBtn}" Margin="0,0,8,0"/>
                <Button Name="TmRestoreBtn" Content="Bu Oturuma Geri Dön" Style="{StaticResource TmPrimaryBtn}" IsEnabled="False"/>
            </StackPanel>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$doc = $xamlStr
    $win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $doc))
    $win.Owner = $sync.Window

    $sessionList = $win.FindName("TmSessionList")
    $listHeader  = $win.FindName("TmListHeader")
    $detailTitle = $win.FindName("TmDetailTitle")
    $detailMeta  = $win.FindName("TmDetailMeta")
    $detailBox   = $win.FindName("TmDetailBox")
    $statusTxt   = $win.FindName("TmStatusTxt")
    $pctTxt      = $win.FindName("TmPctTxt")
    $progressBar = $win.FindName("TmProgress")
    $logBox      = $win.FindName("TmLogBox")
    $restoreBtn  = $win.FindName("TmRestoreBtn")
    $refreshBtn  = $win.FindName("TmRefreshBtn")
    $openDirBtn  = $win.FindName("TmOpenDirBtn")
    $closeBtn    = $win.FindName("TmCloseBtn")

    $bConv = New-Object System.Windows.Media.BrushConverter
    $tmState = @{ Busy = $false; ActivePS = $null; ActiveRS = $null; SelectedSnap = $null }

    $appendLog = {
        param([string]$Line)
        if (-not $win.Dispatcher.HasShutdownStarted) {
            $win.Dispatcher.BeginInvoke([action]{
                $logBox.AppendText("$Line`r`n")
                $logBox.ScrollToEnd()
            })
        }
    }

    $loadSnapshots = {
        $sessionList.Items.Clear()
        $restoreBtn.IsEnabled = $false
        $tmState.SelectedSnap = $null
        $detailTitle.Text = "Oturum Seçin"
        $detailMeta.Text  = "Yedekler taranıyor..."
        $detailBox.Text   = ""
        $statusTxt.Text   = "Yedek oturumları okunuyor..."

        Invoke-UiAsyncTask -OwnerWindow $win -TriggerButton $refreshBtn -RawOutput -Variables @{ LogDir = $sync.LogDir } -WorkScript {
            $items = New-Object System.Collections.ArrayList
            if (Test-Path -LiteralPath $LogDir) {
                $dirs = @(Get-ChildItem -LiteralPath $LogDir -Directory -Filter "backup_*" -ErrorAction SilentlyContinue | Sort-Object Name -Descending)
                foreach ($d in $dirs) {
                    $snapFile = Join-Path $d.FullName "session-snapshot.json"
                    if (-not (Test-Path -LiteralPath $snapFile)) { continue }
                    try {
                        $raw = Get-Content -LiteralPath $snapFile -Raw -Encoding UTF8 -ErrorAction Stop
                        $obj = $raw | ConvertFrom-Json -ErrorAction Stop
                        $regArr = if ($obj.PSObject.Properties.Name -contains "Registry" -and $obj.Registry) { @($obj.Registry) } else { @() }
                        $svcArr = if ($obj.PSObject.Properties.Name -contains "Services" -and $obj.Services) { @($obj.Services) } else { @() }
                        $twIds  = if ($obj.PSObject.Properties.Name -contains "TweakIds" -and $obj.TweakIds) { @($obj.TweakIds) } else { @() }
                        $twCnt  = if ($obj.PSObject.Properties.Name -contains "TweakCount" -and $null -ne $obj.TweakCount) { [int]$obj.TweakCount } else { $twIds.Count }
                        $note   = if ($obj.PSObject.Properties.Name -contains "Note" -and $obj.Note) { [string]$obj.Note } else { "Otomatik Uygulama Oturumu" }
                        $createdStr = if ($obj.PSObject.Properties.Name -contains "CreatedAt" -and $obj.CreatedAt) { [string]$obj.CreatedAt } else { $d.LastWriteTime.ToString("o") }
                        $dispDate = $d.LastWriteTime.ToString("dd.MM.yyyy HH:mm:ss")
                        try { $dispDate = ([datetime]::Parse($createdStr)).ToString("dd.MM.yyyy HH:mm:ss") } catch { }

                        [void]$items.Add([PSCustomObject]@{
                            FolderName = $d.Name
                            FolderPath = $d.FullName
                            SnapFile   = $snapFile
                            DispDate   = $dispDate
                            Note       = $note
                            TweakCount = $twCnt
                            TweakIds   = $twIds
                            RegCount   = $regArr.Count
                            SvcCount   = $svcArr.Count
                            Registry   = $regArr
                            Services   = $svcArr
                        })
                    } catch { }
                }
            }
            return [PSCustomObject]@{ Items = @($items) }
        } -OnCompleted {
            param($res, $err)
            if ($err) {
                $statusTxt.Text = "Tarama hatası: $err"
                return
            }
            $arr = if ($res -and $res.Items) { @($res.Items) } else { @() }
            $listHeader.Text = "Kayıtlı Oturumlar ($($arr.Count))"
            if ($arr.Count -eq 0) {
                $detailTitle.Text = "Henüz Kayıtlı Oturum Yok"
                $detailMeta.Text  = "Ayarları 'Geri yükleme noktası' kutucuğu işaretli olarak uyguladığınızda her oturumun anlık Registry/Servis görüntüsü otomatik buraya kaydedilir."
                $statusTxt.Text   = "Kayıtlı session-snapshot.json bulunamadı."
                return
            }
            foreach ($s in $arr) {
                $lbi = New-Object System.Windows.Controls.ListBoxItem
                $lbi.Tag = $s
                $sp = New-Object System.Windows.Controls.StackPanel
                $t1 = New-Object System.Windows.Controls.TextBlock
                $t1.Text = $s.DispDate; $t1.FontSize = 13; $t1.FontWeight = "SemiBold"; $t1.Foreground = $bConv.ConvertFromString("#F3F3F3")
                $t2 = New-Object System.Windows.Controls.TextBlock
                $t2.Text = $s.Note; $t2.FontSize = 11.5; $t2.Foreground = $bConv.ConvertFromString("#FBBF24"); $t2.TextTrimming = "CharacterEllipsis"; $t2.Margin = New-Object System.Windows.Thickness(0, 2, 0, 2)
                $twLbl = if ($s.TweakCount -gt 0) { "$($s.TweakCount) ayar · " } else { "" }
                $t3 = New-Object System.Windows.Controls.TextBlock
                $t3.Text = "${twLbl}$($s.RegCount) Registry · $($s.SvcCount) Servis"; $t3.FontSize = 11; $t3.Foreground = $bConv.ConvertFromString("#9A9A9A")
                [void]$sp.Children.Add($t1)
                [void]$sp.Children.Add($t2)
                [void]$sp.Children.Add($t3)
                $lbi.Content = $sp
                [void]$sessionList.Items.Add($lbi)
            }
            $sessionList.SelectedIndex = 0
            $statusTxt.Text = "$($arr.Count) adet Zaman Makinesi oturumu yüklendi."
        }
    }

    $sessionList.Add_SelectionChanged({
        $sel = $sessionList.SelectedItem
        if (-not $sel -or -not $sel.Tag) {
            $tmState.SelectedSnap = $null
            $restoreBtn.IsEnabled = $false
            return
        }
        $snap = $sel.Tag
        $tmState.SelectedSnap = $snap
        $restoreBtn.IsEnabled = (-not $tmState.Busy) -and (($snap.RegCount + $snap.SvcCount) -gt 0)
        $detailTitle.Text = "$($snap.DispDate) — $($snap.Note)"
        $detailMeta.Text  = "Klasör: $($snap.FolderName)  |  $($snap.RegCount) Registry kaydı, $($snap.SvcCount) Servis durumu geri yüklenecek."

        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("=== OTURUM ANLIK GÖRÜNTÜSÜ ($($snap.DispDate)) ===")
        if ($snap.TweakIds -and $snap.TweakIds.Count -gt 0) {
            [void]$sb.AppendLine("Etkilenen Ayarlar ($($snap.TweakIds.Count)): $($snap.TweakIds -join ', ')")
            [void]$sb.AppendLine("")
        }
        if ($snap.RegCount -gt 0) {
            [void]$sb.AppendLine("--- REGISTRY KAYITLARI ($($snap.RegCount)) ---")
            foreach ($r in $snap.Registry) {
                $act = if ($r.Existed) { "Geri Yaz -> $($r.OriginalValue) ($($r.Type))" } else { "Sil (Oturum öncesi yoktu)" }
                [void]$sb.AppendLine("[REG] $($r.Path)\$($r.Name)")
                [void]$sb.AppendLine("      $act")
            }
            [void]$sb.AppendLine("")
        }
        if ($snap.SvcCount -gt 0) {
            [void]$sb.AppendLine("--- SERVİS DURUMLARI ($($snap.SvcCount)) ---")
            $startNames = @{ 2 = "Automatic (2)"; 3 = "Manual (3)"; 4 = "Disabled (4)" }
            foreach ($sv in $snap.Services) {
                $sInt = [int]$sv.OriginalStart
                $sTxt = if ($startNames.ContainsKey($sInt)) { $startNames[$sInt] } else { "Start=$sInt" }
                [void]$sb.AppendLine("[SVC] $($sv.Name)  ->  $sTxt")
            }
        }
        $detailBox.Text = $sb.ToString()
    })

    $restoreBtn.Add_Click({
        $snap = $tmState.SelectedSnap
        if (-not $snap) { return }
        if ($sync.IsWorkerRunning -or $tmState.Busy) {
            [System.Windows.MessageBox]::Show("Şu anda başka bir işlem çalışıyor; tamamlanmasını bekleyin.", "Zaman Makinesi", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }

        $confirm = [System.Windows.MessageBox]::Show(
            "Seçili oturuma ($($snap.DispDate)) geri dönmek istediğinize emin misiniz?`n`n• $($snap.RegCount) Registry değeri orijinal haline döndürülecek (oturum öncesi olmayanlar silinecek).`n• $($snap.SvcCount) Servis başlangıç türü eski haline alınacak.",
            "Zaman Makinesi — Geri Yükleme Onayı",
            [System.Windows.MessageBoxButton]::YesNo,
            [System.Windows.MessageBoxImage]::Question
        )
        if ($confirm -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $tmState.Busy = $true
        $sync.IsWorkerRunning = $true
        $restoreBtn.IsEnabled = $false
        $refreshBtn.IsEnabled = $false
        $progressBar.Value    = 0
        $pctTxt.Text          = "0%"
        $logBox.Clear()
        $statusTxt.Text       = "Oturum geri yükleniyor..."

        $rs = [runspacefactory]::CreateRunspace($Host)
        $rs.ApartmentState = "STA"
        $rs.ThreadOptions  = "ReuseThread"
        $rs.Open()
        $rs.SessionStateProxy.SetVariable("sync", $sync)
        $rs.SessionStateProxy.SetVariable("snap", $snap)
        $rs.SessionStateProxy.SetVariable("win", $win)
        $rs.SessionStateProxy.SetVariable("progressBar", $progressBar)
        $rs.SessionStateProxy.SetVariable("pctTxt", $pctTxt)
        $rs.SessionStateProxy.SetVariable("statusTxt", $statusTxt)
        $rs.SessionStateProxy.SetVariable("logBox", $logBox)
        $rs.SessionStateProxy.SetVariable("restoreBtn", $restoreBtn)
        $rs.SessionStateProxy.SetVariable("refreshBtn", $refreshBtn)
        $rs.SessionStateProxy.SetVariable("tmState", $tmState)

        foreach ($fn in @("Write-DebloatLog", "Get-AppliedHistoryFilePath", "Get-AppliedHistory", "Save-AppliedHistoryMap", "Remove-AppliedHistoryIds")) {
            $ci = Get-Item "function:$fn" -ErrorAction SilentlyContinue
            if ($ci) { $rs.SessionStateProxy.InvokeProvider.Item.Set("function:$fn", $ci.Definition) }
        }

        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        $tmState.ActivePS = $ps
        $tmState.ActiveRS = $rs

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
            $setProg = {
                param([int]$Done, [int]$Total)
                $p = if ($Total -gt 0) { [int]([math]::Min(100, [math]::Round(($Done / $Total) * 100))) } else { 100 }
                if (-not $win.Dispatcher.HasShutdownStarted) {
                    $win.Dispatcher.BeginInvoke([action]{
                        $progressBar.Value = $p
                        $pctTxt.Text       = "$p%"
                    })
                }
            }

            try {
                & $logLine "INFO" "Zaman Makinesi geri yükleme başladı: $($snap.DispDate) ($($snap.FolderName))"
                if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
                    New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT -ErrorAction SilentlyContinue | Out-Null
                }

                $regItems = @($snap.Registry)
                $svcItems = @($snap.Services)
                $total = $regItems.Count + $svcItems.Count
                $done  = 0
                $okCnt = 0
                $errCnt = 0

                foreach ($r in $regItems) {
                    try {
                        if ($r.Existed) {
                            if (-not (Test-Path -LiteralPath $r.Path)) {
                                New-Item -Path $r.Path -Force -ErrorAction Stop | Out-Null
                            }
                            $val = $r.OriginalValue
                            $rType = if ($r.Type) { [string]$r.Type } else { "DWord" }
                            if ($rType -eq "DWord") {
                                $numVal = [int64]$val
                                if ($numVal -gt 2147483647) {
                                    $val = [System.BitConverter]::ToInt32([System.BitConverter]::GetBytes([uint32]$numVal), 0)
                                } else {
                                    $val = [int32]$numVal
                                }
                            } elseif ($rType -eq "QWord") {
                                $val = [int64]$val
                            }
                            New-ItemProperty -LiteralPath $r.Path -Name $r.Name -Value $val -PropertyType $rType -Force -ErrorAction Stop | Out-Null
                            & $logLine "OK" "REG geri yüklendi: $($r.Path)\$($r.Name) = $($r.OriginalValue)"
                        } else {
                            if (Test-Path -LiteralPath $r.Path) {
                                $existing = Get-ItemProperty -LiteralPath $r.Path -ErrorAction SilentlyContinue
                                if ($null -ne $existing -and ($existing.PSObject.Properties.Name -contains $r.Name)) {
                                    Remove-ItemProperty -LiteralPath $r.Path -Name $r.Name -Force -ErrorAction Stop
                                    & $logLine "OK" "REG temizlendi (oturum öncesi yoktu): $($r.Path)\$($r.Name)"
                                }
                            }
                        }
                        $okCnt++
                    }
                    catch {
                        $errCnt++
                        & $logLine "WARN" "REG geri yüklenemedi ($($r.Path)\$($r.Name)): $($_.Exception.Message)"
                    }
                    $done++
                    & $setProg $done $total
                }

                $startMap = @{ 2 = "Automatic"; 3 = "Manual"; 4 = "Disabled" }
                foreach ($sv in $svcItems) {
                    try {
                        $sInt = [int]$sv.OriginalStart
                        $sMode = if ($startMap.ContainsKey($sInt)) { $startMap[$sInt] } else { $null }
                        $restored = $false
                        if ($sMode) {
                            try {
                                Set-Service -Name $sv.Name -StartupType $sMode -ErrorAction Stop
                                $restored = $true
                            } catch { }
                        }
                        if (-not $restored) {
                            $svcReg = "HKLM:\SYSTEM\CurrentControlSet\Services\$($sv.Name)"
                            if (Test-Path -LiteralPath $svcReg) {
                                Set-ItemProperty -LiteralPath $svcReg -Name "Start" -Value ([int32]$sInt) -Type DWord -Force -ErrorAction Stop
                                $restored = $true
                            }
                        }
                        if ($restored) {
                            $okCnt++
                            & $logLine "OK" "Servis geri yüklendi: $($sv.Name) -> Start=$sInt"
                        } else {
                            $errCnt++
                            & $logLine "WARN" "Servis bulunamadı veya değiştirilemedi: $($sv.Name)"
                        }
                    }
                    catch {
                        $errCnt++
                        & $logLine "WARN" "Servis geri yüklenemedi ($($sv.Name)): $($_.Exception.Message)"
                    }
                    $done++
                    & $setProg $done $total
                }

                if ($snap.TweakIds -and $snap.TweakIds.Count -gt 0) {
                    Remove-AppliedHistoryIds -Ids @($snap.TweakIds)
                }

                & $logLine "OK" "Zaman Makinesi tamamlandı — Başarılı: $okCnt | Uyarı/Hata: $errCnt. Tam etki için yeniden başlatın."
                if (-not $win.Dispatcher.HasShutdownStarted) {
                    $win.Dispatcher.BeginInvoke([action]{
                        $statusTxt.Text = "Geri yükleme tamamlandı ($okCnt başarılı, $errCnt uyarı)."
                    })
                }
            }
            catch {
                & $logLine "ERROR" "Zaman Makinesi hatası: $($_.Exception.Message)"
            }
            finally {
                $tmState.Busy = $false
                $sync.IsWorkerRunning = $false
                if (-not $win.Dispatcher.HasShutdownStarted) {
                    $win.Dispatcher.BeginInvoke([action]{
                        $restoreBtn.IsEnabled = ($null -ne $tmState.SelectedSnap)
                        $refreshBtn.IsEnabled = $true
                    })
                }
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
                if ($tmState.ActivePS -eq $ctx.PS) { $tmState.ActivePS = $null; $tmState.ActiveRS = $null }
            }
        }.GetNewClosure())
        $timer.Start()
    })

    $refreshBtn.Add_Click({ & $loadSnapshots })
    $openDirBtn.Add_Click({
        try {
            [void][System.IO.Directory]::CreateDirectory($sync.LogDir)
            Start-Process explorer.exe -ArgumentList "`"$($sync.LogDir)`""
        } catch { }
    })
    $closeBtn.Add_Click({ $win.Close() })

    $win.Add_Closing({
        param($s, $e)
        if ($tmState.Busy) {
            $ans = [System.Windows.MessageBox]::Show("Geri yükleme devam ediyor. Yine de kapatmak istiyor musunuz?", "Zaman Makinesi", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
            if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { $e.Cancel = $true; return }
        }
        if ($tmState.ActivePS) { try { $tmState.ActivePS.BeginStop($null, $null) | Out-Null; $tmState.ActivePS.Dispose() } catch { } }
        if ($tmState.ActiveRS) { try { $tmState.ActiveRS.Close(); $tmState.ActiveRS.Dispose() } catch { } }
        $tmState.Busy = $false
        $sync.IsWorkerRunning = $false
    })

    $win.Add_ContentRendered({ & $loadSnapshots })
    [void]$win.ShowDialog()
}
