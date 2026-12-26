# ==============================================================================
# WinLab v0.1.0-beta — Faz 4: Güvenlik, Adli Denetim & Ağ Motoru
# Saf PowerShell 5.1 iş mantığı (sıfır WPF bağımlılığı, -LiteralPath güvenli)
# DiagnosticsLabEngine.ps1 (Invoke-DiagExternalCmd, Test-ProtectedSystemProcess)
# ile uyumludur.
# ==============================================================================

# ==============================================================================
# 1) ORTAM BAZLI AĞ PROFİLLERİ (OYUN / EV / GÜVENLİ KAFE)
# ==============================================================================
function Get-CurrentNetEnvironmentState {
    param([string]$BackupFilePath = "")

    $nics = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" })
    $nicList = New-Object System.Collections.ArrayList
    foreach ($n in $nics) {
        $dns = @()
        try {
            $dObj = Get-DnsClientServerAddress -InterfaceIndex $n.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue
            if ($dObj -and $dObj.ServerAddresses) { $dns = @($dObj.ServerAddresses) }
        } catch { }
        $isDhcpDns = $true
        try {
            $regIf = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($n.InterfaceGuid)"
            if (Test-Path -LiteralPath $regIf) {
                $ns = (Get-ItemProperty -LiteralPath $regIf -Name "NameServer" -ErrorAction SilentlyContinue).NameServer
                if (-not [string]::IsNullOrWhiteSpace("$ns")) { $isDhcpDns = $false }
            }
        } catch { }
        [void]$nicList.Add([PSCustomObject]@{
            InterfaceIndex = [int]$n.ifIndex
            InterfaceAlias = [string]$n.Name
            Description    = [string]$n.InterfaceDescription
            DnsServers     = @($dns)
            IsDhcpDns      = $isDhcpDns
        })
    }

    $profiles = New-Object System.Collections.ArrayList
    foreach ($cp in @(Get-NetConnectionProfile -ErrorAction SilentlyContinue)) {
        [void]$profiles.Add([PSCustomObject]@{
            InterfaceIndex  = [int]$cp.InterfaceIndex
            InterfaceAlias  = [string]$cp.InterfaceAlias
            Name            = [string]$cp.Name
            NetworkCategory = "$($cp.NetworkCategory)"
        })
    }

    $smbEnabled = 0; $smbTotal = 0
    $discEnabled = 0; $discTotal = 0
    try {
        $smbRules = @(Get-NetFirewallRule -Group "@FirewallAPI.dll,-28502" -ErrorAction SilentlyContinue)
        $smbTotal = $smbRules.Count
        $smbEnabled = @($smbRules | Where-Object { "$($_.Enabled)" -eq "True" }).Count
    } catch { }
    try {
        $discRules = @(Get-NetFirewallRule -Group "@FirewallAPI.dll,-32752" -ErrorAction SilentlyContinue)
        $discTotal = $discRules.Count
        $discEnabled = @($discRules | Where-Object { "$($_.Enabled)" -eq "True" }).Count
    } catch { }

    $hasBackup = $false
    $backupDate = ""
    if ($BackupFilePath -and (Test-Path -LiteralPath $BackupFilePath)) {
        $hasBackup = $true
        try {
            $raw = Get-Content -LiteralPath $BackupFilePath -Raw -Encoding UTF8 -ErrorAction Stop
            $parsed = $raw | ConvertFrom-Json -ErrorAction Stop
            if ($parsed -and $parsed.DisplayTime) { $backupDate = [string]$parsed.DisplayTime }
            else { $backupDate = (Get-Item -LiteralPath $BackupFilePath).LastWriteTime.ToString("dd.MM.yyyy HH:mm") }
        } catch {
            $backupDate = (Get-Item -LiteralPath $BackupFilePath).LastWriteTime.ToString("dd.MM.yyyy HH:mm")
        }
    }

    return [PSCustomObject]@{
        Adapters           = @($nicList)
        Profiles           = @($profiles)
        SmbEnabledCount    = $smbEnabled
        SmbTotalCount      = $smbTotal
        DiscEnabledCount   = $discEnabled
        DiscTotalCount     = $discTotal
        HasBackup          = $hasBackup
        BackupDisplayTime  = $backupDate
    }
}

function Save-NetProfileBackup {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [switch]$Force
    )
    if ((-not $Force) -and (Test-Path -LiteralPath $FilePath)) {
        return [PSCustomObject]@{ Saved = $false; AlreadyExisted = $true; Path = $FilePath }
    }
    $parent = Split-Path -Path $FilePath -Parent
    if ($parent) { [void][System.IO.Directory]::CreateDirectory($parent) }

    $cur = Get-CurrentNetEnvironmentState
    $fwStates = New-Object System.Collections.ArrayList
    foreach ($grp in @("@FirewallAPI.dll,-28502", "@FirewallAPI.dll,-32752")) {
        foreach ($r in @(Get-NetFirewallRule -Group $grp -ErrorAction SilentlyContinue)) {
            [void]$fwStates.Add([ordered]@{
                Name    = [string]$r.Name
                Group   = $grp
                Enabled = ("$($r.Enabled)" -eq "True")
            })
        }
    }

    $autoDoh = $null
    $dnsKey = "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters"
    if (Test-Path -LiteralPath $dnsKey) {
        try {
            $p = Get-ItemProperty -LiteralPath $dnsKey -ErrorAction SilentlyContinue
            if ($p -and ($p.PSObject.Properties.Name -contains "EnableAutoDoh")) { $autoDoh = [int]$p.EnableAutoDoh }
        } catch { }
    }

    $payload = [ordered]@{
        version       = 1
        Timestamp     = (Get-Date -Format "o")
        DisplayTime   = (Get-Date -Format "dd.MM.yyyy HH:mm:ss")
        Adapters      = @($cur.Adapters)
        Profiles      = @($cur.Profiles)
        FirewallRules = @($fwStates)
        EnableAutoDoh = $autoDoh
    }
    $json = $payload | ConvertTo-Json -Depth 6
    Set-Content -LiteralPath $FilePath -Value $json -Encoding UTF8
    return [PSCustomObject]@{ Saved = $true; AlreadyExisted = $false; Path = $FilePath }
}

function Apply-NetEnvironmentProfile {
    param(
        [Parameter(Mandatory)]
        [ValidateSet("Gaming", "Home", "SafeCafe")]
        [string]$ProfileName,
        [Parameter(Mandatory)][string]$BackupFilePath
    )

    $bakRes = Save-NetProfileBackup -FilePath $BackupFilePath
    $logs   = New-Object System.Collections.ArrayList
    if ($bakRes.Saved) {
        [void]$logs.Add("Mevcut ağ profili ilk kullanım yedeğine alındı: $BackupFilePath")
    }

    $nics = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" })
    $build = [System.Environment]::OSVersion.Version.Build
    $dnsKey = "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters"

    switch ($ProfileName) {
        "Gaming" {
            foreach ($n in $nics) {
                try { Set-DnsClientServerAddress -InterfaceIndex $n.ifIndex -ServerAddresses @("1.1.1.1", "8.8.8.8") -ErrorAction Stop } catch { }
            }
            [void]$logs.Add("DNS -> Cloudflare + Google (1.1.1.1, 8.8.8.8) ayarlandı.")
            foreach ($cp in @(Get-NetConnectionProfile -ErrorAction SilentlyContinue)) {
                if ("$($cp.NetworkCategory)" -eq "DomainAuthenticated") {
                    [void]$logs.Add("Not: '$($cp.Name)' Domain ağı olduğu için kategorisine dokunulmadı.")
                } else {
                    try { Set-NetConnectionProfile -InterfaceIndex $cp.InterfaceIndex -NetworkCategory Private -ErrorAction Stop } catch { }
                }
            }
            [void]$logs.Add("Ağ kategorisi -> Private (Özel) yapıldı.")
            try { Disable-NetFirewallRule -Group "@FirewallAPI.dll,-28502" -ErrorAction SilentlyContinue } catch { }
            try { Disable-NetFirewallRule -Group "@FirewallAPI.dll,-32752" -ErrorAction SilentlyContinue } catch { }
            [void]$logs.Add("Dosya/Yazıcı Paylaşımı (SMB) ve Ağ Keşfi (broadcast) kapatıldı.")
        }
        "Home" {
            foreach ($n in $nics) {
                try { Set-DnsClientServerAddress -InterfaceIndex $n.ifIndex -ResetServerAddresses -ErrorAction Stop } catch { }
            }
            [void]$logs.Add("DNS -> Otomatik (DHCP) ayarlandı.")
            foreach ($cp in @(Get-NetConnectionProfile -ErrorAction SilentlyContinue)) {
                if ("$($cp.NetworkCategory)" -ne "DomainAuthenticated") {
                    try { Set-NetConnectionProfile -InterfaceIndex $cp.InterfaceIndex -NetworkCategory Private -ErrorAction Stop } catch { }
                }
            }
            [void]$logs.Add("Ağ kategorisi -> Private (Ev Ağı) yapıldı.")
            try {
                Get-NetFirewallRule -Group "@FirewallAPI.dll,-28502" -ErrorAction SilentlyContinue |
                    Where-Object { "$($_.Profile)" -match 'Private|Any' } | Enable-NetFirewallRule -ErrorAction SilentlyContinue
                Get-NetFirewallRule -Group "@FirewallAPI.dll,-32752" -ErrorAction SilentlyContinue |
                    Where-Object { "$($_.Profile)" -match 'Private|Any' } | Enable-NetFirewallRule -ErrorAction SilentlyContinue
            } catch { }
            [void]$logs.Add("Ev ağı için Dosya/Yazıcı Paylaşımı (SMB) ve Ağ Keşfi açıldı (Public kilitli tutuldu).")
        }
        "SafeCafe" {
            foreach ($n in $nics) {
                try { Set-DnsClientServerAddress -InterfaceIndex $n.ifIndex -ServerAddresses @("9.9.9.9", "1.1.1.1") -ErrorAction Stop } catch { }
            }
            if ($build -ge 22000) {
                try {
                    if (-not (Test-Path -LiteralPath $dnsKey)) { New-Item -Path $dnsKey -Force | Out-Null }
                    Set-ItemProperty -LiteralPath $dnsKey -Name "EnableAutoDoh" -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue
                    $netsh = Join-Path $env:SystemRoot "System32\netsh.exe"
                    [void](Invoke-DiagExternalCmd -FilePath $netsh -Arguments "dns add encryption server=9.9.9.9 dohtemplate=https://dns.quad9.net/dns-query autoupgrade=yes udpfallback=no" -TimeoutMs 6000)
                    [void](Invoke-DiagExternalCmd -FilePath $netsh -Arguments "dns add encryption server=1.1.1.1 dohtemplate=https://cloudflare-dns.com/dns-query autoupgrade=yes udpfallback=no" -TimeoutMs 6000)
                } catch { }
            }
            [void]$logs.Add("DNS -> Güvenli Quad9 + Cloudflare (9.9.9.9, 1.1.1.1 + DoH) ayarlandı.")
            foreach ($cp in @(Get-NetConnectionProfile -ErrorAction SilentlyContinue)) {
                if ("$($cp.NetworkCategory)" -ne "DomainAuthenticated") {
                    try { Set-NetConnectionProfile -InterfaceIndex $cp.InterfaceIndex -NetworkCategory Public -ErrorAction Stop } catch { }
                }
            }
            [void]$logs.Add("Ağ kategorisi -> Public (Ortak/Güvensiz Ağ) yapıldı.")
            try { Disable-NetFirewallRule -Group "@FirewallAPI.dll,-28502" -ErrorAction SilentlyContinue } catch { }
            try { Disable-NetFirewallRule -Group "@FirewallAPI.dll,-32752" -ErrorAction SilentlyContinue } catch { }
            [void]$logs.Add("SMB Paylaşımı ve Ağ Keşfi tamamen kapatıldı (Kafe Koruması).")
        }
    }

    $ipcfg = Join-Path $env:SystemRoot "System32\ipconfig.exe"
    [void](Invoke-DiagExternalCmd -FilePath $ipcfg -Arguments "/flushdns" -TimeoutMs 6000)
    [void]$logs.Add("DNS önbelleği temizlendi (ipconfig /flushdns).")
    return @($logs)
}

function Restore-NetProfileBackup {
    param([Parameter(Mandatory)][string]$BackupFilePath)
    if (-not (Test-Path -LiteralPath $BackupFilePath)) {
        throw "Kayıtlı ağ profili yedeği bulunamadı: $BackupFilePath"
    }
    $raw = Get-Content -LiteralPath $BackupFilePath -Raw -Encoding UTF8 -ErrorAction Stop
    $bak = $raw | ConvertFrom-Json -ErrorAction Stop
    $logs = New-Object System.Collections.ArrayList

    foreach ($ad in @($bak.Adapters)) {
        try {
            if ($ad.IsDhcpDns) {
                Set-DnsClientServerAddress -InterfaceIndex ([int]$ad.InterfaceIndex) -ResetServerAddresses -ErrorAction SilentlyContinue
            } elseif ($ad.DnsServers -and @($ad.DnsServers).Count -gt 0) {
                Set-DnsClientServerAddress -InterfaceIndex ([int]$ad.InterfaceIndex) -ServerAddresses @($ad.DnsServers) -ErrorAction SilentlyContinue
            }
        } catch { }
    }
    [void]$logs.Add("Eski DNS ayarları geri yüklendi.")

    foreach ($cp in @($bak.Profiles)) {
        if ($cp.NetworkCategory -in @("Public", "Private")) {
            try { Set-NetConnectionProfile -InterfaceIndex ([int]$cp.InterfaceIndex) -NetworkCategory $cp.NetworkCategory -ErrorAction SilentlyContinue } catch { }
        }
    }
    [void]$logs.Add("Eski ağ kategorileri (Public/Private) geri yüklendi.")

    $restoredRules = 0
    foreach ($fr in @($bak.FirewallRules)) {
        try {
            if ($fr.Enabled) { Enable-NetFirewallRule -Name $fr.Name -ErrorAction SilentlyContinue }
            else { Disable-NetFirewallRule -Name $fr.Name -ErrorAction SilentlyContinue }
            $restoredRules++
        } catch { }
    }
    [void]$logs.Add("$restoredRules Firewall SMB/Keşif kuralı eski durumuna döndürüldü.")

    $dnsKey = "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters"
    if (Test-Path -LiteralPath $dnsKey) {
        try {
            if ($null -eq $bak.EnableAutoDoh) {
                Remove-ItemProperty -LiteralPath $dnsKey -Name "EnableAutoDoh" -ErrorAction SilentlyContinue
            } else {
                Set-ItemProperty -LiteralPath $dnsKey -Name "EnableAutoDoh" -Value ([int]$bak.EnableAutoDoh) -Type DWord -Force -ErrorAction SilentlyContinue
            }
        } catch { }
    }

    $ipcfg = Join-Path $env:SystemRoot "System32\ipconfig.exe"
    [void](Invoke-DiagExternalCmd -FilePath $ipcfg -Arguments "/flushdns" -TimeoutMs 6000)
    [void]$logs.Add("Eski ağ profiline başarıyla dönüldü ($($bak.DisplayTime)).")
    return @($logs)
}

# ==============================================================================
# 2) SEÇMELİ HOSTS REKLAM & TELEMETRİ KALKANI
# ==============================================================================
function Get-HostsShieldCatalog {
    return @{
        Telemetry = @(
            "vortex.data.microsoft.com",
            "vortex-win.data.microsoft.com",
            "telecommand.telemetry.microsoft.com",
            "oca.telemetry.microsoft.com",
            "sqm.telemetry.microsoft.com",
            "watson.telemetry.microsoft.com",
            "telemetry.microsoft.com",
            "telemetry.appex.bing.net",
            "telemetry.urs.microsoft.com",
            "v10.events.data.microsoft.com",
            "v10c.events.data.microsoft.com",
            "v20.events.data.microsoft.com",
            "self.events.data.microsoft.com",
            "umwatsonc.events.data.microsoft.com",
            "diagnostics.support.microsoft.com",
            "feedback.windows.com",
            "feedback.microsoft-hohm.com",
            "nexusrules.officeapps.live.com",
            "telemetry.remoteapp.windowsazure.com",
            "statsfe2.ws.microsoft.com",
            "rad.msn.com",
            "ads.msn.com",
            "telemetry.nvidia.com",
            "telemetry.gfe.nvidia.com",
            "events.gfe.nvidia.com",
            "gfe.nvidia.com",
            "cc-api-data.adobe.io",
            "ic.adobe.io",
            "sstats.adobe.com",
            "data.flurry.com"
        )
        Ads = @(
            "doubleclick.net",
            "ad.doubleclick.net",
            "stats.g.doubleclick.net",
            "pagead2.googlesyndication.com",
            "tpc.googlesyndication.com",
            "googleadservices.com",
            "adservice.google.com",
            "analytics.google.com",
            "www.google-analytics.com",
            "ssl.google-analytics.com",
            "taboola.com",
            "cdn.taboola.com",
            "trc.taboola.com",
            "outbrain.com",
            "widgets.outbrain.com",
            "criteo.com",
            "static.criteo.net",
            "bidder.criteo.com",
            "scorecardresearch.com",
            "sb.scorecardresearch.com",
            "adnxs.com",
            "ib.adnxs.com",
            "pubmatic.com",
            "ads.pubmatic.com",
            "rubiconproject.com",
            "fastlane.rubiconproject.com",
            "openx.net",
            "casalemedia.com",
            "pixel.facebook.com",
            "an.facebook.com",
            "analytics.tiktok.com",
            "ads-api.tiktok.com",
            "hotjar.com",
            "static.hotjar.com",
            "clarity.ms",
            "bat.bing.com",
            "ads.yahoo.com",
            "amazon-adsystem.com",
            "aax.amazon-adsystem.com",
            "moatads.com"
        )
    }
}

function Get-HostsShieldState {
    param([string]$BackupFilePath = "")
    $hostsPath = Join-Path $env:SystemRoot "System32\drivers\etc\hosts"
    $raw = ""
    if (Test-Path -LiteralPath $hostsPath) {
        try { $raw = Get-Content -LiteralPath $hostsPath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue } catch { }
    }
    if ($null -eq $raw) { $raw = "" }

    $hasTel = $raw -match '(?m)^# >>> (?:WinLab|MiniDebloatPro) TELEMETRY START <<<\s*$'
    $hasAds = $raw -match '(?m)^# >>> (?:WinLab|MiniDebloatPro) ADS START <<<\s*$'
    $telCnt = 0; $adsCnt = 0
    if ($hasTel) {
        foreach ($m in [regex]::Matches($raw, '(?ms)# >>> (?:WinLab|MiniDebloatPro) TELEMETRY START <<<(.*?)# >>> (?:WinLab|MiniDebloatPro) TELEMETRY END <<<')) {
            $telCnt += ([regex]::Matches($m.Groups[1].Value, '(?m)^0\.0\.0\.0\s+')).Count
        }
    }
    if ($hasAds) {
        foreach ($m in [regex]::Matches($raw, '(?ms)# >>> (?:WinLab|MiniDebloatPro) ADS START <<<(.*?)# >>> (?:WinLab|MiniDebloatPro) ADS END <<<')) {
            $adsCnt += ([regex]::Matches($m.Groups[1].Value, '(?m)^0\.0\.0\.0\s+')).Count
        }
    }

    $hasBak = $false; $bakDate = ""
    if ($BackupFilePath -and (Test-Path -LiteralPath $BackupFilePath)) {
        $hasBak  = $true
        $bakDate = (Get-Item -LiteralPath $BackupFilePath).LastWriteTime.ToString("dd.MM.yyyy HH:mm")
    }

    return [PSCustomObject]@{
        HostsPath        = $hostsPath
        TelemetryActive  = $hasTel
        TelemetryCount   = $telCnt
        AdsActive        = $hasAds
        AdsCount         = $adsCnt
        HasBackup        = $hasBak
        BackupDate       = $bakDate
    }
}

function Set-HostsShieldState {
    param(
        [bool]$EnableTelemetry,
        [bool]$EnableAds,
        [Parameter(Mandatory)][string]$BackupFilePath
    )

    $hostsPath = Join-Path $env:SystemRoot "System32\drivers\etc\hosts"
    $parent = Split-Path -Path $BackupFilePath -Parent
    if ($parent) { [void][System.IO.Directory]::CreateDirectory($parent) }

    if ((-not (Test-Path -LiteralPath $BackupFilePath)) -and (Test-Path -LiteralPath $hostsPath)) {
        Copy-Item -LiteralPath $hostsPath -Destination $BackupFilePath -Force -ErrorAction Stop
    }

    $content = ""
    if (Test-Path -LiteralPath $hostsPath) {
        $content = [System.IO.File]::ReadAllText($hostsPath, [System.Text.Encoding]::UTF8)
    }

    # Eski WinLab ve MiniDebloatPro bloklarını temizle (kullanıcının kendi satırları %100 korunur)
    $content = [regex]::Replace($content, '(?ms)\r?\n?# >>> (?:WinLab|MiniDebloatPro) TELEMETRY START <<<.*?# >>> (?:WinLab|MiniDebloatPro) TELEMETRY END <<<\r?\n?', "`r`n")
    $content = [regex]::Replace($content, '(?ms)\r?\n?# >>> (?:WinLab|MiniDebloatPro) ADS START <<<.*?# >>> (?:WinLab|MiniDebloatPro) ADS END <<<\r?\n?', "`r`n")
    $content = $content.TrimEnd()

    $cat = Get-HostsShieldCatalog
    $sb  = New-Object System.Text.StringBuilder
    [void]$sb.Append($content)
    if ($content.Length -gt 0) { [void]$sb.AppendLine("") }

    if ($EnableTelemetry) {
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("# >>> WinLab TELEMETRY START <<<")
        foreach ($d in $cat.Telemetry) { [void]$sb.AppendLine("0.0.0.0 $d") }
        [void]$sb.AppendLine("# >>> WinLab TELEMETRY END <<<")
    }
    if ($EnableAds) {
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("# >>> WinLab ADS START <<<")
        foreach ($d in $cat.Ads) { [void]$sb.AppendLine("0.0.0.0 $d") }
        [void]$sb.AppendLine("# >>> WinLab ADS END <<<")
    }
    [void]$sb.AppendLine("")

    if (Test-Path -LiteralPath $hostsPath) {
        $attr = [System.IO.File]::GetAttributes($hostsPath)
        if (($attr -band [System.IO.FileAttributes]::ReadOnly) -ne 0) {
            [System.IO.File]::SetAttributes($hostsPath, ($attr -band (-bnot [System.IO.FileAttributes]::ReadOnly)))
        }
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($hostsPath, $sb.ToString(), $utf8NoBom)

    $ipcfg = Join-Path $env:SystemRoot "System32\ipconfig.exe"
    [void](Invoke-DiagExternalCmd -FilePath $ipcfg -Arguments "/flushdns" -TimeoutMs 6000)

    return (Get-HostsShieldState -BackupFilePath $BackupFilePath)
}

function Restore-OriginalHostsFile {
    param([Parameter(Mandatory)][string]$BackupFilePath)
    if (-not (Test-Path -LiteralPath $BackupFilePath)) {
        throw "Orijinal hosts yedeği bulunamadı: $BackupFilePath"
    }
    $hostsPath = Join-Path $env:SystemRoot "System32\drivers\etc\hosts"
    if (Test-Path -LiteralPath $hostsPath) {
        $attr = [System.IO.File]::GetAttributes($hostsPath)
        if (($attr -band [System.IO.FileAttributes]::ReadOnly) -ne 0) {
            [System.IO.File]::SetAttributes($hostsPath, ($attr -band (-bnot [System.IO.FileAttributes]::ReadOnly)))
        }
    }
    Copy-Item -LiteralPath $BackupFilePath -Destination $hostsPath -Force -ErrorAction Stop
    $ipcfg = Join-Path $env:SystemRoot "System32\ipconfig.exe"
    [void](Invoke-DiagExternalCmd -FilePath $ipcfg -Arguments "/flushdns" -TimeoutMs 6000)
    return (Get-HostsShieldState -BackupFilePath $BackupFilePath)
}

# ==============================================================================
# 3) TARAYICI GİZLİLİK & ÖNBELLEK MERKEZİ
# ==============================================================================
function Get-BrowserPolicyCatalog {
    return @(
        [PSCustomObject]@{
            Id          = "Chrome"
            Name        = "Google Chrome"
            ProcName    = "chrome"
            ExePaths    = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe")
            ProfileRoot = "$env:LOCALAPPDATA\Google\Chrome\User Data"
            CacheRel    = @("Cache\Cache_Data", "Code Cache", "GPUCache")
            RegPath     = "HKLM:\SOFTWARE\Policies\Google\Chrome"
            Policies    = @(
                @{ Name = "MetricsReportingEnabled"; Value = 0 },
                @{ Name = "BackgroundModeEnabled"; Value = 0 },
                @{ Name = "UrlKeyedAnonymizedDataCollectionEnabled"; Value = 0 },
                @{ Name = "PrivacySandboxPromptEnabled"; Value = 0 },
                @{ Name = "PrivacySandboxSiteEnabledAdsEnabled"; Value = 0 },
                @{ Name = "PromotionalTabsEnabled"; Value = 0 }
            )
        },
        [PSCustomObject]@{
            Id          = "Edge"
            Name        = "Microsoft Edge"
            ProcName    = "msedge"
            ExePaths    = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe")
            ProfileRoot = "$env:LOCALAPPDATA\Microsoft\Edge\User Data"
            CacheRel    = @("Cache\Cache_Data", "Code Cache", "GPUCache")
            RegPath     = "HKLM:\SOFTWARE\Policies\Microsoft\Edge"
            Policies    = @(
                @{ Name = "MetricsReportingEnabled"; Value = 0 },
                @{ Name = "BackgroundModeEnabled"; Value = 0 },
                @{ Name = "StartupBoostEnabled"; Value = 0 },
                @{ Name = "PersonalizationReportingEnabled"; Value = 0 },
                @{ Name = "DiagnosticData"; Value = 0 },
                @{ Name = "HubsSidebarEnabled"; Value = 0 },
                @{ Name = "ShowRecommendationsEnabled"; Value = 0 }
            )
        },
        [PSCustomObject]@{
            Id          = "Brave"
            Name        = "Brave Browser"
            ProcName    = "brave"
            ExePaths    = @("$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe", "${env:ProgramFiles(x86)}\BraveSoftware\Brave-Browser\Application\brave.exe", "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\Application\brave.exe")
            ProfileRoot = "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data"
            CacheRel    = @("Cache\Cache_Data", "Code Cache", "GPUCache")
            RegPath     = "HKLM:\SOFTWARE\Policies\BraveSoftware\Brave"
            Policies    = @(
                @{ Name = "MetricsReportingEnabled"; Value = 0 },
                @{ Name = "BackgroundModeEnabled"; Value = 0 },
                @{ Name = "UrlKeyedAnonymizedDataCollectionEnabled"; Value = 0 },
                @{ Name = "PromotionalTabsEnabled"; Value = 0 }
            )
        },
        [PSCustomObject]@{
            Id          = "Firefox"
            Name        = "Mozilla Firefox"
            ProcName    = "firefox"
            ExePaths    = @("$env:ProgramFiles\Mozilla Firefox\firefox.exe", "${env:ProgramFiles(x86)}\Mozilla Firefox\firefox.exe")
            ProfileRoot = "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles"
            CacheRel    = @("cache2")
            RegPath     = "HKLM:\SOFTWARE\Policies\Mozilla\Firefox"
            Policies    = @(
                @{ Name = "DisableTelemetry"; Value = 1 },
                @{ Name = "DisableFirefoxStudies"; Value = 1 },
                @{ Name = "DisablePocket"; Value = 1 }
            )
        }
    )
}

function Get-BrowserCacheFolders {
    param([Parameter(Mandatory)]$BrowserDef)
    $dirs = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $BrowserDef.ProfileRoot)) { return @() }
    if ($BrowserDef.Id -eq "Firefox") {
        foreach ($prof in @(Get-ChildItem -LiteralPath $BrowserDef.ProfileRoot -Directory -ErrorAction SilentlyContinue)) {
            $c = Join-Path $prof.FullName "cache2"
            if (Test-Path -LiteralPath $c) { [void]$dirs.Add($c) }
        }
    } else {
        $profDirs = @(Get-ChildItem -LiteralPath $BrowserDef.ProfileRoot -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq "Default" -or $_.Name -like "Profile *" })
        foreach ($pd in $profDirs) {
            foreach ($rel in $BrowserDef.CacheRel) {
                $c = Join-Path $pd.FullName $rel
                if (Test-Path -LiteralPath $c) { [void]$dirs.Add($c) }
            }
        }
    }
    return @($dirs)
}

function Get-BrowserCenterStatus {
    $out = New-Object System.Collections.ArrayList
    foreach ($b in @(Get-BrowserPolicyCatalog)) {
        $exeFound = $null
        foreach ($ep in $b.ExePaths) {
            if (Test-Path -LiteralPath $ep) { $exeFound = $ep; break }
        }
        $isInstalled = ($null -ne $exeFound) -or (Test-Path -LiteralPath $b.ProfileRoot)
        $isRunning   = (@(Get-Process -Name $b.ProcName -ErrorAction SilentlyContinue).Count -gt 0)

        $cacheBytes = 0L
        $cacheDirs  = @(Get-BrowserCacheFolders -BrowserDef $b)
        foreach ($cd in $cacheDirs) {
            try {
                $m = Get-ChildItem -LiteralPath $cd -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
                if ($m -and $m.Sum) { $cacheBytes += [long]$m.Sum }
            } catch { }
        }

        $applied = 0
        if (Test-Path -LiteralPath $b.RegPath) {
            $props = Get-ItemProperty -LiteralPath $b.RegPath -ErrorAction SilentlyContinue
            foreach ($pol in $b.Policies) {
                if ($props -and ($props.PSObject.Properties.Name -contains $pol.Name) -and ([int]$props.($pol.Name) -eq [int]$pol.Value)) {
                    $applied++
                }
            }
        }

        [void]$out.Add([PSCustomObject]@{
            Id           = $b.Id
            Name         = $b.Name
            IsInstalled  = $isInstalled
            IsRunning    = $isRunning
            CacheMB      = [math]::Round($cacheBytes / 1MB, 1)
            AppliedCount = $applied
            TotalCount   = $b.Policies.Count
            RegPath      = $b.RegPath
        })
    }
    return @($out)
}

function Set-BrowserPrivacyPolicies {
    param(
        [string[]]$BrowserIds,
        [switch]$Undo
    )
    $cat = Get-BrowserPolicyCatalog
    $logs = New-Object System.Collections.ArrayList
    foreach ($b in $cat) {
        if ($BrowserIds -notcontains $b.Id) { continue }
        if ($Undo) {
            $rem = 0
            if (Test-Path -LiteralPath $b.RegPath) {
                foreach ($pol in $b.Policies) {
                    $p = Get-ItemProperty -LiteralPath $b.RegPath -ErrorAction SilentlyContinue
                    if ($p -and ($p.PSObject.Properties.Name -contains $pol.Name)) {
                        Remove-ItemProperty -LiteralPath $b.RegPath -Name $pol.Name -Force -ErrorAction SilentlyContinue
                        $rem++
                    }
                }
            }
            [void]$logs.Add("$($b.Name): $rem gizlilik politikası silindi (deleteOnUndo).")
        } else {
            if (-not (Test-Path -LiteralPath $b.RegPath)) { New-Item -Path $b.RegPath -Force -ErrorAction Stop | Out-Null }
            foreach ($pol in $b.Policies) {
                Set-ItemProperty -LiteralPath $b.RegPath -Name $pol.Name -Value ([int32]$pol.Value) -Type DWord -Force -ErrorAction Stop
            }
            [void]$logs.Add("$($b.Name): $($b.Policies.Count) gizlilik/arka plan politikası uygulandı.")
        }
    }
    return @($logs)
}

function Clear-BrowserCaches {
    param([string[]]$BrowserIds)
    $cat = Get-BrowserPolicyCatalog
    $freed = 0L; $delCount = 0; $skipped = 0
    foreach ($b in $cat) {
        if ($BrowserIds -notcontains $b.Id) { continue }
        foreach ($cd in @(Get-BrowserCacheFolders -BrowserDef $b)) {
            foreach ($f in @(Get-ChildItem -LiteralPath $cd -Recurse -File -Force -ErrorAction SilentlyContinue)) {
                $len = $f.Length
                try {
                    Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop
                    $freed += $len
                    $delCount++
                } catch {
                    $skipped++
                }
            }
        }
    }
    return [PSCustomObject]@{
        FreedMB       = [math]::Round($freed / 1MB, 1)
        DeletedFiles  = $delCount
        SkippedLocked = $skipped
    }
}

# ==============================================================================
# 4) UYGULAMA İZİN MERKEZİ
# ==============================================================================
function Get-AppPermissionStates {
    $csBase = "HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore"
    $readStr = {
        param([string]$P, [string]$N)
        try {
            if (Test-Path -LiteralPath $P) {
                $pr = Get-ItemProperty -LiteralPath $P -ErrorAction SilentlyContinue
                if ($pr -and ($pr.PSObject.Properties.Name -contains $N)) { return "$($pr.$N)" }
            }
        } catch { }
        return $null
    }

    $locVal = & $readStr "$csBase\location" "Value"
    $camVal = & $readStr "$csBase\webcam" "Value"
    $micVal = & $readStr "$csBase\microphone" "Value"
    $notVal = & $readStr "HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications" "ToastEnabled"
    $bgVal  = & $readStr "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled"

    return @(
        [PSCustomObject]@{ Id = "Location";      Name = "Konum Erişimi (Location)";             IsBlocked = ($locVal -eq "Deny"); StatusText = if ($locVal -eq "Deny") { "Kapalı (Deny)" } else { "Açık (Allow)" } },
        [PSCustomObject]@{ Id = "Notifications"; Name = "Uygulama Bildirimleri (Toast)";        IsBlocked = ($notVal -eq "0");    StatusText = if ($notVal -eq "0")    { "Kapalı (0)" }    else { "Açık (Varsayılan)" } },
        [PSCustomObject]@{ Id = "Background";    Name = "Arka Plan Uygulamaları (Global)";      IsBlocked = ($bgVal -eq "1");     StatusText = if ($bgVal -eq "1")     { "Kapalı (1)" }    else { "Açık (Varsayılan)" } },
        [PSCustomObject]@{ Id = "Webcam";        Name = "Kamera Genel İzni (ConsentStore)";     IsBlocked = ($camVal -eq "Deny"); StatusText = if ($camVal -eq "Deny") { "Kapalı (Deny)" } else { "Açık (Allow)" } },
        [PSCustomObject]@{ Id = "Microphone";    Name = "Mikrofon Genel İzni (ConsentStore)";   IsBlocked = ($micVal -eq "Deny"); StatusText = if ($micVal -eq "Deny") { "Kapalı (Deny)" } else { "Açık (Allow)" } }
    )
}

function Set-AppPermissionStates {
    param(
        [string[]]$PermissionIds,
        [ValidateSet("Disable", "RestoreDefault")]
        [string]$Mode = "Disable"
    )
    $csBase = "HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore"
    $ensureKey = { param([string]$P) if (-not (Test-Path -LiteralPath $P)) { New-Item -Path $P -Force -ErrorAction Stop | Out-Null } }
    $valStr = if ($Mode -eq "Disable") { "Deny" } else { "Allow" }
    $logs   = New-Object System.Collections.ArrayList

    foreach ($id in $PermissionIds) {
        switch ($id) {
            "Location" {
                & $ensureKey "$csBase\location"
                Set-ItemProperty -LiteralPath "$csBase\location" -Name "Value" -Value $valStr -Type String -Force
                [void]$logs.Add("Konum izni -> $valStr")
            }
            "Webcam" {
                & $ensureKey "$csBase\webcam"
                Set-ItemProperty -LiteralPath "$csBase\webcam" -Name "Value" -Value $valStr -Type String -Force
                [void]$logs.Add("Kamera izni -> $valStr")
            }
            "Microphone" {
                & $ensureKey "$csBase\microphone"
                Set-ItemProperty -LiteralPath "$csBase\microphone" -Name "Value" -Value $valStr -Type String -Force
                [void]$logs.Add("Mikrofon izni -> $valStr")
            }
            "Notifications" {
                $pNot = "HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications"
                & $ensureKey $pNot
                $v = if ($Mode -eq "Disable") { 0 } else { 1 }
                Set-ItemProperty -LiteralPath $pNot -Name "ToastEnabled" -Value ([int32]$v) -Type DWord -Force
                & $ensureKey "$csBase\userNotificationListener"
                Set-ItemProperty -LiteralPath "$csBase\userNotificationListener" -Name "Value" -Value $valStr -Type String -Force
                [void]$logs.Add("Bildirimler -> ToastEnabled=$v / $valStr")
            }
            "Background" {
                $pBg = "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"
                $pSr = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"
                & $ensureKey $pBg; & $ensureKey $pSr
                $dis = if ($Mode -eq "Disable") { 1 } else { 0 }
                $tog = if ($Mode -eq "Disable") { 0 } else { 1 }
                Set-ItemProperty -LiteralPath $pBg -Name "GlobalUserDisabled" -Value ([int32]$dis) -Type DWord -Force
                Set-ItemProperty -LiteralPath $pSr -Name "BackgroundAppGlobalToggle" -Value ([int32]$tog) -Type DWord -Force
                [void]$logs.Add("Arka Plan Uygulamaları -> GlobalUserDisabled=$dis")
            }
        }
    }
    return @($logs)
}

# ==============================================================================
# 5) SHA-256 HASH & VIRUSTOTAL RAPORU
# ==============================================================================
function Get-FileSha256Report {
    param([Parameter(Mandatory)][string]$FilePath)
    if (-not (Test-Path -LiteralPath $FilePath)) {
        throw "Dosya bulunamadı: $FilePath"
    }
    $fi   = Get-Item -LiteralPath $FilePath -ErrorAction Stop
    $hash = (Get-FileHash -LiteralPath $FilePath -Algorithm SHA256 -ErrorAction Stop).Hash.ToLower()
    $sigTxt = "İmzasız / Okunamadı"
    try {
        $sig = Get-AuthenticodeSignature -LiteralPath $FilePath -ErrorAction SilentlyContinue
        if ($sig) {
            $pub = if ($sig.SignerCertificate -and $sig.SignerCertificate.Subject) { $sig.SignerCertificate.Subject } else { "" }
            $sigTxt = if ($pub) { "$($sig.Status) ($pub)" } else { "$($sig.Status)" }
        }
    } catch { }
    return [PSCustomObject]@{
        FileName  = $fi.Name
        FilePath  = $fi.FullName
        SizeKB    = [math]::Round($fi.Length / 1KB, 1)
        Sha256    = $hash
        Signature = $sigTxt
        VtUrl     = "https://www.virustotal.com/gui/file/$hash"
    }
}

# ==============================================================================
# 6) USB GEÇMİŞİ DEDEKTÖRÜ (USBSTOR)
# ==============================================================================
function Get-UsbHistoryReport {
    $root = "HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR"
    $list = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $root)) { return @() }

    foreach ($devClass in @(Get-ChildItem -LiteralPath $root -ErrorAction SilentlyContinue)) {
        foreach ($inst in @(Get-ChildItem -LiteralPath $devClass.PSPath -ErrorAction SilentlyContinue)) {
            $props = Get-ItemProperty -LiteralPath $inst.PSPath -ErrorAction SilentlyContinue
            $friendly = ""
            if ($props -and ($props.PSObject.Properties.Name -contains "FriendlyName") -and $props.FriendlyName) {
                $friendly = [string]$props.FriendlyName
            } else {
                $friendly = ($devClass.PSChildName -replace '^Disk&Ven_', '' -replace '&Prod_', ' ' -replace '&Rev_.*$', '' -replace '_', ' ').Trim()
            }
            $serial = ($inst.PSChildName -replace '&\d+$', '')
            $instId = "USBSTOR\$($devClass.PSChildName)\$($inst.PSChildName)"

            $lastSeen = "Bilinmiyor"
            $sortKey  = [datetime]::MinValue
            try {
                $pnpProp = Get-PnpDeviceProperty -InstanceId $instId -KeyName "DEVPKEY_Device_LastArrivalDate" -ErrorAction SilentlyContinue
                if ($pnpProp -and $pnpProp.Data -is [datetime]) {
                    $sortKey  = $pnpProp.Data
                    $lastSeen = $pnpProp.Data.ToString("dd.MM.yyyy HH:mm:ss")
                }
            } catch { }

            if ($lastSeen -eq "Bilinmiyor") {
                try {
                    $pnpRem = Get-PnpDeviceProperty -InstanceId $instId -KeyName "DEVPKEY_Device_LastRemovalDate" -ErrorAction SilentlyContinue
                    if ($pnpRem -and $pnpRem.Data -is [datetime]) {
                        $sortKey  = $pnpRem.Data
                        $lastSeen = $pnpRem.Data.ToString("dd.MM.yyyy HH:mm:ss") + " (Çıkarılma)"
                    }
                } catch { }
            }

            [void]$list.Add([PSCustomObject]@{
                DeviceName = $friendly
                Serial     = $serial
                LastSeen   = $lastSeen
                SortTime   = $sortKey
                InstanceId = $instId
            })
        }
    }
    return @($list | Sort-Object SortTime -Descending)
}

# ==============================================================================
# 7) BAŞARISIZ GİRİŞ & RDP DENEMESİ TARAYICISI (EVENT ID 4625)
# ==============================================================================
function Get-FailedLogonEvents {
    param(
        [int]$Days = 30,
        [int]$MaxEvents = 100
    )

    $since = (Get-Date).AddDays(-[math]::Abs($Days))
    $rawEvents = @()
    $errorNote = ""
    try {
        $rawEvents = @(Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4625; StartTime = $since } -MaxEvents $MaxEvents -ErrorAction Stop)
    } catch {
        $msg = $_.Exception.Message
        if ($msg -match 'No events were found|olay bulunamadı|matching') {
            $rawEvents = @()
        } else {
            $errorNote = "Güvenlik günlüğü okunamadı (Yönetici yetkisi gerekebilir): $msg"
        }
    }

    $logonTypeMap = @{
        "2"  = "Yerel Oturum (Konsol)"
        "3"  = "Ağ (SMB / Paylaşım)"
        "4"  = "Toplu İş (Batch)"
        "5"  = "Servis"
        "7"  = "Kilit Ekranı Açma"
        "8"  = "Ağ (Açık Metin)"
        "10" = "RDP Uzak Masaüstü!"
        "11" = "Önbellekli Yerel"
    }
    $statusMap = @{
        "0xc000006a" = "Yanlış parola girildi"
        "0xc0000064" = "Böyle bir kullanıcı adı yok"
        "0xc000006d" = "Geçersiz kullanıcı adı veya parola"
        "0xc0000234" = "Hesap çok fazla hatalı deneme nedeniyle kilitli"
        "0xc0000072" = "Hesap devre dışı bırakılmış"
        "0xc000015b" = "Bu oturum türü (ör. RDP) için yetki yok"
        "0xc0000071" = "Parolanın süresi dolmuş"
        "0xc0000193" = "Hesabın süresi dolmuş"
        "0xc000006f" = "Oturum açma saati kısıtlaması"
    }

    $items = New-Object System.Collections.ArrayList
    $rdpCount = 0
    foreach ($ev in $rawEvents) {
        try {
            [xml]$x = $ev.ToXml()
            $dMap = @{}
            foreach ($d in $x.Event.EventData.Data) {
                if ($d.Name) { $dMap[$d.Name] = "$($d.'#text')" }
            }
            $user   = if ($dMap["TargetUserName"]) { $dMap["TargetUserName"] } else { "-" }
            $dom    = if ($dMap["TargetDomainName"]) { $dMap["TargetDomainName"] } else { "" }
            $ip     = if ($dMap["IpAddress"] -and $dMap["IpAddress"] -ne "-") { $dMap["IpAddress"] } else { "Yerel" }
            $wk     = if ($dMap["WorkstationName"] -and $dMap["WorkstationName"] -ne "-") { $dMap["WorkstationName"] } else { "-" }
            $ltCode = "$($dMap['LogonType'])"
            $ltTxt  = if ($logonTypeMap.ContainsKey($ltCode)) { $logonTypeMap[$ltCode] } else { "Tip $ltCode" }
            $isRdp  = ($ltCode -eq "10")
            if ($isRdp) { $rdpCount++ }

            $subHex = "$($dMap['SubStatus'])".ToLower()
            $stHex  = "$($dMap['Status'])".ToLower()
            $codeUse = if ($subHex -and $subHex -ne "0x0") { $subHex } else { $stHex }
            $reason = if ($statusMap.ContainsKey($codeUse)) { $statusMap[$codeUse] } else { "Giriş reddedildi ($codeUse)" }

            [void]$items.Add([PSCustomObject]@{
                Date        = $ev.TimeCreated.ToString("dd.MM.yyyy HH:mm:ss")
                User        = if ($dom -and $dom -ne "-") { "$dom\$user" } else { $user }
                SourceIp    = $ip
                Workstation = $wk
                LogonType   = $ltCode
                LogonLabel  = $ltTxt
                IsRdp       = $isRdp
                Reason      = $reason
            })
        } catch { }
    }

    return [PSCustomObject]@{
        Total     = $items.Count
        RdpCount  = $rdpCount
        ErrorNote = $errorNote
        Events    = @($items)
    }
}

# ==============================================================================
# 8) DERİN KALICILIK (PERSISTENCE) TARAYICISI
# ==============================================================================
function Get-DeepPersistenceReport {
    $findings = New-Object System.Collections.ArrayList
    $stdWmiSkipped = 0

    # 1) WMI Event Subscriptions (root\subscription)
    try {
        $filters = @(Get-CimInstance -Namespace "root\subscription" -ClassName "__EventFilter" -ErrorAction SilentlyContinue)
        foreach ($f in $filters) {
            if ($f.Name -eq "SCM Event Log Filter") { $stdWmiSkipped++; continue }
            [void]$findings.Add([PSCustomObject]@{
                Vector   = "WMI __EventFilter"
                Severity = "ŞÜPHELİ"
                Name     = [string]$f.Name
                Detail   = "Sorgu: $($f.Query)"
            })
        }
        $cmdCons = @(Get-CimInstance -Namespace "root\subscription" -ClassName "CommandLineEventConsumer" -ErrorAction SilentlyContinue)
        foreach ($c in $cmdCons) {
            [void]$findings.Add([PSCustomObject]@{
                Vector   = "WMI CommandLineEventConsumer"
                Severity = "YÜKSEK RİSK"
                Name     = [string]$c.Name
                Detail   = "Komut: $($c.ExecutablePath) $($c.CommandLineTemplate)"
            })
        }
        $scrCons = @(Get-CimInstance -Namespace "root\subscription" -ClassName "ActiveScriptEventConsumer" -ErrorAction SilentlyContinue)
        foreach ($sc in $scrCons) {
            [void]$findings.Add([PSCustomObject]@{
                Vector   = "WMI ActiveScriptEventConsumer"
                Severity = "YÜKSEK RİSK"
                Name     = [string]$sc.Name
                Detail   = "Betik: $($sc.ScriptFileName) $($sc.ScriptText)"
            })
        }
    } catch { }

    # 2) IFEO Debugger & SilentProcessExit
    $ifeoRoots = @(
        "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Image File Execution Options"
    )
    foreach ($ir in $ifeoRoots) {
        if (-not (Test-Path -LiteralPath $ir)) { continue }
        foreach ($sub in @(Get-ChildItem -LiteralPath $ir -ErrorAction SilentlyContinue)) {
            $p = Get-ItemProperty -LiteralPath $sub.PSPath -ErrorAction SilentlyContinue
            if (-not $p) { continue }
            if (($p.PSObject.Properties.Name -contains "Debugger") -and (-not [string]::IsNullOrWhiteSpace("$($p.Debugger)"))) {
                $isStd = ($sub.PSChildName -eq "Your Image File Name Here without a path")
                [void]$findings.Add([PSCustomObject]@{
                    Vector   = "IFEO Debugger"
                    Severity = if ($isStd) { "BİLGİ" } else { "ŞÜPHELİ" }
                    Name     = [string]$sub.PSChildName
                    Detail   = "Debugger = $($p.Debugger)"
                })
            }
        }
    }
    $speRoot = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SilentProcessExit"
    if (Test-Path -LiteralPath $speRoot) {
        foreach ($sub in @(Get-ChildItem -LiteralPath $speRoot -ErrorAction SilentlyContinue)) {
            $p = Get-ItemProperty -LiteralPath $sub.PSPath -ErrorAction SilentlyContinue
            if ($p -and ($p.PSObject.Properties.Name -contains "MonitorProcess") -and (-not [string]::IsNullOrWhiteSpace("$($p.MonitorProcess)"))) {
                [void]$findings.Add([PSCustomObject]@{
                    Vector   = "IFEO SilentProcessExit"
                    Severity = "ŞÜPHELİ"
                    Name     = [string]$sub.PSChildName
                    Detail   = "MonitorProcess = $($p.MonitorProcess)"
                })
            }
        }
    }

    # 3) AppInit_DLLs
    $appInitPaths = @(
        @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows"; Arch = "x64" },
        @{ Path = "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Windows"; Arch = "x86" }
    )
    foreach ($ai in $appInitPaths) {
        if (-not (Test-Path -LiteralPath $ai.Path)) { continue }
        $p = Get-ItemProperty -LiteralPath $ai.Path -ErrorAction SilentlyContinue
        if (-not $p) { continue }
        $dlls = if ($p.PSObject.Properties.Name -contains "AppInit_DLLs") { "$($p.AppInit_DLLs)".Trim() } else { "" }
        $load = if ($p.PSObject.Properties.Name -contains "LoadAppInit_DLLs") { [int]$p.LoadAppInit_DLLs } else { 0 }
        if ((-not [string]::IsNullOrWhiteSpace($dlls)) -or $load -eq 1) {
            [void]$findings.Add([PSCustomObject]@{
                Vector   = "AppInit_DLLs ($($ai.Arch))"
                Severity = "YÜKSEK RİSK"
                Name     = "LoadAppInit_DLLs=$load"
                Detail   = "DLL Listesi: $(if ($dlls) { $dlls } else { '(Boş ama LoadAppInit_DLLs=1)' })"
            })
        }
    }

    $suspCount = @($findings | Where-Object { $_.Severity -ne "BİLGİ" }).Count
    return [PSCustomObject]@{
        TotalFindings = $findings.Count
        Suspicious    = $suspCount
        StdWmiSkipped = $stdWmiSkipped
        Findings      = @($findings)
    }
}

# ==============================================================================
# 9) AÇIK PORT / SMB GÜVENLİK TARAYICISI & CANLI LOCALHOST PORT YÖNETİCİSİ
# ==============================================================================
function Get-OpenPortsAndSmbReport {
    param([int]$CurrentPid = $PID)

    $devPorts = @(3000, 3001, 4200, 5000, 5173, 5432, 6379, 8000, 8080, 8081, 8443, 8888, 9000, 27017)
    $procMap  = @{}
    foreach ($pr in @(Get-Process -ErrorAction SilentlyContinue)) {
        $procMap[[int]$pr.Id] = $pr.ProcessName
    }

    $ports = New-Object System.Collections.ArrayList
    $seen  = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($c in @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Sort-Object LocalPort)) {
        $k = "$($c.LocalAddress):$($c.LocalPort):$($c.OwningProcess)"
        if (-not $seen.Add($k)) { continue }
        $pidInt = [int]$c.OwningProcess
        $pName  = if ($procMap.ContainsKey($pidInt)) { $procMap[$pidInt] } else { "PID $pidInt" }
        $isLocal = ($c.LocalAddress -in @("127.0.0.1", "::1"))
        $isDev   = ($devPorts -contains [int]$c.LocalPort)
        $scope   = if ($isLocal) { if ($isDev) { "Localhost (Dev)" } else { "Localhost" } } else { "Dışa Açık ($($c.LocalAddress))" }
        $policy  = Test-ProtectedSystemProcess -ProcessName $pName -ProcessId $pidInt -CurrentPid $CurrentPid

        [void]$ports.Add([PSCustomObject]@{
            Port        = [int]$c.LocalPort
            Address     = [string]$c.LocalAddress
            Scope       = $scope
            IsExternal  = (-not $isLocal)
            IsDevPort   = $isDev
            ProcessId   = $pidInt
            ProcessName = $pName
            Policy      = $policy
        })
    }

    $shares = New-Object System.Collections.ArrayList
    try {
        foreach ($s in @(Get-SmbShare -ErrorAction SilentlyContinue)) {
            $isAdminDefault = ($s.Name -match '^(IPC\$|ADMIN\$|print\$|[A-Z]\$)$')
            [void]$shares.Add([PSCustomObject]@{
                Name        = [string]$s.Name
                Path        = [string]$s.Path
                Description = [string]$s.Description
                IsCustom    = (-not $isAdminDefault)
            })
        }
    } catch { }

    return [PSCustomObject]@{
        Ports  = @($ports)
        Shares = @($shares)
    }
}

# ==============================================================================
# 10) WI-FI KANAL ÇAKIŞMASI & 5/6 GHZ ANALİZCİSİ
# ==============================================================================
function Get-WifiChannelAnalysis {
    $netsh = Join-Path $env:SystemRoot "System32\netsh.exe"
    $res   = Invoke-DiagExternalCmd -FilePath $netsh -Arguments "wlan show networks mode=bssid" -TimeoutMs 10000
    $out   = "$($res.StdOut)"

    $networks = New-Object System.Collections.ArrayList
    $curSsid = ""; $curBssid = ""; $curSig = 0; $curCh = 0; $curRadio = ""

    $flushBssid = {
        if ($curBssid -and $curCh -gt 0) {
            $band = if ($curCh -le 14) { "2.4 GHz" } elseif ($curCh -le 177 -and $curRadio -notmatch '6 GHz|be') { "5 GHz" } else { "5/6 GHz" }
            [void]$networks.Add([PSCustomObject]@{
                Ssid    = if ($curSsid) { $curSsid } else { "(Gizli Ağ)" }
                Bssid   = $curBssid
                Signal  = $curSig
                Channel = $curCh
                Band    = $band
                Radio   = $curRadio
            })
        }
        $curBssid = ""; $curSig = 0; $curCh = 0; $curRadio = ""
    }

    foreach ($ln in ($out -split "`r?`n")) {
        if ($ln -match '^\s*SSID\s+\d+\s*:\s*(.*)$') {
            & $flushBssid
            $curSsid = $Matches[1].Trim()
        } elseif ($ln -match '^\s*BSSID\s+\d+\s*:\s*(.+)$') {
            & $flushBssid
            $curBssid = $Matches[1].Trim()
        } elseif ($ln -match '(?:Signal|Sinyal)\s*:\s*(\d+)\s*%') {
            $curSig = [int]$Matches[1]
        } elseif ($ln -match '(?:Radio type|Radyo türü|Radyo tipi)\s*:\s*(.+)$') {
            $curRadio = $Matches[1].Trim()
        } elseif ($ln -match '(?:Channel|Kanal)\s*:\s*(\d+)') {
            $curCh = [int]$Matches[1]
        }
    }
    & $flushBssid

    # 2.4 GHz en boş kanal önerisi (1, 6, 11 ağırlıklı çakışma skoru)
    $nets24 = @($networks | Where-Object { $_.Band -eq "2.4 GHz" })
    $nets5  = @($networks | Where-Object { $_.Band -ne "2.4 GHz" })
    $scores24 = @{}
    foreach ($cand in @(1, 6, 11)) {
        $score = 0
        foreach ($n in $nets24) {
            $dist = [math]::Abs($n.Channel - $cand)
            if ($dist -eq 0) { $score += (100 + $n.Signal) }
            elseif ($dist -le 4) { $score += [int]((5 - $dist) * 20 + ($n.Signal / 2)) }
        }
        $scores24[$cand] = $score
    }
    $best24 = (@(1, 6, 11) | Sort-Object { $scores24[$_] } | Select-Object -First 1)

    $cand5 = @(36, 40, 44, 48, 149, 153, 157, 161)
    $scores5 = @{}
    foreach ($c5 in $cand5) {
        $scores5[$c5] = @($nets5 | Where-Object { $_.Channel -eq $c5 }).Count
    }
    $best5 = ($cand5 | Sort-Object { $scores5[$_] } | Select-Object -First 1)

    $note = ""
    if ($networks.Count -eq 0) {
        $note = "Çevrede Wi-Fi ağı algılanmadı (Masaüstü Ethernet kullanıyor olabilirsiniz veya Windows 11 Konum İzni kapalı olabilir)."
    }

    return [PSCustomObject]@{
        TotalBssid    = $networks.Count
        Count24       = $nets24.Count
        Count5        = $nets5.Count
        Best24Channel = $best24
        Best5Channel  = $best5
        Scores24      = $scores24
        Networks      = @($networks | Sort-Object Band, Channel, Signal -Descending)
        Note          = $note
    }
}

function Get-WifiPreferredBandState {
    $nics = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceDescription -match 'Wi-?Fi|Wireless|802\.11|WLAN' -or $_.Name -match 'Wi-?Fi' })
    foreach ($n in $nics) {
        $props = @(Get-NetAdapterAdvancedProperty -Name $n.Name -ErrorAction SilentlyContinue)
        $hit = $props | Where-Object {
            ($_.RegistryKeyword -match 'PreferredBand|RoamingPreferredBandType') -or
            ($_.DisplayName -match 'Preferred Band|Tercih Edilen Bant')
        } | Select-Object -First 1
        if ($hit) {
            return [PSCustomObject]@{
                Supported    = $true
                AdapterName  = [string]$n.Name
                DisplayName  = [string]$hit.DisplayName
                CurrentValue = [string]$hit.DisplayValue
                ValidValues  = @($hit.ValidDisplayValues)
            }
        }
    }
    return [PSCustomObject]@{ Supported = $false; AdapterName = ""; DisplayName = ""; CurrentValue = ""; ValidValues = @() }
}

function Set-WifiPreferredBand {
    param(
        [Parameter(Mandatory)][string]$AdapterName,
        [Parameter(Mandatory)][string]$DisplayName,
        [Parameter(Mandatory)][string]$DisplayValue
    )
    Set-NetAdapterAdvancedProperty -Name $AdapterName -DisplayName $DisplayName -DisplayValue $DisplayValue -NoRestart -ErrorAction Stop
    return [PSCustomObject]@{ Success = $true; Value = $DisplayValue }
}

# ==============================================================================
# 11) BUFFERBLOAT & DNS/VPN SIZINTI TESTİ (MTR Hub içinde ConcurrentQueue ile)
# ==============================================================================
function Invoke-BufferbloatTest {
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }
    $pinger = New-Object System.Net.NetworkInformation.Ping
    $wc     = New-Object System.Net.WebClient
    try {
        # 1) Boşta gecikme (5 paket)
        $idleRtts = New-Object System.Collections.ArrayList
        for ($i = 0; $i -lt 5; $i++) {
            try {
                $r = $pinger.Send("1.1.1.1", 1200)
                if ($r.Status -eq "Success") { [void]$idleRtts.Add([double]$r.RoundtripTime) }
            } catch { }
            Start-Sleep -Milliseconds 120
        }
        if ($idleRtts.Count -eq 0) {
            return [PSCustomObject]@{ Success = $false; Message = "İnternet bağlantısı veya 1.1.1.1 ICMP erişimi yok." }
        }
        $idleAvg = [math]::Round((($idleRtts | Measure-Object -Average).Average), 1)

        # 2) Hafif indirme yükü altında gecikme (Cloudflare 5 MB, max 7 sn)
        $wc.Headers.Add("User-Agent", "WinLab/0.1.0-beta")
        $dlTask = $wc.DownloadDataTaskAsync([uri]"https://speed.cloudflare.com/__down?bytes=5000000")
        $loadedRtts = New-Object System.Collections.ArrayList
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        while ((-not $dlTask.IsCompleted) -and $sw.ElapsedMilliseconds -lt 7000 -and $loadedRtts.Count -lt 7) {
            try {
                $r = $pinger.Send("1.1.1.1", 1500)
                if ($r.Status -eq "Success") { [void]$loadedRtts.Add([double]$r.RoundtripTime) }
            } catch { }
            Start-Sleep -Milliseconds 150
        }
        try { if (-not $dlTask.IsCompleted) { $wc.CancelAsync() } } catch { }

        if ($loadedRtts.Count -eq 0) {
            return [PSCustomObject]@{ Success = $false; Message = "Yük altında gecikme ölçülemedi (indirme kaynağına erişilemedi veya çok hızlı bitti). Boşta Ping: $idleAvg ms." }
        }
        $loadAvg = [math]::Round((($loadedRtts | Measure-Object -Average).Average), 1)
        $delta   = [math]::Round(($loadAvg - $idleAvg), 1)
        $grade = if ($delta -lt 5) { "A+ (Mükemmel)" } elseif ($delta -lt 30) { "A (Çok İyi)" } elseif ($delta -lt 60) { "B (İyi)" } elseif ($delta -lt 150) { "C (Orta — Bufferbloat Var)" } else { "D (Yüksek Bufferbloat!)" }

        return [PSCustomObject]@{
            Success     = $true
            IdleAvgMs   = $idleAvg
            LoadedAvgMs = $loadAvg
            DeltaMs     = $delta
            Grade       = $grade
            Message     = "Boşta: $idleAvg ms  ->  Yük Altında: $loadAvg ms  (Fark: +$delta ms)  |  Not: $grade"
        }
    } finally {
        try { $wc.Dispose() } catch { }
        try { $pinger.Dispose() } catch { }
    }
}

function Get-DnsVpnLeakReport {
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }
    $httpGet = {
        param([string]$Url)
        try {
            $req = [System.Net.HttpWebRequest]::Create($Url)
            $req.Timeout = 4500
            $req.ReadWriteTimeout = 4500
            $req.UserAgent = "WinLab/0.1.0-beta"
            $resp = $req.GetResponse()
            try {
                $sr = New-Object System.IO.StreamReader($resp.GetResponseStream())
                return $sr.ReadToEnd().Trim()
            } finally {
                $resp.Close()
            }
        } catch { return $null }
    }

    $pubV4 = & $httpGet "https://api4.ipify.org"
    $pubV6 = & $httpGet "https://api6.ipify.org"

    $activeNics = @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" })
    $vpnNics = @($activeNics | Where-Object { $_.InterfaceDescription -match 'WireGuard|OpenVPN|TAP-Windows|Wintun|NordLynx|Mullvad|Proton|Tailscale|ZeroTier|Cisco|VPN' -or $_.Name -match 'VPN|WireGuard|Tailscale' })
    $hasVpn = ($vpnNics.Count -gt 0)

    $dnsList = New-Object System.Collections.ArrayList
    $ipv6EnabledNics = New-Object System.Collections.ArrayList
    foreach ($n in $activeNics) {
        $d4 = @(Get-DnsClientServerAddress -InterfaceIndex $n.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty ServerAddresses)
        $d6 = @(Get-DnsClientServerAddress -InterfaceIndex $n.ifIndex -AddressFamily IPv6 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty ServerAddresses | Where-Object { $_ -notmatch '^fec0:' })
        if ($d4.Count -gt 0 -or $d6.Count -gt 0) {
            [void]$dnsList.Add("$($n.Name): IPv4=[$($d4 -join ', ')]  IPv6=[$($d6 -join ', ')]")
        }
        try {
            $b6 = Get-NetAdapterBinding -Name $n.Name -ComponentID "ms_tcpip6" -ErrorAction SilentlyContinue
            if ($b6 -and $b6.Enabled) { [void]$ipv6EnabledNics.Add($n.Name) }
        } catch { }
    }

    $warnings = New-Object System.Collections.ArrayList
    if ($hasVpn -and $pubV6) {
        [void]$warnings.Add("⚠ VPN aktif görünüyor ancak genel IPv6 adresiniz ($pubV6) dışarıya görünüyor — IPv6 sızıntı riski!")
    }
    if ($hasVpn -and ($dnsList -join " ") -match '192\.168\.|10\.0\.0\.1|192\.168\.1\.1') {
        [void]$warnings.Add("⚠ VPN aktifken yerel modem DNS (192.168.x.x) kullanılıyor — DNS sızıntı riski!")
    }
    if ($warnings.Count -eq 0) {
        [void]$warnings.Add("✓ Belirgin bir DNS veya IPv6 VPN sızıntı riski tespit edilmedi.")
    }

    return [PSCustomObject]@{
        PublicIPv4      = if ($pubV4) { $pubV4 } else { "(Erişilemedi / Çevrimdışı)" }
        PublicIPv6      = if ($pubV6) { $pubV6 } else { "(IPv6 Yok / Kapalı)" }
        VpnActive       = $hasVpn
        VpnAdapters     = @($vpnNics | ForEach-Object { $_.Name })
        DnsSummary      = @($dnsList)
        Ipv6EnabledNics = @($ipv6EnabledNics)
        Warnings        = @($warnings)
    }
}
