function Invoke-DebloatTweak {
    param(
        [Parameter(Mandatory)]$Tweak,
        [ValidateSet("Apply", "Undo")]
        [string]$Mode = "Apply",
        [switch]$DryRun
    )

    $actionLabel = if ($Mode -eq "Apply") { "Uygulanıyor" } else { "Geri alınıyor" }
    Write-DebloatLog -Level "INFO" -Message "[$($Tweak.tier.ToUpper()) | $($Tweak.tab)] $($Tweak.name) -> $actionLabel"

    if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
        $null = New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT -ErrorAction SilentlyContinue
    }

    foreach ($reg in $Tweak.registry) {
        if ($Mode -eq "Undo" -and $reg.deleteKeyOnUndo) {
            if ($DryRun) { Write-DebloatLog -Level "DRYRUN" -Message "Registry anahtarı silinecekti: $($reg.deleteKeyOnUndo)"; continue }
            try {
                if (Test-Path $reg.deleteKeyOnUndo) {
                    Remove-Item -Path $reg.deleteKeyOnUndo -Recurse -Force -ErrorAction Stop
                    Write-DebloatLog -Level "OK" -Message "Registry anahtarı silindi: $($reg.deleteKeyOnUndo)"
                }
            } catch { Write-DebloatLog -Level "WARN" -Message "Registry silinemedi: $($_.Exception.Message)" }
            continue
        }

        if ($Mode -eq "Undo" -and $reg.deleteOnUndo) {
            if ($DryRun) { Write-DebloatLog -Level "DRYRUN" -Message "Registry değeri silinecekti: $($reg.path)\$($reg.name)"; continue }
            try { Remove-ItemProperty -Path $reg.path -Name $reg.name -Force -ErrorAction SilentlyContinue; Write-DebloatLog -Level "OK" -Message "Registry değeri silindi: $($reg.path)\$($reg.name)" } catch { }
            continue
        }

        $targetVal = if ($Mode -eq "Apply") { $reg.applyValue } else { $reg.undoValue }
        if ($DryRun) { Write-DebloatLog -Level "DRYRUN" -Message "Registry: $($reg.path)\$($reg.name) = '$targetVal' ($($reg.type))"; continue }

        try {
            if (-not (Test-Path $reg.path)) { New-Item -Path $reg.path -Force | Out-Null }
            $writeVal = $targetVal
            if ($reg.type -eq "DWord" -and ($writeVal -is [int64] -or $writeVal -is [uint32]) -and [int64]$writeVal -gt 2147483647) {
                $writeVal = [System.BitConverter]::ToInt32([System.BitConverter]::GetBytes([uint32]$writeVal), 0)
            }
            Set-ItemProperty -Path $reg.path -Name $reg.name -Value $writeVal -Type $reg.type -Force
            Write-DebloatLog -Level "OK" -Message "Registry: $($reg.path)\$($reg.name) = $targetVal ($($reg.type))"
        } catch { Write-DebloatLog -Level "ERROR" -Message "Registry hatası ($($reg.path)\$($reg.name)): $($_.Exception.Message)" }
    }

    $startMap = @{ "Automatic" = 2; "Manual" = 3; "Disabled" = 4 }
    foreach ($svc in $Tweak.services) {
        $startup = if ($Mode -eq "Apply") {
            if ($svc.applyStartupType) { $svc.applyStartupType } else { $svc.applyStartup }
        } else {
            if ($svc.undoStartupType) { $svc.undoStartupType } else { $svc.undoStartup }
        }
        if ([string]::IsNullOrWhiteSpace($startup)) { continue }
        if ($DryRun) { Write-DebloatLog -Level "DRYRUN" -Message "Servis: $($svc.name) -> $startup"; continue }

        try {
            $serviceObj = Get-Service -Name $svc.name -ErrorAction SilentlyContinue
            if ($null -eq $serviceObj) { Write-DebloatLog -Level "INFO" -Message "Servis bu sistemde yok (atlandı): $($svc.name)"; continue }
            try { Set-Service -Name $svc.name -StartupType $startup -ErrorAction Stop }
            catch {
                $svcReg = "HKLM:\SYSTEM\CurrentControlSet\Services\$($svc.name)"
                if ((Test-Path $svcReg) -and $startMap.ContainsKey($startup)) {
                    Set-ItemProperty -Path $svcReg -Name "Start" -Value $startMap[$startup] -Type DWord -Force
                } else { throw }
            }
            if ($Mode -eq "Apply" -and $startup -eq "Disabled" -and $serviceObj.Status -eq "Running") {
                Stop-Service -Name $svc.name -Force -ErrorAction SilentlyContinue
            } elseif ($Mode -eq "Undo" -and $startup -eq "Automatic" -and $serviceObj.Status -ne "Running") {
                Start-Service -Name $svc.name -ErrorAction SilentlyContinue
            }
            Write-DebloatLog -Level "OK" -Message "Servis: $($svc.name) -> $startup"
        } catch { Write-DebloatLog -Level "WARN" -Message "Servis güncellenemedi ($($svc.name)): $($_.Exception.Message)" }
    }

    foreach ($task in $Tweak.scheduledTasks) {
        if ($DryRun) {
            $state = if ($Mode -eq "Apply") { "Disable" } else { "Enable" }
            Write-DebloatLog -Level "DRYRUN" -Message "Görev: $($task.taskPath)$($task.taskName) -> $state"
            continue
        }
        try {
            $exists = Get-ScheduledTask -TaskPath $task.taskPath -TaskName $task.taskName -ErrorAction SilentlyContinue
            if ($null -eq $exists) { continue }
            if ($Mode -eq "Apply") {
                Disable-ScheduledTask -TaskPath $task.taskPath -TaskName $task.taskName -ErrorAction Stop | Out-Null
                Write-DebloatLog -Level "OK" -Message "Görev kapatıldı: $($task.taskName)"
            } else {
                Enable-ScheduledTask -TaskPath $task.taskPath -TaskName $task.taskName -ErrorAction Stop | Out-Null
                Write-DebloatLog -Level "OK" -Message "Görev açıldı: $($task.taskName)"
            }
        } catch { Write-DebloatLog -Level "WARN" -Message "Görev atlandı ($($task.taskName)): $($_.Exception.Message)" }
    }

    foreach ($pattern in $Tweak.appx) {
        if ($Mode -eq "Undo") { Write-DebloatLog -Level "WARN" -Message "AppX ($pattern) Microsoft Store'dan geri kurulabilir."; continue }
        if ($DryRun) { Write-DebloatLog -Level "DRYRUN" -Message "AppX kaldırılacaktı: $pattern"; continue }
        try {
            $installed = Get-AppxPackage -AllUsers | Where-Object { $_.Name -like $pattern }
            foreach ($pkg in $installed) {
                try {
                    Remove-AppxPackage -Package $pkg.PackageFullName -AllUsers -ErrorAction Stop
                    Write-DebloatLog -Level "OK" -Message "AppX kaldırıldı: $($pkg.Name)"
                } catch {
                    Write-DebloatLog -Level "WARN" -Message "AppX kaldırılamadı ($($pkg.Name)): $($_.Exception.Message)"
                }
            }
            $prov = Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like $pattern }
            foreach ($p in $prov) {
                try { Remove-AppxProvisionedPackage -Online -PackageName $p.PackageName -ErrorAction Stop | Out-Null } catch { }
            }
        } catch { Write-DebloatLog -Level "WARN" -Message "AppX hatası ($pattern): $($_.Exception.Message)" }
    }

    if ($Tweak.psCommands) {
        foreach ($psCmd in $Tweak.psCommands) {
            $code = if ($Mode -eq "Apply") { $psCmd.apply } else { $psCmd.undo }
            if ([string]::IsNullOrWhiteSpace($code)) { continue }
            if ($DryRun) { Write-DebloatLog -Level "DRYRUN" -Message "PS Komutu çalıştırılacaktı: $($Tweak.id)"; continue }
            try {
                & ([scriptblock]::Create($code))
                Write-DebloatLog -Level "OK" -Message "PowerShell optimizasyonu uygulandı: $($Tweak.id)"
            } catch { Write-DebloatLog -Level "ERROR" -Message "PS komut hatası ($($Tweak.id)): $($_.Exception.Message)" }
        }
    }

    foreach ($cmd in $Tweak.commands) {
        $cmdLine = if ($Mode -eq "Apply") { $cmd.apply } else { $cmd.undo }
        if ([string]::IsNullOrWhiteSpace($cmdLine)) { continue }
        if ($DryRun) { Write-DebloatLog -Level "DRYRUN" -Message "Komut çalıştırılacaktı: $cmdLine"; continue }
        try {
            $cmdOut = cmd.exe /c $cmdLine 2>&1
            $exitCode = $LASTEXITCODE
            if ($exitCode -ne 0) {
                $errDetail = ($cmdOut | Out-String).Trim()
                if ($errDetail.Length -gt 200) { $errDetail = $errDetail.Substring(0, 200) + "..." }
                $suffix = if ($errDetail) { ": $errDetail" } else { "" }
                Write-DebloatLog -Level "WARN" -Message "Komut çıkış kodu $exitCode ($cmdLine)$suffix"
            } else {
                Write-DebloatLog -Level "OK" -Message "Komut tamamlandı: $cmdLine"
            }
        } catch { Write-DebloatLog -Level "ERROR" -Message "Komut hatası ($cmdLine): $($_.Exception.Message)" }
    }
}
