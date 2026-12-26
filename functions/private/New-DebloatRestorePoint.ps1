function New-DebloatRestorePoint {
    param(
        [switch]$DryRun,
        [array]$SelectedTweaks = @(),
        [string]$Note = ""
    )

    $backupDir = Join-Path $sync.LogDir ("backup_" + (Get-Date -Format "yyyyMMdd_HHmmss"))

    if ($DryRun) {
        Write-DebloatLog -Level "DRYRUN" -Message "Sistem Geri Yükleme Noktası + Registry/Servis yedeği oluşturulacaktı: $backupDir"
        return
    }

    try {
        [void][System.IO.Directory]::CreateDirectory($backupDir)
        $staticExports = @(
            @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows"; File = "HKLM_Policies_Windows.reg" },
            @{ Key = "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; File = "HKCU_Explorer_Advanced.reg" },
            @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl"; File = "HKLM_PriorityControl.reg" },
            @{ Key = "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"; File = "HKLM_MMCSS.reg" },
            @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; File = "HKLM_MemoryManagement.reg" },
            @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"; File = "HKLM_GraphicsDrivers.reg" },
            @{ Key = "HKCU\Control Panel\Mouse"; File = "HKCU_Mouse.reg" }
        )
        foreach ($ex in $staticExports) {
            cmd.exe /c "reg export `"$($ex.Key)`" `"$backupDir\$($ex.File)`" /y" 2>&1 | Out-Null
        }

        if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
            New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT -ErrorAction SilentlyContinue | Out-Null
        }

        # Seçili modüllerin dokunacağı tüm Registry ve Servis durumlarını dinamik JSON anlık görüntüsüne kaydet
        if ($SelectedTweaks -and $SelectedTweaks.Count -gt 0) {
            $tweakIds = @($SelectedTweaks | Where-Object { $_ -and $_.id } | ForEach-Object { [string]$_.id })
            $snapNote = if (-not [string]::IsNullOrWhiteSpace($Note)) { $Note } else { "Otomatik Uygulama Yedeği ($($SelectedTweaks.Count) ayar)" }
            $snap = [ordered]@{
                CreatedAt  = (Get-Date -Format "o")
                TweakCount = $SelectedTweaks.Count
                TweakIds   = @($tweakIds)
                Note       = $snapNote
                Registry   = @()
                Services   = @()
            }
            $seenReg = @{}
            $seenSvc = @{}
            foreach ($tw in $SelectedTweaks) {
                foreach ($r in $tw.registry) {
                    $rk = "$($r.path)\$($r.name)"
                    if ($seenReg.ContainsKey($rk)) { continue }
                    $seenReg[$rk] = $true
                    $exists = $false; $val = $null
                    try {
                        if (Test-Path -LiteralPath $r.path) {
                            $p = Get-ItemProperty -LiteralPath $r.path -ErrorAction SilentlyContinue
                            if ($null -ne $p -and ($p.PSObject.Properties.Name -contains $r.name)) {
                                $exists = $true; $val = $p.($r.name)
                            }
                        }
                    } catch {}
                    $snap.Registry += [ordered]@{ Path = $r.path; Name = $r.name; Type = $r.type; Existed = $exists; OriginalValue = $val }
                }
                foreach ($s in $tw.services) {
                    if ($seenSvc.ContainsKey($s.name)) { continue }
                    $seenSvc[$s.name] = $true
                    $svcReg = "HKLM:\SYSTEM\CurrentControlSet\Services\$($s.name)"
                    if (Test-Path -LiteralPath $svcReg) {
                        $curStart = (Get-ItemProperty -LiteralPath $svcReg -Name "Start" -ErrorAction SilentlyContinue).Start
                        $snap.Services += [ordered]@{ Name = $s.name; OriginalStart = $curStart }
                    }
                }
            }
            $snap | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $backupDir "session-snapshot.json") -Encoding UTF8
        }

        Write-DebloatLog -Level "OK" -Message "Registry & servis yedekleri alındı: $backupDir"
    }
    catch {
        Write-DebloatLog -Level "WARN" -Message "Registry yedeği alınamadı: $($_.Exception.Message)"
    }

    try {
        Write-DebloatLog -Level "INFO" -Message "Sistem Geri Yükleme Noktası oluşturuluyor..."
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "WinLab $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
        Write-DebloatLog -Level "OK" -Message "Sistem Geri Yükleme Noktası oluşturuldu."
    }
    catch {
        Write-DebloatLog -Level "WARN" -Message "Geri yükleme noktası oluşturulamadı (24 saat sınırı veya kapalı olabilir): $($_.Exception.Message)"
    }
}
