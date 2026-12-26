# ==============================================================================
# WinLab v0.1.0-beta — Faz 3: Ölçüm, Teşhis & Donanım Lab Ortak Motoru
# Saf PowerShell 5.1 iş mantığı (sıfır WPF bağımlılığı, -LiteralPath güvenli)
# ==============================================================================

function Invoke-DiagExternalCmd {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [string]$Arguments = "",
        [int]$TimeoutMs = 15000
    )

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName               = $FilePath
    $psi.Arguments              = $Arguments
    $psi.UseShellExecute        = $false
    $psi.CreateNoWindow         = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError  = $true
    try {
        $oemCp = [System.Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage
        if ($oemCp -gt 0) {
            $enc = [System.Text.Encoding]::GetEncoding($oemCp)
            $psi.StandardOutputEncoding = $enc
            $psi.StandardErrorEncoding  = $enc
        }
    } catch { }

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi
    try {
        [void]$proc.Start()
        $outTask = $proc.StandardOutput.ReadToEndAsync()
        $errTask = $proc.StandardError.ReadToEndAsync()
        $exited  = $proc.WaitForExit($TimeoutMs)
        if (-not $exited) {
            try { $proc.Kill() } catch { }
            return [PSCustomObject]@{ ExitCode = -1; StdOut = ""; StdErr = "Zaman aşımı ($TimeoutMs ms)"; TimedOut = $true }
        }
        $proc.WaitForExit()
        $stdOut = ""
        $stdErr = ""
        try { $stdOut = $outTask.GetAwaiter().GetResult() } catch { }
        try { $stdErr = $errTask.GetAwaiter().GetResult() } catch { }
        return [PSCustomObject]@{ ExitCode = [int]$proc.ExitCode; StdOut = $stdOut; StdErr = $stdErr; TimedOut = $false }
    }
    catch {
        return [PSCustomObject]@{ ExitCode = -1; StdOut = ""; StdErr = $_.Exception.Message; TimedOut = $false }
    }
    finally {
        try { $proc.Dispose() } catch { }
    }
}

function ConvertTo-SafeHtml {
    param([AllowNull()][string]$Text)
    if ($null -eq $Text) { return "" }
    return [System.Net.WebUtility]::HtmlEncode($Text)
}

# ==============================================================================
# 1) ÖNCE / SONRA PERFORMANS KARNESİ
# ==============================================================================
function Get-PerfBenchmarkSnapshot {
    param([string]$Label = "")

    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $totalRamMB = 0; $freeRamMB = 0; $usedRamMB = 0; $usedRamPct = 0.0
    $lastBootStr = ""; $uptimeMin = 0
    if ($os) {
        $totalRamMB = [int][math]::Round($os.TotalVisibleMemorySize / 1024.0)
        $freeRamMB  = [int][math]::Round($os.FreePhysicalMemory / 1024.0)
        $usedRamMB  = [int][math]::Max(0, ($totalRamMB - $freeRamMB))
        if ($totalRamMB -gt 0) { $usedRamPct = [math]::Round(($usedRamMB / $totalRamMB) * 100.0, 1) }
        if ($os.LastBootUpTime) {
            $lastBootStr = $os.LastBootUpTime.ToString("dd.MM.yyyy HH:mm")
            $uptimeMin   = [int][math]::Round(((Get-Date) - $os.LastBootUpTime).TotalMinutes)
        }
    }

    # Boot Süresi (Event 100 -> fallback null)
    $bootSec = $null
    $bootSrc = "Event 100 bulunamadı"
    try {
        $ev100 = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Diagnostics-Performance/Operational'; Id = 100 } -MaxEvents 1 -ErrorAction Stop
        if ($ev100) {
            [xml]$x = $ev100.ToXml()
            $bootMs = ($x.Event.EventData.Data | Where-Object { $_.Name -eq 'BootTime' }).'#text'
            if ($bootMs) {
                $bootSec = [math]::Round(([double]$bootMs) / 1000.0, 2)
                $bootSrc = "Event 100 ($($ev100.TimeCreated.ToString('dd.MM HH:mm')))"
            }
        }
    } catch { }

    $procCount = @(Get-Process -ErrorAction SilentlyContinue).Count
    $svcs      = @(Get-Service -ErrorAction SilentlyContinue)
    $runSvcs   = @($svcs | Where-Object { "$($_.Status)" -eq "Running" }).Count

    # Ortalama Ping (1.1.1.1 -> fallback 8.8.8.8 -> çevrimdışı güvenli)
    $avgPing    = $null
    $pingTarget = "1.1.1.1"
    $pingStatus = "Çevrimdışı / Erişilemiyor"
    $pinger = New-Object System.Net.NetworkInformation.Ping
    try {
        foreach ($hostIp in @("1.1.1.1", "8.8.8.8")) {
            $rtts = New-Object System.Collections.ArrayList
            for ($k = 0; $k -lt 3; $k++) {
                try {
                    $rep = $pinger.Send($hostIp, 1000)
                    if ($rep.Status -eq "Success") { [void]$rtts.Add([double]$rep.RoundtripTime) }
                } catch { }
            }
            if ($rtts.Count -gt 0) {
                $avgPing    = [math]::Round((($rtts | Measure-Object -Average).Average), 1)
                $pingTarget = $hostIp
                $pingStatus = "OK ($($rtts.Count)/3 paket)"
                break
            }
        }
    } finally {
        try { $pinger.Dispose() } catch { }
    }

    return [PSCustomObject]@{
        Timestamp           = (Get-Date -Format "o")
        DisplayTime         = (Get-Date -Format "dd.MM.yyyy HH:mm:ss")
        Label               = if ([string]::IsNullOrWhiteSpace($Label)) { "Ölçüm" } else { $Label }
        BootSec             = $bootSec
        BootSource          = $bootSrc
        LastBootUpTime      = $lastBootStr
        UptimeMinutes       = $uptimeMin
        TotalRamMB          = $totalRamMB
        FreeRamMB           = $freeRamMB
        UsedRamMB           = $usedRamMB
        UsedRamPct          = $usedRamPct
        ProcessCount        = $procCount
        RunningServiceCount = $runSvcs
        TotalServiceCount   = $svcs.Count
        AvgPingMs           = $avgPing
        PingTarget          = $pingTarget
        PingStatus          = $pingStatus
    }
}

function Get-PerfBenchmarkStore {
    param([Parameter(Mandatory)][string]$FilePath)
    if (-not (Test-Path -LiteralPath $FilePath)) {
        return [PSCustomObject]@{ version = 1; baseline = $null; history = @() }
    }
    try {
        $raw = Get-Content -LiteralPath $FilePath -Raw -Encoding UTF8 -ErrorAction Stop
        if ([string]::IsNullOrWhiteSpace($raw)) {
            return [PSCustomObject]@{ version = 1; baseline = $null; history = @() }
        }
        $obj = $raw | ConvertFrom-Json -ErrorAction Stop
        $bl  = if ($obj.PSObject.Properties.Name -contains "baseline") { $obj.baseline } else { $null }
        $his = if ($obj.PSObject.Properties.Name -contains "history" -and $obj.history) { @($obj.history) } else { @() }
        return [PSCustomObject]@{ version = 1; baseline = $bl; history = $his }
    } catch {
        return [PSCustomObject]@{ version = 1; baseline = $null; history = @() }
    }
}

function Save-PerfBenchmarkEntry {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [Parameter(Mandatory)]$Snapshot,
        [switch]$AsBaseline
    )
    $parent = Split-Path -Path $FilePath -Parent
    if ($parent) { [void][System.IO.Directory]::CreateDirectory($parent) }
    $store = Get-PerfBenchmarkStore -FilePath $FilePath
    $hist  = New-Object System.Collections.ArrayList
    foreach ($h in @($store.history)) { [void]$hist.Add($h) }
    [void]$hist.Add($Snapshot)
    while ($hist.Count -gt 30) { $hist.RemoveAt(0) }

    $newBaseline = if ($AsBaseline) { $Snapshot } else { $store.baseline }
    $payload = [ordered]@{
        version  = 1
        baseline = $newBaseline
        history  = @($hist)
    }
    $json = $payload | ConvertTo-Json -Depth 6
    Set-Content -LiteralPath $FilePath -Value $json -Encoding UTF8
    return [PSCustomObject]@{ version = 1; baseline = $newBaseline; history = @($hist) }
}

function Compare-PerfBenchmarks {
    param($Baseline, $Current)

    $rows = New-Object System.Collections.ArrayList
    if (-not $Baseline -or -not $Current) { return @() }

    $addRow = {
        param([string]$Metric, $ValBefore, $ValAfter, [string]$Unit, [bool]$LowerIsBetter, [string]$NullText = "Yok")
        $bTxt = if ($null -ne $ValBefore) { "$ValBefore $Unit".Trim() } else { $NullText }
        $aTxt = if ($null -ne $ValAfter)  { "$ValAfter $Unit".Trim() }  else { $NullText }
        $dTxt = "—"; $dir = "Neutral"
        if ($null -ne $ValBefore -and $null -ne $ValAfter) {
            $diff = [math]::Round(([double]$ValAfter - [double]$ValBefore), 2)
            if ($diff -eq 0) {
                $dTxt = "0 $Unit (Değişmedi)".Trim()
                $dir  = "Neutral"
            } else {
                $sign = if ($diff -gt 0) { "+" } else { "" }
                $dTxt = "${sign}${diff} $Unit".Trim()
                if ($LowerIsBetter) {
                    $dir = if ($diff -lt 0) { "Improved" } else { "Worsened" }
                } else {
                    $dir = if ($diff -gt 0) { "Improved" } else { "Worsened" }
                }
            }
        }
        [void]$rows.Add([PSCustomObject]@{
            Metric     = $Metric
            BeforeText = $bTxt
            AfterText  = $aTxt
            DeltaText  = $dTxt
            Direction  = $dir
        })
    }

    & $addRow "Açılış Süresi (Boot Time)"   $Baseline.BootSec             $Current.BootSec             "sn" $true  "Kayıt Yok"
    & $addRow "Boşta RAM (Kullanılabilir)"  $Baseline.FreeRamMB           $Current.FreeRamMB           "MB" $false "—"
    & $addRow "Kullanılan RAM"              $Baseline.UsedRamMB           $Current.UsedRamMB           "MB" $true  "—"
    & $addRow "RAM Kullanım Oranı"          $Baseline.UsedRamPct          $Current.UsedRamPct          "%"  $true  "—"
    & $addRow "Çalışan İşlem (Process)"     $Baseline.ProcessCount        $Current.ProcessCount        ""   $true  "—"
    & $addRow "Çalışan Servis"              $Baseline.RunningServiceCount $Current.RunningServiceCount ""   $true  "—"
    & $addRow "Ortalama Ping ($($Current.PingTarget))" $Baseline.AvgPingMs $Current.AvgPingMs          "ms" $true  "Çevrimdışı"

    return @($rows)
}

# ==============================================================================
# 2) EVENT VIEWER TÜRKÇE ÇEVİRMENİ
# ==============================================================================
function Get-TranslatedEventLogs {
    param(
        [int]$Days = 14,
        [int]$MaxPerLog = 120
    )

    $since = (Get-Date).AddDays(-[math]::Abs($Days))
    $allRaw = New-Object System.Collections.ArrayList

    foreach ($logName in @("System", "Application")) {
        try {
            $evs = @(Get-WinEvent -FilterHashtable @{ LogName = $logName; Level = @(1, 2); StartTime = $since } -MaxEvents $MaxPerLog -ErrorAction Stop)
            foreach ($ev in $evs) { [void]$allRaw.Add($ev) }
        } catch { }
    }

    $critCnt = 0
    $errCnt  = 0
    $translated = New-Object System.Collections.ArrayList

    foreach ($ev in ($allRaw | Sort-Object TimeCreated -Descending)) {
        $lvl = [int]$ev.Level
        if ($lvl -eq 1) { $critCnt++ } else { $errCnt++ }
        $lvlText = if ($lvl -eq 1) { "KRİTİK" } else { "HATA" }
        $prov = "$($ev.ProviderName)"
        $eid  = [int]$ev.Id
        $msg  = if ($ev.Message) { ($ev.Message -replace "`r|`n", " ").Trim() } else { "" }
        $snip = if ($msg.Length -gt 150) { $msg.Substring(0, 150) + "..." } else { $msg }

        $cat = "Genel Sistem"
        $what = "Sistem/Uygulama hatası kaydedildi ($prov, ID $eid)."
        $cause = "Detay için olay özetini veya ilgili yazılımın güncelliğini kontrol edin."

        if ($prov -match 'Kernel-Power' -and $eid -eq 41) {
            $cat = "Güç / Çökme"
            $what = "Bilgisayar düzgün kapatılmadan aniden kapandı veya yeniden başladı."
            $cause = "Elektrik/PSU kesintisi, kararsız RAM XMP/Undervolt, aşırı ısınma veya güç düğmesine basılı tutma."
        } elseif ($prov -match 'EventLog' -and $eid -eq 6008) {
            $cat = "Güç / Çökme"
            $what = "Önceki sistem kapanışı beklenmedik şekilde gerçekleşti."
            $cause = "Ani kilitlenme, mavi ekran veya güç kaybı sonrası açılışta kaydedilir."
        } elseif ($prov -match 'WHEA-Logger') {
            $cat = "Donanım (CPU/RAM)"
            $what = "Donanım seviyesinde kritik işlemci/bellek/PCIe hatası (WHEA ID $eid)."
            $cause = "Kararsız CPU overclock/undervolt, arızalı RAM/XMP profili veya anakart BIOS/chipset sürücüsü."
        } elseif ($prov -match 'nvlddmkm') {
            $cat = "Ekran Kartı (NVIDIA)"
            $what = "NVIDIA ekran kartı sürücüsü yanıt vermeyi kesti veya çöktü (ID $eid)."
            $cause = "Bozuk GPU sürücüsü (DDU ile temiz kurulum önerilir), aşırı GPU OC veya güç kablosu yetersizliği."
        } elseif ($prov -match 'amdkmdag|amdwddmg|amduw23g') {
            $cat = "Ekran Kartı (AMD)"
            $what = "AMD Radeon ekran kartı sürücüsü zaman aşımına uğradı veya sıfırlandı (ID $eid)."
            $cause = "Bozuk Adrenalin sürücüsü, MPO/ULPS çakışması veya kararsız VRAM/GPU ayarı."
        } elseif ($eid -eq 4101 -or $prov -match '^Display$|igfx') {
            $cat = "Ekran Kartı (GPU)"
            $what = "Görüntü sürücüsü yanıt vermeyi kesti ve başarıyla kurtarıldı (TDR 4101)."
            $cause = "Oyun/tarayıcı GPU zaman aşımı, eski sürücü veya yüksek sıcaklık."
        } elseif ($prov -match '^(disk|Ntfs|stornvme|volmgr|iaStor|partmgr)$') {
            $cat = "Disk / Depolama"
            $what = "Disk veya dosya sistemi okuma/yazma hatası ($prov, ID $eid)."
            $cause = "Bozuk sektör/SSD aşınması (S.M.A.R.T. kontrol edin), gevşek SATA/NVMe bağlantısı veya NTFS bozulması (chkdsk)."
        } elseif ($prov -match 'BugCheck|WER-SystemErrorReporting' -and $eid -eq 1001) {
            $cat = "Mavi Ekran (BSOD)"
            $what = "Windows mavi ekran (BugCheck) ile çöktü ve hata dökümü oluşturdu."
            $cause = "Uyumsuz çekirdek sürücüsü, anti-cheat yazılımı veya RAM/depolama hatası (Minidump incelenmeli)."
        } elseif ($prov -match 'DistributedCOM|DCOM') {
            $cat = "Windows / DCOM"
            $what = "Bir arka plan Windows bileşeni DCOM izin veya zaman aşımı hatası verdi (ID $eid)."
            $cause = "Çoğunlukla zararsızdır; bir servis/uygulama geç yanıt verdiğinde veya devre dışı bırakıldığında oluşur."
        } elseif ($prov -match 'Service Control Manager') {
            $cat = "Servisler"
            $what = "Bir Windows servisi başlatılamadı veya beklenmedik şekilde durdu (ID $eid)."
            $cause = "Bağımlı servisin kapalı olması, bozuk program kurulumu veya zaman aşımı."
        } elseif ($prov -match 'Application Error' -and $eid -eq 1000) {
            $cat = "Uygulama Çökmesi"
            $exeMatch = [regex]::Match($msg, '([A-Za-z0-9_\-\.]+\.exe)')
            $exeName = if ($exeMatch.Success) { $exeMatch.Groups[1].Value } else { "Bir uygulama" }
            $what = "'$exeName' beklenmedik bir hata nedeniyle kapandı (Event 1000)."
            $cause = "Uygulama içi hata, eksik VC++/.NET DLL, bozuk oyun dosyası veya overlay (RTSS/Discord) çakışması."
        } elseif ($prov -match 'Application Hang' -and $eid -eq 1002) {
            $cat = "Uygulama Donması"
            $what = "Bir program Windows ile etkileşimi kesti ve dondu (Event 1002)."
            $cause = "Disk/GPU beklemesi, ağır eklenti veya yanıt vermeyen uygulama kilitlenmesi."
        } elseif ($prov -match 'TPM') {
            $cat = "Güvenlik (TPM)"
            $what = "TPM güvenlik modülü iletişim/anahtar hatası bildirdi (ID $eid)."
            $cause = "Eski anakart BIOS/AGESA sürümü veya fTPM geçici takılması."
        } elseif ($prov -match 'DNS Client' -and $eid -eq 1014) {
            $cat = "Ağ / DNS"
            $what = "DNS sunucusu alan adı çözümlemesine zamanında yanıt vermedi (ID 1014)."
            $cause = "Geçici internet kopması, ISS DNS yavaşlığı veya VPN/Firewall engeli."
        } elseif ($prov -match 'WindowsUpdateClient') {
            $cat = "Windows Update"
            $what = "Bir Windows güncellemesi indirilemedi veya kurulamadı (ID $eid)."
            $cause = "Bozuk SoftwareDistribution önbelleği, internet kesintisi veya engellenmiş güncelleme servisi."
        }

        [void]$translated.Add([PSCustomObject]@{
            Date         = $ev.TimeCreated.ToString("dd.MM.yyyy HH:mm")
            LogName      = $ev.LogName
            LevelText    = $lvlText
            Provider     = $prov
            EventId      = $eid
            Category     = $cat
            WhatHappened = $what
            LikelyCause  = $cause
            Snippet      = $snip
        })
    }

    # Aynı (Provider + EventId + Category) olayları özet tablosu için grupla
    $grpMap = @{}
    foreach ($t in $translated) {
        $gk = "$($t.Provider)|$($t.EventId)|$($t.Category)"
        if (-not $grpMap.ContainsKey($gk)) {
            $grpMap[$gk] = [PSCustomObject]@{
                LatestDate   = $t.Date
                LevelText    = $t.LevelText
                Provider     = $t.Provider
                EventId      = $t.EventId
                Category     = $t.Category
                Count        = 1
                WhatHappened = $t.WhatHappened
                LikelyCause  = $t.LikelyCause
            }
        } else {
            $grpMap[$gk].Count++
        }
    }
    $summaryGroups = @($grpMap.Values | Sort-Object Count -Descending)

    return [PSCustomObject]@{
        TotalScanned  = $translated.Count
        CriticalCount = $critCnt
        ErrorCount    = $errCnt
        SummaryGroups = $summaryGroups
        RecentEntries = @($translated | Select-Object -First 80)
    }
}

# ==============================================================================
# 4) MODERN STANDBY & UYKU SIZINTISI ANALİZCİSİ
# ==============================================================================
function Get-SleepWakeAnalysis {
    $powercfg = Join-Path $env:SystemRoot "System32\powercfg.exe"

    $aRes    = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/a" -TimeoutMs 8000
    $lwRes   = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/lastwake" -TimeoutMs 8000
    $waRes   = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/devicequery wake_armed" -TimeoutMs 8000
    $wtRes   = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/waketimers" -TimeoutMs 8000

    $aOut = "$($aRes.StdOut)"
    $sleepMode = "Klasik Uyku (S3)"
    $isModernStandby = $false
    if ($aOut -match 'Standby \(S0 Low Power Idle\)|S0 Düşük Güç Boşta|S0 Low Power') {
        $isModernStandby = $true
        $sleepMode = "Modern Standby (S0 Düşük Güç Boşta)"
    } elseif ($aOut -match 'Standby \(S3\)|Bekleme \(S3\)') {
        $sleepMode = "Klasik Uyku (S3)"
    }

    $armedDevices = New-Object System.Collections.ArrayList
    foreach ($ln in ($waRes.StdOut -split "`r?`n")) {
        $tr = $ln.Trim()
        if ([string]::IsNullOrWhiteSpace($tr)) { continue }
        if ($tr -match '^(NONE|YOK)$') { continue }
        [void]$armedDevices.Add($tr)
    }

    $lastWakeLines = @($lwRes.StdOut -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
    $wakeTimerLines = @($wtRes.StdOut -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })

    # Opsiyonel SleepStudy (S0 Modern Standby destekleyen sistemlerde kısa timeout ile)
    $sleepStudySummary = "Bu sistemde S0 Modern Standby SleepStudy raporu desteklenmiyor (Masaüstü / S3 uyku sistemi)."
    if ($isModernStandby) {
        $tmpHtml = Join-Path $env:TEMP ("md_sleepstudy_" + [guid]::NewGuid().ToString("N") + ".html")
        try {
            $ssRes = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/sleepstudy /output `"$tmpHtml`" /duration 3" -TimeoutMs 10000
            if ((-not $ssRes.TimedOut) -and (Test-Path -LiteralPath $tmpHtml)) {
                $htmlRaw = Get-Content -LiteralPath $tmpHtml -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
                if ($htmlRaw) {
                    $offenders = New-Object System.Collections.ArrayList
                    $offMatches = [regex]::Matches($htmlRaw, '"Name"\s*:\s*"([^"]{3,80})"[^\}]{0,200}"ActiveTime"\s*:\s*(\d+)')
                    $seenOff = New-Object 'System.Collections.Generic.HashSet[string]'
                    foreach ($om in $offMatches) {
                        $nm = $om.Groups[1].Value
                        if ($seenOff.Add($nm) -and $offenders.Count -lt 8) {
                            [void]$offenders.Add($nm)
                        }
                    }
                    $drainMatches = [regex]::Matches($htmlRaw, '"DrainRate"\s*:\s*(\d+)')
                    $maxDrain = 0
                    foreach ($dm in $drainMatches) {
                        $v = [int]$dm.Groups[1].Value
                        if ($v -gt $maxDrain) { $maxDrain = $v }
                    }
                    if ($offenders.Count -gt 0 -or $maxDrain -gt 0) {
                        $drTxt = if ($maxDrain -gt 0) { "En yüksek uyku tüketimi: ~$maxDrain mW. " } else { "" }
                        $ofTxt = if ($offenders.Count -gt 0) { "Uykuda en aktif bileşenler: " + ($offenders -join ", ") } else { "Aktif sızıntı bileşeni tespit edilmedi." }
                        $sleepStudySummary = "${drTxt}${ofTxt}"
                    } else {
                        $sleepStudySummary = "SleepStudy raporu üretildi; son 3 günde belirgin Modern Standby sızıntı kaydı bulunmadı."
                    }
                }
            } else {
                $sleepStudySummary = "SleepStudy raporu alınamadı (yönetici izni veya son 3 günde S0 uyku oturumu yok)."
            }
        } catch {
            $sleepStudySummary = "SleepStudy okunamadı: $($_.Exception.Message)"
        } finally {
            if (Test-Path -LiteralPath $tmpHtml) {
                Remove-Item -LiteralPath $tmpHtml -Force -ErrorAction SilentlyContinue
            }
        }
    }

    # Sade Türkçe öneriler
    $tips = New-Object System.Collections.ArrayList
    foreach ($dev in $armedDevices) {
        if ($dev -match 'Ethernet|Network|Wi-Fi|Wireless|LAN|Realtek|Intel.*Connection|PCIe GBE') {
            [void]$tips.Add("Ağ kartı ('$dev') bilgisayarı uykudan uyandırmaya yetkili — Aygıt Yöneticisi > Güç Yönetimi'nden kapatılabilir.")
        } elseif ($dev -match 'Mouse|Fare|HID-compliant mouse') {
            [void]$tips.Add("Mouse ('$dev') ufak titreşimlerde bile PC'yi uyandırabilir.")
        }
    }
    if ($isModernStandby) {
        [void]$tips.Add("Laptop Modern Standby (S0) kullanıyor — çantada ısınma/şarj bitmesi yaşıyorsanız Ana listedeki 'Modern Standby Ağ Bağlantısını Kapat' ayarını uygulayın.")
    }
    if ($tips.Count -eq 0) {
        [void]$tips.Add("Uyku uyandırma yapılandırmasında belirgin bir sızıntı riski görünmüyor.")
    }

    return [PSCustomObject]@{
        SleepMode         = $sleepMode
        IsModernStandby   = $isModernStandby
        ArmedDevices      = @($armedDevices)
        LastWakeLines     = @($lastWakeLines)
        WakeTimerLines    = @($wakeTimerLines)
        SleepStudySummary = $sleepStudySummary
        Tips              = @($tips)
    }
}

# ==============================================================================
# 5) RAM SIZINTISI İZLEYİCİ YARDIMCILARI
# ==============================================================================
function Test-ProtectedSystemProcess {
    param(
        [string]$ProcessName,
        [int]$ProcessId = 0,
        [int]$CurrentPid = $PID
    )
    if ($ProcessId -le 4 -or $ProcessId -eq $CurrentPid) { return "Protected" }
    $n = "$ProcessName".ToLower()
    if ($n -eq "explorer") { return "RestartOnly" }

    $protectedList = @(
        "system", "idle", "registry", "memory compression", "smss", "csrss", "wininit",
        "winlogon", "services", "lsass", "lsaiso", "svchost", "dwm", "fontdrvhost",
        "sihost", "ctfmon", "taskhostw", "runtimebroker", "shellexperiencehost",
        "startmenuexperiencehost", "securityhealthservice", "msmpeng", "nissrv",
        "wmiprvse", "audiodg", "spoolsv", "searchindexer", "dllhost", "conhost",
        "powershell", "pwsh", "ntoskrnl"
    )
    if ($protectedList -contains $n) { return "Protected" }
    return "KillOrRestart"
}

function Get-RamProcessSample {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $usedPct = 0.0; $usedMB = 0; $totalMB = 0
    if ($os -and $os.TotalVisibleMemorySize -gt 0) {
        $totalMB = [int][math]::Round($os.TotalVisibleMemorySize / 1024.0)
        $usedMB  = [int][math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1024.0)
        $usedPct = [math]::Round(($usedMB / $totalMB) * 100.0, 1)
    }
    $procs = New-Object System.Collections.ArrayList
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        $wsMB = [math]::Round($p.WorkingSet64 / 1MB, 1)
        if ($wsMB -lt 5) { continue }
        $path = ""
        try { if ($p.Path) { $path = [string]$p.Path } } catch { }
        [void]$procs.Add([PSCustomObject]@{
            Key     = "$($p.Id):$($p.ProcessName)"
            Id      = [int]$p.Id
            Name    = [string]$p.ProcessName
            RamMB   = $wsMB
            ExePath = $path
        })
    }
    return [PSCustomObject]@{
        SampleTime = (Get-Date -Format "HH:mm:ss")
        TotalRamMB = $totalMB
        UsedRamMB  = $usedMB
        UsedRamPct = $usedPct
        Processes  = @($procs)
    }
}

# ==============================================================================
# 7) VBS / BELLEK BÜTÜNLÜĞÜ (HVCI) & BOOT (BCD) YÖNETİCİSİ
# ==============================================================================
function Get-VbsAndBcdState {
    $vbsStatus = 0
    $vbsText   = "Kapalı (Etkin Değil)"
    $hvciRunning = $false
    try {
        $dg = Get-CimInstance -Namespace "root\Microsoft\Windows\DeviceGuard" -ClassName "Win32_DeviceGuard" -ErrorAction Stop | Select-Object -First 1
        if ($dg) {
            $vbsStatus = [int]$dg.VirtualizationBasedSecurityStatus
            $vbsText = switch ($vbsStatus) {
                2 { "Çalışıyor (Aktif)" }
                1 { "Etkin (Çalışmıyor)" }
                default { "Kapalı" }
            }
            if ($dg.SecurityServicesRunning -and (@($dg.SecurityServicesRunning) -contains 2)) {
                $hvciRunning = $true
            }
        }
    } catch {
        $vbsText = "Okunamadı / Desteklenmiyor"
    }

    $hvciRegPath = "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity"
    $hvciRegEnabled = $false
    try {
        if (Test-Path -LiteralPath $hvciRegPath) {
            $v = (Get-ItemProperty -LiteralPath $hvciRegPath -Name "Enabled" -ErrorAction SilentlyContinue).Enabled
            if ($v -eq 1) { $hvciRegEnabled = $true }
        }
    } catch { }

    $bcdedit = Join-Path $env:SystemRoot "System32\bcdedit.exe"
    $curRes  = Invoke-DiagExternalCmd -FilePath $bcdedit -Arguments "/enum {current}" -TimeoutMs 8000
    $mgrRes  = Invoke-DiagExternalCmd -FilePath $bcdedit -Arguments "/enum {bootmgr}" -TimeoutMs 8000

    $hypLaunch = "Belirtilmemiş (Varsayılan)"
    $mHyp = [regex]::Match("$($curRes.StdOut)", '(?im)^\s*hypervisorlaunchtype\s+(\S+)')
    if ($mHyp.Success) { $hypLaunch = $mHyp.Groups[1].Value }

    $bootTimeout = $null
    $mTo = [regex]::Match("$($mgrRes.StdOut)", '(?im)^\s*timeout\s+(\d+)')
    if ($mTo.Success) { $bootTimeout = [int]$mTo.Groups[1].Value }

    return [PSCustomObject]@{
        VbsStatusCode        = $vbsStatus
        VbsStatusText        = $vbsText
        HvciRunning          = $hvciRunning
        HvciRegistryEnabled  = $hvciRegEnabled
        HypervisorLaunchType = $hypLaunch
        BootTimeoutSec       = $bootTimeout
        BcdAccessible        = ($curRes.ExitCode -eq 0 -or $mgrRes.ExitCode -eq 0)
    }
}

function Set-HvciState {
    param([bool]$Enable)
    $hvciRegPath = "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity"
    if (-not (Test-Path -LiteralPath $hvciRegPath)) {
        New-Item -Path $hvciRegPath -Force -ErrorAction Stop | Out-Null
    }
    $val = if ($Enable) { 1 } else { 0 }
    Set-ItemProperty -LiteralPath $hvciRegPath -Name "Enabled" -Value ([int32]$val) -Type DWord -Force -ErrorAction Stop
    return [PSCustomObject]@{ Success = $true; Enabled = $Enable }
}

function Set-BcdBootTimeout {
    param([int]$Seconds)
    if ($Seconds -lt 3 -or $Seconds -gt 30) {
        throw "Açılış zaman aşımı (timeout) güvenlik nedeniyle 3 ile 30 saniye arasında olmalıdır."
    }
    $bcdedit = Join-Path $env:SystemRoot "System32\bcdedit.exe"
    $res = Invoke-DiagExternalCmd -FilePath $bcdedit -Arguments "/timeout $Seconds" -TimeoutMs 8000
    if ($res.ExitCode -ne 0) {
        throw "bcdedit /timeout başarısız oldu (Kod $($res.ExitCode)): $($res.StdErr) $($res.StdOut)"
    }
    return [PSCustomObject]@{ Success = $true; Seconds = $Seconds }
}

# ==============================================================================
# 10) HAYALET (GHOST) AYGIT TEMİZLEYİCİ
# ==============================================================================
function Get-GhostPnpDevices {
    param([string]$ClassFilter = "Tümü")

    $excludedClasses = @("System", "Processor", "Computer", "Volume", "Firmware", "SecurityDevices", "Memory", "SoftwareComponent", "SystemDevices", "VolumeSnapshot")
    $all = @(Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object { ($_.Present -eq $false) -or ("$($_.Status)" -eq "Unknown") })

    $list = New-Object System.Collections.ArrayList
    foreach ($d in $all) {
        if (-not $d.InstanceId) { continue }
        $cls = if ($d.Class) { [string]$d.Class } else { "Diğer" }
        if ($excludedClasses -contains $cls) { continue }
        if ($d.InstanceId -match '^(HTREE\\ROOT|ACPI_HAL\\|ROOT\\)') { continue }

        $matchesFilter = switch ($ClassFilter) {
            "USB"                 { $cls -match '^USB' -or $d.InstanceId -match '^USB' }
            "Monitör / Ekran"     { $cls -in @("Monitor", "Display") }
            "Ses (Audio / MEDIA)" { $cls -in @("AudioEndpoint", "MEDIA", "Sound") }
            "Ağ (Net)"            { $cls -eq "Net" }
            "Klavye / Mouse (HID)"{ $cls -in @("HIDClass", "Keyboard", "Mouse") }
            "Bluetooth"           { $cls -match 'Bluetooth' }
            "Disk / Depolama"     { $cls -in @("DiskDrive", "WPD", "USBSTOR") }
            default               { $true }
        }
        if (-not $matchesFilter) { continue }

        $fname = if (-not [string]::IsNullOrWhiteSpace($d.FriendlyName)) { [string]$d.FriendlyName } else { [string]$d.InstanceId }
        [void]$list.Add([PSCustomObject]@{
            FriendlyName = $fname
            Class        = $cls
            Status       = "$($d.Status)"
            InstanceId   = [string]$d.InstanceId
        })
    }

    return @($list | Sort-Object Class, FriendlyName)
}

# ==============================================================================
# 6) GİZLİ CPU GÜÇ & SICAKLIK STÜDYOSU (powercfg /qh dil-bağımsız GUID)
# ==============================================================================
function Get-HiddenCpuPowerSettings {
    $powercfg = Join-Path $env:SystemRoot "System32\powercfg.exe"
    $subProc  = "54533251-82be-4824-96c1-47b60b740d00"
    $gBoost   = "be337238-0d82-4146-a960-4f3749d470c7"
    $gMaxFreq = "75b0ae3f-bce0-45a7-8c89-c9611c25e100"

    $schRes = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/getactivescheme" -TimeoutMs 8000
    $schTxt = "$($schRes.StdOut)"
    $mGuid  = [regex]::Match($schTxt, '([0-9a-fA-F]{8}-(?:[0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12})')
    $planGuid = if ($mGuid.Success) { $mGuid.Groups[1].Value } else { "SCHEME_CURRENT" }
    $mName  = [regex]::Match($schTxt, '\(([^)]+)\)')
    $planName = if ($mName.Success) { $mName.Groups[1].Value } else { "Aktif Güç Planı" }

    $parseAcDcHex = {
        param([string]$SettingGuid)
        $qRes = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/qh SCHEME_CURRENT $subProc $SettingGuid" -TimeoutMs 8000
        $hexMatches = [regex]::Matches("$($qRes.StdOut)", '0x([0-9a-fA-F]{8})')
        if ($hexMatches.Count -ge 2) {
            $acVal = [Convert]::ToInt32($hexMatches[$hexMatches.Count - 2].Groups[1].Value, 16)
            $dcVal = [Convert]::ToInt32($hexMatches[$hexMatches.Count - 1].Groups[1].Value, 16)
            return [PSCustomObject]@{ AC = $acVal; DC = $dcVal; Found = $true }
        }
        return [PSCustomObject]@{ AC = $null; DC = $null; Found = $false }
    }

    $boostRes = & $parseAcDcHex $gBoost
    $freqRes  = & $parseAcDcHex $gMaxFreq

    $boostNames = @{
        0 = "Devre Dışı (0 — En Serin)"
        1 = "Etkin (1)"
        2 = "Agresif (2 — Windows Varsayılanı)"
        3 = "Verimli Etkin (3)"
        4 = "Verimli Agresif (4 — Dengeli/Serin)"
        5 = "Garantili Agresif (5)"
        6 = "Garantili Verimli Agresif (6)"
    }

    $unhidden = $false
    try {
        $regBoost = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\$subProc\$gBoost"
        if (Test-Path -LiteralPath $regBoost) {
            $attr = (Get-ItemProperty -LiteralPath $regBoost -Name "Attributes" -ErrorAction SilentlyContinue).Attributes
            if ($attr -eq 2) { $unhidden = $true }
        }
    } catch { }

    $acBoostLbl = if ($null -ne $boostRes.AC -and $boostNames.ContainsKey([int]$boostRes.AC)) { $boostNames[[int]$boostRes.AC] } else { "Okunamadı" }
    $dcBoostLbl = if ($null -ne $boostRes.DC -and $boostNames.ContainsKey([int]$boostRes.DC)) { $boostNames[[int]$boostRes.DC] } else { "Okunamadı" }

    return [PSCustomObject]@{
        PlanGuid          = $planGuid
        PlanName          = $planName
        BoostAC           = $boostRes.AC
        BoostDC           = $boostRes.DC
        BoostACLabel      = $acBoostLbl
        BoostDCLabel      = $dcBoostLbl
        MaxFreqAC         = $freqRes.AC
        MaxFreqDC         = $freqRes.DC
        IsUnhiddenInWinUI = $unhidden
    }
}

function Set-HiddenCpuPowerSettings {
    param(
        [Nullable[int]]$BoostAC = $null,
        [Nullable[int]]$BoostDC = $null,
        [Nullable[int]]$MaxFreqAC = $null,
        [Nullable[int]]$MaxFreqDC = $null,
        [switch]$UnhideInPowerOptions,
        [switch]$ResetToDefaults
    )

    $powercfg = Join-Path $env:SystemRoot "System32\powercfg.exe"
    $subProc  = "54533251-82be-4824-96c1-47b60b740d00"
    $gBoost   = "be337238-0d82-4146-a960-4f3749d470c7"
    $gMaxFreq = "75b0ae3f-bce0-45a7-8c89-c9611c25e100"

    if ($ResetToDefaults) {
        $BoostAC   = 2
        $BoostDC   = 2
        $MaxFreqAC = 0
        $MaxFreqDC = 0
    }

    $applied = New-Object System.Collections.ArrayList

    if ($null -ne $BoostAC) {
        $r = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/setacvalueindex SCHEME_CURRENT $subProc $gBoost $BoostAC" -TimeoutMs 8000
        if ($r.ExitCode -ne 0) { throw "Boost AC ayarlanamadı (Kod $($r.ExitCode)): $($r.StdErr)" }
        [void]$applied.Add("Boost Modu (AC/Priz) = $BoostAC")
    }
    if ($null -ne $BoostDC) {
        $r = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/setdcvalueindex SCHEME_CURRENT $subProc $gBoost $BoostDC" -TimeoutMs 8000
        if ($r.ExitCode -ne 0) { throw "Boost DC ayarlanamadı (Kod $($r.ExitCode)): $($r.StdErr)" }
        [void]$applied.Add("Boost Modu (DC/Pil) = $BoostDC")
    }
    if ($null -ne $MaxFreqAC) {
        if ($MaxFreqAC -lt 0 -or $MaxFreqAC -gt 9000) { throw "Geçersiz AC MHz değeri: $MaxFreqAC" }
        $r = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/setacvalueindex SCHEME_CURRENT $subProc $gMaxFreq $MaxFreqAC" -TimeoutMs 8000
        if ($r.ExitCode -ne 0) { throw "Max Frekans AC ayarlanamadı (Kod $($r.ExitCode)): $($r.StdErr)" }
        $lbl = if ($MaxFreqAC -eq 0) { "Limitsiz (0)" } else { "$MaxFreqAC MHz" }
        [void]$applied.Add("Maks. Frekans (AC/Priz) = $lbl")
    }
    if ($null -ne $MaxFreqDC) {
        if ($MaxFreqDC -lt 0 -or $MaxFreqDC -gt 9000) { throw "Geçersiz DC MHz değeri: $MaxFreqDC" }
        $r = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/setdcvalueindex SCHEME_CURRENT $subProc $gMaxFreq $MaxFreqDC" -TimeoutMs 8000
        if ($r.ExitCode -ne 0) { throw "Max Frekans DC ayarlanamadı (Kod $($r.ExitCode)): $($r.StdErr)" }
        $lbl = if ($MaxFreqDC -eq 0) { "Limitsiz (0)" } else { "$MaxFreqDC MHz" }
        [void]$applied.Add("Maks. Frekans (DC/Pil) = $lbl")
    }

    if ($UnhideInPowerOptions) {
        foreach ($g in @($gBoost, $gMaxFreq)) {
            $rp = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\$subProc\$g"
            if (Test-Path -LiteralPath $rp) {
                Set-ItemProperty -LiteralPath $rp -Name "Attributes" -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue
            }
        }
        [void]$applied.Add("Windows Güç Seçenekleri gelişmiş menüsünde görünür yapıldı (Attributes=2)")
    }

    $act = Invoke-DiagExternalCmd -FilePath $powercfg -Arguments "/setactive SCHEME_CURRENT" -TimeoutMs 8000
    if ($act.ExitCode -ne 0) { throw "Aktif güç planı yenilenemedi (Kod $($act.ExitCode))." }

    return @($applied)
}

# ==============================================================================
# 3) TEK TIK STATİK (JS'SİZ) HTML "PC SAĞLIK RAPORU" OLUŞTURUCU
# ==============================================================================
function Build-PcHealthHtmlReport {
    param(
        [string]$BenchmarkFilePath = "",
        [string]$AppliedHistoryFilePath = "",
        [string]$AppVersion = "0.1.0-beta"
    )

    $nowStr = Get-Date -Format "dd.MM.yyyy HH:mm:ss"
    $pcName = ConvertTo-SafeHtml $env:COMPUTERNAME

    $os   = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $cpu  = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
    $mb   = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue | Select-Object -First 1
    $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue)
    $rams = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)
    $totalRamGb = if ($rams.Count -gt 0) { [math]::Round((($rams | Measure-Object -Property Capacity -Sum).Sum) / 1GB, 1) } else { 0 }

    $hwRows = New-Object System.Text.StringBuilder
    if ($os)  { [void]$hwRows.AppendLine("<tr><td>İşletim Sistemi</td><td>$(ConvertTo-SafeHtml "$($os.Caption) (Build $($os.BuildNumber))")</td></tr>") }
    if ($cpu) { [void]$hwRows.AppendLine("<tr><td>İşlemci (CPU)</td><td>$(ConvertTo-SafeHtml "$($cpu.Name) ($($cpu.NumberOfCores)C / $($cpu.NumberOfLogicalProcessors)T)")</td></tr>") }
    if ($mb)  { [void]$hwRows.AppendLine("<tr><td>Anakart</td><td>$(ConvertTo-SafeHtml "$($mb.Manufacturer) $($mb.Product)")</td></tr>") }
    $chInfo = if ($rams.Count -ge 2) { "Dual/Multi-Channel ($($rams.Count) slot)" } elseif ($rams.Count -eq 1) { "Single-Channel (1 slot)" } else { "-" }
    [void]$hwRows.AppendLine("<tr><td>Bellek (RAM)</td><td>$(ConvertTo-SafeHtml "$totalRamGb GB · $chInfo")</td></tr>")
    foreach ($g in $gpus) {
        [void]$hwRows.AppendLine("<tr><td>Ekran Kartı (GPU)</td><td>$(ConvertTo-SafeHtml "$($g.Name) — Sürücü: $($g.DriverVersion) ($($g.CurrentHorizontalResolution)x$($g.CurrentVerticalResolution) @ $($g.CurrentRefreshRate) Hz)")</td></tr>")
    }

    # Disk sağlığı + doluluk
    $diskRows = New-Object System.Text.StringBuilder
    try {
        foreach ($d in @(Get-PhysicalDisk -ErrorAction SilentlyContinue)) {
            $szGb = [math]::Round($d.Size / 1GB, 0)
            $temp = "-"; $wear = "-"; $errTot = "0"
            try {
                $rel = $d | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
                if ($rel) {
                    if ($null -ne $rel.Temperature -and $rel.Temperature -gt 0) { $temp = "$($rel.Temperature) °C" }
                    if ($null -ne $rel.Wear) { $wear = "%$($rel.Wear) aşınma" }
                    $errTot = "$($rel.ReadErrorsTotal) / $($rel.WriteErrorsTotal)"
                }
            } catch { }
            $badgeCls = if ("$($d.HealthStatus)" -eq "Healthy") { "ok" } else { "err" }
            [void]$diskRows.AppendLine("<tr><td>$(ConvertTo-SafeHtml $d.FriendlyName)</td><td>$(ConvertTo-SafeHtml "$($d.MediaType) · $($d.BusType) · ${szGb} GB")</td><td><span class='badge $badgeCls'>$(ConvertTo-SafeHtml $d.HealthStatus)</span></td><td>$(ConvertTo-SafeHtml "$temp / $wear")</td><td>$(ConvertTo-SafeHtml $errTot)</td></tr>")
        }
    } catch { }

    $volRows = New-Object System.Text.StringBuilder
    try {
        foreach ($v in @(Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction SilentlyContinue)) {
            if ($v.Size -gt 0) {
                $totGb  = [math]::Round($v.Size / 1GB, 1)
                $freeGb = [math]::Round($v.FreeSpace / 1GB, 1)
                $usedPct = [math]::Round((($v.Size - $v.FreeSpace) / $v.Size) * 100.0, 1)
                $barCls = if ($usedPct -ge 90) { "bar-err" } elseif ($usedPct -ge 75) { "bar-warn" } else { "bar-ok" }
                [void]$volRows.AppendLine("<tr><td><strong>$(ConvertTo-SafeHtml $v.DeviceID)</strong> $(ConvertTo-SafeHtml $v.VolumeName)</td><td>$freeGb GB boş / $totGb GB</td><td><div class='bar-wrap'><div class='bar-fill $barCls' style='width:${usedPct}%'></div></div> <small>%$usedPct dolu</small></td></tr>")
            }
        }
    } catch { }

    # Güç, VBS & Boot
    $vbs = Get-VbsAndBcdState
    $pwr = Get-HiddenCpuPowerSettings
    $sbTxt = "Bilinmiyor"
    try { $sbTxt = if (Confirm-SecureBootUEFI) { "Açık (UEFI)" } else { "Kapalı" } } catch { $sbTxt = "Legacy / Okunamadı" }

    # Olay Günlüğü Özeti (Türkçe Çevirmen)
    $evRep = Get-TranslatedEventLogs -Days 14 -MaxPerLog 80
    $evRows = New-Object System.Text.StringBuilder
    if ($evRep.SummaryGroups.Count -eq 0) {
        [void]$evRows.AppendLine("<tr><td colspan='5'>Son 14 günde kritik veya hata düzeyinde olay kaydı bulunmadı.</td></tr>")
    } else {
        foreach ($eg in ($evRep.SummaryGroups | Select-Object -First 15)) {
            $lc = if ($eg.LevelText -eq "KRİTİK") { "err" } else { "warn" }
            [void]$evRows.AppendLine("<tr><td>$(ConvertTo-SafeHtml $eg.LatestDate)</td><td><span class='badge $lc'>$(ConvertTo-SafeHtml $eg.LevelText)</span> ×$($eg.Count)</td><td>$(ConvertTo-SafeHtml "$($eg.Provider) ($($eg.EventId))")</td><td>$(ConvertTo-SafeHtml $eg.WhatHappened)</td><td>$(ConvertTo-SafeHtml $eg.LikelyCause)</td></tr>")
        }
    }

    # Uygulanan WinLab Ayarları (applied-history.json)
    $appliedCount = 0
    $appliedRows  = New-Object System.Text.StringBuilder
    if ($AppliedHistoryFilePath -and (Test-Path -LiteralPath $AppliedHistoryFilePath)) {
        try {
            $rawH = Get-Content -LiteralPath $AppliedHistoryFilePath -Raw -Encoding UTF8 -ErrorAction Stop
            $objH = $rawH | ConvertFrom-Json -ErrorAction Stop
            $ent  = if ($objH -and ($objH.PSObject.Properties.Name -contains "entries")) { $objH.entries } else { $null }
            if ($ent) {
                $tabCounts = @{}
                foreach ($p in $ent.PSObject.Properties) {
                    $appliedCount++
                    $tb = if ($p.Value -and ($p.Value.PSObject.Properties.Name -contains "tab") -and $p.Value.tab) { [string]$p.Value.tab } else { "Diğer" }
                    if (-not $tabCounts.ContainsKey($tb)) { $tabCounts[$tb] = 0 }
                    $tabCounts[$tb]++
                }
                foreach ($tk in ($tabCounts.Keys | Sort-Object)) {
                    [void]$appliedRows.AppendLine("<span class='pill'>$(ConvertTo-SafeHtml $tk): $($tabCounts[$tk])</span>")
                }
            }
        } catch { }
    }
    if ($appliedCount -eq 0) {
        [void]$appliedRows.AppendLine("<span class='muted'>Henüz kaydedilmiş uygulanmış ayar geçmişi yok.</span>")
    }

    # Performans Karnesi Özeti
    $benchHtml = New-Object System.Text.StringBuilder
    $liveSnap  = Get-PerfBenchmarkSnapshot -Label "Rapor Anı"
    $store     = if ($BenchmarkFilePath) { Get-PerfBenchmarkStore -FilePath $BenchmarkFilePath } else { $null }
    if ($store -and $store.baseline) {
        $cmpRows = @(Compare-PerfBenchmarks -Baseline $store.baseline -Current $liveSnap)
        [void]$benchHtml.AppendLine("<p class='muted'>Baseline: $(ConvertTo-SafeHtml $store.baseline.DisplayTime) &rarr; Rapor Anı: $(ConvertTo-SafeHtml $liveSnap.DisplayTime)</p>")
        [void]$benchHtml.AppendLine("<table><thead><tr><th>Metrik</th><th>Önce (Baseline)</th><th>Şu An</th><th>Fark (Δ)</th></tr></thead><tbody>")
        foreach ($cr in $cmpRows) {
            $dc = switch ($cr.Direction) { "Improved" { "ok" } "Worsened" { "err" } default { "neu" } }
            [void]$benchHtml.AppendLine("<tr><td>$(ConvertTo-SafeHtml $cr.Metric)</td><td>$(ConvertTo-SafeHtml $cr.BeforeText)</td><td>$(ConvertTo-SafeHtml $cr.AfterText)</td><td><span class='badge $dc'>$(ConvertTo-SafeHtml $cr.DeltaText)</span></td></tr>")
        }
        [void]$benchHtml.AppendLine("</tbody></table>")
    } else {
        $bootDisp = if ($null -ne $liveSnap.BootSec) { "$($liveSnap.BootSec) sn" } else { "Kayıt Yok" }
        $pingDisp = if ($null -ne $liveSnap.AvgPingMs) { "$($liveSnap.AvgPingMs) ms ($($liveSnap.PingTarget))" } else { "Çevrimdışı" }
        [void]$benchHtml.AppendLine("<table><tbody><tr><td>Açılış Süresi</td><td>$bootDisp</td><td>Boşta RAM</td><td>$($liveSnap.FreeRamMB) MB / $($liveSnap.TotalRamMB) MB</td></tr><tr><td>Çalışan İşlem / Servis</td><td>$($liveSnap.ProcessCount) işlem · $($liveSnap.RunningServiceCount) servis</td><td>Ortalama Ping</td><td>$(ConvertTo-SafeHtml $pingDisp)</td></tr></tbody></table>")
    }

    $bootToDisp = if ($null -ne $vbs.BootTimeoutSec) { "$($vbs.BootTimeoutSec) sn" } else { "Okunamadı" }
    $hvciDisp   = if ($vbs.HvciRunning) { "Çalışıyor (Aktif)" } elseif ($vbs.HvciRegistryEnabled) { "Etkin (Yeniden başlatma bekler)" } else { "Kapalı" }
    $freqDisp   = if ($null -ne $pwr.MaxFreqAC -and $pwr.MaxFreqAC -gt 0) { "$($pwr.MaxFreqAC) MHz" } else { "Limitsiz (0)" }

    $html = @"
<!DOCTYPE html>
<html lang="tr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>WinLab — PC Sağlık Raporu ($pcName)</title>
<style>
:root { --bg:#f4f6f9; --card:#ffffff; --bd:#dce2ea; --txt:#141b24; --sub:#526072; --acc:#0284c7; --ok-bg:#dcfce7; --ok-fg:#15803d; --warn-bg:#fef3c7; --warn-fg:#b45309; --err-bg:#fee2e2; --err-fg:#b91c1c; --neu-bg:#e5e7eb; --neu-fg:#374151; }
@media (prefers-color-scheme: dark) {
  :root { --bg:#12151a; --card:#1a1f27; --bd:#2a323f; --txt:#eef2f7; --sub:#9aa7b8; --acc:#38bdf8; --ok-bg:#122b1e; --ok-fg:#4ade80; --warn-bg:#2b2110; --warn-fg:#fbbf24; --err-bg:#2e1414; --err-fg:#f87171; --neu-bg:#262d38; --neu-fg:#cbd5e1; }
}
* { box-sizing:border-box; }
body { margin:0; padding:24px; background:var(--bg); color:var(--txt); font-family:"Segoe UI",system-ui,-apple-system,sans-serif; line-height:1.5; }
.wrap { max-width:1080px; margin:0 auto; }
header { background:var(--card); border:1px solid var(--bd); border-radius:12px; padding:20px 24px; margin-bottom:18px; display:flex; flex-wrap:wrap; justify-content:space-between; align-items:center; gap:12px; }
header h1 { margin:0; font-size:22px; color:var(--acc); }
header .meta { font-size:13px; color:var(--sub); }
.kpi-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(200px,1fr)); gap:12px; margin-bottom:18px; }
.kpi { background:var(--card); border:1px solid var(--bd); border-radius:10px; padding:14px 16px; }
.kpi .lbl { font-size:12px; color:var(--sub); }
.kpi .val { font-size:20px; font-weight:700; margin-top:4px; }
section { background:var(--card); border:1px solid var(--bd); border-radius:10px; padding:18px 20px; margin-bottom:16px; }
section h2 { margin:0 0 12px 0; font-size:16px; color:var(--acc); border-bottom:1px solid var(--bd); padding-bottom:8px; }
table { width:100%; border-collapse:collapse; font-size:13px; }
th, td { text-align:left; padding:8px 10px; border-bottom:1px solid var(--bd); vertical-align:top; }
th { font-size:12px; color:var(--sub); font-weight:600; }
.badge { display:inline-block; padding:2px 8px; border-radius:999px; font-size:11.5px; font-weight:600; }
.badge.ok { background:var(--ok-bg); color:var(--ok-fg); }
.badge.warn { background:var(--warn-bg); color:var(--warn-fg); }
.badge.err { background:var(--err-bg); color:var(--err-fg); }
.badge.neu { background:var(--neu-bg); color:var(--neu-fg); }
.pill { display:inline-block; background:var(--neu-bg); color:var(--txt); padding:4px 10px; border-radius:6px; font-size:12px; margin:3px 6px 3px 0; }
.bar-wrap { display:inline-block; width:140px; height:8px; background:var(--neu-bg); border-radius:999px; overflow:hidden; vertical-align:middle; margin-right:6px; }
.bar-fill { height:100%; }
.bar-ok { background:#22c55e; } .bar-warn { background:#f59e0b; } .bar-err { background:#ef4444; }
.muted { color:var(--sub); font-size:12.5px; }
footer { text-align:center; color:var(--sub); font-size:12px; margin-top:20px; }
@media print { body { padding:0; background:#fff; color:#000; } section, header, .kpi { break-inside:avoid; } }
</style>
</head>
<body>
<div class="wrap">
  <header>
    <div>
      <h1>WinLab — PC Sağlık Raporu</h1>
      <div class="meta">Bilgisayar: <strong>$pcName</strong> &middot; Tarih: $nowStr &middot; Sürüm: v$(ConvertTo-SafeHtml $AppVersion)</div>
    </div>
    <div><span class="badge ok">Statik Rapor (JS'siz)</span></div>
  </header>

  <div class="kpi-grid">
    <div class="kpi"><div class="lbl">RAM Kullanımı</div><div class="val">$($liveSnap.UsedRamMB) / $($liveSnap.TotalRamMB) MB (%$($liveSnap.UsedRamPct))</div></div>
    <div class="kpi"><div class="lbl">Kritik / Hata Olayı (14 Gün)</div><div class="val">$($evRep.CriticalCount) Kritik / $($evRep.ErrorCount) Hata</div></div>
    <div class="kpi"><div class="lbl">VBS / Bellek Bütünlüğü</div><div class="val">$(ConvertTo-SafeHtml $hvciDisp)</div></div>
    <div class="kpi"><div class="lbl">Uygulanan WinLab Ayarı</div><div class="val">$appliedCount ayar</div></div>
  </div>

  <section>
    <h2>1. Donanım Özeti</h2>
    <table><tbody>$($hwRows.ToString())</tbody></table>
  </section>

  <section>
    <h2>2. Disk Sağlığı (S.M.A.R.T.) &amp; Depolama Alanı</h2>
    <table><thead><tr><th>Fiziksel Disk</th><th>Tür / Boyut</th><th>Sağlık</th><th>Sıcaklık / Aşınma</th><th>Okuma / Yazma Hatası</th></tr></thead><tbody>$($diskRows.ToString())</tbody></table>
    <br>
    <table><thead><tr><th>Bölüm</th><th>Kalan / Toplam</th><th>Doluluk</th></tr></thead><tbody>$($volRows.ToString())</tbody></table>
  </section>

  <section>
    <h2>3. Güç Planı, VBS / HVCI &amp; Açılış (BCD) Durumu</h2>
    <table><tbody>
      <tr><td>Aktif Güç Planı</td><td>$(ConvertTo-SafeHtml $pwr.PlanName) ($(ConvertTo-SafeHtml $pwr.PlanGuid))</td></tr>
      <tr><td>CPU Boost Modu (AC / DC)</td><td>$(ConvertTo-SafeHtml $pwr.BoostACLabel) / $(ConvertTo-SafeHtml $pwr.BoostDCLabel)</td></tr>
      <tr><td>Maks. CPU Frekansı (AC)</td><td>$(ConvertTo-SafeHtml $freqDisp)</td></tr>
      <tr><td>VBS / Bellek Bütünlüğü (HVCI)</td><td>$(ConvertTo-SafeHtml $vbs.VbsStatusText) &middot; HVCI: $(ConvertTo-SafeHtml $hvciDisp)</td></tr>
      <tr><td>Hypervisor Launch / Boot Timeout</td><td>$(ConvertTo-SafeHtml $vbs.HypervisorLaunchType) &middot; Zaman Aşımı: $bootToDisp &middot; Secure Boot: $(ConvertTo-SafeHtml $sbTxt)</td></tr>
    </tbody></table>
  </section>

  <section>
    <h2>4. Performans Karnesi</h2>
    $($benchHtml.ToString())
  </section>

  <section>
    <h2>5. Son 14 Gün Kritik / Hata Olay Özeti (Türkçe Çevirmen)</h2>
    <table><thead><tr><th>Son Tarih</th><th>Seviye / Adet</th><th>Kaynak (ID)</th><th>Ne Oldu?</th><th>Olası Sebep</th></tr></thead><tbody>$($evRows.ToString())</tbody></table>
  </section>

  <section>
    <h2>6. Uygulanan WinLab Ayarları ($appliedCount kayıt)</h2>
    <div>$($appliedRows.ToString())</div>
  </section>

  <footer>WinLab tarafından yerel olarak oluşturuldu — Hiçbir harici betik veya internet bağlantısı içermez.</footer>
</div>
</body>
</html>
"@
    return $html
}
