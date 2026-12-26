function Start-DebloatWorker {
    param(
        [ValidateSet("Apply", "Undo")]
        [string]$Mode,
        $SingleTweak = $null
    )

    if ($sync.IsWorkerRunning) {
        Write-DebloatLog -Level "WARN" -Message "Başka bir işlem veya tarama şu anda çalışıyor; tamamlanmasını bekleyin."
        return
    }

    $selected = @()
    if ($null -ne $SingleTweak) {
        $selected = @($SingleTweak)
    } else {
        foreach ($tweak in $sync.configs.tweaks) {
            $cb = $sync.TweakCheckboxes[$tweak.id]
            if ($cb -and $cb.IsChecked) { $selected += $tweak }
        }
    }

    if ($selected.Count -eq 0) {
        Write-DebloatLog -Level "WARN" -Message "Önce bir seviye veya en az bir ayar seçin."
        return
    }

    $dryRun          = [bool]$sync.DryRunCheck.IsChecked
    $makeRestore     = ($Mode -eq "Apply") -and ($null -eq $SingleTweak) -and [bool]$sync.CreateRestorePointCheck.IsChecked
    $restartExplorer = [bool]$sync.RestartExplorerCheck.IsChecked

    if ($Mode -eq "Apply" -and (-not $dryRun) -and ($null -eq $SingleTweak)) {
        $ultraSelected = @($selected | Where-Object { $_.tier -eq "Ultra" })
        if ($ultraSelected.Count -gt 0) {
            $warnMsg = "Seçiminizde $($ultraSelected.Count) adet ULTRA seviye ayar bulunuyor (Edge kaldırma, Xbox, VBS/Bellek Bütünlüğü, C-States, Yazıcı veya sistem servisleri dahil olabilir).`n`nToplam $($selected.Count) ayar uygulanacak. Devam etmek istiyor musunuz?"
            $ans = [System.Windows.MessageBox]::Show($warnMsg, "WinLab — Ultra Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
            if ($ans -ne [System.Windows.MessageBoxResult]::Yes) {
                Write-DebloatLog -Level "INFO" -Message "İşlem kullanıcı tarafından iptal edildi."
                return
            }
        }
    }

    # Önceki tamamlanmış runspace varsa belleği temizle
    if ($sync.LastWorkerPS) {
        try { $sync.LastWorkerPS.Dispose() } catch { }
        try { $sync.LastWorkerRS.Close(); $sync.LastWorkerRS.Dispose() } catch { }
    }

    $sync.IsWorkerRunning = $true
    $sync.CancelRequested = $false

    $sync.WPFApplyTweaks.IsEnabled = $false
    $sync.WPFUndoTweaks.IsEnabled  = $false
    $sync.WPFScanSystem.IsEnabled  = $false
    if ($sync.PreviewDiffBtn)        { $sync.PreviewDiffBtn.IsEnabled        = $false }
    if ($sync.WPFSmartWizard)        { $sync.WPFSmartWizard.IsEnabled        = $false }
    if ($sync.WPFTimeMachine)        { $sync.WPFTimeMachine.IsEnabled        = $false }
    if ($sync.WPFDriftGuard)         { $sync.WPFDriftGuard.IsEnabled         = $false }
    if ($sync.WPFCustomTweakBuilder) { $sync.WPFCustomTweakBuilder.IsEnabled = $false }
    $sync.CancelBtn.IsEnabled      = $true
    $sync.CancelBtn.Visibility     = [System.Windows.Visibility]::Visible
    $sync.LogDrawer.Visibility     = [System.Windows.Visibility]::Visible
    $sync.ProgressBar.Value        = 0

    $rs = [runspacefactory]::CreateRunspace($Host)
    $rs.ApartmentState = "STA"
    $rs.ThreadOptions  = "ReuseThread"
    $rs.Open()
    $rs.SessionStateProxy.SetVariable("sync", $sync)
    $rs.SessionStateProxy.SetVariable("selected", $selected)
    $rs.SessionStateProxy.SetVariable("mode", $Mode)
    $rs.SessionStateProxy.SetVariable("dryRun", $dryRun)
    $rs.SessionStateProxy.SetVariable("makeRestore", $makeRestore)
    $rs.SessionStateProxy.SetVariable("restartExplorer", $restartExplorer)

    foreach ($fnName in @("Write-DebloatLog", "New-DebloatRestorePoint", "Invoke-DebloatTweak", "Test-DebloatTweakStatus", "Get-SystemInfoSummary", "Get-AppliedHistoryFilePath", "Get-AppliedHistory", "Save-AppliedHistoryMap", "Update-AppliedHistory", "Remove-AppliedHistoryIds")) {
        $cmdItem = Get-Item "function:$fnName" -ErrorAction SilentlyContinue
        if ($cmdItem) {
            $rs.SessionStateProxy.InvokeProvider.Item.Set("function:$fnName", $cmdItem.Definition)
        }
    }

    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    $sync.LastWorkerPS = $ps
    $sync.LastWorkerRS = $rs

    [void]$ps.AddScript({
        try {
            $beforeProcs = (Get-Process -ErrorAction SilentlyContinue).Count
            $osBefore    = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
            $beforeRamMB = if ($osBefore) { [math]::Round(($osBefore.TotalVisibleMemorySize - $osBefore.FreePhysicalMemory) / 1024, 0) } else { 0 }

            if ($makeRestore) { New-DebloatRestorePoint -DryRun:$dryRun -SelectedTweaks $selected }

            $needsExplorerRestart = $false
            $total = $selected.Count
            $brushConv = New-Object System.Windows.Media.BrushConverter
            $installedAppx = @()
            if (-not $dryRun -and ($selected | Where-Object { $_.appx -and $_.appx.Count -gt 0 })) {
                $installedAppx = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
            }

            $appliedDone = New-Object System.Collections.ArrayList
            for ($i = 0; $i -lt $total; $i++) {
                if ($sync.CancelRequested) {
                    Write-DebloatLog -Level "WARN" -Message "İşlem iptal edildi ($i/$total tamamlandı)."
                    break
                }

                $item = $selected[$i]
                Invoke-DebloatTweak -Tweak $item -Mode $mode -DryRun:$dryRun
                [void]$appliedDone.Add($item)
                if ($item.restartExplorer) { $needsExplorerRestart = $true }

                # Uygulanan ayarın rozetini anında güncelle
                if (-not $dryRun -and (Get-Command Test-DebloatTweakStatus -ErrorAction SilentlyContinue)) {
                    if ($item.appx -and $item.appx.Count -gt 0) {
                        $installedAppx = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
                    }
                    $newStatus = Test-DebloatTweakStatus -Tweak $item -InstalledAppxNames $installedAppx
                    if ($sync.Window -and (-not $sync.Window.Dispatcher.HasShutdownStarted)) {
                        try {
                            $sync.Window.Dispatcher.Invoke([action]{
                                $badge = $sync.StatusBadges[$item.id]
                                if ($sync.TweakRows.ContainsKey($item.id)) { $sync.TweakRows[$item.id].Status = $newStatus }
                                if ($badge) {
                                    $badge.Border.Visibility = [System.Windows.Visibility]::Visible
                                    switch ($newStatus) {
                                        "Applied" {
                                            $badge.Text.Text        = "Aktif"
                                            $badge.Border.Background = $brushConv.ConvertFromString("#162B22")
                                            $badge.Text.Foreground   = $brushConv.ConvertFromString("#6EE7B7")
                                        }
                                        "Partial" {
                                            $badge.Text.Text        = "Kısmi"
                                            $badge.Border.Background = $brushConv.ConvertFromString("#2E2514")
                                            $badge.Text.Foreground   = $brushConv.ConvertFromString("#FCD34D")
                                        }
                                        "Default" {
                                            $badge.Text.Text        = "Varsayılan"
                                            $badge.Border.Background = $brushConv.ConvertFromString("#2C2C2C")
                                            $badge.Text.Foreground   = $brushConv.ConvertFromString("#9E9E9E")
                                        }
                                        default {
                                            $badge.Text.Text        = "Komut"
                                            $badge.Border.Background = $brushConv.ConvertFromString("#162633")
                                            $badge.Text.Foreground   = $brushConv.ConvertFromString("#7DD3FC")
                                        }
                                    }
                                }
                            })
                        } catch { }
                    }
                }

                $pct = [int]((($i + 1) / $total) * 100)
                if ($sync.Window -and (-not $sync.Window.Dispatcher.HasShutdownStarted)) {
                    try { $sync.Window.Dispatcher.Invoke([action]{ $sync.ProgressBar.Value = $pct }) } catch { }
                }
            }

            if (-not $dryRun -and $appliedDone.Count -gt 0) {
                if ($mode -eq "Apply" -and (Get-Command Update-AppliedHistory -ErrorAction SilentlyContinue)) {
                    Update-AppliedHistory -Tweaks @($appliedDone)
                } elseif ($mode -eq "Undo" -and (Get-Command Remove-AppliedHistoryIds -ErrorAction SilentlyContinue)) {
                    $doneIds = @($appliedDone | ForEach-Object { [string]$_.id })
                    Remove-AppliedHistoryIds -Ids $doneIds
                }
            }

            if ($needsExplorerRestart -and $restartExplorer -and (-not $dryRun) -and (-not $sync.CancelRequested)) {
                Write-DebloatLog -Level "INFO" -Message "Explorer yeniden başlatılıyor..."
                Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
                Start-Sleep -Milliseconds 600
                if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
                Write-DebloatLog -Level "OK" -Message "Explorer yenilendi."
            }

            if (-not $sync.CancelRequested) {
                $afterProcs = (Get-Process -ErrorAction SilentlyContinue).Count
                $osAfter    = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
                $afterRamMB = if ($osAfter) { [math]::Round(($osAfter.TotalVisibleMemorySize - $osAfter.FreePhysicalMemory) / 1024, 0) } else { 0 }
                $procDiff   = $beforeProcs - $afterProcs
                $procTag    = if ($procDiff -gt 0) { "-$procDiff" } elseif ($procDiff -lt 0) { "+$([math]::Abs($procDiff))" } else { "0" }
                $ramDiff    = $beforeRamMB - $afterRamMB
                $ramTag     = if ($ramDiff -gt 0) { " · RAM: -$ramDiff MB" } elseif ($ramDiff -lt 0) { " · RAM: +$([math]::Abs($ramDiff)) MB" } else { "" }
                $doneText   = if ($mode -eq "Apply") { "Tamamlandı." } else { "Varsayılana döndürüldü." }
                Write-DebloatLog -Level "OK" -Message "$doneText Process: $beforeProcs -> $afterProcs (Fark: $procTag)$ramTag. Tam etki için yeniden başlatın."
            }
        }
        catch {
            Write-DebloatLog -Level "ERROR" -Message "Beklenmeyen hata: $($_.Exception.Message)"
        }
        finally {
            $sync.IsWorkerRunning = $false
            $freshInfo = $null
            if ((-not $sync.CancelRequested) -and (Get-Command Get-SystemInfoSummary -ErrorAction SilentlyContinue)) {
                $freshInfo = Get-SystemInfoSummary
            }
            if ($sync.Window -and (-not $sync.Window.Dispatcher.HasShutdownStarted)) {
                try {
                    $sync.Window.Dispatcher.Invoke([action]{
                        $sync.WPFApplyTweaks.IsEnabled = $true
                        $sync.WPFUndoTweaks.IsEnabled  = $true
                        $sync.WPFScanSystem.IsEnabled  = $true
                        if ($sync.PreviewDiffBtn)        { $sync.PreviewDiffBtn.IsEnabled        = $true }
                        if ($sync.WPFSmartWizard)        { $sync.WPFSmartWizard.IsEnabled        = $true }
                        if ($sync.WPFTimeMachine)        { $sync.WPFTimeMachine.IsEnabled        = $true }
                        if ($sync.WPFDriftGuard)         { $sync.WPFDriftGuard.IsEnabled         = $true }
                        if ($sync.WPFCustomTweakBuilder) { $sync.WPFCustomTweakBuilder.IsEnabled = $true }
                        $sync.CancelBtn.IsEnabled      = $false
                        $sync.CancelBtn.Visibility     = [System.Windows.Visibility]::Collapsed
                        if ($freshInfo) { $sync.SystemInfoText.Text = $freshInfo }
                        if (Get-Command Update-StatusFilterCounts -ErrorAction SilentlyContinue) {
                            Update-StatusFilterCounts
                        }
                        if (($sync.ActiveFilter -in @("Default", "Applied", "Partial")) -and (Get-Command Update-TweakVisibility -ErrorAction SilentlyContinue)) {
                            Update-TweakVisibility -KeepScroll
                        }
                        if ((-not $dryRun) -and (Get-Command Start-HardwareAdvisorScan -ErrorAction SilentlyContinue)) {
                            Start-HardwareAdvisorScan
                        }
                    })
                } catch { }
            }
        }
    })

    $handle = $ps.BeginInvoke()
    $cleanTimer = New-Object System.Windows.Threading.DispatcherTimer
    $cleanTimer.Interval = [TimeSpan]::FromMilliseconds(350)
    $cleanCtx = @{ PS = $ps; RS = $rs; Handle = $handle; Timer = $cleanTimer }
    $cleanTimer.Add_Tick({
        if ($cleanCtx.Handle.IsCompleted -or ($sync.Window -and $sync.Window.Dispatcher.HasShutdownStarted)) {
            $cleanCtx.Timer.Stop()
            try { $null = $cleanCtx.PS.EndInvoke($cleanCtx.Handle) } catch { }
            try { $cleanCtx.PS.Dispose() } catch { }
            try { $cleanCtx.RS.Close(); $cleanCtx.RS.Dispose() } catch { }
            if ($sync.LastWorkerPS -eq $cleanCtx.PS) { $sync.LastWorkerPS = $null; $sync.LastWorkerRS = $null }
        }
    }.GetNewClosure())
    $cleanTimer.Start()
}

function Invoke-WPFApplyTweaks { Start-DebloatWorker -Mode "Apply" }
