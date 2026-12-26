function Invoke-WPFScanSystem {
    if ($sync.IsWorkerRunning) {
        Write-DebloatLog -Level "WARN" -Message "Başka bir işlem veya tarama şu anda çalışıyor; tamamlanmasını bekleyin."
        return
    }

    if ($sync.LastScanPS) {
        try { $sync.LastScanPS.Dispose() } catch { }
        try { $sync.LastScanRS.Close(); $sync.LastScanRS.Dispose() } catch { }
    }

    $sync.IsWorkerRunning = $true
    $sync.CancelRequested = $false

    $sync.WPFScanSystem.IsEnabled  = $false
    $sync.WPFApplyTweaks.IsEnabled = $false
    $sync.WPFUndoTweaks.IsEnabled  = $false
    if ($sync.PreviewDiffBtn) { $sync.PreviewDiffBtn.IsEnabled = $false }
    if ($sync.WPFSmartWizard) { $sync.WPFSmartWizard.IsEnabled = $false }
    $sync.ProgressBar.Value        = 0

    Write-DebloatLog -Level "INFO" -Message "Sistem ve yüklü paketler taranıyor..."

    # Brush nesnelerini UI thread üzerinde oluştur ve Freeze() et
    $styleMap = @{
        "Applied" = @{ Text = "Aktif";      Fg = "#6EE7B7"; Bg = "#162B22" }
        "Partial" = @{ Text = "Kısmi";      Fg = "#FCD34D"; Bg = "#2E2514" }
        "Default" = @{ Text = "Varsayılan"; Fg = "#9E9E9E"; Bg = "#2C2C2C" }
        "Action"  = @{ Text = "Komut";      Fg = "#7DD3FC"; Bg = "#162633" }
    }
    $bc = New-Object System.Windows.Media.BrushConverter
    $frozenBrushes = @{}
    foreach ($k in $styleMap.Keys) {
        $fgB = $bc.ConvertFromString($styleMap[$k].Fg); $fgB.Freeze()
        $bgB = $bc.ConvertFromString($styleMap[$k].Bg); $bgB.Freeze()
        $frozenBrushes[$k] = @{ Text = $styleMap[$k].Text; Fg = $fgB; Bg = $bgB }
    }

    # Arka plan -> UI thread iletişimi için kilitlenmesiz kuyruk (BeginInvoke cross-thread hatasını tamamen ortadan kaldırır)
    $scanQueue = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'
    $scanState = [hashtable]::Synchronized(@{ FreshInfo = $null })

    $rs = [runspacefactory]::CreateRunspace($Host)
    $rs.ApartmentState = "STA"
    $rs.ThreadOptions  = "ReuseThread"
    $rs.Open()
    $rs.SessionStateProxy.SetVariable("sync", $sync)
    $rs.SessionStateProxy.SetVariable("scanQueue", $scanQueue)
    $rs.SessionStateProxy.SetVariable("scanState", $scanState)

    foreach ($fnName in @("Write-DebloatLog", "Test-DebloatTweakStatus", "Get-SystemInfoSummary")) {
        $cmdItem = Get-Item "function:$fnName" -ErrorAction SilentlyContinue
        if ($cmdItem) {
            $rs.SessionStateProxy.InvokeProvider.Item.Set("function:$fnName", $cmdItem.Definition)
        }
    }

    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    $sync.LastScanPS = $ps
    $sync.LastScanRS = $rs

    [void]$ps.AddScript({
        try {
            $appxNames = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
            $tweaks = @($sync.configs.tweaks)
            $total = $tweaks.Count
            $counts = @{ "Applied" = 0; "Partial" = 0; "Default" = 0; "Action" = 0 }

            $batch = New-Object System.Collections.ArrayList
            for ($i = 0; $i -lt $total; $i++) {
                if ($sync.CancelRequested -or ($sync.Window -and $sync.Window.Dispatcher.HasShutdownStarted)) { break }
                $tw = $tweaks[$i]
                $status = Test-DebloatTweakStatus -Tweak $tw -InstalledAppxNames $appxNames
                $counts[$status]++
                [void]$batch.Add([PSCustomObject]@{ Id = [string]$tw.id; Status = [string]$status })

                if ($batch.Count -ge 20 -or $i -eq ($total - 1)) {
                    $chunk = $batch.ToArray()
                    $batch = New-Object System.Collections.ArrayList
                    $pct = if ($total -gt 0) { [int]((($i + 1) / $total) * 100) } else { 100 }
                    $scanQueue.Enqueue([PSCustomObject]@{ Items = $chunk; Pct = $pct })
                }
            }

            if (-not $sync.CancelRequested) {
                Write-DebloatLog -Level "OK" -Message "Tarama bitti ($total ayar) · Aktif: $($counts['Applied']), Kısmi: $($counts['Partial']), Varsayılan: $($counts['Default']), Komut: $($counts['Action'])"
            }
        }
        catch {
            Write-DebloatLog -Level "ERROR" -Message "Tarama hatası: $($_.Exception.Message)"
        }
        finally {
            $sync.IsWorkerRunning = $false
            if ((-not $sync.CancelRequested) -and (Get-Command Get-SystemInfoSummary -ErrorAction SilentlyContinue)) {
                try { $scanState.FreshInfo = Get-SystemInfoSummary } catch { }
            }
        }
    })

    $handle = $ps.BeginInvoke()
    $cleanTimer = New-Object System.Windows.Threading.DispatcherTimer
    $cleanTimer.Interval = [TimeSpan]::FromMilliseconds(80)
    $cleanCtx = @{
        PS      = $ps
        RS      = $rs
        Handle  = $handle
        Timer   = $cleanTimer
        Queue   = $scanQueue
        State   = $scanState
        Brushes = $frozenBrushes
    }
    $cleanTimer.Add_Tick({
        # 1) Kuyruktaki tüm tarama sonuçlarını doğrudan UI thread üzerinde uygula
        $entry = $null
        $hadUpdates = $false
        while ($cleanCtx.Queue.TryDequeue([ref]$entry)) {
            $hadUpdates = $true
            if ($entry -and $entry.Items) {
                foreach ($u in $entry.Items) {
                    $br = $cleanCtx.Brushes[$u.Status]
                    $badgeObj = $sync.StatusBadges[$u.Id]
                    if ($badgeObj -and $br) {
                        $badgeObj.Text.Text         = $br.Text
                        $badgeObj.Text.Foreground   = $br.Fg
                        $badgeObj.Border.Background = $br.Bg
                        $badgeObj.Border.Visibility = [System.Windows.Visibility]::Visible
                    }
                    if ($sync.TweakRows.ContainsKey($u.Id)) {
                        $sync.TweakRows[$u.Id].Status = $u.Status
                    }
                }
            }
            if ($entry -and $null -ne $entry.Pct) {
                $sync.ProgressBar.Value = $entry.Pct
            }
        }
        if ($hadUpdates -and (Get-Command Update-StatusFilterCounts -ErrorAction SilentlyContinue)) {
            Update-StatusFilterCounts
        }

        # 2) Arka plan işi bittiyse UI kontrollerini aç ve Runspace'i temizle
        if ($cleanCtx.Handle.IsCompleted -or ($sync.Window -and $sync.Window.Dispatcher.HasShutdownStarted)) {
            $cleanCtx.Timer.Stop()
            try { $null = $cleanCtx.PS.EndInvoke($cleanCtx.Handle) } catch { }
            try { $cleanCtx.PS.Dispose() } catch { }
            try { $cleanCtx.RS.Close(); $cleanCtx.RS.Dispose() } catch { }
            if ($sync.LastScanPS -eq $cleanCtx.PS) { $sync.LastScanPS = $null; $sync.LastScanRS = $null }

            if ($sync.Window -and (-not $sync.Window.Dispatcher.HasShutdownStarted)) {
                $sync.WPFScanSystem.IsEnabled  = $true
                $sync.WPFApplyTweaks.IsEnabled = $true
                $sync.WPFUndoTweaks.IsEnabled  = $true
                if ($sync.PreviewDiffBtn) { $sync.PreviewDiffBtn.IsEnabled = $true }
                if ($sync.WPFSmartWizard) { $sync.WPFSmartWizard.IsEnabled = $true }
                if ($cleanCtx.State.FreshInfo) { $sync.SystemInfoText.Text = $cleanCtx.State.FreshInfo }
                if (Get-Command Update-StatusFilterCounts -ErrorAction SilentlyContinue) { Update-StatusFilterCounts }
                if (($sync.ActiveFilter -in @("Default", "Applied", "Partial")) -and (Get-Command Update-TweakVisibility -ErrorAction SilentlyContinue)) {
                    Update-TweakVisibility -KeepScroll
                }
            }
        }
    }.GetNewClosure())
    $cleanTimer.Start()
}
