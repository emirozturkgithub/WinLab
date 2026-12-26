function Invoke-UiAsyncTask {
    param(
        [Parameter(Mandatory = $true)][scriptblock]$WorkScript,
        [Parameter(Mandatory = $true)][scriptblock]$OnCompleted,
        [System.Windows.Controls.Button]$TriggerButton = $null,
        [System.Windows.Controls.TextBlock]$StatusLabel = $null,
        [string]$BusyText = "Arka planda taranıyor (pencere donmadan kullanabilirsin)...",
        [System.Windows.Window]$OwnerWindow = $null,
        [hashtable]$Variables = $null,
        [switch]$RawOutput
    )

    if ($TriggerButton) { $TriggerButton.IsEnabled = $false }
    if ($StatusLabel)   { $StatusLabel.Text = $BusyText }

    $ps = $null
    $rs = $null
    $handle = $null
    try {
        if ($Variables -and $Variables.Count -gt 0) {
            $rs = [runspacefactory]::CreateRunspace()
            $rs.Open()
            foreach ($k in $Variables.Keys) {
                $rs.SessionStateProxy.SetVariable($k, $Variables[$k])
            }
            $ps = [powershell]::Create()
            $ps.Runspace = $rs
        } else {
            $ps = [powershell]::Create()
        }
        [void]$ps.AddScript($WorkScript)
        $handle = $ps.BeginInvoke()
    } catch {
        $startErr = $_.Exception.Message
        if ($ps) { try { $ps.Dispose() } catch {} }
        if ($rs) { try { $rs.Close(); $rs.Dispose() } catch {} }
        if ($TriggerButton) { $TriggerButton.IsEnabled = $true }
        try { & $OnCompleted $null $startErr } catch {
            if (Get-Command Write-DebloatLog -ErrorAction SilentlyContinue) {
                Write-DebloatLog -Level "ERROR" -Message "Asenkron görev başlatma hatası: $($_.Exception.Message)"
            }
        }
        return
    }

    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(120)

    $ctx = @{
        PS          = $ps
        RS          = $rs
        Handle      = $handle
        Timer       = $timer
        OnCompleted = $OnCompleted
        Button      = $TriggerButton
        StatusLabel = $StatusLabel
        OwnerWindow = $OwnerWindow
        RawOutput   = [bool]$RawOutput
        Cancelled   = $false
    }

    if ($OwnerWindow) {
        $OwnerWindow.Add_Closed({
            $ctx.Cancelled = $true
            try { $ctx.Timer.Stop() } catch {}
            try { $ctx.PS.BeginStop($null, $null) | Out-Null } catch {}
            try { $ctx.PS.Dispose() } catch {}
            if ($ctx.RS) { try { $ctx.RS.Close(); $ctx.RS.Dispose() } catch {} }
        }.GetNewClosure())
    }

    $timer.Add_Tick({
        if ($ctx.Cancelled -or ($ctx.OwnerWindow -and (-not $ctx.OwnerWindow.IsLoaded))) {
            $ctx.Cancelled = $true
            try { $ctx.Timer.Stop() } catch {}
            try { $ctx.PS.BeginStop($null, $null) | Out-Null } catch {}
            try { $ctx.PS.Dispose() } catch {}
            if ($ctx.RS) { try { $ctx.RS.Close(); $ctx.RS.Dispose() } catch {} }
            return
        }
        if ($ctx.Handle.IsCompleted) {
            $ctx.Timer.Stop()
            $result = $null
            $errMsg = $null
            try {
                $out = $ctx.PS.EndInvoke($ctx.Handle)
                if ($ctx.RawOutput) {
                    $result = if ($out -and $out.Count -eq 1) { $out[0] } else { @($out) }
                } elseif ($out -and $out.Count -gt 0) {
                    $result = if ($out.Count -eq 1) { $out[0] } else { ($out -join "`r`n") }
                }
                if ($ctx.PS.HadErrors -and $ctx.PS.Streams.Error.Count -gt 0) {
                    $streamErr = ($ctx.PS.Streams.Error | ForEach-Object { $_.ToString() }) -join "; "
                    if (-not $errMsg) { $errMsg = $streamErr }
                }
            } catch {
                $errMsg = $_.Exception.Message
            } finally {
                try { $ctx.PS.Dispose() } catch {}
                if ($ctx.RS) { try { $ctx.RS.Close(); $ctx.RS.Dispose() } catch {} }
                if ($ctx.Button) { try { $ctx.Button.IsEnabled = $true } catch {} }
            }
            if (-not $ctx.Cancelled -and (-not $ctx.OwnerWindow -or $ctx.OwnerWindow.IsLoaded)) {
                try {
                    & $ctx.OnCompleted $result $errMsg
                } catch {
                    if (Get-Command Write-DebloatLog -ErrorAction SilentlyContinue) {
                        Write-DebloatLog -Level "ERROR" -Message "Asenkron UI tamamlama hatası: $($_.Exception.Message)"
                    }
                }
            }
        }
    }.GetNewClosure())

    $timer.Start()
}
