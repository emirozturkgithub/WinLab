# ==============================================================================
# WinLab v0.1.0-beta — Faz 2: Kurulum & Sürücü Merkezi Motoru
# Saf PowerShell 5.1 iş mantığı (sıfır WPF bağımlılığı, -LiteralPath güvenli)
# ==============================================================================

function Resolve-WingetPath {
    try {
        $cmd = Get-Command "winget.exe" -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source -and (Test-Path -LiteralPath $cmd.Source)) {
            return $cmd.Source
        }
    } catch { }

    $aliasPath = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps\winget.exe"
    if (Test-Path -LiteralPath $aliasPath) {
        return $aliasPath
    }

    try {
        $waDir = Join-Path $env:ProgramFiles "WindowsApps"
        if (Test-Path -LiteralPath $waDir) {
            $dirs = @(Get-ChildItem -LiteralPath $waDir -Directory -Filter "Microsoft.DesktopAppInstaller_*_8wekyb3d8bbwe" -ErrorAction SilentlyContinue | Sort-Object Name -Descending)
            foreach ($d in $dirs) {
                $cand = Join-Path $d.FullName "winget.exe"
                if (Test-Path -LiteralPath $cand) { return $cand }
            }
        }
    } catch { }

    return $null
}

function Get-WingetAppCatalog {
    return @(
        # Tarayıcılar
        [PSCustomObject]@{ Id = "Mozilla.Firefox";             Name = "Mozilla Firefox";         Category = "Tarayıcılar";      Desc = "Açık kaynaklı, gizlilik odaklı hızlı web tarayıcısı" },
        [PSCustomObject]@{ Id = "Brave.Brave";                 Name = "Brave Browser";           Category = "Tarayıcılar";      Desc = "Dahili reklam ve takipçi engelleyicili Chromium tarayıcı" },
        [PSCustomObject]@{ Id = "Google.Chrome";               Name = "Google Chrome";           Category = "Tarayıcılar";      Desc = "Standart Google web tarayıcısı" },
        [PSCustomObject]@{ Id = "Vivaldi.Vivaldi";             Name = "Vivaldi";                 Category = "Tarayıcılar";      Desc = "İleri düzey özelleştirilebilir güç kullanıcısı tarayıcısı" },
        [PSCustomObject]@{ Id = "LibreWolf.LibreWolf";         Name = "LibreWolf";               Category = "Tarayıcılar";      Desc = "Telemetrisiz, sertleştirilmiş Firefox tabanlı tarayıcı" },

        # Araçlar & Arşiv
        [PSCustomObject]@{ Id = "7zip.7zip";                   Name = "7-Zip";                   Category = "Araçlar & Arşiv";  Desc = "Hızlı, ücretsiz ve açık kaynaklı dosya sıkıştırma aracı" },
        [PSCustomObject]@{ Id = "RARLab.WinRAR";               Name = "WinRAR";                  Category = "Araçlar & Arşiv";  Desc = "RAR/ZIP arşiv yöneticisi" },
        [PSCustomObject]@{ Id = "voidtools.Everything";        Name = "Everything Search";       Category = "Araçlar & Arşiv";  Desc = "NTFS disklerde milisaniyede dosya bulma motoru" },
        [PSCustomObject]@{ Id = "Microsoft.PowerToys";         Name = "Microsoft PowerToys";     Category = "Araçlar & Arşiv";  Desc = "FancyZones, Renk Seçici, OCR ve Windows verimlilik araçları" },
        [PSCustomObject]@{ Id = "Notepad++.Notepad++";         Name = "Notepad++";               Category = "Araçlar & Arşiv";  Desc = "Hafif ve çok hızlı kod/metin düzenleyici" },
        [PSCustomObject]@{ Id = "ShareX.ShareX";               Name = "ShareX";                  Category = "Araçlar & Arşiv";  Desc = "Gelişmiş ekran görüntüsü, GIF ve video yakalama aracı" },

        # Medya
        [PSCustomObject]@{ Id = "VideoLAN.VLC";                Name = "VLC Media Player";        Category = "Medya";            Desc = "Tüm video/ses kodeklerini açan açık kaynaklı oynatıcı" },
        [PSCustomObject]@{ Id = "OBSProject.OBSStudio";        Name = "OBS Studio";              Category = "Medya";            Desc = "Yayın ve kayıpsız ekran/oyun kayıt yazılımı" },
        [PSCustomObject]@{ Id = "Audacity.Audacity";           Name = "Audacity";                Category = "Medya";            Desc = "Açık kaynaklı ses kayıt ve düzenleme aracı" },
        [PSCustomObject]@{ Id = "HandBrake.HandBrake";         Name = "HandBrake";               Category = "Medya";            Desc = "Video dönüştürme ve sıkıştırma aracı" },
        [PSCustomObject]@{ Id = "Spotify.Spotify";             Name = "Spotify";                 Category = "Medya";            Desc = "Müzik ve podcast masaüstü uygulaması" },

        # İletişim
        [PSCustomObject]@{ Id = "Discord.Discord";             Name = "Discord";                 Category = "İletişim";         Desc = "Sesli, görüntülü ve metin topluluk sohbet uygulaması" },
        [PSCustomObject]@{ Id = "Telegram.TelegramDesktop";    Name = "Telegram Desktop";        Category = "İletişim";         Desc = "Hızlı bulut tabanlı mesajlaşma istemcisi" },
        [PSCustomObject]@{ Id = "Zoom.Zoom";                   Name = "Zoom Workplace";          Category = "İletişim";         Desc = "Görüntülü toplantı ve konferans uygulaması" },
        [PSCustomObject]@{ Id = "OpenWhisperSystems.Signal";   Name = "Signal Desktop";          Category = "İletişim";         Desc = "Uçtan uca şifreli gizlilik odaklı mesajlaşma" },
        [PSCustomObject]@{ Id = "Mozilla.Thunderbird";         Name = "Mozilla Thunderbird";     Category = "İletişim";         Desc = "Açık kaynaklı masaüstü e-posta istemcisi" },

        # Geliştirici
        [PSCustomObject]@{ Id = "Microsoft.VisualStudioCode";  Name = "Visual Studio Code";      Category = "Geliştirici";      Desc = "Modern, eklenti destekli kod düzenleyici" },
        [PSCustomObject]@{ Id = "Git.Git";                     Name = "Git for Windows";         Category = "Geliştirici";      Desc = "Dağıtık sürüm kontrol sistemi ve Git Bash" },
        [PSCustomObject]@{ Id = "Python.Python.3.12";          Name = "Python 3.12";             Category = "Geliştirici";      Desc = "Python 3.12 çalışma zamanı ve pip" },
        [PSCustomObject]@{ Id = "OpenJS.NodeJS.LTS";           Name = "Node.js (LTS)";           Category = "Geliştirici";      Desc = "JavaScript çalışma zamanı ve npm (Uzun Süreli Destek)" },
        [PSCustomObject]@{ Id = "Microsoft.WindowsTerminal";   Name = "Windows Terminal";        Category = "Geliştirici";      Desc = "Sekmeli, GPU hızlandırmalı modern komut satırı" },

        # Oyun İstemcileri
        [PSCustomObject]@{ Id = "Valve.Steam";                 Name = "Steam";                   Category = "Oyun İstemcileri"; Desc = "Valve PC oyun mağazası ve kütüphanesi" },
        [PSCustomObject]@{ Id = "EpicGames.EpicGamesLauncher"; Name = "Epic Games Launcher";     Category = "Oyun İstemcileri"; Desc = "Epic Games mağazası ve Unreal Engine başlatıcısı" },
        [PSCustomObject]@{ Id = "ElectronicArts.EADesktop";    Name = "EA App";                  Category = "Oyun İstemcileri"; Desc = "Electronic Arts PC oyun istemcisi" },
        [PSCustomObject]@{ Id = "Ubisoft.Connect";             Name = "Ubisoft Connect";         Category = "Oyun İstemcileri"; Desc = "Ubisoft oyun platformu" },
        [PSCustomObject]@{ Id = "GOG.Galaxy";                  Name = "GOG GALAXY";              Category = "Oyun İstemcileri"; Desc = "DRM'siz PC oyun kütüphanesi ve başlatıcı" }
    )
}

function Parse-WingetUpgradeOutput {
    param([string]$RawText)

    $results = New-Object System.Collections.ArrayList
    if ([string]::IsNullOrWhiteSpace($RawText)) { return @() }

    $escRegex = [regex]'\x1B\[[0-9;?]*[ -/]*[@-~]'
    $rawLines = $RawText -split "`n"
    $lines = New-Object System.Collections.ArrayList
    foreach ($rl in $rawLines) {
        $clean = $escRegex.Replace($rl, "")
        if ($clean.Contains("`r")) {
            $parts = $clean -split "`r"
            $clean = $parts[$parts.Length - 1]
        }
        $trimmedEnd = $clean.TrimEnd()
        if (-not [string]::IsNullOrWhiteSpace($trimmedEnd)) {
            [void]$lines.Add($trimmedEnd)
        }
    }

    $sepIdx = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^-{10,}$') {
            $sepIdx = $i
            break
        }
    }
    if ($sepIdx -lt 1) { return @() }

    $header = [string]$lines[$sepIdx - 1]
    $colMatches = [regex]::Matches($header, '\S+')
    $colStarts = @()
    foreach ($m in $colMatches) { $colStarts += $m.Index }

    $seen = New-Object 'System.Collections.Generic.HashSet[string]'
    for ($i = $sepIdx + 1; $i -lt $lines.Count; $i++) {
        $ln = [string]$lines[$i]
        if ($ln -match '^\d+\s+(upgrades?|yükseltme|güncelleme)' -or $ln -match '^The following' -or $ln -match '^Aşağıdaki') { break }
        if ($ln -match '^-{5,}$') { continue }

        $name = ""; $id = ""; $ver = ""; $avail = ""; $src = ""

        # 1) Kolon ofsetleri 4+ sütun ise dilimle
        $parsedOk = $false
        if ($colStarts.Count -ge 4 -and $ln.Length -gt $colStarts[3]) {
            try {
                $c0 = $colStarts[0]; $c1 = $colStarts[1]; $c2 = $colStarts[2]; $c3 = $colStarts[3]
                $c4 = if ($colStarts.Count -ge 5 -and $ln.Length -gt $colStarts[4]) { $colStarts[4] } else { $ln.Length }
                $name  = $ln.Substring($c0, [Math]::Min($c1 - $c0, $ln.Length - $c0)).Trim()
                $id    = $ln.Substring($c1, [Math]::Min($c2 - $c1, $ln.Length - $c1)).Trim()
                $ver   = $ln.Substring($c2, [Math]::Min($c3 - $c2, $ln.Length - $c2)).Trim()
                $avail = $ln.Substring($c3, [Math]::Min($c4 - $c3, $ln.Length - $c3)).Trim()
                if ($c4 -lt $ln.Length) { $src = $ln.Substring($c4).Trim() }
                if ($id -and (-not $id.Contains(" ")) -and $avail) {
                    $parsedOk = $true
                }
            } catch { }
        }

        # 2) Çok baytlı / kırpılmış adlarda kayma varsa sağdan-sola token ayrıştırma fallback'i
        if (-not $parsedOk) {
            $toks = @($ln.Trim() -split '\s+')
            if ($toks.Count -ge 5) {
                $n = $toks.Count
                $lastTok = $toks[$n - 1]
                $hasSource = ($lastTok -in @("winget", "msstore"))
                if ($hasSource -and $n -ge 5) {
                    $src   = $toks[$n - 1]
                    $avail = $toks[$n - 2]
                    $ver   = $toks[$n - 3]
                    $id    = $toks[$n - 4]
                    $name  = ($toks[0..($n - 5)] -join " ")
                    $parsedOk = $true
                } elseif ($n -ge 4) {
                    $avail = $toks[$n - 1]
                    $ver   = $toks[$n - 2]
                    $id    = $toks[$n - 3]
                    $name  = ($toks[0..($n - 4)] -join " ")
                    $parsedOk = $true
                }
            }
        }

        if (-not $parsedOk) { continue }
        if ([string]::IsNullOrWhiteSpace($id) -or $id.Length -lt 3) { continue }
        if ($id -notmatch '^[A-Za-z0-9][A-Za-z0-9\._\-\+]+$') { continue }
        if ($ver -match '^(Unknown|Bilinmiyor|<)' -or $avail -match '^(Unknown|Bilinmiyor)$') { continue }
        if ($ver -eq $avail) { continue }

        if ($seen.Add($id)) {
            [void]$results.Add([PSCustomObject]@{
                Name      = if ($name) { $name } else { $id }
                Id        = $id
                Version   = $ver
                Available = $avail
                Source    = $src
            })
        }
    }

    return @($results)
}

function Invoke-SetupStreamingProcess {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [string]$Arguments = "",
        [hashtable]$State = $null,
        [scriptblock]$OnLine = $null
    )

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName               = $FilePath
    $psi.Arguments              = $Arguments
    $psi.UseShellExecute        = $false
    $psi.CreateNoWindow         = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError  = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.StandardErrorEncoding  = [System.Text.Encoding]::UTF8

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi
    [void]$proc.Start()
    if ($State) { $State.ActiveProc = $proc }

    $escRegex = [regex]'\x1B\[[0-9;?]*[ -/]*[@-~]'
    $outTask = $proc.StandardOutput.ReadLineAsync()
    $errTask = $proc.StandardError.ReadLineAsync()
    $outDone = $false
    $errDone = $false

    try {
        while (-not ($outDone -and $errDone)) {
            if ($State -and $State.CancelRequested) {
                try { if (-not $proc.HasExited) { $proc.Kill() } } catch { }
                return -999
            }

            $progressed = $false
            if (-not $outDone -and $outTask.IsCompleted) {
                $progressed = $true
                $ln = $null
                try { $ln = $outTask.Result } catch { }
                if ($null -eq $ln) {
                    $outDone = $true
                } else {
                    $clean = $escRegex.Replace($ln, "").Trim()
                    if (-not [string]::IsNullOrWhiteSpace($clean) -and $clean -notmatch '^[\-\|\\/\s█▓▒░]+$') {
                        if ($OnLine) { & $OnLine "OUT" $clean }
                    }
                    $outTask = $proc.StandardOutput.ReadLineAsync()
                }
            }

            if (-not $errDone -and $errTask.IsCompleted) {
                $progressed = $true
                $eln = $null
                try { $eln = $errTask.Result } catch { }
                if ($null -eq $eln) {
                    $errDone = $true
                } else {
                    $cleanE = $escRegex.Replace($eln, "").Trim()
                    if (-not [string]::IsNullOrWhiteSpace($cleanE)) {
                        if ($OnLine) { & $OnLine "ERR" $cleanE }
                    }
                    $errTask = $proc.StandardError.ReadLineAsync()
                }
            }

            if (-not $progressed) {
                Start-Sleep -Milliseconds 70
            }
        }
        $proc.WaitForExit()
        return [int]$proc.ExitCode
    }
    finally {
        if ($State -and $State.ActiveProc -eq $proc) { $State.ActiveProc = $null }
        try { $proc.Dispose() } catch { }
    }
}

function Get-RuntimeHealthReport {
    $uninstallEntries = New-Object System.Collections.ArrayList
    $regRoots = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    foreach ($rootPath in $regRoots) {
        try {
            $props = Get-ItemProperty -Path $rootPath -ErrorAction SilentlyContinue
            foreach ($p in @($props)) {
                if ($p -and $p.DisplayName) {
                    [void]$uninstallEntries.Add([PSCustomObject]@{
                        Name    = [string]$p.DisplayName
                        Version = if ($p.DisplayVersion) { [string]$p.DisplayVersion } else { "" }
                    })
                }
            }
        } catch { }
    }

    $findUninstall = {
        param([string]$Pattern)
        foreach ($u in $uninstallEntries) {
            if ($u.Name -match $Pattern) { return $u }
        }
        return $null
    }

    # VC++ 2015-2022 için doğrudan VisualStudio\14.0\VC\Runtimes doğrulaması
    $vc14x64Ver = $null
    $vc14x86Ver = $null
    try {
        $k64 = Get-ItemProperty -LiteralPath "HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64" -ErrorAction SilentlyContinue
        if ($k64 -and $k64.Installed -eq 1) { $vc14x64Ver = "$($k64.Version)" }
    } catch { }
    try {
        $k86 = Get-ItemProperty -LiteralPath "HKLM:\SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\x86" -ErrorAction SilentlyContinue
        if ($k86 -and $k86.Installed -eq 1) { $vc14x86Ver = "$($k86.Version)" }
    } catch { }

    $items = New-Object System.Collections.ArrayList

    $vcDefs = @(
        @{ Key = "vc2015-x64"; Name = "Visual C++ 2015-2022 Redistributable (x64)"; WingetId = "Microsoft.VCRedist.2015+.x64"; Pattern = 'Microsoft Visual C\+\+ 201[5-9].*Redistributable.*\(x64\)|Microsoft Visual C\+\+ 2022.*Redistributable.*\(x64\)|Microsoft Visual C\+\+ 2015-2022.*\(x64\)'; RegFallback = $vc14x64Ver },
        @{ Key = "vc2015-x86"; Name = "Visual C++ 2015-2022 Redistributable (x86)"; WingetId = "Microsoft.VCRedist.2015+.x86"; Pattern = 'Microsoft Visual C\+\+ 201[5-9].*Redistributable.*\(x86\)|Microsoft Visual C\+\+ 2022.*Redistributable.*\(x86\)|Microsoft Visual C\+\+ 2015-2022.*\(x86\)'; RegFallback = $vc14x86Ver },
        @{ Key = "vc2013-x64"; Name = "Visual C++ 2013 Redistributable (x64)";      WingetId = "Microsoft.VCRedist.2013.x64";  Pattern = 'Microsoft Visual C\+\+ 2013.*Redistributable.*\(x64\)|Microsoft Visual C\+\+ 2013.*x64'; RegFallback = $null },
        @{ Key = "vc2013-x86"; Name = "Visual C++ 2013 Redistributable (x86)";      WingetId = "Microsoft.VCRedist.2013.x86";  Pattern = 'Microsoft Visual C\+\+ 2013.*Redistributable.*\(x86\)|Microsoft Visual C\+\+ 2013.*x86'; RegFallback = $null },
        @{ Key = "vc2012-x64"; Name = "Visual C++ 2012 Redistributable (x64)";      WingetId = "Microsoft.VCRedist.2012.x64";  Pattern = 'Microsoft Visual C\+\+ 2012.*Redistributable.*\(x64\)|Microsoft Visual C\+\+ 2012.*x64'; RegFallback = $null },
        @{ Key = "vc2012-x86"; Name = "Visual C++ 2012 Redistributable (x86)";      WingetId = "Microsoft.VCRedist.2012.x86";  Pattern = 'Microsoft Visual C\+\+ 2012.*Redistributable.*\(x86\)|Microsoft Visual C\+\+ 2012.*x86'; RegFallback = $null },
        @{ Key = "vc2010-x64"; Name = "Visual C++ 2010 Redistributable (x64)";      WingetId = "Microsoft.VCRedist.2010.x64";  Pattern = 'Microsoft Visual C\+\+ 2010.*x64'; RegFallback = $null },
        @{ Key = "vc2010-x86"; Name = "Visual C++ 2010 Redistributable (x86)";      WingetId = "Microsoft.VCRedist.2010.x86";  Pattern = 'Microsoft Visual C\+\+ 2010.*x86'; RegFallback = $null }
    )

    foreach ($v in $vcDefs) {
        $hit = & $findUninstall $v.Pattern
        $installed = $false
        $detail = "Sistemde bulunamadı"
        if ($hit) {
            $installed = $true
            $detail = if ($hit.Version) { "Kurulu (v$($hit.Version))" } else { "Kurulu" }
        } elseif ($v.RegFallback) {
            $installed = $true
            $detail = "Kurulu ($($v.RegFallback))"
        }
        [void]$items.Add([PSCustomObject]@{
            Key       = $v.Key
            Group     = "Visual C++"
            Name      = $v.Name
            Installed = $installed
            Detail    = $detail
            Method    = "Winget"
            PackageId = $v.WingetId
        })
    }

    # .NET Desktop Runtime 8 & 6
    $dotnetDir = Join-Path $env:ProgramFiles "dotnet\shared\Microsoft.WindowsDesktop.App"
    $dotnetListTxt = ""
    try {
        if (Get-Command "dotnet.exe" -ErrorAction SilentlyContinue) {
            $dotnetListTxt = (& dotnet.exe --list-runtimes 2>&1) -join "`n"
        }
    } catch { }

    foreach ($major in @(8, 6)) {
        $instDot = $false
        $detDot  = "Sistemde bulunamadı"
        if ($dotnetListTxt -match ("Microsoft\.WindowsDesktop\.App\s+($major\.\d+\.\d+)")) {
            $instDot = $true
            $detDot  = "Kurulu (v$($Matches[1]))"
        } elseif (Test-Path -LiteralPath $dotnetDir) {
            $sub = @(Get-ChildItem -LiteralPath $dotnetDir -Directory -Filter "$major.*" -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1)
            if ($sub.Count -gt 0) {
                $instDot = $true
                $detDot  = "Kurulu (v$($sub[0].Name))"
            }
        }
        [void]$items.Add([PSCustomObject]@{
            Key       = "dotnet-$major"
            Group     = ".NET Runtime"
            Name      = ".NET Desktop Runtime $major (x64)"
            Installed = $instDot
            Detail    = $detDot
            Method    = "Winget"
            PackageId = "Microsoft.DotNet.DesktopRuntime.$major"
        })
    }

    # DirectX End-User Runtime (d3dx9_43.dll + xinput1_3.dll)
    $sys32 = Join-Path $env:SystemRoot "System32"
    $wow64 = Join-Path $env:SystemRoot "SysWOW64"
    $hasD3d = (Test-Path -LiteralPath (Join-Path $sys32 "d3dx9_43.dll")) -and (Test-Path -LiteralPath (Join-Path $sys32 "xinput1_3.dll"))
    $hasD3d32 = (Test-Path -LiteralPath (Join-Path $wow64 "d3dx9_43.dll"))
    $dxDet = if ($hasD3d -and $hasD3d32) { "Kurulu (d3dx9_43.dll + xinput1_3.dll x64/x86 mevcut)" } elseif ($hasD3d) { "Kurulu (System32 DLL'leri mevcut)" } else { "Eski DirectX 9/XInput DLL'leri eksik (d3dx9_43.dll)" }
    [void]$items.Add([PSCustomObject]@{
        Key       = "directx-runtime"
        Group     = "DirectX"
        Name      = "DirectX End-User Runtime (d3dx9 / XInput)"
        Installed = $hasD3d
        Detail    = $dxDet
        Method    = "Winget"
        PackageId = "Microsoft.DirectX"
    })

    # DirectPlay (Windows Optional Feature / DISM)
    $dpInstalled = $false
    $dpDetail = "Kapalı (Eski oyunlar için gerekebilir)"
    try {
        $feat = Get-WindowsOptionalFeature -Online -FeatureName "DirectPlay" -ErrorAction Stop
        if ($feat -and "$($feat.State)" -eq "Enabled") {
            $dpInstalled = $true
            $dpDetail = "Etkin (Windows İsteğe Bağlı Özellik)"
        }
    }
    catch {
        try {
            $dismOut = (& dism.exe /Online /Get-FeatureInfo /FeatureName:DirectPlay /English 2>&1) -join "`n"
            if ($dismOut -match 'State\s*:\s*Enabled') {
                $dpInstalled = $true
                $dpDetail = "Etkin (DISM)"
            }
        } catch { }
    }
    [void]$items.Add([PSCustomObject]@{
        Key       = "directplay"
        Group     = "DirectX"
        Name      = "DirectPlay (Eski Oyun Ağı Bileşeni)"
        Installed = $dpInstalled
        Detail    = $dpDetail
        Method    = "DISM"
        PackageId = "DirectPlay"
    })

    return @($items)
}

function Get-WuDriverPolicyState {
    $wuPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $wuUx  = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
    $drvSr = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching"

    $readDword = {
        param([string]$RegPath, [string]$ValName)
        try {
            if (Test-Path -LiteralPath $RegPath) {
                $p = Get-ItemProperty -LiteralPath $RegPath -ErrorAction SilentlyContinue
                if ($null -ne $p -and ($p.PSObject.Properties.Name -contains $ValName)) {
                    return [int]$p.$ValName
                }
            }
        } catch { }
        return $null
    }

    $exclDrv = & $readDword $wuPol "ExcludeWUDriversInQualityUpdate"
    $srchOrd = & $readDword $drvSr "SearchOrderConfig"
    $defFeat = & $readDword $wuPol "DeferFeatureUpdatesPeriodInDays"
    if ($null -eq $defFeat) { $defFeat = & $readDword $wuUx "DeferFeatureUpdatesPeriodInDays" }
    $defQual = & $readDword $wuPol "DeferQualityUpdatesPeriodInDays"
    if ($null -eq $defQual) { $defQual = & $readDword $wuUx "DeferQualityUpdatesPeriodInDays" }

    return [PSCustomObject]@{
        ExcludeWuDrivers = ($exclDrv -eq 1)
        DriverSearchOff  = ($srchOrd -eq 0)
        DriverSearchVal  = $srchOrd
        FeatureDeferDays = if ($null -ne $defFeat) { [int]$defFeat } else { 0 }
        QualityDeferDays = if ($null -ne $defQual) { [int]$defQual } else { 0 }
    }
}

function Set-WuDriverPolicyState {
    param(
        [ValidateSet("Apply", "Undo")]
        [string]$Mode = "Apply",
        [switch]$TouchExcludeDrivers,
        [switch]$TouchDriverSearch,
        [switch]$TouchFeatureDefer,
        [int]$FeatureDeferDays = 0,
        [switch]$TouchQualityDefer,
        [int]$QualityDeferDays = 0
    )

    $wuPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $wuUx  = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
    $drvSr = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching"

    $ensureKey = {
        param([string]$P)
        if (-not (Test-Path -LiteralPath $P)) {
            New-Item -Path $P -Force -ErrorAction Stop | Out-Null
        }
    }
    $removeVal = {
        param([string]$P, [string]$Name)
        if (Test-Path -LiteralPath $P) {
            $pr = Get-ItemProperty -LiteralPath $P -ErrorAction SilentlyContinue
            if ($null -ne $pr -and ($pr.PSObject.Properties.Name -contains $Name)) {
                Remove-ItemProperty -LiteralPath $P -Name $Name -Force -ErrorAction Stop
            }
        }
    }

    $logMsgs = New-Object System.Collections.ArrayList

    if ($TouchExcludeDrivers) {
        if ($Mode -eq "Apply") {
            & $ensureKey $wuPol
            Set-ItemProperty -LiteralPath $wuPol -Name "ExcludeWUDriversInQualityUpdate" -Value 1 -Type DWord -Force
            [void]$logMsgs.Add("WU sürücü kilidi etkinleştirildi (ExcludeWUDriversInQualityUpdate = 1).")
        } else {
            & $removeVal $wuPol "ExcludeWUDriversInQualityUpdate"
            [void]$logMsgs.Add("WU sürücü kilidi kaldırıldı (Windows varsayılanı).")
        }
    }

    if ($TouchDriverSearch) {
        if ($Mode -eq "Apply") {
            & $ensureKey $drvSr
            Set-ItemProperty -LiteralPath $drvSr -Name "SearchOrderConfig" -Value 0 -Type DWord -Force
            [void]$logMsgs.Add("Donanım takınca Windows Update sürücü araması kapatıldı (SearchOrderConfig = 0).")
        } else {
            & $ensureKey $drvSr
            Set-ItemProperty -LiteralPath $drvSr -Name "SearchOrderConfig" -Value 1 -Type DWord -Force
            [void]$logMsgs.Add("Donanım sürücü araması varsayılana alındı (SearchOrderConfig = 1).")
        }
    }

    if ($TouchFeatureDefer) {
        if ($Mode -eq "Apply" -and $FeatureDeferDays -gt 0) {
            & $ensureKey $wuPol
            & $ensureKey $wuUx
            Set-ItemProperty -LiteralPath $wuPol -Name "DeferFeatureUpdates" -Value 1 -Type DWord -Force
            Set-ItemProperty -LiteralPath $wuPol -Name "DeferFeatureUpdatesPeriodInDays" -Value ([int32]$FeatureDeferDays) -Type DWord -Force
            Set-ItemProperty -LiteralPath $wuUx  -Name "DeferFeatureUpdatesPeriodInDays" -Value ([int32]$FeatureDeferDays) -Type DWord -Force
            [void]$logMsgs.Add("Özellik Güncellemesi ertelemesi $FeatureDeferDays gün olarak ayarlandı.")
        } else {
            & $removeVal $wuPol "DeferFeatureUpdates"
            & $removeVal $wuPol "DeferFeatureUpdatesPeriodInDays"
            & $removeVal $wuUx  "DeferFeatureUpdatesPeriodInDays"
            [void]$logMsgs.Add("Özellik Güncellemesi ertelemesi varsayılana (0 gün) döndürüldü.")
        }
    }

    if ($TouchQualityDefer) {
        if ($Mode -eq "Apply" -and $QualityDeferDays -gt 0) {
            & $ensureKey $wuPol
            & $ensureKey $wuUx
            Set-ItemProperty -LiteralPath $wuPol -Name "DeferQualityUpdates" -Value 1 -Type DWord -Force
            Set-ItemProperty -LiteralPath $wuPol -Name "DeferQualityUpdatesPeriodInDays" -Value ([int32]$QualityDeferDays) -Type DWord -Force
            Set-ItemProperty -LiteralPath $wuUx  -Name "DeferQualityUpdatesPeriodInDays" -Value ([int32]$QualityDeferDays) -Type DWord -Force
            [void]$logMsgs.Add("Kalite Güncellemesi ertelemesi $QualityDeferDays gün olarak ayarlandı.")
        } else {
            & $removeVal $wuPol "DeferQualityUpdates"
            & $removeVal $wuPol "DeferQualityUpdatesPeriodInDays"
            & $removeVal $wuUx  "DeferQualityUpdatesPeriodInDays"
            [void]$logMsgs.Add("Kalite Güncellemesi ertelemesi varsayılana (0 gün) döndürüldü.")
        }
    }

    return @($logMsgs)
}

function Get-RemovableUsbDrives {
    $drives = New-Object System.Collections.ArrayList
    $seen   = New-Object 'System.Collections.Generic.HashSet[string]'

    try {
        $logical = @(Get-CimInstance Win32_LogicalDisk -Filter "DriveType=2" -ErrorAction SilentlyContinue)
        foreach ($d in $logical) {
            if ($d.DeviceID -and $seen.Add($d.DeviceID.ToUpper())) {
                $sizeGB = if ($d.Size -and $d.Size -gt 0) { [math]::Round($d.Size / 1GB, 1) } else { 0 }
                $lbl = if ($d.VolumeName) { $d.VolumeName } else { "USB Sürücü" }
                [void]$drives.Add([PSCustomObject]@{
                    Root    = "$($d.DeviceID)\"
                    Label   = "$($d.DeviceID)\ — $lbl ($sizeGB GB)"
                })
            }
        }
    } catch { }

    # Harici USB SSD/HDD (DriveType=3 ama BusType=USB) desteği
    try {
        $usbDisks = @(Get-Disk -ErrorAction SilentlyContinue | Where-Object { $_.BusType -eq "USB" })
        foreach ($ud in $usbDisks) {
            $parts = @(Get-Partition -DiskNumber $ud.Number -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter })
            foreach ($pt in $parts) {
                $dl = "$($pt.DriveLetter):"
                if ($seen.Add($dl.ToUpper())) {
                    $vol = Get-Volume -DriveLetter $pt.DriveLetter -ErrorAction SilentlyContinue
                    $lbl = if ($vol -and $vol.FileSystemLabel) { $vol.FileSystemLabel } else { "USB Disk" }
                    $sz  = if ($vol -and $vol.Size -gt 0) { [math]::Round($vol.Size / 1GB, 1) } else { 0 }
                    [void]$drives.Add([PSCustomObject]@{
                        Root  = "$dl\"
                        Label = "$dl\ — $lbl ($sz GB · USB)"
                    })
                }
            }
        }
    } catch { }

    return @($drives)
}
