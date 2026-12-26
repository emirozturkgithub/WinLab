function Find-OscdimgPath {
    param([string]$ScriptRoot = "")

    $candidates = New-Object System.Collections.ArrayList
    $pf86 = ${env:ProgramFiles(x86)}
    if ($pf86) {
        [void]$candidates.Add("$pf86\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe")
        [void]$candidates.Add("$pf86\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\x86\Oscdimg\oscdimg.exe")
        [void]$candidates.Add("$pf86\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\arm64\Oscdimg\oscdimg.exe")
    }
    if ($ScriptRoot) {
        [void]$candidates.Add((Join-Path $ScriptRoot "tools\oscdimg.exe"))
        try {
            $parent = Split-Path -LiteralPath $ScriptRoot -Parent
            if ($parent) { [void]$candidates.Add((Join-Path $parent "tools\oscdimg.exe")) }
        } catch {}
    }

    foreach ($p in $candidates) {
        if ($p -and (Test-Path -LiteralPath $p)) { return $p }
    }

    $cmd = Get-Command "oscdimg.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd -and $cmd.Source) { return $cmd.Source }
    return $null
}

function Get-LiveBitLockerDrives {
    $encrypted = New-Object System.Collections.ArrayList

    # 1) Birincil (dil-bagimsiz, Home + Pro): Win32_EncryptableVolume
    try {
        $vols = @(Get-CimInstance -Namespace "root\cimv2\Security\MicrosoftVolumeEncryption" -ClassName "Win32_EncryptableVolume" -ErrorAction Stop)
        foreach ($v in $vols) {
            if ($v.DriveLetter -and (($v.ProtectionStatus -eq 1) -or ($v.ConversionStatus -in @(1, 2)))) {
                $dl = "$($v.DriveLetter)".Trim()
                if ($dl -and ($encrypted -notcontains $dl)) { [void]$encrypted.Add($dl) }
            }
        }
        return ,@($encrypted)
    } catch {}

    # 2) Ikincil fallback: Get-BitLockerVolume
    try {
        if (Get-Command "Get-BitLockerVolume" -ErrorAction SilentlyContinue) {
            $bvs = @(Get-BitLockerVolume -ErrorAction Stop)
            foreach ($bv in $bvs) {
                if ($bv.MountPoint -and (($bv.ProtectionStatus -eq "On") -or ($bv.VolumeStatus -ne "FullyDecrypted"))) {
                    $dl = "$($bv.MountPoint)".Trim()
                    if ($dl -and ($encrypted -notcontains $dl)) { [void]$encrypted.Add($dl) }
                }
            }
            return ,@($encrypted)
        }
    } catch {}

    # 3) Ucuncul fallback: manage-bde -status
    try {
        $out = (& manage-bde.exe -status 2>$null) -join "`n"
        if ($out) {
            $blocks = $out -split '(?m)(?=^(?:Volume|Birim)\s+[A-Z]:)'
            foreach ($blk in $blocks) {
                $m = [regex]::Match($blk, '(?:Volume|Birim)\s+([A-Z]:)')
                if ($m.Success) {
                    if (($blk -match 'Protection On|Koruma A[çc][ıi]k|Fully Encrypted|Tamamen [ŞS]ifrelendi') -or ($blk -match '(?m)(?:Percentage Encrypted|[ŞS]ifrelenme Y[üu]zdesi)\s*:\s*[1-9]')) {
                        $dl = $m.Groups[1].Value
                        if ($encrypted -notcontains $dl) { [void]$encrypted.Add($dl) }
                    }
                }
            }
        }
    } catch {}

    return ,@($encrypted)
}

function Get-IsoFileSha256 {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [hashtable]$State = $null,
        [string]$ExpectedHash = ""
    )

    if (-not (Test-Path -LiteralPath $FilePath)) {
        throw "Dosya bulunamadı: $FilePath"
    }

    $bufSize = 4 * 1024 * 1024
    $buffer  = New-Object byte[] $bufSize
    $sha     = [System.Security.Cryptography.SHA256]::Create()
    $fs      = [System.IO.File]::OpenRead($FilePath)
    try {
        $total = $fs.Length
        [int64]$readTotal = 0
        while (($bytesRead = $fs.Read($buffer, 0, $bufSize)) -gt 0) {
            if ($State -and $State.Cancel) {
                throw "SHA-256 doğrulama kullanıcı tarafından iptal edildi."
            }
            [void]$sha.TransformBlock($buffer, 0, $bytesRead, $buffer, 0)
            $readTotal += $bytesRead
            if ($State -and $total -gt 0) {
                $State.Percent = [int]([math]::Min(100, [math]::Round(($readTotal * 100.0) / $total, 0)))
            }
        }
        [void]$sha.TransformFinalBlock($buffer, 0, 0)
        $actual = ([System.BitConverter]::ToString($sha.Hash) -replace '-', '').ToUpperInvariant()
    } finally {
        if ($fs)  { $fs.Dispose() }
        if ($sha) { $sha.Dispose() }
    }

    $normExpected = ($ExpectedHash -replace '[\s\-:]', '').ToUpperInvariant()
    $formatValid  = ($normExpected.Length -eq 0) -or ($normExpected -match '^[0-9A-F]{64}$')
    $isMatch      = if ($normExpected.Length -eq 64) { $actual -ceq $normExpected } else { $null }

    return [PSCustomObject]@{
        ActualHash   = $actual
        ExpectedHash = $normExpected
        FormatValid  = $formatValid
        IsMatch      = $isMatch
    }
}

function Remove-OfflineProtectedPath {
    param([Parameter(Mandatory)][string]$TargetPath)

    if (-not (Test-Path -LiteralPath $TargetPath)) { return }
    try {
        # Dil-bagimsiz Administrators SID (*S-1-5-32-544) ile sahipligi ve tam yetkiyi al
        & icacls.exe "$TargetPath" /setowner "*S-1-5-32-544" /T /C /Q 2>&1 | Out-Null
        & icacls.exe "$TargetPath" /grant "*S-1-5-32-544:(OI)(CI)F" /T /C /Q 2>&1 | Out-Null
        $item = Get-Item -LiteralPath $TargetPath -Force -ErrorAction SilentlyContinue
        if ($item -and $item.PSIsContainer) {
            Get-ChildItem -LiteralPath $TargetPath -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object {
                try { $_.Attributes = [System.IO.FileAttributes]::Normal } catch {}
            }
        }
        if ($item) {
            try { $item.Attributes = [System.IO.FileAttributes]::Normal } catch {}
        }
        Remove-Item -LiteralPath $TargetPath -Recurse -Force -ErrorAction Stop
    } catch {
        throw "Çevrimdışı yol silinemedi ($TargetPath): $($_.Exception.Message)"
    }
}

function Dismount-OfflineRegistryHive {
    param([Parameter(Mandatory)][string]$HiveKey)

    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
    [GC]::Collect()
    for ($try = 1; $try -le 6; $try++) {
        & reg.exe unload "$HiveKey" 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) { return $true }
        Start-Sleep -Milliseconds (400 * $try)
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
    }
    return $false
}

function Invoke-IsoExternalProcess {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [Parameter(Mandatory)][string]$Arguments,
        [hashtable]$IsoState = $null,
        [scriptblock]$OnOutputLine = $null,
        [int[]]$SuccessExitCodes = @(0)
    )

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName               = $FilePath
    $psi.Arguments              = $Arguments
    $psi.UseShellExecute        = $false
    $psi.CreateNoWindow         = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError  = $true

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi

    $tailLines = New-Object System.Collections.Generic.Queue[string]
    try {
        [void]$proc.Start()
        if ($IsoState) { $IsoState.ActiveProc = $proc }

        $stdOutTask = $proc.StandardOutput.ReadToEndAsync()
        $stdErrTask = $proc.StandardError.ReadToEndAsync()

        while (-not $proc.WaitForExit(250)) {
            if ($IsoState -and $IsoState.CancelRequested) {
                try { if (-not $proc.HasExited) { $proc.Kill() } } catch {}
                throw "USER_CANCELLED"
            }
        }
        $proc.WaitForExit()
        $outText = $stdOutTask.GetAwaiter().GetResult()
        $errText = $stdErrTask.GetAwaiter().GetResult()

        foreach ($line in (($outText + "`n" + $errText) -split "`r?`n")) {
            $clean = $line.Trim()
            if ([string]::IsNullOrWhiteSpace($clean)) { continue }
            $tailLines.Enqueue($clean)
            while ($tailLines.Count -gt 10) { [void]$tailLines.Dequeue() }
            if ($OnOutputLine) {
                try { & $OnOutputLine $clean } catch {}
            }
        }

        $code = $proc.ExitCode
        if ($SuccessExitCodes -notcontains $code) {
            $tail = ($tailLines.ToArray()) -join " | "
            throw "$FilePath hata kodu $code ile sonlandı: $tail"
        }
        return $code
    } finally {
        if ($IsoState -and ($IsoState.ActiveProc -eq $proc)) { $IsoState.ActiveProc = $null }
        try { $proc.Dispose() } catch {}
    }
}

function Build-IsoFirstLogonScript {
    param([Parameter(Mandatory)][hashtable]$Config)

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("# WinLab - Kurulum Sonrasi Otomatik Yapilandirma")
    [void]$sb.AppendLine('$ErrorActionPreference = "Continue"')
    [void]$sb.AppendLine('$logDir = Join-Path $env:LOCALAPPDATA "WinLab"')
    [void]$sb.AppendLine('if (-not (Test-Path -LiteralPath $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }')
    [void]$sb.AppendLine('$logFile = Join-Path $logDir "iso-firstlogon.log"')
    [void]$sb.AppendLine('function Log-Step([string]$m) { $l = "[$(Get-Date -Format HH:mm:ss)] $m"; Write-Host $l -ForegroundColor Cyan; Add-Content -LiteralPath $logFile -Value $l -Encoding UTF8 }')
    [void]$sb.AppendLine('Log-Step "WinLab kurulum sonrasi yapilandirma basladi."')

    if ($Config.PostReservedStorageOff) {
        [void]$sb.AppendLine('Log-Step "Ayrilmis Depolama (Reserved Storage) kapatiliyor..."')
        [void]$sb.AppendLine('try { & dism.exe /Online /Set-ReservedStorageState /State:Disabled 2>&1 | Out-Null; Log-Step "[OK] Reserved Storage kapatildi." } catch { Log-Step "[WARN] Reserved Storage hatasi: $($_.Exception.Message)" }')
    }
    if ($Config.PostHibernationOff) {
        [void]$sb.AppendLine('Log-Step "Hazirda Bekletme (hiberfil.sys) kapatiliyor..."')
        [void]$sb.AppendLine('try { & powercfg.exe /h off 2>&1 | Out-Null; Log-Step "[OK] Hibernation kapatildi." } catch { Log-Step "[WARN] Hibernation hatasi: $($_.Exception.Message)" }')
    }
    if ($Config.PostCompactOS) {
        [void]$sb.AppendLine('Log-Step "CompactOS (LZX) sistem sikistirmasi uygulanıyor..."')
        [void]$sb.AppendLine('try { & compact.exe /CompactOS:always 2>&1 | Out-Null; Log-Step "[OK] CompactOS uygulandi." } catch { Log-Step "[WARN] CompactOS hatasi: $($_.Exception.Message)" }')
    }

    $wingetApps = @($Config.WingetApps)
    if ($wingetApps.Count -gt 0) {
        $idLiteral = ($wingetApps | ForEach-Object { "'$_'" }) -join ", "
        [void]$sb.AppendLine('Log-Step "Secili Winget uygulamalari icin internet baglantisi kontrol ediliyor..."')
        [void]$sb.AppendLine('$online = $false; for ($i = 0; $i -lt 5; $i++) { try { if (Test-Connection -ComputerName 1.1.1.1 -Count 1 -Quiet -ErrorAction SilentlyContinue) { $online = $true; break } } catch {}; Start-Sleep -Seconds 3 }')
        [void]$sb.AppendLine('if ($online -and (Get-Command "winget.exe" -ErrorAction SilentlyContinue)) {')
        [void]$sb.AppendLine("    foreach (`$pkg in @($idLiteral)) {")
        [void]$sb.AppendLine('        Log-Step "Winget kuruluyor: $pkg"')
        [void]$sb.AppendLine('        try { & winget.exe install --id $pkg --exact --silent --accept-package-agreements --accept-source-agreements 2>&1 | Out-Null } catch { Log-Step "[WARN] Kurulamadi ($pkg): $($_.Exception.Message)" }')
        [void]$sb.AppendLine('    }')
        [void]$sb.AppendLine('} else { Log-Step "[WARN] Internet veya winget.exe bulunamadi; uygulama kurulumu atlandi." }')
    }

    [void]$sb.AppendLine('Log-Step "Kurulum sonrasi yapilandirma tamamlandi."')
    return $sb.ToString()
}

function Build-IsoAutounattendXml {
    param([Parameter(Mandatory)][hashtable]$Config)

    $arch = if ($Config.Architecture) { [string]$Config.Architecture } else { "amd64" }
    $imgLang = if ($Config.ImageLanguage -and $Config.ImageLanguage -match '^[a-zA-Z]{2,3}-[a-zA-Z]{2,4}') {
        ($Config.ImageLanguage -split ',')[0].Trim()
    } else {
        "tr-TR"
    }

    $kbMap = @{
        "TR-Q"  = @{ Input = "041f:0000041f"; Locale = "tr-TR" }
        "TR-F"  = @{ Input = "041f:0001041f"; Locale = "tr-TR" }
        "EN-US" = @{ Input = "0409:00000409"; Locale = "en-US" }
    }
    $kbKey = if ($Config.KeyboardLayout -and $kbMap.ContainsKey($Config.KeyboardLayout)) { $Config.KeyboardLayout } else { "TR-Q" }
    $kbInfo = $kbMap[$kbKey]
    $tzVal = if ($Config.TimeZone) { [string]$Config.TimeZone } else { "Turkey Standard Time" }

    $askLocale = [bool]$Config.AskLocaleInOobe
    $askUser   = [bool]$Config.AskUserInOobe
    $skipMsa   = [bool]$Config.SkipMsaAndPrivacy
    $bypassHw  = [bool]$Config.BypassHwChecks
    $noBitLck  = [bool]$Config.DisableBitLocker
    $hasFirstLogon = [bool]($Config.PostCompactOS -or $Config.PostReservedStorageOff -or $Config.PostHibernationOff -or (@($Config.WingetApps).Count -gt 0))

    $rawUser = ($Config.LocalUserName -replace '[\\/\[\]:;\|=,\+\*\?<>"@]', '').Trim()
    if ([string]::IsNullOrWhiteSpace($rawUser)) { $rawUser = "Kullanici" }
    if ($rawUser.Length -gt 20) { $rawUser = $rawUser.Substring(0, 20) }
    $safeUser = [System.Security.SecurityElement]::Escape($rawUser)

    $rawPc = ($Config.ComputerName -replace '[^A-Za-z0-9-]', '').Trim('-')
    if ($rawPc.Length -gt 15) { $rawPc = $rawPc.Substring(0, 15).Trim('-') }
    if ([string]::IsNullOrWhiteSpace($rawPc) -or ($rawPc -match '^\d+$')) { $rawPc = "WINLAB-PC" }
    $safePc = [System.Security.SecurityElement]::Escape($rawPc)

    $escImgLang = [System.Security.SecurityElement]::Escape($imgLang)
    $escInput   = [System.Security.SecurityElement]::Escape($kbInfo.Input)
    $escLocale  = [System.Security.SecurityElement]::Escape($kbInfo.Locale)
    $escTz      = [System.Security.SecurityElement]::Escape($tzVal)

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<?xml version="1.0" encoding="utf-8"?>')
    [void]$sb.AppendLine('<unattend xmlns="urn:schemas-microsoft-com:unattend" xmlns:wcm="http://schemas.microsoft.com/WMIConfig/2002/State">')

    # --- PASS 1: windowsPE ---
    [void]$sb.AppendLine('  <settings pass="windowsPE">')
    if (-not $askLocale) {
        [void]$sb.AppendLine("    <component name=`"Microsoft-Windows-International-Core-WinPE`" processorArchitecture=`"$arch`" publicKeyToken=`"31bf3856ad364e35`" language=`"neutral`" versionScope=`"nonSxS`">")
        [void]$sb.AppendLine('      <SetupUILanguage>')
        [void]$sb.AppendLine("        <UILanguage>$escImgLang</UILanguage>")
        [void]$sb.AppendLine('      </SetupUILanguage>')
        [void]$sb.AppendLine("      <InputLocale>$escInput</InputLocale>")
        [void]$sb.AppendLine("      <SystemLocale>$escLocale</SystemLocale>")
        [void]$sb.AppendLine("      <UILanguage>$escImgLang</UILanguage>")
        [void]$sb.AppendLine("      <UserLocale>$escLocale</UserLocale>")
        [void]$sb.AppendLine('    </component>')
    }

    [void]$sb.AppendLine("    <component name=`"Microsoft-Windows-Setup`" processorArchitecture=`"$arch`" publicKeyToken=`"31bf3856ad364e35`" language=`"neutral`" versionScope=`"nonSxS`">")
    [void]$sb.AppendLine('      <UserData>')
    [void]$sb.AppendLine('        <AcceptEula>true</AcceptEula>')
    [void]$sb.AppendLine('      </UserData>')
    if ($bypassHw) {
        [void]$sb.AppendLine('      <RunSynchronous>')
        $labCmds = @(
            'reg add "HKLM\SYSTEM\Setup\LabConfig" /v BypassTPMCheck /t REG_DWORD /d 1 /f',
            'reg add "HKLM\SYSTEM\Setup\LabConfig" /v BypassSecureBootCheck /t REG_DWORD /d 1 /f',
            'reg add "HKLM\SYSTEM\Setup\LabConfig" /v BypassRAMCheck /t REG_DWORD /d 1 /f',
            'reg add "HKLM\SYSTEM\Setup\LabConfig" /v BypassCPUCheck /t REG_DWORD /d 1 /f',
            'reg add "HKLM\SYSTEM\Setup\LabConfig" /v BypassStorageCheck /t REG_DWORD /d 1 /f'
        )
        for ($i = 0; $i -lt $labCmds.Count; $i++) {
            $ord = $i + 1
            $cEsc = [System.Security.SecurityElement]::Escape($labCmds[$i])
            [void]$sb.AppendLine('        <RunSynchronousCommand wcm:action="add">')
            [void]$sb.AppendLine("          <Order>$ord</Order>")
            [void]$sb.AppendLine("          <Path>$cEsc</Path>")
            [void]$sb.AppendLine('        </RunSynchronousCommand>')
        }
        [void]$sb.AppendLine('      </RunSynchronous>')
    }
    [void]$sb.AppendLine('    </component>')
    [void]$sb.AppendLine('  </settings>')

    # --- PASS 4: specialize ---
    [void]$sb.AppendLine('  <settings pass="specialize">')
    if ((-not $askUser) -or (-not $askLocale)) {
        [void]$sb.AppendLine("    <component name=`"Microsoft-Windows-Shell-Setup`" processorArchitecture=`"$arch`" publicKeyToken=`"31bf3856ad364e35`" language=`"neutral`" versionScope=`"nonSxS`">")
        if (-not $askUser)   { [void]$sb.AppendLine("      <ComputerName>$safePc</ComputerName>") }
        if (-not $askLocale) { [void]$sb.AppendLine("      <TimeZone>$escTz</TimeZone>") }
        [void]$sb.AppendLine('    </component>')
    }

    $specCmds = New-Object System.Collections.ArrayList
    if ($skipMsa -or $askUser) {
        [void]$specCmds.Add('reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\OOBE" /v BypassNRO /t REG_DWORD /d 1 /f')
    }
    if ($noBitLck) {
        [void]$specCmds.Add('reg add "HKLM\SYSTEM\CurrentControlSet\Control\BitLocker" /v PreventDeviceEncryption /t REG_DWORD /d 1 /f')
    }
    if ($specCmds.Count -gt 0) {
        [void]$sb.AppendLine("    <component name=`"Microsoft-Windows-Deployment`" processorArchitecture=`"$arch`" publicKeyToken=`"31bf3856ad364e35`" language=`"neutral`" versionScope=`"nonSxS`">")
        [void]$sb.AppendLine('      <RunSynchronous>')
        for ($i = 0; $i -lt $specCmds.Count; $i++) {
            $ord = $i + 1
            $cEsc = [System.Security.SecurityElement]::Escape($specCmds[$i])
            [void]$sb.AppendLine('        <RunSynchronousCommand wcm:action="add">')
            [void]$sb.AppendLine("          <Order>$ord</Order>")
            [void]$sb.AppendLine("          <Path>$cEsc</Path>")
            [void]$sb.AppendLine('        </RunSynchronousCommand>')
        }
        [void]$sb.AppendLine('      </RunSynchronous>')
        [void]$sb.AppendLine('    </component>')
    }
    [void]$sb.AppendLine('  </settings>')

    # --- PASS 7: oobeSystem ---
    [void]$sb.AppendLine('  <settings pass="oobeSystem">')
    if (-not $askLocale) {
        [void]$sb.AppendLine("    <component name=`"Microsoft-Windows-International-Core`" processorArchitecture=`"$arch`" publicKeyToken=`"31bf3856ad364e35`" language=`"neutral`" versionScope=`"nonSxS`">")
        [void]$sb.AppendLine("      <InputLocale>$escInput</InputLocale>")
        [void]$sb.AppendLine("      <SystemLocale>$escLocale</SystemLocale>")
        [void]$sb.AppendLine("      <UILanguage>$escImgLang</UILanguage>")
        [void]$sb.AppendLine("      <UserLocale>$escLocale</UserLocale>")
        [void]$sb.AppendLine('    </component>')
    }

    [void]$sb.AppendLine("    <component name=`"Microsoft-Windows-Shell-Setup`" processorArchitecture=`"$arch`" publicKeyToken=`"31bf3856ad364e35`" language=`"neutral`" versionScope=`"nonSxS`">")
    [void]$sb.AppendLine('      <OOBE>')
    if ($skipMsa -or (-not $askUser)) {
        [void]$sb.AppendLine('        <HideEULAPage>true</HideEULAPage>')
        [void]$sb.AppendLine('        <HideOEMRegistrationScreen>true</HideOEMRegistrationScreen>')
        [void]$sb.AppendLine('        <HideOnlineAccountScreens>true</HideOnlineAccountScreens>')
        [void]$sb.AppendLine('        <HideWirelessSetupInOOBE>true</HideWirelessSetupInOOBE>')
        [void]$sb.AppendLine('        <ProtectYourPC>3</ProtectYourPC>')
    }
    if (-not $askUser) {
        [void]$sb.AppendLine('        <HideLocalAccountScreen>true</HideLocalAccountScreen>')
    }
    [void]$sb.AppendLine('      </OOBE>')

    if (-not $askUser) {
        [void]$sb.AppendLine('      <UserAccounts>')
        [void]$sb.AppendLine('        <LocalAccounts>')
        [void]$sb.AppendLine('          <LocalAccount wcm:action="add">')
        [void]$sb.AppendLine("            <Name>$safeUser</Name>")
        [void]$sb.AppendLine("            <DisplayName>$safeUser</DisplayName>")
        [void]$sb.AppendLine('            <Group>Administrators</Group>')
        [void]$sb.AppendLine('            <Password>')
        [void]$sb.AppendLine('              <Value></Value>')
        [void]$sb.AppendLine('              <PlainText>true</PlainText>')
        [void]$sb.AppendLine('            </Password>')
        [void]$sb.AppendLine('          </LocalAccount>')
        [void]$sb.AppendLine('        </LocalAccounts>')
        [void]$sb.AppendLine('      </UserAccounts>')
        [void]$sb.AppendLine('      <AutoLogon>')
        [void]$sb.AppendLine('        <Enabled>true</Enabled>')
        [void]$sb.AppendLine('        <LogonCount>1</LogonCount>')
        [void]$sb.AppendLine("        <Username>$safeUser</Username>")
        [void]$sb.AppendLine('        <Password>')
        [void]$sb.AppendLine('          <Value></Value>')
        [void]$sb.AppendLine('          <PlainText>true</PlainText>')
        [void]$sb.AppendLine('        </Password>')
        [void]$sb.AppendLine('      </AutoLogon>')
    }

    if ($hasFirstLogon) {
        [void]$sb.AppendLine('      <FirstLogonCommands>')
        [void]$sb.AppendLine('        <SynchronousCommand wcm:action="add">')
        [void]$sb.AppendLine('          <Order>1</Order>')
        [void]$sb.AppendLine('          <Description>WinLab Kurulum Sonrasi Yapilandirma</Description>')
        [void]$sb.AppendLine('          <CommandLine>powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Windows\Setup\Scripts\WinLabFirstLogon.ps1</CommandLine>')
        [void]$sb.AppendLine('        </SynchronousCommand>')
        [void]$sb.AppendLine('      </FirstLogonCommands>')
    }

    [void]$sb.AppendLine('    </component>')
    [void]$sb.AppendLine('  </settings>')
    [void]$sb.AppendLine('</unattend>')
    return $sb.ToString()
}

function Invoke-IsoStudioBuildPipeline {
    param(
        [Parameter(Mandatory)][hashtable]$Config,
        [Parameter(Mandatory)][hashtable]$IsoState,
        [scriptblock]$LogCallback = $null,
        [scriptblock]$ProgressCallback = $null
    )

    function _EmitLog([string]$Level, [string]$Msg) {
        if ($LogCallback) { & $LogCallback $Level $Msg }
    }
    function _EmitProg([int]$Pct, [string]$StepText) {
        if ($ProgressCallback) { & $ProgressCallback $Pct $StepText }
    }
    function _CheckCancel {
        if ($IsoState.CancelRequested) { throw "USER_CANCELLED" }
    }

    $isoPath     = $Config.SourceIsoPath
    $outIsoPath  = $Config.OutputIsoPath
    $workRoot    = $Config.WorkDir
    $selectedIdx = [int]$Config.SelectedIndex

    if (-not (Test-Path -LiteralPath $isoPath)) { throw "Kaynak ISO dosyası bulunamadı: $isoPath" }
    if ($selectedIdx -lt 1) { throw "Geçerli bir Windows sürümü (Index) seçilmedi." }

    # Disk alani on kontrolu
    $wDrive = [System.IO.Path]::GetPathRoot($workRoot)
    $oDrive = [System.IO.Path]::GetPathRoot($outIsoPath)
    $wFreeGB = [math]::Round(([System.IO.DriveInfo]::new($wDrive)).AvailableFreeSpace / 1GB, 2)
    $oFreeGB = [math]::Round(([System.IO.DriveInfo]::new($oDrive)).AvailableFreeSpace / 1GB, 2)
    if ($wDrive.Equals($oDrive, [StringComparison]::OrdinalIgnoreCase)) {
        if ($wFreeGB -lt 20) { throw "Çalışma/çıktı sürücüsünde ($wDrive) en az 20 GB boş alan gereklidir (Mevcut: $wFreeGB GB)." }
    } else {
        if ($wFreeGB -lt 16) { throw "Çalışma sürücüsünde ($wDrive) en az 16 GB boş alan gereklidir (Mevcut: $wFreeGB GB)." }
        if ($oFreeGB -lt 7)  { throw "Çıktı sürücüsünde ($oDrive) en az 7 GB boş alan gereklidir (Mevcut: $oFreeGB GB)." }
    }

    $sessionTag   = "iso_" + (Get-Date -Format "yyyyMMdd_HHmmss")
    $sessionDir   = Join-Path $workRoot $sessionTag
    $isoDir       = Join-Path $sessionDir "iso_root"
    $mountDir     = Join-Path $sessionDir "mount_install"
    $bootMountDir = Join-Path $sessionDir "mount_boot"
    $drvDir       = Join-Path $sessionDir "drivers"
    $workWim      = Join-Path $sessionDir "work_install.wim"

    $isoMounted     = $false
    $installMounted = $false
    $bootMounted    = $false
    $loadedHives    = New-Object System.Collections.ArrayList
    $isoCreated     = $false
    $keepIsoDir     = $false

    try {
        foreach ($d in @($sessionDir, $isoDir, $mountDir, $bootMountDir)) {
            if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
        }
        $IsoState.MountDir = $mountDir

        # ADIM 1: ISO bagla & staging kopyala
        _EmitProg 5 "Adım 1/8 — Kaynak ISO bağlanıyor ve dosyalar hazırlanıyor..."
        _EmitLog "INFO" "Kaynak ISO bağlanıyor: $isoPath"
        $null = Mount-DiskImage -ImagePath $isoPath -PassThru -ErrorAction Stop
        $isoMounted = $true

        $driveRoot = $null
        for ($i = 0; $i -lt 20; $i++) {
            $vol = Get-DiskImage -ImagePath $isoPath -ErrorAction SilentlyContinue | Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter } | Select-Object -First 1
            if ($vol -and $vol.DriveLetter) { $driveRoot = "$($vol.DriveLetter):"; break }
            Start-Sleep -Milliseconds 250
        }
        if (-not $driveRoot) { throw "ISO bağlandı ancak 5 sn içinde sürücü harfi atanamadı." }

        $sourceRoot = $null; $installImg = $null
        $probeList = @(
            @{ Root = $driveRoot;          Img = "$driveRoot\sources\install.wim" },
            @{ Root = $driveRoot;          Img = "$driveRoot\sources\install.esd" },
            @{ Root = "$driveRoot\x64";    Img = "$driveRoot\x64\sources\install.wim" },
            @{ Root = "$driveRoot\x64";    Img = "$driveRoot\x64\sources\install.esd" }
        )
        foreach ($pr in $probeList) {
            if (Test-Path -LiteralPath $pr.Img) { $sourceRoot = $pr.Root; $installImg = $pr.Img; break }
        }
        if (-not $installImg) { throw "ISO içinde sources\install.wim veya sources\install.esd bulunamadı." }
        _EmitLog "OK" "İmaj kaynağı bulundu: $installImg"

        _CheckCancel
        _EmitProg 12 "Adım 2/8 — ISO dosyaları çalışma alanına kopyalanıyor..."
        $null = Invoke-IsoExternalProcess -FilePath "robocopy.exe" -Arguments "`"$sourceRoot`" `"$isoDir`" /E /XF install.wim install.esd /R:2 /W:1 /NFL /NDL /NP" -IsoState $IsoState -SuccessExitCodes @(0,1,2,3,4,5,6,7)
        & attrib.exe -R "$isoDir\*.*" /S /D 2>&1 | Out-Null

        # ADIM 2: Tek indeksi calisma WIM'ine cikar (ESD veya WIM)
        _CheckCancel
        _EmitProg 20 "Adım 3/8 — Seçili sürüm (Index $selectedIdx) çalışma WIM'ine çıkarılıyor..."
        _EmitLog "INFO" "Index $selectedIdx çıkarılıyor -> $workWim"
        $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Export-Image /SourceImageFile:`"$installImg`" /SourceIndex:$selectedIdx /DestinationImageFile:`"$workWim`" /Compress:fast /CheckIntegrity" -IsoState $IsoState -OnOutputLine {
            param($ln)
            if ($ln -match '(\d{1,3})\.\d%') {
                $p = 20 + [int]([double]$Matches[1] * 0.12)
                _EmitProg $p "Adım 3/8 — Sürüm çıkarılıyor ($($Matches[1])%)..."
            }
        }

        # Kaynak ISO'yu artik serbest birakabiliriz
        Dismount-DiskImage -ImagePath $isoPath -ErrorAction SilentlyContinue | Out-Null
        $isoMounted = $false

        # ADIM 3: Calisma WIM'ini bagla
        _CheckCancel
        _EmitProg 34 "Adım 4/8 — İmaj bağlanıyor (DISM Mount)..."
        $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Mount-Image /ImageFile:`"$workWim`" /Index:1 /MountDir:`"$mountDir`"" -IsoState $IsoState
        $installMounted = $true
        $IsoState.IsMounted = $true
        _EmitLog "OK" "İmaj bağlandı: $mountDir"

        # ADIM 4: Cevrimdisi Temizlik (Cekirdek WU / Defender / .NET / WebView2 HER ZAMAN KORUNUR)
        _CheckCancel
        _EmitProg 42 "Adım 5/8 — Seçili bileşenler ve AppX paketleri çevrimdışı temizleniyor..."

        $coreProtectedAppx = '(?i)^(Microsoft\.(VCLibs|NET\.|UI\.Xaml|DirectX|EdgeWebView|WebView2|Win32WebViewHost|WindowsTerminal|WindowsCalculator|WindowsNotepad|Windows\.Photos|Paint|ScreenSketch|SecHealthUI|Windows\.SecHealthUI|Windows\.ShellExperienceHost|Windows\.StartMenuExperienceHost|Windows\.Search|Windows\.CloudExperienceHost|Windows\.OOBENetwork|AccountsControl|AsyncTextService|BioEnrollment|CredDialogHost|ECApp|LockApp|HEIFImageExtension|VP9VideoExtensions|WebMediaExtensions|WebpImageExtension|AV1VideoExtension|RawImageExtension|MPEG2VideoExtension|HEVCVideoExtension|Services\.Store\.Engagement)|MicrosoftWindows\.(Client\.CBS|Client\.Core|UndockedDevKit)|Windows\.(CBSPreview|PrintDialog|ImmersiveControlPanel))'
        $bloatAppxPattern  = '(?i)(BingNews|BingWeather|BingSearch|BingFinance|BingSports|BingTranslator|Clipchamp|Cortana|Copilot|Microsoft\.549981C3F5F10|FeedbackHub|GetHelp|Getstarted|MicrosoftSolitaireCollection|People|MixedReality|SkypeApp|MSTeams|Teams|Todos|YourPhone|ZuneMusic|ZuneVideo|QuickAssist|DevHome|OutlookForWindows|PowerAutomateDesktop|Office\.OneNote|MicrosoftOfficeHub|Microsoft3DViewer|Print3D|Messaging|OneConnect|Wallet|WindowsMaps|WindowsSoundRecorder|WindowsAlarms|WindowsCommunicationsApps|LinkedInforWindows|SpotifyAB|Disney|TikTok|Instagram|Facebook|PrimeVideo|Netflix|MicrosoftCorporationII\.QuickAssist|MicrosoftCorporationII\.MicrosoftFamily)'
        $storeXboxPattern  = '(?i)(Microsoft\.WindowsStore|Microsoft\.StorePurchaseApp|Microsoft\.XboxIdentityProvider|Microsoft\.GamingApp|Microsoft\.XboxGamingOverlay|Microsoft\.XboxGameOverlay|Microsoft\.XboxSpeechToTextOverlay|Microsoft\.Xbox\.TCUI)'
        $needWinget        = (@($Config.WingetApps).Count -gt 0)

        if ($Config.CleanAppx -or $Config.CleanStoreXbox) {
            _EmitLog "INFO" "Provisioned AppX paketleri taranıyor..."
            $pkgs = @(Get-AppxProvisionedPackage -Path $mountDir -ErrorAction SilentlyContinue)
            $rmAppx = 0
            foreach ($p in $pkgs) {
                _CheckCancel
                if ($p.DisplayName -match $coreProtectedAppx) { continue }
                if ($needWinget -and ($p.DisplayName -match 'DesktopAppInstaller')) { continue }
                $hit = $false
                if ($Config.CleanAppx -and ($p.DisplayName -match $bloatAppxPattern)) { $hit = $true }
                if ($Config.CleanStoreXbox -and (($p.DisplayName -match $storeXboxPattern) -or ((-not $needWinget) -and ($p.DisplayName -match 'DesktopAppInstaller')))) { $hit = $true }
                if ($hit) {
                    try {
                        Remove-AppxProvisionedPackage -Path $mountDir -PackageName $p.PackageName -ErrorAction Stop | Out-Null
                        $rmAppx++
                        _EmitLog "OK" "AppX kaldırıldı: $($p.DisplayName)"
                    } catch {
                        _EmitLog "WARN" "AppX atlandı ($($p.DisplayName)): $($_.Exception.Message)"
                    }
                }
            }
            _EmitLog "INFO" "Toplam $rmAppx Provisioned AppX paketi kaldırıldı."
        }

        if ($Config.CleanCapabilities -or $Config.CleanLangExtras -or $Config.CleanHelloFace) {
            _EmitLog "INFO" "Windows Yetenekleri (Capabilities) taranıyor (Language.Basic & Fonts korunur)..."
            $caps = @(Get-WindowsCapability -Path $mountDir -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Installed' })
            $rmCap = 0
            foreach ($c in $caps) {
                _CheckCancel
                if ($c.Name -match '(?i)^Language\.(Basic|Fonts)') { continue }
                $hit = $false
                if ($Config.CleanCapabilities -and ($c.Name -match '(?i)^(Browser\.InternetExplorer|App\.StepsRecorder|Microsoft\.Windows\.WordPad|MathRecognizer|Print\.Fax\.Scan|App\.Support\.QuickAssist)~~~~')) { $hit = $true }
                if ($Config.CleanLangExtras   -and ($c.Name -match '(?i)^Language\.(Handwriting|OCR|Speech|TextToSpeech)~')) { $hit = $true }
                if ($Config.CleanHelloFace    -and ($c.Name -match '(?i)^Hello\.Face\.')) { $hit = $true }
                if ($hit) {
                    try {
                        Remove-WindowsCapability -Path $mountDir -Name $c.Name -ErrorAction Stop | Out-Null
                        $rmCap++
                        _EmitLog "OK" "Yetenek kaldırıldı: $($c.Name)"
                    } catch {
                        _EmitLog "WARN" "Yetenek atlandı ($($c.Name)): $($_.Exception.Message)"
                    }
                }
            }
            _EmitLog "INFO" "Toplam $rmCap Windows Yeteneği kaldırıldı."
        }

        if ($Config.CleanCapabilities -or $Config.CleanLegacyDrivers -or $Config.CleanAiOneDrive) {
            $featsToDisable = New-Object System.Collections.ArrayList
            if ($Config.CleanCapabilities -or $Config.CleanLegacyDrivers) {
                foreach ($f in @('WorkFolders-Client','Printing-XPSServices-Features','FaxServicesClientPackage','SMB1Protocol','Internet-Explorer-Optional-amd64')) {
                    if ($featsToDisable -notcontains $f) { [void]$featsToDisable.Add($f) }
                }
            }
            if ($Config.CleanAiOneDrive) {
                if ($featsToDisable -notcontains 'Recall') { [void]$featsToDisable.Add('Recall') }
            }
            $enabledFeats = @(Get-WindowsOptionalFeature -Path $mountDir -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Enabled' } | Select-Object -ExpandProperty FeatureName)
            foreach ($fn in $featsToDisable) {
                _CheckCancel
                if ($enabledFeats -contains $fn) {
                    try {
                        Disable-WindowsOptionalFeature -Path $mountDir -FeatureName $fn -NoRestart -ErrorAction Stop | Out-Null
                        _EmitLog "OK" "İsteğe bağlı özellik kapatıldı: $fn"
                    } catch {
                        _EmitLog "WARN" "Özellik kapatılamadı ($fn): $($_.Exception.Message)"
                    }
                }
            }
        }

        if ($Config.CleanLegacyDrivers) {
            _EmitLog "INFO" "Gömülü 3. parti eski yazıcı/modem sürücüleri denetleniyor (çekirdek DriverStore & Print-to-PDF korunur)..."
            try {
                $oemDrvs = @(Get-WindowsDriver -Path $mountDir -ErrorAction SilentlyContinue | Where-Object {
                    ($_.Inbox -eq $false) -and ($_.ClassName -in @('Printer', 'Modem')) -and ($_.OriginalFileName -notmatch 'prnms009|PrintToPDF')
                })
                foreach ($od in $oemDrvs) {
                    _CheckCancel
                    try {
                        Remove-WindowsDriver -Path $mountDir -Driver $od.Driver -ErrorAction Stop | Out-Null
                        _EmitLog "OK" "3. parti eski sürücü kaldırıldı: $($od.Driver) ($($od.ClassName))"
                    } catch {
                        _EmitLog "WARN" "Sürücü atlandı ($($od.Driver)): $($_.Exception.Message)"
                    }
                }
            } catch {}
        }

        if ($Config.CleanAiOneDrive) {
            _EmitLog "INFO" "OneDrive yükleyicisi ve ekstra 4K duvar kağıtları temizleniyor..."
            foreach ($odExe in @("$mountDir\Windows\SysWOW64\OneDriveSetup.exe", "$mountDir\Windows\System32\OneDriveSetup.exe")) {
                if (Test-Path -LiteralPath $odExe) {
                    try { Remove-OfflineProtectedPath -TargetPath $odExe; _EmitLog "OK" "Silindi: $odExe" }
                    catch { _EmitLog "WARN" "$($_.Exception.Message)" }
                }
            }
            $wp4k = "$mountDir\Windows\Web\4K\Wallpapers"
            if (Test-Path -LiteralPath $wp4k) {
                Get-ChildItem -LiteralPath $wp4k -Force -ErrorAction SilentlyContinue | ForEach-Object {
                    try { Remove-OfflineProtectedPath -TargetPath $_.FullName } catch {}
                }
            }
            $wpScreen = "$mountDir\Windows\Web\Screen"
            if (Test-Path -LiteralPath $wpScreen) {
                Get-ChildItem -LiteralPath $wpScreen -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'img100.jpg' } | ForEach-Object {
                    try { Remove-OfflineProtectedPath -TargetPath $_.FullName } catch {}
                }
            }
        }

        if ($Config.CleanEdge) {
            _EmitLog "INFO" "Microsoft Edge ana tarayıcısı kaldırılıyor (EdgeWebView / WebView2 korunur)..."
            $edgeTargets = @(
                "$mountDir\Program Files (x86)\Microsoft\Edge",
                "$mountDir\Program Files (x86)\Microsoft\EdgeCore",
                "$mountDir\Program Files (x86)\Microsoft\EdgeUpdate",
                "$mountDir\Users\Public\Desktop\Microsoft Edge.lnk",
                "$mountDir\ProgramData\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk"
            )
            foreach ($et in $edgeTargets) {
                if (Test-Path -LiteralPath $et) {
                    try { Remove-OfflineProtectedPath -TargetPath $et; _EmitLog "OK" "Kaldırıldı: $et" }
                    catch { _EmitLog "WARN" "$($_.Exception.Message)" }
                }
            }
        }

        if ($Config.CleanWinRE) {
            $winrePath = "$mountDir\Windows\System32\Recovery\Winre.wim"
            if (Test-Path -LiteralPath $winrePath) {
                _EmitLog "WARN" "Winre.wim kaldırılıyor (~500 MB kazanç)..."
                try { Remove-OfflineProtectedPath -TargetPath $winrePath; _EmitLog "OK" "Winre.wim kaldırıldı." }
                catch { _EmitLog "WARN" "$($_.Exception.Message)" }
            }
        }

        # Cevrimdisi Kayit Defteri Hive Islemleri (reg.exe load / add / unload)
        _CheckCancel
        _EmitProg 56 "Adım 5/8 — Çevrimdışı Kayıt Defteri (SOFTWARE/SYSTEM/NTUSER) güncelleniyor..."
        $swHive  = "$mountDir\Windows\System32\config\SOFTWARE"
        $sysHive = "$mountDir\Windows\System32\config\SYSTEM"
        $usrHive = "$mountDir\Users\Default\NTUSER.DAT"

        if (Test-Path -LiteralPath $swHive) {
            & reg.exe load "HKLM\MiniDebloat_SOFTWARE" "$swHive" 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                [void]$loadedHives.Add("HKLM\MiniDebloat_SOFTWARE")
                if ($Config.SkipMsaAndPrivacy -or $Config.AskUserInOobe) {
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Microsoft\Windows\CurrentVersion\OOBE" /v BypassNRO /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                }
                if ($Config.CleanAppx -or $Config.SkipMsaAndPrivacy) {
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v DisableWindowsConsumerFeatures /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f 2>&1 | Out-Null
                }
                if ($Config.CleanAiOneDrive) {
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v DisableAIDataAnalysis /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v AllowRecallEnablement /t REG_DWORD /d 0 /f 2>&1 | Out-Null
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v DisableFileSyncNGSC /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                }
                if ($Config.CleanEdge) {
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Microsoft\EdgeUpdate" /v DoNotUpdateToEdgeWithChromium /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "Install{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}" /t REG_DWORD /d 0 /f 2>&1 | Out-Null
                    & reg.exe add "HKLM\MiniDebloat_SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "Update{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}" /t REG_DWORD /d 0 /f 2>&1 | Out-Null
                }
            }
        }

        if (Test-Path -LiteralPath $sysHive) {
            & reg.exe load "HKLM\MiniDebloat_SYSTEM" "$sysHive" 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                [void]$loadedHives.Add("HKLM\MiniDebloat_SYSTEM")
                if ($Config.DisableBitLocker) {
                    & reg.exe add "HKLM\MiniDebloat_SYSTEM\ControlSet001\Control\BitLocker" /v PreventDeviceEncryption /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                }
                if ($Config.CleanLegacyDrivers) {
                    & reg.exe add "HKLM\MiniDebloat_SYSTEM\ControlSet001\Services\Fax" /v Start /t REG_DWORD /d 4 /f 2>&1 | Out-Null
                }
            }
        }

        if (Test-Path -LiteralPath $usrHive) {
            & reg.exe load "HKLM\MiniDebloat_NTUSER" "$usrHive" 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                [void]$loadedHives.Add("HKLM\MiniDebloat_NTUSER")
                if ($Config.CleanAiOneDrive) {
                    & reg.exe delete "HKLM\MiniDebloat_NTUSER\Software\Microsoft\Windows\CurrentVersion\Run" /v OneDriveSetup /f 2>&1 | Out-Null
                    & reg.exe add "HKLM\MiniDebloat_NTUSER\Software\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                    & reg.exe add "HKLM\MiniDebloat_NTUSER\Software\Microsoft\Windows\WindowsAI" /v DisableAIDataAnalysis /t REG_DWORD /d 1 /f 2>&1 | Out-Null
                }
                if ($Config.CleanAppx -or $Config.SkipMsaAndPrivacy) {
                    & reg.exe add "HKLM\MiniDebloat_NTUSER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SilentInstalledAppsEnabled /t REG_DWORD /d 0 /f 2>&1 | Out-Null
                }
            }
        }

        # Hive'lari DISM WinSxS / Unmount oncesinde derhal indir
        foreach ($hk in @($loadedHives.ToArray())) {
            $unloaded = Dismount-OfflineRegistryHive -HiveKey $hk
            if ($unloaded) { [void]$loadedHives.Remove($hk) }
            else { _EmitLog "WARN" "Hive hemen indirilemedi ($hk); finally bloğunda tekrar denenecek." }
        }

        # ADIM 5: Surucu Enjeksiyonu (install.wim + boot.wim Index 2)
        if ($Config.DriverMode -in @("NetStorage", "AllThirdParty")) {
            _CheckCancel
            _EmitProg 62 "Adım 6/8 — Mevcut PC sürücüleri dışa aktarılıyor ve imaja gömülüyor..."
            $drvAllDir  = Join-Path $drvDir "all"
            $drvSelDir  = Join-Path $drvDir "selected"
            $drvStorDir = Join-Path $drvDir "storage_boot"
            foreach ($dd in @($drvAllDir, $drvSelDir, $drvStorDir)) { New-Item -ItemType Directory -Path $dd -Force | Out-Null }

            _EmitLog "INFO" "Mevcut PC 3. parti sürücüleri Export-WindowsDriver ile dışa aktarılıyor..."
            try {
                $exported = @(Export-WindowsDriver -Online -Destination $drvAllDir -ErrorAction Stop)
                _EmitLog "OK" "$($exported.Count) adet 3. parti sürücü paketi dışa aktarıldı."

                # Depolama (NVMe/VMD/RAID) alt kumesini boot.wim Index 2 icin her zaman ayir
                $allMeta = @(Get-WindowsDriver -Online -ErrorAction SilentlyContinue)
                $storInfs = @($allMeta | Where-Object { $_.ClassName -in @('SCSIAdapter', 'HDC') } | ForEach-Object { [System.IO.Path]::GetFileName($_.OriginalFileName) })
                $netStorInfs = @($allMeta | Where-Object { $_.ClassName -in @('Net', 'SCSIAdapter', 'HDC') } | ForEach-Object { [System.IO.Path]::GetFileName($_.OriginalFileName) })

                foreach ($sub in @(Get-ChildItem -LiteralPath $drvAllDir -Directory -ErrorAction SilentlyContinue)) {
                    $infs = @(Get-ChildItem -LiteralPath $sub.FullName -Filter "*.inf" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
                    if ($infs | Where-Object { $storInfs -contains $_ }) {
                        Copy-Item -LiteralPath $sub.FullName -Destination (Join-Path $drvStorDir $sub.Name) -Recurse -Force -ErrorAction SilentlyContinue
                    }
                    if ($Config.DriverMode -eq "NetStorage" -and ($infs | Where-Object { $netStorInfs -contains $_ })) {
                        Copy-Item -LiteralPath $sub.FullName -Destination (Join-Path $drvSelDir $sub.Name) -Recurse -Force -ErrorAction SilentlyContinue
                    }
                }

                $targetDrvFolder = if ($Config.DriverMode -eq "AllThirdParty") { $drvAllDir } else { $drvSelDir }
                if ((Get-ChildItem -LiteralPath $targetDrvFolder -Filter "*.inf" -Recurse -ErrorAction SilentlyContinue).Count -gt 0) {
                    _EmitLog "INFO" "Sürücüler install.wim içine gömülüyor ($($Config.DriverMode))..."
                    $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Image:`"$mountDir`" /Add-Driver /Driver:`"$targetDrvFolder`" /Recurse /ForceUnsigned" -IsoState $IsoState -SuccessExitCodes @(0, 2, 50)
                    _EmitLog "OK" "Sürücüler install.wim imajına eklendi."
                } else {
                    _EmitLog "INFO" "Seçilen sınıfta gömülecek 3. parti sürücü bulunamadı."
                }

                # boot.wim Index 2 (Windows Setup) icine NVMe / Intel VMD suruculeri
                $bootWim = Join-Path $isoDir "sources\boot.wim"
                if ((Test-Path -LiteralPath $bootWim) -and ((Get-ChildItem -LiteralPath $drvStorDir -Filter "*.inf" -Recurse -ErrorAction SilentlyContinue).Count -gt 0)) {
                    $hasIdx2 = Get-WindowsImage -ImagePath $bootWim -ErrorAction SilentlyContinue | Where-Object { $_.ImageIndex -eq 2 }
                    if ($hasIdx2) {
                        _EmitLog "INFO" "NVMe / Intel VMD depolama sürücüleri boot.wim (Index 2) içine gömülüyor..."
                        $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Mount-Image /ImageFile:`"$bootWim`" /Index:2 /MountDir:`"$bootMountDir`"" -IsoState $IsoState
                        $bootMounted = $true
                        $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Image:`"$bootMountDir`" /Add-Driver /Driver:`"$drvStorDir`" /Recurse /ForceUnsigned" -IsoState $IsoState -SuccessExitCodes @(0, 2, 50)
                        $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Unmount-Image /MountDir:`"$bootMountDir`" /Commit" -IsoState $IsoState
                        $bootMounted = $false
                        _EmitLog "OK" "boot.wim (Index 2) depolama sürücüleri güncellendi."
                    }
                }
            } catch {
                _EmitLog "WARN" "Sürücü enjeksiyonu atlandı/kısmi: $($_.Exception.Message)"
            }
        }

        # ADIM 6: WinSxS Temizligi (tum kaldirma/eklemelerden SONRA)
        if ($Config.CleanWinSxS) {
            _CheckCancel
            _EmitProg 70 "Adım 6/8 — WinSxS bileşen deposu temizleniyor (StartComponentCleanup /ResetBase)..."
            _EmitLog "INFO" "DISM WinSxS /StartComponentCleanup /ResetBase başlatılıyor..."
            try {
                $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Image:`"$mountDir`" /Cleanup-Image /StartComponentCleanup /ResetBase" -IsoState $IsoState
                _EmitLog "OK" "WinSxS /ResetBase tamamlandı."
            } catch {
                if ($_.Exception.Message -eq "USER_CANCELLED") { throw }
                _EmitLog "WARN" "/ResetBase uyarısı ($($_.Exception.Message)); standart /StartComponentCleanup deneniyor..."
                try {
                    $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Image:`"$mountDir`" /Cleanup-Image /StartComponentCleanup" -IsoState $IsoState
                    _EmitLog "OK" "Standart WinSxS temizliği tamamlandı."
                } catch {
                    if ($_.Exception.Message -eq "USER_CANCELLED") { throw }
                    _EmitLog "WARN" "WinSxS temizliği atlandı: $($_.Exception.Message)"
                }
            }
        }

        # ADIM 7: Commit + Final Export (ESD veya WIM)
        _CheckCancel
        _EmitProg 76 "Adım 7/8 — Değişiklikler kaydediliyor (DISM Unmount /Commit)..."
        $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Unmount-Image /MountDir:`"$mountDir`" /Commit" -IsoState $IsoState
        $installMounted = $false
        $IsoState.IsMounted = $false
        _EmitLog "OK" "İmaj değişiklikleri başarıyla kaydedildi."

        _CheckCancel
        $useEsd = ($Config.CompressionMode -eq "ESD")
        $finalImgName = if ($useEsd) { "install.esd" } else { "install.wim" }
        $compressArg  = if ($useEsd) { "recovery" } else { "max" }
        $finalImgPath = Join-Path $isoDir "sources\$finalImgName"
        _EmitProg 82 "Adım 7/8 — Final $finalImgName sıkıştırılıyor (/Compress:$compressArg)..."
        _EmitLog "INFO" "Final imaj dışa aktarılıyor: $finalImgPath (/Compress:$compressArg)"
        $null = Invoke-IsoExternalProcess -FilePath "dism.exe" -Arguments "/Export-Image /SourceImageFile:`"$workWim`" /SourceIndex:1 /DestinationImageFile:`"$finalImgPath`" /Compress:$compressArg /CheckIntegrity" -IsoState $IsoState -OnOutputLine {
            param($ln)
            if ($ln -match '(\d{1,3})\.\d%') {
                $p = 82 + [int]([double]$Matches[1] * 0.10)
                _EmitProg $p "Adım 7/8 — Final $finalImgName sıkıştırılıyor ($($Matches[1])%)..."
            }
        }
        $finalImgGb = [math]::Round((Get-Item -LiteralPath $finalImgPath).Length / 1GB, 2)
        _EmitLog "OK" "Final $finalImgName oluşturuldu ($finalImgGb GB)."

        # ADIM 8: autounattend.xml + $OEM$ (Masaustu araci & FirstLogon) + oscdimg ISO
        _CheckCancel
        _EmitProg 93 "Adım 8/8 — autounattend.xml, `$OEM`$ araçları ve önyüklenebilir ISO hazırlanıyor..."

        if ($Config.WriteAutounattend) {
            $xmlText = Build-IsoAutounattendXml -Config $Config
            $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
            [System.IO.File]::WriteAllText((Join-Path $isoDir "autounattend.xml"), $xmlText, $utf8NoBom)
            _EmitLog "OK" "autounattend.xml ISO köküne yazıldı."
        }

        $hasFirstLogon = [bool]($Config.PostCompactOS -or $Config.PostReservedStorageOff -or $Config.PostHibernationOff -or (@($Config.WingetApps).Count -gt 0))
        if ($hasFirstLogon) {
            $scriptsDir = Join-Path $isoDir 'sources\$OEM$\$$\Setup\Scripts'
            if (-not (Test-Path -LiteralPath $scriptsDir)) { New-Item -ItemType Directory -Path $scriptsDir -Force | Out-Null }
            $flScript = Build-IsoFirstLogonScript -Config $Config
            [System.IO.File]::WriteAllText((Join-Path $scriptsDir "WinLabFirstLogon.ps1"), $flScript, (New-Object System.Text.UTF8Encoding($true)))
            _EmitLog "OK" "FirstLogon kurulum sonrası betiği `$OEM$` içine eklendi."
        }

        if ($Config.EmbedMiniDebloatDesktop) {
            $deskDir = Join-Path $isoDir 'sources\$OEM$\$1\Users\Public\Desktop\WinLab'
            if (-not (Test-Path -LiteralPath $deskDir)) { New-Item -ItemType Directory -Path $deskDir -Force | Out-Null }
            $srcPs1Candidates = @(
                $Config.CompiledScriptPath,
                (Join-Path $Config.ScriptRoot "winlab.ps1"),
                (Join-Path $Config.ScriptRoot "dist\winlab.ps1")
            )
            try {
                $par = Split-Path -LiteralPath $Config.ScriptRoot -Parent
                if ($par) { $srcPs1Candidates += (Join-Path $par "dist\winlab.ps1") }
            } catch {}
            $srcPs1 = $srcPs1Candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
            if ($srcPs1) {
                Copy-Item -LiteralPath $srcPs1 -Destination (Join-Path $deskDir "winlab.ps1") -Force
                $batBody = "@echo off`r`nchcp 65001 >nul`r`npowershell.exe -NoProfile -ExecutionPolicy Bypass -Command `"Start-Process powershell.exe -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-File', ([char]34 + '%~dp0winlab.ps1' + [char]34)) -Verb RunAs`"`r`n"
                [System.IO.File]::WriteAllText((Join-Path $deskDir "WinLab.bat"), $batBody, [System.Text.Encoding]::ASCII)
                _EmitLog "OK" "WinLab yeni Windows Masaüstüne (`$OEM$`) gömüldü."
            } else {
                _EmitLog "WARN" "Derlenmiş winlab.ps1 bulunamadığı için Masaüstü kopyası atlandı."
            }
        }

        $oscdimg = Find-OscdimgPath -ScriptRoot $Config.ScriptRoot
        if ($oscdimg) {
            $outDir = Split-Path -LiteralPath $outIsoPath -Parent
            if ($outDir -and (-not (Test-Path -LiteralPath $outDir))) { [void][System.IO.Directory]::CreateDirectory($outDir) }

            $etfsBoot = Join-Path $isoDir "boot\etfsboot.com"
            $efiBoot  = Join-Path $isoDir "efi\microsoft\boot\efisys.bin"
            if (-not (Test-Path -LiteralPath $efiBoot)) {
                $efiBoot = Join-Path $isoDir "efi\microsoft\boot\efisys_noprompt.bin"
            }

            $volLabel = (($Config.VolumeLabel -replace '[^A-Za-z0-9_]', '').ToUpper())
            if ([string]::IsNullOrWhiteSpace($volLabel)) { $volLabel = "WINLAB_WIN" }
            if ($volLabel.Length -gt 32) { $volLabel = $volLabel.Substring(0, 32) }

            $oscArgs = if ((Test-Path -LiteralPath $etfsBoot) -and (Test-Path -LiteralPath $efiBoot)) {
                "-m -o -u2 -udfver102 -bootdata:2#p0,e,b`"$etfsBoot`"#pEF,e,b`"$efiBoot`" -l`"$volLabel`" `"$isoDir`" `"$outIsoPath`""
            } elseif (Test-Path -LiteralPath $efiBoot) {
                "-m -o -u2 -udfver102 -bootdata:1#pEF,e,b`"$efiBoot`" -l`"$volLabel`" `"$isoDir`" `"$outIsoPath`""
            } else {
                throw "Önyükleme dosyaları (etfsboot.com / efisys.bin) ISO ağacında bulunamadı."
            }

            _EmitLog "INFO" "oscdimg.exe ile önyüklenebilir ISO derleniyor -> $outIsoPath"
            $null = Invoke-IsoExternalProcess -FilePath $oscdimg -Arguments $oscArgs -IsoState $IsoState
            $isoCreated = $true
            $outGb = [math]::Round((Get-Item -LiteralPath $outIsoPath).Length / 1GB, 2)
            _EmitProg 100 "Tamamlandı — Önyüklenebilir ISO hazır ($outGb GB)"
            _EmitLog "OK" "Önyüklenebilir ISO başarıyla oluşturuldu: $outIsoPath ($outGb GB)"
            return [PSCustomObject]@{
                IsoCreated   = $true
                OutputPath   = $outIsoPath
                SizeGB       = $outGb
                StagingDir   = $isoDir
                FinalImgSize = $finalImgGb
            }
        } else {
            $keepIsoDir = $true
            _EmitProg 100 "Hazır ISO klasörü oluşturuldu (oscdimg.exe bulunamadı)"
            _EmitLog "WARN" "oscdimg.exe (Windows ADK) bulunamadı! Hazır ISO içeriği ve $finalImgName korundu: $isoDir"
            return [PSCustomObject]@{
                IsoCreated   = $false
                OutputPath   = $isoDir
                SizeGB       = $finalImgGb
                StagingDir   = $isoDir
                FinalImgSize = $finalImgGb
            }
        }
    }
    finally {
        # GARANTILI TEMIZLIK SIRASI: 1) reg unload -> 2) DISM Unmount /Discard -> 3) Dismount-DiskImage -> 4) Temp sil
        foreach ($hk in @($loadedHives.ToArray())) {
            try { [void](Dismount-OfflineRegistryHive -HiveKey $hk) } catch {}
        }
        $needCleanupMt = $false
        if ($bootMounted) {
            try { & dism.exe /Unmount-Image /MountDir:"$bootMountDir" /Discard 2>&1 | Out-Null } catch { $needCleanupMt = $true }
            if ($LASTEXITCODE -ne 0) { $needCleanupMt = $true }
        }
        if ($installMounted) {
            try { & dism.exe /Unmount-Image /MountDir:"$mountDir" /Discard 2>&1 | Out-Null } catch { $needCleanupMt = $true }
            if ($LASTEXITCODE -ne 0) { $needCleanupMt = $true }
            $IsoState.IsMounted = $false
        }
        if ($needCleanupMt) {
            try { & dism.exe /Cleanup-Mountpoints 2>&1 | Out-Null } catch {}
        }
        if ($isoMounted) {
            try { Dismount-DiskImage -ImagePath $isoPath -ErrorAction SilentlyContinue | Out-Null } catch {}
        }
        foreach ($tmp in @($mountDir, $bootMountDir, $drvDir, $workWim)) {
            if ($tmp -and (Test-Path -LiteralPath $tmp)) {
                try { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue } catch {}
            }
        }
        if ((-not $keepIsoDir) -and (-not ($isoCreated -and $Config.KeepStagingFolder))) {
            try { Remove-Item -LiteralPath $sessionDir -Recurse -Force -ErrorAction SilentlyContinue } catch {}
        }
    }
}
