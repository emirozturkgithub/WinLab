function Invoke-WPFRamBooster {
    $sync.LogDrawer.Visibility = [System.Windows.Visibility]::Visible
    Write-DebloatLog -Level "INFO" -Message "RAM çalışma kümesi arka planda optimize ediliyor..."

    Invoke-UiAsyncTask -OwnerWindow $sync.Window -TriggerButton $sync.WPFRamBooster -RawOutput -WorkScript {
        if (-not ("MiniDebloatMem.NativeMethods" -as [type])) {
            Add-Type -Namespace "MiniDebloatMem" -Name "NativeMethods" -MemberDefinition @"
[DllImport("psapi.dll", SetLastError = true)]
public static extern bool EmptyWorkingSet(IntPtr hProcess);
"@ -ErrorAction SilentlyContinue
        }

        $osBefore = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
        $beforeMB = if ($osBefore) { [math]::Round(($osBefore.TotalVisibleMemorySize - $osBefore.FreePhysicalMemory) / 1024, 0) } else { 0 }

        $trimmed = 0
        foreach ($p in (Get-Process -ErrorAction SilentlyContinue)) {
            try {
                if ($p.Handle -and $p.Id -gt 4) {
                    if ([MiniDebloatMem.NativeMethods]::EmptyWorkingSet($p.Handle)) { $trimmed++ }
                }
            } catch { }
        }

        [System.GC]::Collect()
        Start-Sleep -Milliseconds 350

        $osAfter = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
        $afterMB = if ($osAfter) { [math]::Round(($osAfter.TotalVisibleMemorySize - $osAfter.FreePhysicalMemory) / 1024, 0) } else { 0 }
        $freedMB = [math]::Max(0, $beforeMB - $afterMB)

        return [PSCustomObject]@{ Trimmed = $trimmed; BeforeMB = $beforeMB; AfterMB = $afterMB; FreedMB = $freedMB }
    } -OnCompleted {
        param($res, $err)
        if ($err -and (-not $res)) {
            Write-DebloatLog -Level "ERROR" -Message "RAM optimizasyonu hatası: $err"
            return
        }
        try {
            if (Get-Command Get-SystemInfoSummary -ErrorAction SilentlyContinue) {
                $sync.SystemInfoText.Text = Get-SystemInfoSummary
            }
        } catch { }
        Write-DebloatLog -Level "OK" -Message "RAM Boşaltıldı ($($res.Trimmed) işlem optimize edildi): $($res.BeforeMB) MB -> $($res.AfterMB) MB (-$($res.FreedMB) MB kazanıldı)."
    }
}
