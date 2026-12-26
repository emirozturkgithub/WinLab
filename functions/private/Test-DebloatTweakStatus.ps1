function Test-DebloatTweakStatus {
    param(
        [Parameter(Mandatory)]$Tweak,
        [array]$InstalledAppxNames = @()
    )

    if (-not (Get-PSDrive -Name HKCR -ErrorAction SilentlyContinue)) {
        $null = New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT -ErrorAction SilentlyContinue
    }

    $totalChecks = 0
    $matchedChecks = 0

    foreach ($reg in $Tweak.registry) {
        $totalChecks++
        try {
            if ($reg.deleteKeyOnUndo -and ([string]::IsNullOrWhiteSpace($reg.name))) {
                if (Test-Path -LiteralPath $reg.path) { $matchedChecks++ }
                continue
            }
            if (Test-Path -LiteralPath $reg.path) {
                $props = Get-ItemProperty -LiteralPath $reg.path -ErrorAction SilentlyContinue
                if ($null -ne $props -and ($props.PSObject.Properties.Name -contains $reg.name)) {
                    $cur = $props.($reg.name)
                    $expected = $reg.applyValue
                    if ($reg.type -eq "DWord" -and ($expected -is [int64] -or $expected -is [uint32]) -and [int64]$expected -gt 2147483647) {
                        $expectedSigned = [System.BitConverter]::ToInt32([System.BitConverter]::GetBytes([uint32]$expected), 0)
                        if ("$cur" -eq "$expected" -or "$cur" -eq "$expectedSigned") { $matchedChecks++ }
                    } elseif ("$cur" -eq "$expected") {
                        $matchedChecks++
                    }
                }
            }
        } catch { }
    }

    $startMap = @{ "Automatic" = 2; "Manual" = 3; "Disabled" = 4 }
    foreach ($svc in $Tweak.services) {
        $svcReg = "HKLM:\SYSTEM\CurrentControlSet\Services\$($svc.name)"
        if (-not (Test-Path $svcReg)) { continue }
        $expectedType = if ($svc.applyStartupType) { $svc.applyStartupType } else { $svc.applyStartup }
        if ([string]::IsNullOrWhiteSpace($expectedType)) { continue }
        $totalChecks++
        try {
            $curStart = (Get-ItemProperty -Path $svcReg -Name "Start" -ErrorAction SilentlyContinue).Start
            if ($startMap.ContainsKey($expectedType) -and ($curStart -eq $startMap[$expectedType])) {
                $matchedChecks++
            }
        } catch { }
    }

    foreach ($task in $Tweak.scheduledTasks) {
        $tObj = Get-ScheduledTask -TaskPath $task.taskPath -TaskName $task.taskName -ErrorAction SilentlyContinue
        if ($null -eq $tObj) { continue }
        $totalChecks++
        if ($tObj.State -eq "Disabled") { $matchedChecks++ }
    }

    if ($Tweak.appx -and $Tweak.appx.Count -gt 0 -and $InstalledAppxNames.Count -gt 0) {
        $totalChecks++
        $stillFound = $false
        foreach ($pattern in $Tweak.appx) {
            if ($InstalledAppxNames | Where-Object { $_ -like $pattern } | Select-Object -First 1) {
                $stillFound = $true
                break
            }
        }
        if (-not $stillFound) { $matchedChecks++ }
    }

    if ($Tweak.id -eq "gpu-msi-mode") {
        $gpus = @(Get-PnpDevice -Class Display -Status OK -ErrorAction SilentlyContinue)
        foreach ($g in $gpus) {
            $p = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($g.InstanceId)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
            if (Test-Path $p) {
                $totalChecks++
                $v = (Get-ItemProperty -Path $p -Name "MSISupported" -ErrorAction SilentlyContinue).MSISupported
                if ($v -eq 1) { $matchedChecks++ }
            }
        }
    }

    if ($Tweak.id -eq "svc-svchost-merge") {
        $totalChecks++
        $sv = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control" -Name "SvcHostSplitThresholdInKB" -ErrorAction SilentlyContinue).SvcHostSplitThresholdInKB
        if ($sv -and [uint64]$sv -gt 3800000) { $matchedChecks++ }
    }

    if ($Tweak.id -eq "app-edge-full-uninstall") {
        $totalChecks++
        $edgeExe = Join-Path ${env:ProgramFiles(x86)} "Microsoft\Edge\Application\msedge.exe"
        if (-not (Test-Path $edgeExe)) { $matchedChecks++ }
    }

    if ($totalChecks -eq 0) { return "Action" }
    if ($matchedChecks -eq $totalChecks) { return "Applied" }
    if ($matchedChecks -gt 0) { return "Partial" }
    return "Default"
}
