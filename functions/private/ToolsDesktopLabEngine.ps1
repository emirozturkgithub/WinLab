# WinLab v0.1.0-beta — Faz 5 Ortak Motor (Depolama, Masaüstü, Ses & Araçlar)
# Saf PowerShell 5.1 iş mantığı (WPF bağımlılığı yoktur).

# ==============================================================================
# YARDIMCI: GÜVENLİ BOYUT / İSTATİSTİK HESAPLAMA (REPARSE POINT ATLAR)
# ==============================================================================
function Get-ToolsDirStatsSafe {
    param(
        [Parameter(Mandatory)][string]$Path,
        [int]$MaxDepth = 16
    )

    $files = [int64]0
    $bytes = [int64]0
    $latestWrite = [datetime]::MinValue
    if ([string]::IsNullOrWhiteSpace($Path) -or (-not (Test-Path -LiteralPath $Path))) {
        return [PSCustomObject]@{ Files = $files; Bytes = $bytes; LatestFileWrite = $latestWrite }
    }

    $stack = New-Object System.Collections.Generic.Stack[object]
    $stack.Push([PSCustomObject]@{ Dir = $Path; Depth = 0 })

    while ($stack.Count -gt 0) {
        $cur = $stack.Pop()
        try {
            $di = New-Object System.IO.DirectoryInfo($cur.Dir)
            if (($di.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
            foreach ($fi in $di.GetFiles()) {
                $files++
                $bytes += $fi.Length
                if ($fi.LastWriteTime -gt $latestWrite) {
                    $latestWrite = $fi.LastWriteTime
                }
            }
            if ($cur.Depth -lt $MaxDepth) {
                foreach ($sub in $di.GetDirectories()) {
                    if (($sub.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
                    $stack.Push([PSCustomObject]@{ Dir = $sub.FullName; Depth = ($cur.Depth + 1) })
                }
            }
        } catch {}
    }

    return [PSCustomObject]@{ Files = $files; Bytes = $bytes; LatestFileWrite = $latestWrite }
}

function Format-ToolsSizeText {
    param([int64]$Bytes)
    if ($Bytes -ge 1GB) { return ("{0:N2} GB" -f ($Bytes / 1GB)) }
    if ($Bytes -ge 1MB) { return ("{0:N1} MB" -f ($Bytes / 1MB)) }
    if ($Bytes -ge 1KB) { return ("{0:N0} KB" -f ($Bytes / 1KB)) }
    return "$Bytes B"
}

# ==============================================================================
# 1. KALDIRILMIŞ PROGRAM / OYUN ARTIĞI AVCISI (LEFTOVER HUNTER)
# ==============================================================================
function Get-ProtectedLeftoverWhitelist {
    return @(
        "microsoft", "windows", "windowsapps", "packages", "temp", "d3dscache", "crashdumps",
        "connecteddevicesplatform", "programs", "virtualstore", "winlab", "minidebloatpro", "package cache",
        "nuget", "dotnet", "npm", "npm-cache", "pip", "pipx", "agy", "winsparkle", "everything",
        "whesvc", "yarn", "pnpm", "cargo", "rustup", "go", "uv", "powershell", "windowspowershell",
        "intel", "amd", "nvidia", "nvidia corporation", "realtek", "onedrive", "onedrivetemp",
        "saved games", "my music", "my pictures", "my videos", "usoprivate", "usoshared",
        ".ssh", ".nuget", ".dotnet", ".vscode", ".cargo", ".rustup",
        "comms", "diagnostics", "elevateddiagnostics",
        "iconcache", "internet explorer", "media player", "speech", "systemcertificates",
        "identities", "cryptneturlcache", "fontcache", "squirreltemp", "assembly",
        "application data", "start menu", "sendto", "templates", "desktop", "downloads",
        "favorites", "links", "contacts", "searches", "3d objects", "regid.1991-06.com.microsoft",
        "ssh", "windows defender", "windows nt", "windows security", "windows update",
        "windows feedback", "cache", "logs", "software", "drivers", "oem", "hp", "dell",
        "lenovo", "asus", "msi", "acer", "gigabyte", "logitech", "razer", "corsair", "steelseries"
    )
}

function ConvertTo-NormalizedAppToken {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    return ([regex]::Replace($Text.ToLowerInvariant(), '[^a-z0-9]', ''))
}

function Get-InstalledAppMatchData {
    $tokenSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $pathSet  = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

    $genericSegs = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($gs in @(
        "users", "appdata", "local", "locallow", "roaming", "programdata", "programs",
        "program files", "program files (x86)", "common files", "windows", "system32",
        "syswow64", "bin", "lib", "app", "apps", "games", "data", "files", "temp",
        "downloads", "documents", "desktop", "current", "resources", "updates", "cache",
        "Microsoft", "WindowsApps"
    )) {
        [void]$genericSegs.Add($gs)
    }
    if ($env:USERNAME) { [void]$genericSegs.Add($env:USERNAME) }

    $excludedRoots = @(
        $env:LOCALAPPDATA,
        $env:APPDATA,
        $env:ProgramData,
        $env:USERPROFILE,
        $env:SystemRoot,
        $env:ProgramFiles,
        ${env:ProgramFiles(x86)},
        [Environment]::GetFolderPath("MyDocuments")
    ) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.Trim().TrimEnd('\') }

    $addToken = {
        param([string]$Raw)
        if ([string]::IsNullOrWhiteSpace($Raw)) { return }
        $norm = ConvertTo-NormalizedAppToken -Text $Raw
        if ($norm.Length -ge 3) { [void]$tokenSet.Add($norm) }
        foreach ($part in ($Raw -split '[\s\-_\.,\\/:\(\)\[\]]+')) {
            $pn = ConvertTo-NormalizedAppToken -Text $part
            if ($pn.Length -ge 4) { [void]$tokenSet.Add($pn) }
        }
    }

    $addPathRef = {
        param([string]$RawPath)
        if ([string]::IsNullOrWhiteSpace($RawPath)) { return }
        $clean = $RawPath.Trim().Trim('"').TrimEnd('\')
        if ([string]::IsNullOrWhiteSpace($clean) -or $clean -notmatch '^[A-Za-z]:\\') { return }

        # Genel kökleri (AppData\Local, ProgramData, Windows vb.) birebir ekleme
        $isRoot = $false
        foreach ($er in $excludedRoots) {
            if ($clean.Equals($er, [System.StringComparison]::OrdinalIgnoreCase)) { $isRoot = $true; break }
        }
        if (-not $isRoot -and $clean.Length -gt 4) {
            [void]$pathSet.Add($clean)
        }

        # Yoldaki anlamlı klasör parçalarını da token olarak ekle (ör. AppData\Local\SomeApp\app-1.0)
        $parts = $clean -split '\\'
        foreach ($seg in $parts) {
            if ([string]::IsNullOrWhiteSpace($seg) -or $seg -match '^[A-Za-z]:$' -or $seg -match '^app-\d') { continue }
            if ($genericSegs.Contains($seg)) { continue }
            if ($seg -like "*.exe" -or $seg -like "*.dll" -or $seg -like "*.ico") { continue }
            & $addToken $seg
        }
    }

    $uninstPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    foreach ($up in $uninstPaths) {
        try {
            $items = Get-ItemProperty -Path $up -ErrorAction SilentlyContinue
            foreach ($it in $items) {
                if ($it.DisplayName)     { & $addToken ([string]$it.DisplayName) }
                if ($it.Publisher)       { & $addToken ([string]$it.Publisher) }
                if ($it.InstallLocation) {
                    $loc = [Environment]::ExpandEnvironmentVariables(([string]$it.InstallLocation).Trim().Trim('"'))
                    & $addPathRef $loc
                }
                if ($it.DisplayIcon) {
                    try {
                        $iconClean = [Environment]::ExpandEnvironmentVariables(([string]$it.DisplayIcon).Split(',')[0].Trim().Trim('"'))
                        if ($iconClean -match '^[A-Za-z]:\\') {
                            $dir = Split-Path -Path $iconClean -Parent -ErrorAction SilentlyContinue
                            if ($dir) { & $addPathRef $dir }
                        }
                    } catch {}
                }
                if ($it.UninstallString) {
                    try {
                        $uStr = [Environment]::ExpandEnvironmentVariables([string]$it.UninstallString).Trim()
                        $exePath = ""
                        if ($uStr -match '^"([^"]+\.exe)"') {
                            $exePath = $Matches[1]
                        } elseif ($uStr -match '^([A-Za-z]:\\[^\s]+\.exe)') {
                            $exePath = $Matches[1]
                        }
                        if ($exePath -and ($exePath -notmatch '\\msiexec\.exe$') -and ($exePath -notmatch '\\System32\\') -and ($exePath -notmatch '\\SysWOW64\\')) {
                            $uDir = Split-Path -Path $exePath -Parent -ErrorAction SilentlyContinue
                            if ($uDir) { & $addPathRef $uDir }
                        }
                    } catch {}
                }
            }
        } catch {}
    }

    try {
        foreach ($pkg in @(Get-AppxPackage -ErrorAction SilentlyContinue)) {
            if ($pkg.Name)              { & $addToken ([string]$pkg.Name) }
            if ($pkg.PackageFamilyName) { & $addToken ([string]$pkg.PackageFamilyName) }
            if ($pkg.InstallLocation)   { & $addPathRef ([string]$pkg.InstallLocation) }
        }
    } catch {}

    # Çalışan süreçlerin adları ve çalıştırılabilir dosya yolları (AppData/ProgramData içi taşınabilir/aktif araçları korur)
    try {
        $procs = @(Get-CimInstance -ClassName Win32_Process -Property Name, ExecutablePath -ErrorAction SilentlyContinue)
        foreach ($pr in $procs) {
            if ($pr.Name) {
                $baseName = [System.IO.Path]::GetFileNameWithoutExtension([string]$pr.Name)
                if ($baseName) { & $addToken $baseName }
            }
            if ($pr.ExecutablePath) {
                $ep = [string]$pr.ExecutablePath
                if ($ep -notmatch '\\System32\\' -and $ep -notmatch '\\SysWOW64\\') {
                    $pDir = Split-Path -Path $ep -Parent -ErrorAction SilentlyContinue
                    if ($pDir) { & $addPathRef $pDir }
                }
            }
        }
    } catch {}

    $progRoots = @(
        $env:ProgramFiles,
        ${env:ProgramFiles(x86)},
        (Join-Path $env:LOCALAPPDATA "Programs")
    )
    foreach ($pr in $progRoots) {
        if ($pr -and (Test-Path -LiteralPath $pr)) {
            foreach ($d in @(Get-ChildItem -LiteralPath $pr -Directory -ErrorAction SilentlyContinue)) {
                & $addToken $d.Name
            }
        }
    }

    return [PSCustomObject]@{
        Tokens       = $tokenSet
        PathPrefixes = @($pathSet)
    }
}

function Get-InstalledAppTokens {
    return (Get-InstalledAppMatchData).Tokens
}

function Get-LeftoverAppFolders {
    param(
        [string[]]$Scopes = @("Local", "Roaming", "ProgramData"),
        [int]$MinSizeMB = 20,
        [int]$HideRecentDays = 30
    )

    if ($MinSizeMB -lt 1) { $MinSizeMB = 1 }
    if ($HideRecentDays -lt 0) { $HideRecentDays = 0 }
    $minBytes   = [int64]$MinSizeMB * 1MB
    $cutoffDate = if ($HideRecentDays -gt 0) { (Get-Date).AddDays(-$HideRecentDays) } else { [datetime]::MinValue }
    $nowDate    = Get-Date
    $docsPath   = [Environment]::GetFolderPath("MyDocuments")

    $scopeRoots = @{
        "Local"       = $env:LOCALAPPDATA
        "Roaming"     = $env:APPDATA
        "ProgramData" = $env:ProgramData
        "Documents"   = $docsPath
    }

    $whitelist = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($w in (Get-ProtectedLeftoverWhitelist)) {
        [void]$whitelist.Add($w)
        $wn = ConvertTo-NormalizedAppToken -Text $w
        if ($wn) { [void]$whitelist.Add($wn) }
    }

    $matchData       = Get-InstalledAppMatchData
    $installedTokens = $matchData.Tokens
    $pathPrefixes    = @($matchData.PathPrefixes)
    $tokenArray      = New-Object System.Collections.Generic.List[string]
    foreach ($tk in $installedTokens) { [void]$tokenArray.Add($tk) }

    $results = New-Object System.Collections.ArrayList

    foreach ($sc in $Scopes) {
        $root = $scopeRoots[$sc]
        if ([string]::IsNullOrWhiteSpace($root) -or (-not (Test-Path -LiteralPath $root))) { continue }

        $dirs = @(Get-ChildItem -LiteralPath $root -Directory -Force -ErrorAction SilentlyContinue)
        foreach ($d in $dirs) {
            try {
                if (($d.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
                if (($d.Attributes -band [System.IO.FileAttributes]::System) -ne 0) { continue }

                $nameLower = $d.Name.ToLowerInvariant()
                $nameNorm  = ConvertTo-NormalizedAppToken -Text $d.Name
                if ([string]::IsNullOrWhiteSpace($nameNorm)) { continue }
                if ($whitelist.Contains($nameLower) -or $whitelist.Contains($nameNorm)) { continue }
                if ($nameLower.StartsWith("microsoft") -or $nameLower.StartsWith("windows")) { continue }

                # 1. Token eşleşmesi (DisplayName, Publisher, Appx, süreç adı, InstallLocation parçaları)
                $matched = $false
                if ($installedTokens.Contains($nameNorm)) {
                    $matched = $true
                } elseif ($nameNorm.Length -ge 4) {
                    foreach ($tk in $tokenArray) {
                        if ($tk.Length -ge 4 -and ($tk.Contains($nameNorm) -or $nameNorm.Contains($tk))) {
                            $matched = $true
                            break
                        }
                    }
                }

                # 2. Tam yol eşleşmesi (InstallLocation, DisplayIcon, UninstallString veya çalışan süreç .exe yolu bu klasör içindeyse)
                if (-not $matched) {
                    $dirClean  = $d.FullName.TrimEnd('\')
                    $dirPrefix = $dirClean + "\"
                    foreach ($pref in $pathPrefixes) {
                        if ($pref.Equals($dirClean, [System.StringComparison]::OrdinalIgnoreCase) -or $pref.StartsWith($dirPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                            $matched = $true
                            break
                        }
                    }
                }
                if ($matched) { continue }

                $stats = Get-ToolsDirStatsSafe -Path $d.FullName -MaxDepth 10
                if ($stats.Bytes -lt $minBytes) { continue }

                $latestWrite = if ($stats.LatestFileWrite -gt [datetime]::MinValue) { $stats.LatestFileWrite } else { $d.LastWriteTime }
                if ($HideRecentDays -gt 0 -and $latestWrite -gt $cutoffDate) { continue }

                $daysAgo = [math]::Max(0, [int][math]::Floor(($nowDate - $latestWrite).TotalDays))
                $risk = if ($sc -eq "Documents") {
                    "Belgeler / Oyun Kaydı Riski — İçeriği kontrol edin"
                } elseif ($daysAgo -lt 30) {
                    "Son 30 gün içinde aktif dosya değişimi ($daysAgo gün önce) — Dikkat!"
                } else {
                    "Kurulu programlarla ve aktif süreçlerle eşleşmedi (Son değişim: $daysAgo gün önce)"
                }

                [void]$results.Add([PSCustomObject]@{
                    Name              = $d.Name
                    FullPath          = $d.FullName
                    Scope             = $sc
                    SizeBytes         = [int64]$stats.Bytes
                    SizeMB            = [math]::Round($stats.Bytes / 1MB, 1)
                    SizeText          = Format-ToolsSizeText -Bytes $stats.Bytes
                    FileCount         = [int64]$stats.Files
                    LastWriteTime     = $latestWrite
                    DaysSinceModified = $daysAgo
                    IsRecent          = ($daysAgo -lt 30)
                    RiskNote          = $risk
                })
            } catch {}
        }
    }

    return @($results | Sort-Object -Property SizeBytes -Descending)
}

function Remove-LeftoverAppFolders {
    param([Parameter(Mandatory)][string[]]$Paths)

    $docsPath = [Environment]::GetFolderPath("MyDocuments")
    $allowedRoots = @(
        $env:LOCALAPPDATA,
        $env:APPDATA,
        $env:ProgramData,
        $docsPath
    ) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.TrimEnd('\') }

    $whitelist = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($w in (Get-ProtectedLeftoverWhitelist)) {
        [void]$whitelist.Add($w)
        $wn = ConvertTo-NormalizedAppToken -Text $w
        if ($wn) { [void]$whitelist.Add($wn) }
    }

    $deletedCount = 0
    $freedBytes   = [int64]0
    $failedItems  = New-Object System.Collections.ArrayList

    foreach ($p in $Paths) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        $clean = $p.TrimEnd('\')
        try {
            if (-not (Test-Path -LiteralPath $clean)) { continue }
            $parent = (Split-Path -Path $clean -Parent).TrimEnd('\')
            $leaf   = Split-Path -Path $clean -Leaf

            $inAllowed = $false
            foreach ($ar in $allowedRoots) {
                if ($parent.Equals($ar, [System.StringComparison]::OrdinalIgnoreCase)) {
                    $inAllowed = $true
                    break
                }
            }
            if (-not $inAllowed) {
                [void]$failedItems.Add("$clean (İzin verilen kök dışında — engellendi)")
                continue
            }

            $leafNorm = ConvertTo-NormalizedAppToken -Text $leaf
            if ($whitelist.Contains($leaf.ToLowerInvariant()) -or $whitelist.Contains($leafNorm)) {
                [void]$failedItems.Add("$clean (Korumalı klasör — engellendi)")
                continue
            }

            $di = Get-Item -LiteralPath $clean -Force -ErrorAction Stop
            if (-not $di.PSIsContainer) { continue }
            if (($di.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
                [void]$failedItems.Add("$clean (ReparsePoint/Junction — güvenlik nedeniyle atlandı)")
                continue
            }

            $stats = Get-ToolsDirStatsSafe -Path $clean -MaxDepth 10
            Remove-Item -LiteralPath $clean -Recurse -Force -ErrorAction Stop
            $deletedCount++
            $freedBytes += $stats.Bytes
        } catch {
            [void]$failedItems.Add("$clean ($($_.Exception.Message))")
        }
    }

    return [PSCustomObject]@{
        DeletedCount = $deletedCount
        FreedBytes   = $freedBytes
        FailedItems  = @($failedItems)
    }
}

# ==============================================================================
# 2. SYMLINK KLASÖR TAŞIYICI (C: -> D:) & JUNCTION GERİ ALMA
# ==============================================================================
function Test-SymlinkMovePlan {
    param(
        [Parameter(Mandatory)][string]$SourcePath,
        [Parameter(Mandatory)][string]$TargetPath
    )

    $fail = {
        param([string]$Msg)
        return [PSCustomObject]@{
            Valid           = $false
            Reason          = $Msg
            SourcePath      = $SourcePath
            TargetPath      = $TargetPath
            SourceBytes     = [int64]0
            SourceFiles     = [int64]0
            TargetFreeBytes = [int64]0
            TargetDrive     = ""
            FileSystem      = ""
        }
    }

    if ([string]::IsNullOrWhiteSpace($SourcePath) -or [string]::IsNullOrWhiteSpace($TargetPath)) {
        return (& $fail "Kaynak ve hedef klasör yollarını seçin.")
    }

    $src = $SourcePath.Trim().TrimEnd('\')
    $dstRaw = $TargetPath.Trim()

    if (-not (Test-Path -LiteralPath $src)) {
        return (& $fail "Kaynak klasör bulunamadı: $src")
    }
    $srcItem = Get-Item -LiteralPath $src -Force -ErrorAction SilentlyContinue
    if (-not $srcItem -or (-not $srcItem.PSIsContainer)) {
        return (& $fail "Kaynak bir klasör olmalıdır.")
    }
    if (($srcItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        return (& $fail "Kaynak klasör zaten bir Junction / Symlink (ReparsePoint).")
    }
    if ($src -match '^[A-Za-z]:$') {
        return (& $fail "Sürücü kökü taşınamaz.")
    }

    $sysDrive = if ($env:SystemDrive) { $env:SystemDrive } else { "C:" }
    $protectedPaths = @(
        $env:SystemRoot,
        $env:ProgramFiles,
        ${env:ProgramFiles(x86)},
        "$sysDrive\Users",
        $env:USERPROFILE,
        $env:APPDATA,
        $env:LOCALAPPDATA,
        $env:ProgramData,
        "$sysDrive\Boot",
        "$sysDrive\Recovery",
        "$sysDrive\System Volume Information"
    ) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.TrimEnd('\') }

    foreach ($pp in $protectedPaths) {
        if ($src.Equals($pp, [System.StringComparison]::OrdinalIgnoreCase)) {
            return (& $fail "Kritik Windows klasörü doğrudan taşınamaz: $src")
        }
    }
    if ($src.StartsWith("$($env:SystemRoot)\", [System.StringComparison]::OrdinalIgnoreCase)) {
        return (& $fail "Windows sistem klasörü içindeki dizinler taşınamaz.")
    }

    $leaf = Split-Path -Path $src -Leaf
    if ($dstRaw -match '^[A-Za-z]:\\?$') {
        $dst = ($dstRaw.Substring(0, 2) + "\" + $leaf)
    } else {
        $dst = $dstRaw.TrimEnd('\')
        if ((Test-Path -LiteralPath $dst) -and ((Get-ChildItem -LiteralPath $dst -Force -ErrorAction SilentlyContinue | Measure-Object).Count -gt 0)) {
            $dst = Join-Path $dst $leaf
        }
    }

    if ($dst.Equals($src, [System.StringComparison]::OrdinalIgnoreCase)) {
        return (& $fail "Hedef yol kaynak yol ile aynı olamaz.")
    }
    if ($dst.StartsWith("$src\", [System.StringComparison]::OrdinalIgnoreCase) -or $src.StartsWith("$dst\", [System.StringComparison]::OrdinalIgnoreCase)) {
        return (& $fail "Hedef klasör kaynağın içinde (veya kaynağı kapsayan üst dizin) olamaz.")
    }
    if (Test-Path -LiteralPath $dst) {
        $existingCount = (Get-ChildItem -LiteralPath $dst -Force -ErrorAction SilentlyContinue | Measure-Object).Count
        if ($existingCount -gt 0) {
            return (& $fail "Hedef klasör zaten dolu: $dst (Lütfen boş bir hedef klasör seçin).")
        }
    }

    if ($dst -notmatch '^([A-Za-z]):\\') {
        return (& $fail "Geçerli bir yerel sürücü hedef yolu girin (ör. D:\Tasinanlar\Oyun).")
    }
    $targetLetter = $Matches[1].ToUpperInvariant()

    $driveInfo = $null
    try {
        $driveInfo = New-Object System.IO.DriveInfo($targetLetter)
        if (-not $driveInfo.IsReady) { return (& $fail "Hedef sürücü ($targetLetter`:) hazır değil.") }
    } catch {
        return (& $fail "Hedef sürücü okunamadı: $($_.Exception.Message)")
    }

    if (-not $driveInfo.DriveFormat.Equals("NTFS", [System.StringComparison]::OrdinalIgnoreCase)) {
        return (& $fail "Hedef sürücü ($targetLetter`:) dosya sistemi $($driveInfo.DriveFormat); Junction taşıma için NTFS gereklidir.")
    }

    $srcStats = Get-ToolsDirStatsSafe -Path $src -MaxDepth 20
    $requiredBytes = [int64]([math]::Ceiling($srcStats.Bytes * 1.05)) + 100MB
    if ($driveInfo.AvailableFreeSpace -lt $requiredBytes) {
        return (& $fail "Hedef sürücüde ($targetLetter`:) yetersiz boş alan. Gereken: $(Format-ToolsSizeText $requiredBytes), Mevcut: $(Format-ToolsSizeText $driveInfo.AvailableFreeSpace).")
    }

    return [PSCustomObject]@{
        Valid           = $true
        Reason          = "Plan doğrulandı: $($srcStats.Files) dosya ($(Format-ToolsSizeText $srcStats.Bytes)) -> $dst (Hedef boş: $(Format-ToolsSizeText $driveInfo.AvailableFreeSpace), NTFS)"
        SourcePath      = $src
        TargetPath      = $dst
        SourceBytes     = [int64]$srcStats.Bytes
        SourceFiles     = [int64]$srcStats.Files
        TargetFreeBytes = [int64]$driveInfo.AvailableFreeSpace
        TargetDrive     = "${targetLetter}:"
        FileSystem      = $driveInfo.DriveFormat
    }
}

function Invoke-SymlinkFolderMove {
    param(
        [Parameter(Mandatory)][string]$SourcePath,
        [Parameter(Mandatory)][string]$TargetPath,
        [string]$HistoryFilePath = "",
        [switch]$KeepBackup,
        $LogQueue = $null
    )

    $pushLog = {
        param([string]$Line)
        if ($LogQueue) { try { $LogQueue.Enqueue($Line) } catch {} }
    }

    $plan = Test-SymlinkMovePlan -SourcePath $SourcePath -TargetPath $TargetPath
    if (-not $plan.Valid) {
        & $pushLog "HATA: $($plan.Reason)"
        return [PSCustomObject]@{ Success = $false; Message = $plan.Reason; SourcePath = $SourcePath; TargetPath = $TargetPath }
    }

    $src = $plan.SourcePath
    $dst = $plan.TargetPath
    & $pushLog "Plan doğrulandı: $src -> $dst ($(Format-ToolsSizeText $plan.SourceBytes), $($plan.SourceFiles) dosya)"

    try {
        if (-not (Test-Path -LiteralPath $dst)) {
            New-Item -Path $dst -ItemType Directory -Force -ErrorAction Stop | Out-Null
        }
    } catch {
        $msg = "Hedef klasör oluşturulamadı: $($_.Exception.Message)"
        & $pushLog "HATA: $msg"
        return [PSCustomObject]@{ Success = $false; Message = $msg; SourcePath = $src; TargetPath = $dst }
    }

    & $pushLog "Robocopy ile güvenli kopyalama başlıyor..."
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "robocopy.exe"
    $psi.Arguments = "`"$src`" `"$dst`" /E /COPY:DAT /DCOPY:DAT /XJ /R:2 /W:2 /NP /NDL /NJH /NJS"
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi
    [void]$proc.Start()
    while (-not $proc.StandardOutput.EndOfStream) {
        $ln = $proc.StandardOutput.ReadLine()
        if (-not [string]::IsNullOrWhiteSpace($ln)) { & $pushLog $ln.Trim() }
    }
    $errOut = $proc.StandardError.ReadToEnd()
    $proc.WaitForExit()
    $rc = $proc.ExitCode
    $proc.Dispose()

    if ($rc -ge 8) {
        $msg = "Robocopy başarısız oldu (Çıkış kodu: $rc). Kaynak klasöre dokunulmadı. $errOut"
        & $pushLog "HATA: $msg"
        return [PSCustomObject]@{ Success = $false; Message = $msg; SourcePath = $src; TargetPath = $dst }
    }

    & $pushLog "Kopyalama doğrulaması yapılıyor..."
    $dstStats = Get-ToolsDirStatsSafe -Path $dst -MaxDepth 20
    if ($dstStats.Files -lt $plan.SourceFiles -or $dstStats.Bytes -lt $plan.SourceBytes) {
        $msg = "Doğrulama uyuşmazlığı (Kaynak: $($plan.SourceFiles) dosya / $($plan.SourceBytes) B, Hedef: $($dstStats.Files) dosya / $($dstStats.Bytes) B). Kaynak korundu."
        & $pushLog "HATA: $msg"
        return [PSCustomObject]@{ Success = $false; Message = $msg; SourcePath = $src; TargetPath = $dst }
    }

    $stamp = Get-Date -Format "yyyyMMddHHmmss"
    $bakPath = "$src.winlab_bak_$stamp"
    & $pushLog "Kaynak geçici yedeğe taşınıyor (kilit testi): $bakPath"
    try {
        [System.IO.Directory]::Move($src, $bakPath)
    } catch {
        $msg = "Kaynak klasör kilitli olduğu için yeniden adlandırılamadı ($($_.Exception.Message)). Önce 'Dosya Kilidi Bulucu' ile kilitli süreçleri kapatın."
        & $pushLog "HATA: $msg"
        return [PSCustomObject]@{ Success = $false; Message = $msg; SourcePath = $src; TargetPath = $dst }
    }

    & $pushLog "Junction (mklink /J) oluşturuluyor..."
    $mkProc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c mklink /J `"$src`" `"$dst`"" -Wait -PassThru -WindowStyle Hidden
    $mkOk = ($mkProc.ExitCode -eq 0) -and (Test-Path -LiteralPath $src)
    if ($mkOk) {
        $jItem = Get-Item -LiteralPath $src -Force -ErrorAction SilentlyContinue
        $mkOk = ($null -ne $jItem) -and (($jItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)
    }

    if (-not $mkOk) {
        & $pushLog "HATA: mklink /J başarısız oldu! Kaynak klasör geri alınıyor..."
        try {
            if (Test-Path -LiteralPath $src) { [System.IO.Directory]::Delete($src, $false) }
            [System.IO.Directory]::Move($bakPath, $src)
        } catch {}
        return [PSCustomObject]@{ Success = $false; Message = "Junction oluşturulamadı, orijinal klasör geri yüklendi."; SourcePath = $src; TargetPath = $dst }
    }

    if (-not $KeepBackup) {
        & $pushLog "Geçici kaynak yedeği temizleniyor..."
        try { Remove-Item -LiteralPath $bakPath -Recurse -Force -ErrorAction Stop } catch {
            & $pushLog "UYARI: Yedek klasör tam silinemedi, elle silebilirsiniz: $bakPath"
        }
    } else {
        & $pushLog "Yedek klasör isteğinizle korundu: $bakPath"
    }

    if (-not [string]::IsNullOrWhiteSpace($HistoryFilePath)) {
        try {
            $histDir = Split-Path -Path $HistoryFilePath -Parent
            if ($histDir -and (-not (Test-Path -LiteralPath $histDir))) {
                New-Item -Path $histDir -ItemType Directory -Force | Out-Null
            }
            $entries = New-Object System.Collections.ArrayList
            if (Test-Path -LiteralPath $HistoryFilePath) {
                $old = Get-Content -LiteralPath $HistoryFilePath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue | ConvertFrom-Json -ErrorAction SilentlyContinue
                foreach ($o in @($old)) {
                    if ($o -and $o.SourcePath -and (-not $o.SourcePath.Equals($src, [System.StringComparison]::OrdinalIgnoreCase))) {
                        [void]$entries.Add($o)
                    }
                }
            }
            [void]$entries.Add([PSCustomObject]@{
                SourcePath = $src
                TargetPath = $dst
                MovedAt    = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
                SizeBytes  = [int64]$plan.SourceBytes
                BackupPath = if ($KeepBackup) { $bakPath } else { "" }
            })
            $json = ConvertTo-Json -InputObject @($entries) -Depth 4
            Set-Content -LiteralPath $HistoryFilePath -Value $json -Encoding UTF8
        } catch {}
    }

    & $pushLog "TAMAMLANDI: $src artık şeffaf olarak $dst hedefine bağlı."
    return [PSCustomObject]@{ Success = $true; Message = "Taşıma ve Junction oluşturma tamamlandı: $src -> $dst"; SourcePath = $src; TargetPath = $dst; BackupPath = if ($KeepBackup) { $bakPath } else { "" } }
}

function Get-DirectoryJunctions {
    param([string]$HistoryFilePath = "")

    $list = New-Object System.Collections.ArrayList
    if (-not [string]::IsNullOrWhiteSpace($HistoryFilePath) -and (Test-Path -LiteralPath $HistoryFilePath)) {
        try {
            $raw = Get-Content -LiteralPath $HistoryFilePath -Raw -Encoding UTF8 -ErrorAction Stop
            $items = ConvertFrom-Json -InputObject $raw -ErrorAction Stop
            foreach ($it in @($items)) {
                if (-not $it -or [string]::IsNullOrWhiteSpace($it.SourcePath)) { continue }
                $status = "Eksik"
                $liveTarget = [string]$it.TargetPath
                if (Test-Path -LiteralPath $it.SourcePath) {
                    $gi = Get-Item -LiteralPath $it.SourcePath -Force -ErrorAction SilentlyContinue
                    if ($gi -and (($gi.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)) {
                        try {
                            if ($gi.Target) { $liveTarget = @($gi.Target)[0] }
                        } catch {}
                        if ($liveTarget -and (Test-Path -LiteralPath $liveTarget)) { $status = "Aktif Junction" }
                        else { $status = "Hedef Eksik!" }
                    } else {
                        $status = "Normal Klasör (Çözülmüş)"
                    }
                }
                [void]$list.Add([PSCustomObject]@{
                    SourcePath = [string]$it.SourcePath
                    TargetPath = $liveTarget
                    MovedAt    = [string]$it.MovedAt
                    SizeText   = Format-ToolsSizeText -Bytes ([int64]$it.SizeBytes)
                    Status     = $status
                })
            }
        } catch {}
    }
    return @($list)
}

function Restore-SymlinkFolderMove {
    param(
        [Parameter(Mandatory)][string]$JunctionPath,
        [string]$HistoryFilePath = "",
        $LogQueue = $null
    )

    $pushLog = {
        param([string]$Line)
        if ($LogQueue) { try { $LogQueue.Enqueue($Line) } catch {} }
    }

    $jPath = $JunctionPath.Trim().TrimEnd('\')
    if (-not (Test-Path -LiteralPath $jPath)) {
        return [PSCustomObject]@{ Success = $false; Message = "Junction yolu bulunamadı: $jPath" }
    }

    $gi = Get-Item -LiteralPath $jPath -Force -ErrorAction SilentlyContinue
    if (-not $gi -or (-not $gi.PSIsContainer) -or (($gi.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -eq 0)) {
        return [PSCustomObject]@{ Success = $false; Message = "Seçili yol aktif bir Directory Junction (ReparsePoint) değil." }
    }

    $targetPath = ""
    try { if ($gi.Target) { $targetPath = @($gi.Target)[0] } } catch {}
    if ([string]::IsNullOrWhiteSpace($targetPath) -and $HistoryFilePath -and (Test-Path -LiteralPath $HistoryFilePath)) {
        try {
            $hist = ConvertFrom-Json (Get-Content -LiteralPath $HistoryFilePath -Raw -Encoding UTF8)
            $match = @($hist) | Where-Object { $_.SourcePath -and $_.SourcePath.Equals($jPath, [System.StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1
            if ($match) { $targetPath = [string]$match.TargetPath }
        } catch {}
    }
    if ([string]::IsNullOrWhiteSpace($targetPath) -or (-not (Test-Path -LiteralPath $targetPath))) {
        return [PSCustomObject]@{ Success = $false; Message = "Junction hedef klasörü bulunamadı: $targetPath" }
    }

    $targetPath = $targetPath.TrimEnd('\')
    $srcDriveLetter = $jPath.Substring(0, 1).ToUpperInvariant()
    $drv = New-Object System.IO.DriveInfo($srcDriveLetter)
    $tStats = Get-ToolsDirStatsSafe -Path $targetPath -MaxDepth 20
    $need = [int64]([math]::Ceiling($tStats.Bytes * 1.05)) + 100MB
    if ($drv.AvailableFreeSpace -lt $need) {
        return [PSCustomObject]@{ Success = $false; Message = "Geri taşıma için ${srcDriveLetter}: sürücüsünde yeterli boş alan yok (Gereken: $(Format-ToolsSizeText $need), Boş: $(Format-ToolsSizeText $drv.AvailableFreeSpace))." }
    }

    & $pushLog "Junction bağlantısı güvenle çözülüyor (hedef verilere dokunulmadan)..."
    try {
        [System.IO.Directory]::Delete($jPath, $false)
    } catch {
        return [PSCustomObject]@{ Success = $false; Message = "Junction kaldırılamadı: $($_.Exception.Message)" }
    }

    try {
        New-Item -Path $jPath -ItemType Directory -Force -ErrorAction Stop | Out-Null
    } catch {
        Start-Process -FilePath "cmd.exe" -ArgumentList "/c mklink /J `"$jPath`" `"$targetPath`"" -Wait -WindowStyle Hidden | Out-Null
        return [PSCustomObject]@{ Success = $false; Message = "Orijinal klasör yeniden oluşturulamadı; junction geri bağlandı." }
    }

    & $pushLog "Robocopy ile dosyalar geri taşınıyor: $targetPath -> $jPath"
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "robocopy.exe"
    $psi.Arguments = "`"$targetPath`" `"$jPath`" /E /COPY:DAT /DCOPY:DAT /XJ /R:2 /W:2 /NP /NDL /NJH /NJS"
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi
    [void]$proc.Start()
    while (-not $proc.StandardOutput.EndOfStream) {
        $ln = $proc.StandardOutput.ReadLine()
        if (-not [string]::IsNullOrWhiteSpace($ln)) { & $pushLog $ln.Trim() }
    }
    $proc.WaitForExit()
    $rc = $proc.ExitCode
    $proc.Dispose()

    $restoredStats = Get-ToolsDirStatsSafe -Path $jPath -MaxDepth 20
    if ($rc -ge 8 -or $restoredStats.Files -lt $tStats.Files) {
        return [PSCustomObject]@{ Success = $false; Message = "Geri kopyalama eksik kaldı (kod: $rc). Hedef kopya ($targetPath) güvenlik için korundu." }
    }

    & $pushLog "Doğrulama başarılı. Eski hedef klasör temizleniyor: $targetPath"
    try { Remove-Item -LiteralPath $targetPath -Recurse -Force -ErrorAction Stop } catch {
        & $pushLog "UYARI: Eski hedef klasör tam silinemedi, elle silebilirsiniz: $targetPath"
    }

    if (-not [string]::IsNullOrWhiteSpace($HistoryFilePath) -and (Test-Path -LiteralPath $HistoryFilePath)) {
        try {
            $old = ConvertFrom-Json (Get-Content -LiteralPath $HistoryFilePath -Raw -Encoding UTF8)
            $rem = @($old | Where-Object { $_ -and $_.SourcePath -and (-not $_.SourcePath.Equals($jPath, [System.StringComparison]::OrdinalIgnoreCase)) })
            Set-Content -LiteralPath $HistoryFilePath -Value (ConvertTo-Json -InputObject $rem -Depth 4) -Encoding UTF8
        } catch {}
    }

    & $pushLog "TAMAMLANDI: $jPath orijinal konumuna geri taşındı."
    return [PSCustomObject]@{ Success = $true; Message = "Junction çözüldü ve klasör orijinal konumuna geri taşındı." }
}

# ==============================================================================
# 3. "BU DOSYA KULLANILIYOR" KİLİT ÇÖZÜCÜ (RESTART MANAGER API — rstrtmgr.dll)
# ==============================================================================
function Initialize-FileLockNative {
    if ("MiniDebloatTools.FileLockNative" -as [type]) { return }
    $src = @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

namespace MiniDebloatTools {
    public class LockedProcessHit {
        public int Pid;
        public string AppName;
        public string ServiceName;
        public int AppType;
    }

    public static class FileLockNative {
        private const int ERROR_MORE_DATA = 234;
        private const int CCH_RM_MAX_APP_NAME = 255;
        private const int CCH_RM_MAX_SVC_NAME = 63;

        [StructLayout(LayoutKind.Sequential)]
        private struct RM_UNIQUE_PROCESS {
            public int dwProcessId;
            public System.Runtime.InteropServices.ComTypes.FILETIME ProcessStartTime;
        }

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        private struct RM_PROCESS_INFO {
            public RM_UNIQUE_PROCESS Process;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = CCH_RM_MAX_APP_NAME + 1)]
            public string strAppName;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = CCH_RM_MAX_SVC_NAME + 1)]
            public string strServiceShortName;
            public int ApplicationType;
            public uint AppStatus;
            public uint TSSessionId;
            [MarshalAs(UnmanagedType.Bool)]
            public bool bRestartable;
        }

        [DllImport("rstrtmgr.dll", CharSet = CharSet.Unicode)]
        private static extern int RmStartSession(out uint pSessionHandle, int dwSessionFlags, string strSessionKey);

        [DllImport("rstrtmgr.dll", CharSet = CharSet.Unicode)]
        private static extern int RmRegisterResources(uint pSessionHandle, uint nFiles, string[] rgsFilenames,
            uint nApplications, IntPtr rgApplications, uint nServices, string[] rgsServiceNames);

        [DllImport("rstrtmgr.dll")]
        private static extern int RmGetList(uint dwSessionHandle, out uint pnProcInfoNeeded, ref uint pnProcInfo,
            [In, Out] RM_PROCESS_INFO[] rgAffectedApps, ref uint lpdwRebootReasons);

        [DllImport("rstrtmgr.dll")]
        private static extern int RmEndSession(uint pSessionHandle);

        public static LockedProcessHit[] GetLockingProcesses(string[] filePaths) {
            var hits = new Dictionary<int, LockedProcessHit>();
            if (filePaths == null || filePaths.Length == 0) return new LockedProcessHit[0];

            uint handle = 0;
            string key = Guid.NewGuid().ToString("N");
            int res = RmStartSession(out handle, 0, key);
            if (res != 0) throw new InvalidOperationException("RmStartSession failed with code " + res);

            try {
                res = RmRegisterResources(handle, (uint)filePaths.Length, filePaths, 0, IntPtr.Zero, 0, null);
                if (res != 0) return new LockedProcessHit[0];

                uint pnProcInfoNeeded = 0;
                uint pnProcInfo = 0;
                uint lpdwRebootReasons = 0;

                res = RmGetList(handle, out pnProcInfoNeeded, ref pnProcInfo, null, ref lpdwRebootReasons);
                if (res == ERROR_MORE_DATA && pnProcInfoNeeded > 0) {
                    pnProcInfo = pnProcInfoNeeded + 4;
                    RM_PROCESS_INFO[] infos = new RM_PROCESS_INFO[pnProcInfo];
                    res = RmGetList(handle, out pnProcInfoNeeded, ref pnProcInfo, infos, ref lpdwRebootReasons);
                    if (res == 0) {
                        for (int i = 0; i < pnProcInfo; i++) {
                            int pid = infos[i].Process.dwProcessId;
                            if (pid > 0 && !hits.ContainsKey(pid)) {
                                hits[pid] = new LockedProcessHit {
                                    Pid = pid,
                                    AppName = infos[i].strAppName ?? "",
                                    ServiceName = infos[i].strServiceShortName ?? "",
                                    AppType = infos[i].ApplicationType
                                };
                            }
                        }
                    }
                }
            } finally {
                RmEndSession(handle);
            }

            var arr = new LockedProcessHit[hits.Count];
            hits.Values.CopyTo(arr, 0);
            return arr;
        }
    }
}
"@
    Add-Type -TypeDefinition $src -Language CSharp -ErrorAction Stop
}

function Get-FileLockingProcesses {
    param(
        [Parameter(Mandatory)][string]$TargetPath,
        [int]$MaxFolderFiles = 250
    )

    if ([string]::IsNullOrWhiteSpace($TargetPath) -or (-not (Test-Path -LiteralPath $TargetPath))) {
        throw "Hedef dosya veya klasör bulunamadı: $TargetPath"
    }

    Initialize-FileLockNative

    $files = New-Object System.Collections.Generic.List[string]
    $item = Get-Item -LiteralPath $TargetPath -Force -ErrorAction Stop
    if ($item.PSIsContainer) {
        $found = @(Get-ChildItem -LiteralPath $TargetPath -File -Recurse -Force -ErrorAction SilentlyContinue | Select-Object -First $MaxFolderFiles)
        foreach ($f in $found) { [void]$files.Add($f.FullName) }
    } else {
        [void]$files.Add($item.FullName)
    }

    if ($files.Count -eq 0) { return @() }

    $hitMap = @{}
    $chunkSize = 50
    for ($i = 0; $i -lt $files.Count; $i += $chunkSize) {
        $take = [math]::Min($chunkSize, $files.Count - $i)
        $chunk = New-Object string[] $take
        for ($j = 0; $j -lt $take; $j++) { $chunk[$j] = $files[$i + $j] }
        try {
            $res = [MiniDebloatTools.FileLockNative]::GetLockingProcesses($chunk)
            foreach ($r in @($res)) {
                if (-not $hitMap.ContainsKey($r.Pid)) {
                    $hitMap[$r.Pid] = $r
                }
            }
        } catch {}
    }

    $output = New-Object System.Collections.ArrayList
    foreach ($pidKey in $hitMap.Keys) {
        $h = $hitMap[$pidKey]
        $pName = ""
        $exePath = ""
        try {
            $pObj = Get-Process -Id $h.Pid -ErrorAction SilentlyContinue
            if ($pObj) {
                $pName = $pObj.ProcessName
                try { $exePath = $pObj.MainModule.FileName } catch {}
            }
        } catch {}
        if ([string]::IsNullOrWhiteSpace($pName)) { $pName = $h.AppName }

        $prot = "KillOrRestart"
        if (Get-Command Test-ProtectedSystemProcess -ErrorAction SilentlyContinue) {
            $prot = Test-ProtectedSystemProcess -ProcessName $pName -ProcessId $h.Pid
        }

        [void]$output.Add([PSCustomObject]@{
            Pid            = [int]$h.Pid
            ProcessName    = $pName
            AppName        = $h.AppName
            ServiceName    = $h.ServiceName
            ExecutablePath = $exePath
            Protection     = $prot
            ScannedFiles   = $files.Count
        })
    }

    return @($output | Sort-Object -Property ProcessName)
}

function Stop-FileLockingProcess {
    param(
        [Parameter(Mandatory)][int]$ProcessId,
        [string]$ProcessName = ""
    )

    if ([string]::IsNullOrWhiteSpace($ProcessName)) {
        $p = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
        if ($p) { $ProcessName = $p.ProcessName }
    }

    $prot = "KillOrRestart"
    if (Get-Command Test-ProtectedSystemProcess -ErrorAction SilentlyContinue) {
        $prot = Test-ProtectedSystemProcess -ProcessName $ProcessName -ProcessId $ProcessId
    }

    if ($prot -eq "Protected") {
        return [PSCustomObject]@{ Success = $false; Action = "Blocked"; Message = "Kritik sistem süreci ($ProcessName / PID $ProcessId) güvenlik nedeniyle sonlandırılamaz." }
    }

    if ($prot -eq "RestartOnly") {
        try {
            Stop-Process -Id $ProcessId -Force -ErrorAction Stop
            Start-Sleep -Milliseconds 600
            if (-not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
                Start-Process "explorer.exe"
            }
            return [PSCustomObject]@{ Success = $true; Action = "Restarted"; Message = "explorer.exe güvenli şekilde yeniden başlatıldı." }
        } catch {
            return [PSCustomObject]@{ Success = $false; Action = "Error"; Message = "explorer.exe yeniden başlatılamadı: $($_.Exception.Message)" }
        }
    }

    try {
        Stop-Process -Id $ProcessId -Force -ErrorAction Stop
        return [PSCustomObject]@{ Success = $true; Action = "Killed"; Message = "Süreç sonlandırıldı: $ProcessName (PID $ProcessId)." }
    } catch {
        return [PSCustomObject]@{ Success = $false; Action = "Error"; Message = "Süreç sonlandırılamadı: $($_.Exception.Message)" }
    }
}

# ==============================================================================
# 4. WSL2 / DOCKER .VHDX DİSK SIKIŞTIRICI & .WSLCONFIG DÜZENLEYİCİ
# ==============================================================================
function Get-WslDockerVhdxFiles {
    param([string[]]$ExtraPaths = @())

    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $out  = New-Object System.Collections.ArrayList

    $addVhdx = {
        param([System.IO.FileInfo]$Fi, [string]$SourceLabel)
        if (-not $Fi -or (-not $seen.Add($Fi.FullName))) { return }
        $lbl = $SourceLabel
        if ($Fi.FullName -match '\\Packages\\([^\\]+)\\LocalState\\') {
            $lbl = "WSL Distro ($($Matches[1]))"
        } elseif ($Fi.FullName -match 'Docker') {
            $lbl = "Docker Desktop ($($Fi.Name))"
        } elseif ($Fi.FullName -match '\\wsl\\') {
            $lbl = "WSL2 Disk ($($Fi.Name))"
        }
        [void]$out.Add([PSCustomObject]@{
            Label         = $lbl
            FullPath      = $Fi.FullName
            SizeBytes     = [int64]$Fi.Length
            SizeGB        = [math]::Round($Fi.Length / 1GB, 2)
            SizeText      = Format-ToolsSizeText -Bytes $Fi.Length
            LastWriteTime = $Fi.LastWriteTime
            Source        = $SourceLabel
        })
    }

    # 1. AppData\Local\Packages\*\LocalState\*.vhdx (shallow, fast)
    $pkgRoot = Join-Path $env:LOCALAPPDATA "Packages"
    if (Test-Path -LiteralPath $pkgRoot) {
        foreach ($pd in @(Get-ChildItem -LiteralPath $pkgRoot -Directory -ErrorAction SilentlyContinue)) {
            $ls = Join-Path $pd.FullName "LocalState"
            if (Test-Path -LiteralPath $ls) {
                foreach ($vf in @(Get-ChildItem -LiteralPath $ls -Filter "*.vhdx" -File -ErrorAction SilentlyContinue)) {
                    & $addVhdx $vf "WSL Package"
                }
            }
        }
    }

    # 2. Docker & WSL roots
    $scanDirs = @(
        @{ Path = (Join-Path $env:LOCALAPPDATA "Docker\wsl"); Label = "Docker WSL" },
        @{ Path = (Join-Path $env:LOCALAPPDATA "wsl"); Label = "WSL2" },
        @{ Path = (Join-Path $env:ProgramData "DockerDesktop"); Label = "Docker ProgramData" }
    )
    foreach ($sd in $scanDirs) {
        if (Test-Path -LiteralPath $sd.Path) {
            foreach ($vf in @(Get-ChildItem -LiteralPath $sd.Path -Filter "*.vhdx" -File -Recurse -ErrorAction SilentlyContinue)) {
                & $addVhdx $vf $sd.Label
            }
        }
    }

    # 3. Extra paths
    foreach ($ep in $ExtraPaths) {
        if ([string]::IsNullOrWhiteSpace($ep) -or (-not (Test-Path -LiteralPath $ep))) { continue }
        $it = Get-Item -LiteralPath $ep -ErrorAction SilentlyContinue
        if ($it -and (-not $it.PSIsContainer) -and $it.Extension -ieq ".vhdx") {
            & $addVhdx $it "Özel Yol"
        }
    }

    return @($out | Sort-Object -Property SizeBytes -Descending)
}

function Invoke-VhdxCompact {
    param(
        [Parameter(Mandatory)][string]$VhdxPath,
        [switch]$StopDocker,
        $LogQueue = $null
    )

    $pushLog = {
        param([string]$Line)
        if ($LogQueue) { try { $LogQueue.Enqueue($Line) } catch {} }
    }

    if ([string]::IsNullOrWhiteSpace($VhdxPath) -or (-not (Test-Path -LiteralPath $VhdxPath))) {
        return [PSCustomObject]@{ Success = $false; ExitCode = -1; BeforeBytes = 0; AfterBytes = 0; SavedBytes = 0; Message = "VHDX dosyası bulunamadı." }
    }
    if ($VhdxPath -notlike "*.vhdx") {
        return [PSCustomObject]@{ Success = $false; ExitCode = -1; BeforeBytes = 0; AfterBytes = 0; SavedBytes = 0; Message = "Yalnızca .vhdx dosyaları sıkıştırılabilir." }
    }
    if ($VhdxPath.IndexOf('"') -ge 0 -or $VhdxPath.IndexOf("`r") -ge 0 -or $VhdxPath.IndexOf("`n") -ge 0) {
        return [PSCustomObject]@{ Success = $false; ExitCode = -1; BeforeBytes = 0; AfterBytes = 0; SavedBytes = 0; Message = "Geçersiz dosya yolu karakteri tespit edildi." }
    }

    $before = (Get-Item -LiteralPath $VhdxPath -ErrorAction Stop).Length
    & $pushLog "Hedef VHDX: $VhdxPath (Başlangıç: $(Format-ToolsSizeText $before))"

    if ($StopDocker) {
        & $pushLog "Docker Desktop süreçleri durduruluyor..."
        foreach ($dp in @("Docker Desktop", "com.docker.backend", "com.docker.proxy")) {
            Get-Process -Name $dp -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        }
        Start-Sleep -Seconds 2
    }

    if (Get-Command "wsl.exe" -ErrorAction SilentlyContinue) {
        & $pushLog "wsl --shutdown çalıştırılıyor..."
        try {
            $wProc = Start-Process -FilePath "wsl.exe" -ArgumentList "--shutdown" -Wait -PassThru -WindowStyle Hidden -ErrorAction SilentlyContinue
            if ($wProc) { & $pushLog "wsl --shutdown tamamlandı (Kod: $($wProc.ExitCode))." }
        } catch {}
        Start-Sleep -Milliseconds 2500
    }

    $tmpScript = Join-Path $env:TEMP ("winlab_compact_" + [Guid]::NewGuid().ToString("N") + ".txt")
    $scriptText = @(
        "select vdisk file=`"$VhdxPath`""
        "attach vdisk readonly"
        "compact vdisk"
        "detach vdisk"
        "exit"
    ) -join "`r`n"

    $exitCode = -1
    try {
        [System.IO.File]::WriteAllText($tmpScript, $scriptText, [System.Text.Encoding]::ASCII)
        & $pushLog "diskpart compact vdisk başlatılıyor (bu işlem disk boyutuna göre birkaç dakika sürebilir)..."

        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "diskpart.exe"
        $psi.Arguments = "/s `"$tmpScript`""
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true

        $proc = New-Object System.Diagnostics.Process
        $proc.StartInfo = $psi
        [void]$proc.Start()
        while (-not $proc.StandardOutput.EndOfStream) {
            $ln = $proc.StandardOutput.ReadLine()
            if (-not [string]::IsNullOrWhiteSpace($ln)) { & $pushLog $ln.Trim() }
        }
        $errTxt = $proc.StandardError.ReadToEnd()
        if (-not [string]::IsNullOrWhiteSpace($errTxt)) { & $pushLog "STDERR: $errTxt" }
        $proc.WaitForExit()
        $exitCode = $proc.ExitCode
        $proc.Dispose()
    } finally {
        if (Test-Path -LiteralPath $tmpScript) {
            Remove-Item -LiteralPath $tmpScript -Force -ErrorAction SilentlyContinue
        }
    }

    $after = (Get-Item -LiteralPath $VhdxPath -ErrorAction SilentlyContinue).Length
    if (-not $after) { $after = $before }
    $saved = [math]::Max([int64]0, $before - $after)
    $ok = ($exitCode -eq 0)
    $msg = if ($ok) {
        "Sıkıştırma tamamlandı: $(Format-ToolsSizeText $before) -> $(Format-ToolsSizeText $after) (Kazanılan: $(Format-ToolsSizeText $saved))"
    } else {
        "diskpart hata kodu ile çıktı ($exitCode). VHDX başka bir süreç tarafından kullanılıyor olabilir."
    }
    & $pushLog $msg

    return [PSCustomObject]@{
        Success     = $ok
        ExitCode    = $exitCode
        BeforeBytes = [int64]$before
        AfterBytes  = [int64]$after
        SavedBytes  = [int64]$saved
        Message     = $msg
    }
}

function Get-WslConfigSettings {
    $cfgPath = Join-Path $env:USERPROFILE ".wslconfig"
    $res = [PSCustomObject]@{
        FilePath          = $cfgPath
        Exists            = (Test-Path -LiteralPath $cfgPath)
        Memory            = ""
        Processors        = ""
        Swap              = ""
        AutoMemoryReclaim = ""
        RawContent        = ""
    }
    if (-not $res.Exists) { return $res }

    try {
        $raw = [System.IO.File]::ReadAllText($cfgPath, [System.Text.Encoding]::UTF8)
        $res.RawContent = $raw
        $inWsl2 = $false
        foreach ($line in ($raw -split "`r?`n")) {
            $tr = $line.Trim()
            if ($tr -match '^\[(.+)\]$') {
                $inWsl2 = ($Matches[1].Trim().Equals("wsl2", [System.StringComparison]::OrdinalIgnoreCase))
                continue
            }
            if (-not $inWsl2 -or $tr.StartsWith("#") -or $tr.StartsWith(";")) { continue }
            if ($tr -match '^([^=]+)=(.*)$') {
                $k = $Matches[1].Trim().ToLowerInvariant()
                $v = $Matches[2].Trim()
                switch ($k) {
                    "memory"            { $res.Memory = $v }
                    "processors"        { $res.Processors = $v }
                    "swap"              { $res.Swap = $v }
                    "automemoryreclaim" { $res.AutoMemoryReclaim = $v }
                }
            }
        }
    } catch {}
    return $res
}

function Set-WslConfigSettings {
    param(
        [string]$Memory = "",
        [string]$Processors = "",
        [string]$Swap = "",
        [string]$AutoMemoryReclaim = ""
    )

    $cfgPath = Join-Path $env:USERPROFILE ".wslconfig"
    $updates = [ordered]@{}
    if (-not [string]::IsNullOrWhiteSpace($Memory)) {
        $m = $Memory.Trim()
        if ($m -match '^\d+$') { $m = "${m}GB" }
        $updates["memory"] = $m
    }
    if (-not [string]::IsNullOrWhiteSpace($Processors)) {
        $pNum = 0
        if ([int]::TryParse($Processors.Trim(), [ref]$pNum) -and $pNum -gt 0) {
            $updates["processors"] = "$pNum"
        }
    }
    if (-not [string]::IsNullOrWhiteSpace($Swap)) {
        $sw = $Swap.Trim()
        if ($sw -match '^\d+$') { $sw = "${sw}GB" }
        $updates["swap"] = $sw
    }
    if (-not [string]::IsNullOrWhiteSpace($AutoMemoryReclaim) -and $AutoMemoryReclaim -ne "(Değiştirme)") {
        $updates["autoMemoryReclaim"] = $AutoMemoryReclaim.Trim()
    }

    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path -LiteralPath $cfgPath) {
        $existing = [System.IO.File]::ReadAllText($cfgPath, [System.Text.Encoding]::UTF8) -split "`r?`n"
        foreach ($l in $existing) { [void]$lines.Add($l) }
    }

    $outLines = New-Object System.Collections.Generic.List[string]
    $foundWsl2 = $false
    $inWsl2 = $false
    $written = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

    $flushRemaining = {
        foreach ($uk in $updates.Keys) {
            if (-not $written.Contains($uk)) {
                [void]$outLines.Add("$uk=$($updates[$uk])")
                [void]$written.Add($uk)
            }
        }
    }

    foreach ($line in $lines) {
        $tr = $line.Trim()
        if ($tr -match '^\[(.+)\]$') {
            if ($inWsl2) { & $flushRemaining }
            $secName = $Matches[1].Trim()
            if ($secName.Equals("wsl2", [System.StringComparison]::OrdinalIgnoreCase)) {
                $foundWsl2 = $true
                $inWsl2 = $true
            } else {
                $inWsl2 = $false
            }
            [void]$outLines.Add($line)
            continue
        }

        if ($inWsl2 -and (-not $tr.StartsWith("#")) -and (-not $tr.StartsWith(";")) -and ($tr -match '^([^=]+)=')) {
            $key = $Matches[1].Trim()
            $matchedKey = $null
            foreach ($uk in $updates.Keys) {
                if ($uk.Equals($key, [System.StringComparison]::OrdinalIgnoreCase)) { $matchedKey = $uk; break }
            }
            if ($matchedKey) {
                [void]$outLines.Add("$matchedKey=$($updates[$matchedKey])")
                [void]$written.Add($matchedKey)
                continue
            }
        }
        [void]$outLines.Add($line)
    }

    if ($inWsl2) { & $flushRemaining }
    if (-not $foundWsl2) {
        if ($outLines.Count -gt 0 -and (-not [string]::IsNullOrWhiteSpace($outLines[$outLines.Count - 1]))) {
            [void]$outLines.Add("")
        }
        [void]$outLines.Add("[wsl2]")
        & $flushRemaining
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($cfgPath, (($outLines -join "`r`n").TrimEnd() + "`r`n"), $utf8NoBom)

    return [PSCustomObject]@{ Success = $true; FilePath = $cfgPath; Message = ".wslconfig UTF-8 (BOM'suz) kaydedildi. Etkin olması için 'wsl --shutdown' gerekir." }
}

# ==============================================================================
# 5. GELİŞMİŞ PANO / THUMBCACHE / ICONCACHE MERKEZİ
# ==============================================================================
function Get-ExplorerCacheStatus {
    $expDir = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Explorer"
    $thumbFiles = @()
    $iconFiles  = @()
    $thumbBytes = [int64]0
    $iconBytes  = [int64]0

    if (Test-Path -LiteralPath $expDir) {
        $thumbFiles = @(Get-ChildItem -LiteralPath $expDir -Filter "thumbcache*.db" -File -Force -ErrorAction SilentlyContinue)
        foreach ($f in $thumbFiles) { $thumbBytes += $f.Length }
        $iconFiles = @(Get-ChildItem -LiteralPath $expDir -Filter "iconcache*.db" -File -Force -ErrorAction SilentlyContinue)
        foreach ($f in $iconFiles) { $iconBytes += $f.Length }
    }
    $legacyIcon = Join-Path $env:LOCALAPPDATA "IconCache.db"
    if (Test-Path -LiteralPath $legacyIcon) {
        $li = Get-Item -LiteralPath $legacyIcon -Force -ErrorAction SilentlyContinue
        if ($li) { $iconBytes += $li.Length; $iconFiles += $li }
    }

    $clipHist = $null
    try {
        $clipHist = (Get-ItemProperty -LiteralPath "HKCU:\Software\Microsoft\Clipboard" -Name "EnableClipboardHistory" -ErrorAction SilentlyContinue).EnableClipboardHistory
    } catch {}
    $cbSvc = Get-Service -Name "cbdhsvc*" -ErrorAction SilentlyContinue | Select-Object -First 1

    return [PSCustomObject]@{
        ExplorerDir        = $expDir
        ThumbCount         = $thumbFiles.Count
        ThumbBytes         = $thumbBytes
        ThumbSizeText      = Format-ToolsSizeText -Bytes $thumbBytes
        IconCount          = $iconFiles.Count
        IconBytes          = $iconBytes
        IconSizeText       = Format-ToolsSizeText -Bytes $iconBytes
        ClipboardHistoryOn = ($clipHist -eq 1)
        ClipboardService   = if ($cbSvc) { "$($cbSvc.Name) ($($cbSvc.Status))" } else { "Bilinmiyor" }
    }
}

function Clear-ExplorerCaches {
    param(
        [bool]$ClearIconCache = $false,
        [bool]$ClearThumbCache = $false,
        [bool]$ClearClipboard = $false,
        [bool]$RestartExplorer = $false
    )

    $expDir = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Explorer"
    $iconDel = 0; $thumbDel = 0; $freed = [int64]0
    $locked = New-Object System.Collections.ArrayList
    $restarted = $false

    if ($ClearClipboard) {
        try {
            Start-Process -FilePath "cmd.exe" -ArgumentList "/c echo off | clip" -Wait -WindowStyle Hidden -ErrorAction SilentlyContinue
        } catch {}
    }

    $needFileOp = ($ClearIconCache -or $ClearThumbCache)
    if ($needFileOp) {
        try {
            if ($RestartExplorer) {
                Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
                Start-Sleep -Milliseconds 700
            }

            if ($ClearThumbCache -and (Test-Path -LiteralPath $expDir)) {
                foreach ($f in @(Get-ChildItem -LiteralPath $expDir -Filter "thumbcache*.db" -File -Force -ErrorAction SilentlyContinue)) {
                    try {
                        $sz = $f.Length
                        Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop
                        $thumbDel++; $freed += $sz
                    } catch { [void]$locked.Add($f.Name) }
                }
            }

            if ($ClearIconCache -and (Test-Path -LiteralPath $expDir)) {
                foreach ($f in @(Get-ChildItem -LiteralPath $expDir -Filter "iconcache*.db" -File -Force -ErrorAction SilentlyContinue)) {
                    try {
                        $sz = $f.Length
                        Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop
                        $iconDel++; $freed += $sz
                    } catch { [void]$locked.Add($f.Name) }
                }
                $legacyIcon = Join-Path $env:LOCALAPPDATA "IconCache.db"
                if (Test-Path -LiteralPath $legacyIcon) {
                    try {
                        $sz = (Get-Item -LiteralPath $legacyIcon -Force).Length
                        Remove-Item -LiteralPath $legacyIcon -Force -ErrorAction Stop
                        $iconDel++; $freed += $sz
                    } catch { [void]$locked.Add("IconCache.db") }
                }
            }
        } finally {
            if ($RestartExplorer) {
                Start-Sleep -Milliseconds 300
                if (-not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
                    Start-Process "explorer.exe"
                }
                $restarted = $true
            }
        }
    }

    return [PSCustomObject]@{
        Success           = $true
        IconDeleted       = $iconDel
        ThumbDeleted      = $thumbDel
        FreedBytes        = $freed
        FreedText         = Format-ToolsSizeText -Bytes $freed
        ClipboardCleared  = $ClearClipboard
        ExplorerRestarted = $restarted
        LockedFiles       = @($locked)
    }
}

# ==============================================================================
# 6. SES & MİKROFON STÜDYOSU
# ==============================================================================
function Get-AudioStudioState {
    $regPath = "HKCU:\Software\Microsoft\Multimedia\Audio"
    $duck = 1
    try {
        $prop = Get-ItemProperty -LiteralPath $regPath -Name "UserDuckingPreference" -ErrorAction SilentlyContinue
        if ($null -ne $prop -and $null -ne $prop.UserDuckingPreference) {
            $duck = [int]$prop.UserDuckingPreference
        }
    } catch {}

    $duckLabel = switch ($duck) {
        0 { "Tüm diğer sesleri kapat (%100 Kıs)" }
        1 { "Diğer sesleri %80 azalt (Windows Varsayılanı)" }
        2 { "Diğer sesleri %50 azalt" }
        3 { "Hiçbir şey yapma (Önerilen — Discord/Oyun)" }
        default { "Bilinmiyor ($duck)" }
    }

    $audioSvc = Get-Service -Name "Audiosrv" -ErrorAction SilentlyContinue
    $epSvc    = Get-Service -Name "AudioEndpointBuilder" -ErrorAction SilentlyContinue

    $devices = New-Object System.Collections.ArrayList
    try {
        $pnp = @(Get-PnpDevice -Class AudioEndpoint -Status OK -ErrorAction SilentlyContinue)
        foreach ($d in $pnp) {
            $kind = if ($d.InstanceId -like "*{0.0.1.00000000}*") { "Mikrofon (Giriş)" } elseif ($d.InstanceId -like "*{0.0.0.00000000}*") { "Hoparlör / Kulaklık (Çıkış)" } else { "Ses Aygıtı" }
            [void]$devices.Add([PSCustomObject]@{
                Name       = $d.FriendlyName
                Direction  = $kind
                Status     = [string]$d.Status
                InstanceId = $d.InstanceId
            })
        }
    } catch {}

    if ($devices.Count -eq 0) {
        try {
            foreach ($sd in @(Get-CimInstance -ClassName Win32_SoundDevice -ErrorAction SilentlyContinue)) {
                [void]$devices.Add([PSCustomObject]@{
                    Name       = $sd.Name
                    Direction  = "Ses Denetleyicisi"
                    Status     = [string]$sd.Status
                    InstanceId = $sd.DeviceID
                })
            }
        } catch {}
    }

    return [PSCustomObject]@{
        DuckingValue        = $duck
        DuckingLabel        = $duckLabel
        AudiosrvStatus      = if ($audioSvc) { [string]$audioSvc.Status } else { "Yok" }
        EndpointSvcStatus   = if ($epSvc) { [string]$epSvc.Status } else { "Yok" }
        Devices             = @($devices | Sort-Object -Property Direction, Name)
    }
}

function Set-AudioDuckingPreference {
    param([Parameter(Mandatory)][ValidateRange(0, 3)][int]$Mode)
    $regPath = "HKCU:\Software\Microsoft\Multimedia\Audio"
    if (-not (Test-Path -LiteralPath $regPath)) {
        New-Item -Path $regPath -Force -ErrorAction Stop | Out-Null
    }
    Set-ItemProperty -LiteralPath $regPath -Name "UserDuckingPreference" -Value $Mode -Type DWord -ErrorAction Stop
    return [PSCustomObject]@{ Success = $true; Mode = $Mode; Message = "İletişim ses kısma (UserDuckingPreference) ayarı güncellendi ($Mode)." }
}

function Restart-AudioServices {
    try {
        Restart-Service -Name "AudioEndpointBuilder" -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 400
        Restart-Service -Name "Audiosrv" -Force -ErrorAction Stop
        Start-Sleep -Milliseconds 500
        $a = (Get-Service -Name "Audiosrv" -ErrorAction SilentlyContinue).Status
        $e = (Get-Service -Name "AudioEndpointBuilder" -ErrorAction SilentlyContinue).Status
        return [PSCustomObject]@{ Success = ($a -eq "Running"); Audiosrv = "$a"; EndpointBuilder = "$e"; Message = "Ses servisleri yeniden başlatıldı (Audiosrv: $a, AudioEndpointBuilder: $e)." }
    } catch {
        return [PSCustomObject]@{ Success = $false; Audiosrv = "Hata"; EndpointBuilder = "Hata"; Message = "Ses servisleri yeniden başlatılamadı: $($_.Exception.Message)" }
    }
}

# ==============================================================================
# 7. BLUETOOTH & KABLOSUZ CİHAZ MERKEZİ
# ==============================================================================
function Get-BluetoothDevicesReport {
    $adapters = New-Object System.Collections.ArrayList
    $peripherals = New-Object System.Collections.ArrayList
    $bthSvc = Get-Service -Name "bthserv" -ErrorAction SilentlyContinue

    $batteryKey   = "{104EA319-6EE2-4701-BD47-8DDBF425BBE5} 2"
    $containerKey = "{8C7ED206-3F8A-4827-B3AB-AE9E1FAEFC6C} 2"

    try {
        $allBt = @(Get-PnpDevice -Class Bluetooth -ErrorAction SilentlyContinue)
        $containerBattery = @{}

        # Tüm sistemdeki ilgili PnP düğümlerinden pil yüzdesini ContainerId'ye göre topla
        try {
            $btRelated = @(Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object {
                $_.InstanceId -like "BTHENUM\*" -or $_.InstanceId -like "BTHLE*" -or $_.Class -eq "Bluetooth"
            })
            foreach ($node in $btRelated) {
                try {
                    $batProp = Get-PnpDeviceProperty -InstanceId $node.InstanceId -KeyName $batteryKey -ErrorAction SilentlyContinue
                    if ($batProp -and $null -ne $batProp.Data) {
                        $pct = [int]$batProp.Data
                        if ($pct -ge 0 -and $pct -le 100) {
                            $cProp = Get-PnpDeviceProperty -InstanceId $node.InstanceId -KeyName $containerKey -ErrorAction SilentlyContinue
                            if ($cProp -and $cProp.Data) {
                                $cid = [string]$cProp.Data
                                if (-not $containerBattery.ContainsKey($cid)) { $containerBattery[$cid] = $pct }
                            }
                        }
                    }
                } catch {}
            }
        } catch {}

        $seenContainers = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

        foreach ($dev in $allBt) {
            $id = [string]$dev.InstanceId
            $name = if (-not [string]::IsNullOrWhiteSpace($dev.FriendlyName)) { $dev.FriendlyName } else { $dev.Name }
            if ([string]::IsNullOrWhiteSpace($name)) { continue }

            if ($id -like "USB\*" -or $id -like "PCI\*" -or $id -like "ACPI\*") {
                [void]$adapters.Add([PSCustomObject]@{ Name = $name; Status = [string]$dev.Status; InstanceId = $id })
                continue
            }
            if ($id -like "BTH\MS_BTHBRB*" -or $id -like "BTH\MS_BTHLE*" -or $id -like "BTH\MS_RFCOMM*" -or $name -like "*Enumerator*" -or $name -like "*Avrcp*" -or $name -like "*Protocol*") {
                continue
            }

            $cid = ""
            try {
                $cp = Get-PnpDeviceProperty -InstanceId $id -KeyName $containerKey -ErrorAction SilentlyContinue
                if ($cp -and $cp.Data) { $cid = [string]$cp.Data }
            } catch {}

            $dedupKey = if ($cid) { $cid } else { $name }
            if (-not $seenContainers.Add($dedupKey)) { continue }

            $bat = $null
            try {
                $bp = Get-PnpDeviceProperty -InstanceId $id -KeyName $batteryKey -ErrorAction SilentlyContinue
                if ($bp -and $null -ne $bp.Data) { $bat = [int]$bp.Data }
            } catch {}
            if ($null -eq $bat -and $cid -and $containerBattery.ContainsKey($cid)) {
                $bat = $containerBattery[$cid]
            }

            [void]$peripherals.Add([PSCustomObject]@{
                Name        = $name
                Status      = [string]$dev.Status
                Connected   = ($dev.Status -eq "OK")
                BatteryPct  = $bat
                BatteryText = if ($null -ne $bat) { "%$bat" } else { "Raporlanmıyor" }
                InstanceId  = $id
            })
        }
    } catch {}

    return [PSCustomObject]@{
        ServiceStatus = if ($bthSvc) { [string]$bthSvc.Status } else { "Yok" }
        Adapters      = @($adapters)
        Devices       = @($peripherals | Sort-Object -Property @{Expression = { $_.Connected }; Descending = $true}, Name)
    }
}

function Get-WirelessPowerState {
    $subGuid = "2a737441-1930-4402-8d77-b2bebba308a3"
    $setGuid = "48e6b7a6-50f5-4782-a5d4-53bb8f07e226"
    $acVal = -1; $dcVal = -1
    $raw = ""
    try {
        if (Get-Command Invoke-DiagExternalCmd -ErrorAction SilentlyContinue) {
            $r = Invoke-DiagExternalCmd -FilePath "powercfg.exe" -Arguments "/query SCHEME_CURRENT $subGuid $setGuid" -TimeoutMs 8000
            $raw = $r.StdOut
        } else {
            $raw = (& powercfg.exe /query SCHEME_CURRENT $subGuid $setGuid 2>&1) -join "`n"
        }
        $hexMatches = [regex]::Matches($raw, '0x([0-9a-fA-F]{8})')
        if ($hexMatches.Count -ge 2) {
            $acVal = [Convert]::ToInt32($hexMatches[$hexMatches.Count - 2].Groups[1].Value, 16)
            $dcVal = [Convert]::ToInt32($hexMatches[$hexMatches.Count - 1].Groups[1].Value, 16)
        }
    } catch {}

    $stateText = if ($acVal -eq 0 -and $dcVal -eq 0) {
        "Kapalı (Yüksek Kararlılık — Bluetooth/USB kesilmez)"
    } elseif ($acVal -eq 1 -or $dcVal -eq 1) {
        "Açık (Güç Tasarrufu — AC:$acVal / Pil:$dcVal)"
    } else {
        "Okunamadı (Güç şeması desteklemiyor olabilir)"
    }

    return [PSCustomObject]@{
        AcValue    = $acVal
        DcValue    = $dcVal
        IsDisabled = ($acVal -eq 0 -and $dcVal -eq 0)
        StateText  = $stateText
    }
}

function Set-WirelessPowerState {
    param([Parameter(Mandatory)][bool]$DisableUsbSelectiveSuspend)
    $subGuid = "2a737441-1930-4402-8d77-b2bebba308a3"
    $setGuid = "48e6b7a6-50f5-4782-a5d4-53bb8f07e226"
    $val = if ($DisableUsbSelectiveSuspend) { 0 } else { 1 }
    try {
        & powercfg.exe /setacvalueindex SCHEME_CURRENT $subGuid $setGuid $val 2>&1 | Out-Null
        & powercfg.exe /setdcvalueindex SCHEME_CURRENT $subGuid $setGuid $val 2>&1 | Out-Null
        & powercfg.exe /setactive SCHEME_CURRENT 2>&1 | Out-Null
        $st = Get-WirelessPowerState
        return [PSCustomObject]@{ Success = $true; State = $st; Message = "USB/Bluetooth Seçici Askıya Alma güncellendi: $($st.StateText)" }
    } catch {
        return [PSCustomObject]@{ Success = $false; State = $null; Message = "Güç ayarı değiştirilemedi: $($_.Exception.Message)" }
    }
}

# ==============================================================================
# 8. MONİTÖR YENİLEME HIZI (Hz), HDR & ÇOKLU EKRAN ANAHTARI
# ==============================================================================
function Initialize-DisplayModeNative {
    if ("MiniDebloatTools.DisplayModeNative" -as [type]) { return }
    $src = @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

namespace MiniDebloatTools {
    public class MonitorModeInfo {
        public string DeviceName;
        public string DeviceString;
        public string MonitorName;
        public bool IsPrimary;
        public int Width;
        public int Height;
        public int BitsPerPel;
        public int CurrentHz;
        public int[] SupportedHz;
    }

    public static class DisplayModeNative {
        private const int ENUM_CURRENT_SETTINGS = -1;
        private const int DISPLAY_DEVICE_ACTIVE = 0x1;
        private const int DISPLAY_DEVICE_PRIMARY_DEVICE = 0x4;
        private const int DM_BITSPERPEL = 0x40000;
        private const int DM_PELSWIDTH = 0x80000;
        private const int DM_PELSHEIGHT = 0x100000;
        private const int DM_DISPLAYFREQUENCY = 0x400000;
        public const int CDS_UPDATEREGISTRY = 0x01;
        public const int CDS_TEST = 0x02;
        public const int DISP_CHANGE_SUCCESSFUL = 0;

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        private struct DISPLAY_DEVICE {
            public int cb;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
            public string DeviceName;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)]
            public string DeviceString;
            public int StateFlags;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)]
            public string DeviceID;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)]
            public string DeviceKey;
        }

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        private struct DEVMODE {
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
            public string dmDeviceName;
            public short dmSpecVersion;
            public short dmDriverVersion;
            public short dmSize;
            public short dmDriverExtra;
            public int dmFields;
            public int dmPositionX;
            public int dmPositionY;
            public int dmDisplayOrientation;
            public int dmDisplayFixedOutput;
            public short dmColor;
            public short dmDuplex;
            public short dmYResolution;
            public short dmTTOption;
            public short dmCollate;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
            public string dmFormName;
            public short dmLogPixels;
            public int dmBitsPerPel;
            public int dmPelsWidth;
            public int dmPelsHeight;
            public int dmDisplayFlags;
            public int dmDisplayFrequency;
            public int dmICMMethod;
            public int dmICMIntent;
            public int dmMediaType;
            public int dmDitherType;
            public int dmReserved1;
            public int dmReserved2;
            public int dmPanningWidth;
            public int dmPanningHeight;
        }

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        private static extern bool EnumDisplayDevices(string lpDevice, uint iDevNum, ref DISPLAY_DEVICE lpDisplayDevice, uint dwFlags);

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        private static extern bool EnumDisplaySettings(string lpszDeviceName, int iModeNum, ref DEVMODE lpDevMode);

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        private static extern int ChangeDisplaySettingsEx(string lpszDeviceName, ref DEVMODE lpDevMode, IntPtr hwnd, int dwflags, IntPtr lParam);

        public static MonitorModeInfo[] GetActiveMonitors() {
            var list = new List<MonitorModeInfo>();
            for (uint i = 0; i < 32; i++) {
                DISPLAY_DEVICE dd = new DISPLAY_DEVICE();
                dd.cb = Marshal.SizeOf(dd);
                if (!EnumDisplayDevices(null, i, ref dd, 0)) break;
                if ((dd.StateFlags & DISPLAY_DEVICE_ACTIVE) == 0) continue;

                DEVMODE cur = new DEVMODE();
                cur.dmSize = (short)Marshal.SizeOf(cur);
                if (!EnumDisplaySettings(dd.DeviceName, ENUM_CURRENT_SETTINGS, ref cur)) continue;

                string monName = dd.DeviceString;
                DISPLAY_DEVICE monDd = new DISPLAY_DEVICE();
                monDd.cb = Marshal.SizeOf(monDd);
                if (EnumDisplayDevices(dd.DeviceName, 0, ref monDd, 0) && !string.IsNullOrWhiteSpace(monDd.DeviceString)) {
                    monName = monDd.DeviceString;
                }

                var hzSet = new HashSet<int>();
                hzSet.Add(cur.dmDisplayFrequency);
                int modeIdx = 0;
                DEVMODE dm = new DEVMODE();
                dm.dmSize = (short)Marshal.SizeOf(dm);
                while (EnumDisplaySettings(dd.DeviceName, modeIdx++, ref dm)) {
                    if (dm.dmPelsWidth == cur.dmPelsWidth && dm.dmPelsHeight == cur.dmPelsHeight && dm.dmBitsPerPel == cur.dmBitsPerPel && dm.dmDisplayFrequency > 0) {
                        hzSet.Add(dm.dmDisplayFrequency);
                    }
                }

                var hzList = new List<int>(hzSet);
                hzList.Sort((a, b) => b.CompareTo(a));

                list.Add(new MonitorModeInfo {
                    DeviceName = dd.DeviceName,
                    DeviceString = dd.DeviceString,
                    MonitorName = monName,
                    IsPrimary = (dd.StateFlags & DISPLAY_DEVICE_PRIMARY_DEVICE) != 0,
                    Width = cur.dmPelsWidth,
                    Height = cur.dmPelsHeight,
                    BitsPerPel = cur.dmBitsPerPel,
                    CurrentHz = cur.dmDisplayFrequency,
                    SupportedHz = hzList.ToArray()
                });
            }
            return list.ToArray();
        }

        public static int SetRefreshRate(string deviceName, int width, int height, int bpp, int hz, bool persist) {
            DEVMODE dm = new DEVMODE();
            dm.dmSize = (short)Marshal.SizeOf(dm);
            if (!EnumDisplaySettings(deviceName, ENUM_CURRENT_SETTINGS, ref dm)) return -99;

            dm.dmPelsWidth = width;
            dm.dmPelsHeight = height;
            dm.dmBitsPerPel = bpp;
            dm.dmDisplayFrequency = hz;
            dm.dmFields = DM_PELSWIDTH | DM_PELSHEIGHT | DM_BITSPERPEL | DM_DISPLAYFREQUENCY;

            int testRes = ChangeDisplaySettingsEx(deviceName, ref dm, IntPtr.Zero, CDS_TEST, IntPtr.Zero);
            if (testRes != DISP_CHANGE_SUCCESSFUL) return testRes;

            int flags = persist ? CDS_UPDATEREGISTRY : 0;
            return ChangeDisplaySettingsEx(deviceName, ref dm, IntPtr.Zero, flags, IntPtr.Zero);
        }
    }
}
"@
    Add-Type -TypeDefinition $src -Language CSharp -ErrorAction Stop
}

function Get-DisplayMonitorsInfo {
    Initialize-DisplayModeNative
    return @([MiniDebloatTools.DisplayModeNative]::GetActiveMonitors())
}

function Set-DisplayRefreshRate {
    param(
        [Parameter(Mandatory)][string]$DeviceName,
        [Parameter(Mandatory)][int]$Width,
        [Parameter(Mandatory)][int]$Height,
        [Parameter(Mandatory)][int]$BitsPerPel,
        [Parameter(Mandatory)][int]$Frequency,
        [switch]$Persist
    )

    Initialize-DisplayModeNative
    $before = @([MiniDebloatTools.DisplayModeNative]::GetActiveMonitors()) | Where-Object { $_.DeviceName -eq $DeviceName } | Select-Object -First 1
    $code = [MiniDebloatTools.DisplayModeNative]::SetRefreshRate($DeviceName, $Width, $Height, $BitsPerPel, $Frequency, [bool]$Persist)
    $ok = ($code -eq 0)
    $msg = switch ($code) {
        0   { if ($Persist) { "Yenileme hızı kalıcı olarak ${Frequency} Hz kaydedildi." } else { "Yenileme hızı geçici olarak ${Frequency} Hz uygulandı (onay bekleniyor)." } }
        1   { "Değişiklik için yeniden başlatma gerekiyor." }
        -1  { "Sürücü bu modu reddetti (DISP_CHANGE_FAILED)." }
        -2  { "Bu çözünürlük/Hz kombinasyonu desteklenmiyor (DISP_CHANGE_BADMODE)." }
        default { "Ekran modu değiştirilemedi (Kod: $code)." }
    }

    return [PSCustomObject]@{
        Success      = $ok
        ResultCode   = $code
        Message      = $msg
        PreviousMode = $before
        AppliedHz    = $Frequency
    }
}

function Invoke-MultiDisplaySwitch {
    param([Parameter(Mandatory)][ValidateSet("Internal", "Extend", "Clone", "External")][string]$Mode)
    $arg = switch ($Mode) {
        "Internal" { "/internal" }
        "Extend"   { "/extend" }
        "Clone"    { "/clone" }
        "External" { "/external" }
    }
    $exe = Join-Path $env:SystemRoot "System32\DisplaySwitch.exe"
    if (-not (Test-Path -LiteralPath $exe)) { $exe = "DisplaySwitch.exe" }
    Start-Process -FilePath $exe -ArgumentList $arg -ErrorAction Stop
    return [PSCustomObject]@{ Success = $true; Message = "Ekran projeksiyon modu uygulandı: $Mode ($arg)" }
}

function Get-HdrStatusSummary {
    $hdrOn = 0; $total = 0
    $store = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\MonitorDataStore"
    if (Test-Path -LiteralPath $store) {
        foreach ($sub in @(Get-ChildItem -LiteralPath $store -ErrorAction SilentlyContinue)) {
            $p = Get-ItemProperty -LiteralPath $sub.PSPath -ErrorAction SilentlyContinue
            if ($p -and ($null -ne $p.AdvancedColorEnabled)) {
                $total++
                if ([int]$p.AdvancedColorEnabled -eq 1) { $hdrOn++ }
            }
        }
    }
    if ($total -eq 0) { return "HDR durumu okunamadı (Windows HDR Ayarları'ndan kontrol edebilirsiniz)." }
    if ($hdrOn -gt 0) { return "HDR Aktif ($hdrOn / $total monitör kaydında AdvancedColorEnabled=1)" }
    return "HDR Kapalı ($total monitör kaydı incelendi)"
}

# ==============================================================================
# 9. MASAÜSTÜ SİMGE & GÖREV ÇUBUĞU DÜZENİ YEDEKLEYİCİ
# ==============================================================================
function Backup-DesktopTaskbarLayout {
    param([Parameter(Mandatory)][string]$FilePath)

    $deskReg = "HKCU:\Software\Microsoft\Windows\Shell\Bags\1\Desktop"
    $advReg  = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    $srchReg = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"

    $readKeyValues = {
        param([string]$SubKeyPath, [string[]]$ExactNames, [string[]]$PrefixNames)
        $out = @{}
        $rk = $null
        try {
            $rk = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($SubKeyPath, $false)
            if (-not $rk) { return $out }
            foreach ($vn in $rk.GetValueNames()) {
                $match = $false
                if ($ExactNames -and ($ExactNames -contains $vn)) { $match = $true }
                if (-not $match -and $PrefixNames) {
                    foreach ($pf in $PrefixNames) {
                        if ($vn.StartsWith($pf, [System.StringComparison]::OrdinalIgnoreCase)) { $match = $true; break }
                    }
                }
                if (-not $match) { continue }
                $kind = $rk.GetValueKind($vn).ToString()
                $val  = $rk.GetValue($vn)
                $encoded = if ($kind -eq "Binary" -and ($val -is [byte[]])) {
                    [Convert]::ToBase64String($val)
                } else {
                    $val
                }
                $out[$vn] = @{ Kind = $kind; Value = $encoded }
            }
        } finally {
            if ($rk) { $rk.Close() }
        }
        return $out
    }

    $deskValues = & $readKeyValues "Software\Microsoft\Windows\Shell\Bags\1\Desktop" `
        @("IconLayouts", "IconSize", "FFlags", "Mode", "LogicalViewMode", "Sort", "IconNameVersion") `
        @("ItemPos")

    $advValues = & $readKeyValues "Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
        @("TaskbarAl", "TaskbarBadges", "ShowTaskViewButton", "TaskbarDa", "TaskbarMn", "TaskbarSi", "ShowSecondsInSystemClock", "TaskbarGlomLevel") `
        $null

    $srchValues = & $readKeyValues "Software\Microsoft\Windows\CurrentVersion\Search" `
        @("SearchboxTaskbarMode") `
        $null

    $resText = "Bilinmiyor"
    try {
        $mons = Get-DisplayMonitorsInfo
        $pri = $mons | Where-Object { $_.IsPrimary } | Select-Object -First 1
        if ($pri) { $resText = "$($pri.Width)x$($pri.Height) @ $($pri.CurrentHz) Hz" }
    } catch {}

    $payload = [PSCustomObject]@{
        SchemaVersion = 1
        CreatedAt     = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
        Resolution    = $resText
        DesktopBag    = $deskValues
        TaskbarAdv    = $advValues
        TaskbarSearch = $srchValues
    }

    $dir = Split-Path -Path $FilePath -Parent
    if ($dir -and (-not (Test-Path -LiteralPath $dir))) {
        New-Item -Path $dir -ItemType Directory -Force | Out-Null
    }
    $json = ConvertTo-Json -InputObject $payload -Depth 6
    Set-Content -LiteralPath $FilePath -Value $json -Encoding UTF8

    return [PSCustomObject]@{
        Success      = $true
        FilePath     = $FilePath
        DesktopCount = $deskValues.Count
        TaskbarCount = ($advValues.Count + $srchValues.Count)
        Resolution   = $resText
        Message      = "Masaüstü ($($deskValues.Count) kayıt) ve Görev Çubuğu ($($advValues.Count + $srchValues.Count) kayıt) yedeklendi."
    }
}

function Get-DesktopLayoutBackupInfo {
    param([Parameter(Mandatory)][string]$FilePath)
    if (-not (Test-Path -LiteralPath $FilePath)) {
        return [PSCustomObject]@{ Exists = $false; Summary = "Henüz yedek alınmamış ($FilePath)." }
    }
    try {
        $obj = ConvertFrom-Json (Get-Content -LiteralPath $FilePath -Raw -Encoding UTF8 -ErrorAction Stop)
        $dCnt = if ($obj.DesktopBag) { @($obj.DesktopBag.PSObject.Properties).Count } else { 0 }
        $tCnt = 0
        if ($obj.TaskbarAdv)    { $tCnt += @($obj.TaskbarAdv.PSObject.Properties).Count }
        if ($obj.TaskbarSearch) { $tCnt += @($obj.TaskbarSearch.PSObject.Properties).Count }
        return [PSCustomObject]@{
            Exists       = $true
            CreatedAt    = [string]$obj.CreatedAt
            Resolution   = [string]$obj.Resolution
            DesktopCount = $dCnt
            TaskbarCount = $tCnt
            Summary      = "Son Yedek: $($obj.CreatedAt) | Çözünürlük: $($obj.Resolution) | Masaüstü: $dCnt değer, Görev Çubuğu: $tCnt ayar"
        }
    } catch {
        return [PSCustomObject]@{ Exists = $false; Summary = "Yedek dosyası okunamadı: $($_.Exception.Message)" }
    }
}

function Restore-DesktopTaskbarLayout {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [bool]$RestartExplorer = $true
    )

    if (-not (Test-Path -LiteralPath $FilePath)) {
        return [PSCustomObject]@{ Success = $false; Message = "Yedek dosyası bulunamadı: $FilePath" }
    }

    $obj = ConvertFrom-Json (Get-Content -LiteralPath $FilePath -Raw -Encoding UTF8 -ErrorAction Stop)

    $writeValues = {
        param([string]$SubKeyPath, $BagObj)
        $written = 0
        if (-not $BagObj) { return 0 }
        $rk = $null
        try {
            $rk = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($SubKeyPath, $true)
            foreach ($prop in $BagObj.PSObject.Properties) {
                $vn   = $prop.Name
                $info = $prop.Value
                if (-not $info -or (-not $info.Kind)) { continue }
                $kind = [System.Enum]::Parse([Microsoft.Win32.RegistryValueKind], [string]$info.Kind)
                if ($kind -eq [Microsoft.Win32.RegistryValueKind]::Binary) {
                    $bytes = [Convert]::FromBase64String([string]$info.Value)
                    $rk.SetValue($vn, $bytes, $kind)
                } elseif ($kind -eq [Microsoft.Win32.RegistryValueKind]::DWord) {
                    $rk.SetValue($vn, [int]$info.Value, $kind)
                } else {
                    $rk.SetValue($vn, [string]$info.Value, $kind)
                }
                $written++
            }
        } finally {
            if ($rk) { $rk.Close() }
        }
        return $written
    }

    $total = 0
    try {
        # Kritik: Explorer kapanırken kendi önbelleğini Bags\1\Desktop üzerine yazar;
        # bu yüzden geri yüklemeden ÖNCE Explorer durdurulur.
        if ($RestartExplorer) {
            Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 600
        }

        $total += (& $writeValues "Software\Microsoft\Windows\Shell\Bags\1\Desktop" $obj.DesktopBag)
        $total += (& $writeValues "Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" $obj.TaskbarAdv)
        $total += (& $writeValues "Software\Microsoft\Windows\CurrentVersion\Search" $obj.TaskbarSearch)
    } finally {
        if ($RestartExplorer) {
            Start-Sleep -Milliseconds 300
            if (-not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
                Start-Process "explorer.exe"
            }
        }
    }

    return [PSCustomObject]@{ Success = $true; RestoredCount = $total; Message = "$total düzen kaydı geri yüklendi." + $(if ($RestartExplorer) { " Explorer yenilendi." } else { " Değişiklik için Explorer'ı yenileyin." }) }
}

# ==============================================================================
# 10. PENCERE SABİTLEYİCİ (ALWAYS-ON-TOP) & ŞEFFAFLIK KONTROLÜ
# ==============================================================================
function Initialize-WindowControlNative {
    if ("MiniDebloatTools.WindowControlNative" -as [type]) { return }
    $src = @"
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;

namespace MiniDebloatTools {
    public class WindowEntryInfo {
        public long Hwnd;
        public string Title;
        public int Pid;
        public string ProcessName;
        public bool IsTopMost;
        public int OpacityPercent;
    }

    public static class WindowControlNative {
        private delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);

        private const int GWL_EXSTYLE = -20;
        private const int WS_EX_TOPMOST = 0x00000008;
        private const int WS_EX_TOOLWINDOW = 0x00000080;
        private const int WS_EX_LAYERED = 0x00080000;
        private const uint LWA_ALPHA = 0x00000002;
        private const uint SWP_NOSIZE = 0x0001;
        private const uint SWP_NOMOVE = 0x0002;
        private const uint SWP_NOACTIVATE = 0x0010;
        private const int DWMWA_CLOAKED = 14;

        private static readonly IntPtr HWND_TOPMOST = new IntPtr(-1);
        private static readonly IntPtr HWND_NOTOPMOST = new IntPtr(-2);

        [DllImport("user32.dll")]
        private static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

        [DllImport("user32.dll")]
        private static extern bool IsWindowVisible(IntPtr hWnd);

        [DllImport("user32.dll")]
        public static extern bool IsWindow(IntPtr hWnd);

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        private static extern int GetWindowTextLength(IntPtr hWnd);

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        private static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);

        [DllImport("user32.dll")]
        private static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);

        [DllImport("user32.dll")]
        private static extern int GetWindowLong(IntPtr hWnd, int nIndex);

        [DllImport("user32.dll")]
        private static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);

        [DllImport("user32.dll")]
        private static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

        [DllImport("user32.dll")]
        private static extern bool SetLayeredWindowAttributes(IntPtr hwnd, uint crKey, byte bAlpha, uint dwFlags);

        [DllImport("user32.dll")]
        private static extern bool GetLayeredWindowAttributes(IntPtr hwnd, out uint pcrKey, out byte pbAlpha, out uint pdwFlags);

        [DllImport("dwmapi.dll")]
        private static extern int DwmGetWindowAttribute(IntPtr hwnd, int dwAttribute, out int pvAttribute, int cbAttribute);

        public static WindowEntryInfo[] GetVisibleWindows(int excludePid) {
            var list = new List<WindowEntryInfo>();
            EnumWindows((hWnd, lParam) => {
                if (!IsWindowVisible(hWnd)) return true;
                int len = GetWindowTextLength(hWnd);
                if (len <= 0) return true;

                int exStyle = GetWindowLong(hWnd, GWL_EXSTYLE);
                if ((exStyle & WS_EX_TOOLWINDOW) != 0) return true;

                int cloaked = 0;
                try {
                    if (DwmGetWindowAttribute(hWnd, DWMWA_CLOAKED, out cloaked, sizeof(int)) == 0 && cloaked != 0) return true;
                } catch {}

                uint pid = 0;
                GetWindowThreadProcessId(hWnd, out pid);
                if (excludePid > 0 && pid == (uint)excludePid) return true;

                var sb = new StringBuilder(len + 1);
                GetWindowText(hWnd, sb, sb.Capacity);
                string title = sb.ToString().Trim();
                if (string.IsNullOrEmpty(title)) return true;

                string procName = "";
                try { procName = Process.GetProcessById((int)pid).ProcessName; } catch {}

                int opacity = 100;
                if ((exStyle & WS_EX_LAYERED) != 0) {
                    uint crKey = 0; byte alpha = 255; uint flags = 0;
                    if (GetLayeredWindowAttributes(hWnd, out crKey, out alpha, out flags) && (flags & LWA_ALPHA) != 0) {
                        opacity = (int)Math.Round(alpha * 100.0 / 255.0);
                    }
                }

                list.Add(new WindowEntryInfo {
                    Hwnd = hWnd.ToInt64(),
                    Title = title,
                    Pid = (int)pid,
                    ProcessName = procName,
                    IsTopMost = (exStyle & WS_EX_TOPMOST) != 0,
                    OpacityPercent = opacity
                });
                return true;
            }, IntPtr.Zero);
            return list.ToArray();
        }

        public static bool SetTopMost(long hwndVal, bool enable) {
            IntPtr h = new IntPtr(hwndVal);
            if (!IsWindow(h)) return false;
            return SetWindowPos(h, enable ? HWND_TOPMOST : HWND_NOTOPMOST, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
        }

        public static bool SetOpacity(long hwndVal, int percent) {
            IntPtr h = new IntPtr(hwndVal);
            if (!IsWindow(h)) return false;
            if (percent < 25) percent = 25;
            if (percent > 100) percent = 100;

            int exStyle = GetWindowLong(h, GWL_EXSTYLE);
            if (percent < 100) {
                if ((exStyle & WS_EX_LAYERED) == 0) {
                    SetWindowLong(h, GWL_EXSTYLE, exStyle | WS_EX_LAYERED);
                }
                byte alpha = (byte)Math.Round(percent * 255.0 / 100.0);
                return SetLayeredWindowAttributes(h, 0, alpha, LWA_ALPHA);
            } else {
                if ((exStyle & WS_EX_LAYERED) != 0) {
                    SetLayeredWindowAttributes(h, 0, 255, LWA_ALPHA);
                    SetWindowLong(h, GWL_EXSTYLE, exStyle & ~WS_EX_LAYERED);
                }
                return true;
            }
        }
    }
}
"@
    Add-Type -TypeDefinition $src -Language CSharp -ErrorAction Stop
}

function Get-VisibleTopLevelWindows {
    param([int]$ExcludePid = $PID)
    Initialize-WindowControlNative
    return @([MiniDebloatTools.WindowControlNative]::GetVisibleWindows($ExcludePid) | Sort-Object -Property ProcessName, Title)
}

function Set-WindowTopMostState {
    param([Parameter(Mandatory)][int64]$Hwnd, [Parameter(Mandatory)][bool]$Enable)
    Initialize-WindowControlNative
    return [MiniDebloatTools.WindowControlNative]::SetTopMost($Hwnd, $Enable)
}

function Set-WindowOpacityPercent {
    param([Parameter(Mandatory)][int64]$Hwnd, [Parameter(Mandatory)][int]$Percent)
    Initialize-WindowControlNative
    return [MiniDebloatTools.WindowControlNative]::SetOpacity($Hwnd, $Percent)
}

function Reset-ModifiedWindows {
    param([int64[]]$TrackedHandles = @())
    Initialize-WindowControlNative
    $resetCount = 0
    foreach ($h in $TrackedHandles) {
        try {
            if ([MiniDebloatTools.WindowControlNative]::IsWindow([IntPtr]$h)) {
                [void][MiniDebloatTools.WindowControlNative]::SetTopMost($h, $false)
                [void][MiniDebloatTools.WindowControlNative]::SetOpacity($h, 100)
                $resetCount++
            }
        } catch {}
    }
    return $resetCount
}

# ==============================================================================
# 11. LİSANS & BİTLOCKER KURTARMA ANAHTARI YEDEKLEYİCİ
# ==============================================================================
function Format-MaskedSecretKey {
    param([string]$Key)
    if ([string]::IsNullOrWhiteSpace($Key)) { return "(Yok)" }
    $parts = $Key.Trim() -split '-'
    if ($parts.Count -ge 2) {
        $masked = New-Object System.Collections.Generic.List[string]
        for ($i = 0; $i -lt ($parts.Count - 1); $i++) {
            [void]$masked.Add(("*" * $parts[$i].Length))
        }
        [void]$masked.Add($parts[$parts.Count - 1])
        return ($masked -join '-')
    }
    if ($Key.Length -le 5) { return ("*" * $Key.Length) }
    return (("*" * ($Key.Length - 4)) + $Key.Substring($Key.Length - 4))
}

function Get-WindowsLicenseInfo {
    $oa3Key = ""
    $oa3Desc = ""
    $edition = ""
    $channel = ""
    $partial = ""
    $status  = "Bilinmiyor"
    $backupKey = ""

    try {
        $sls = Get-CimInstance -ClassName SoftwareLicensingService -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($sls) {
            if ($sls.OA3xOriginalProductKey)            { $oa3Key = [string]$sls.OA3xOriginalProductKey }
            if ($sls.OA3xOriginalProductKeyDescription) { $oa3Desc = [string]$sls.OA3xOriginalProductKeyDescription }
        }
    } catch {}

    try {
        $prod = Get-CimInstance -ClassName SoftwareLicensingProduct -Filter "ApplicationId='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($prod) {
            $edition = [string]$prod.Name
            $channel = [string]$prod.Description
            $partial = [string]$prod.PartialProductKey
            $status  = switch ([int]$prod.LicenseStatus) {
                0 { "Lisanssız" }
                1 { "Lisanslı (Etkin)" }
                2 { "OOB Grace" }
                3 { "OOT Grace" }
                5 { "Bildirim Modu" }
                default { "Kod $($prod.LicenseStatus)" }
            }
        }
    } catch {}

    try {
        $bk = (Get-ItemProperty -LiteralPath "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SoftwareProtectionPlatform" -Name "BackupProductKeyDefault" -ErrorAction SilentlyContinue).BackupProductKeyDefault
        if ($bk) { $backupKey = [string]$bk }
    } catch {}

    return [PSCustomObject]@{
        OemKey          = $oa3Key
        OemDescription  = $oa3Desc
        BackupKey       = $backupKey
        Edition         = $edition
        Channel         = $channel
        PartialKey      = $partial
        LicenseStatus   = $status
    }
}

function Get-BitLockerRecoveryReport {
    $volumes = New-Object System.Collections.ArrayList
    $note = ""

    if (Get-Command "Get-BitLockerVolume" -ErrorAction SilentlyContinue) {
        try {
            foreach ($v in @(Get-BitLockerVolume -ErrorAction Stop)) {
                $protKeys = New-Object System.Collections.ArrayList
                foreach ($kp in @($v.KeyProtector)) {
                    if ($kp.RecoveryPassword) {
                        [void]$protKeys.Add([PSCustomObject]@{
                            ProtectorId      = [string]$kp.KeyProtectorId
                            ProtectorType    = [string]$kp.KeyProtectorType
                            RecoveryPassword = [string]$kp.RecoveryPassword
                        })
                    }
                }
                [void]$volumes.Add([PSCustomObject]@{
                    MountPoint       = [string]$v.MountPoint
                    VolumeStatus     = [string]$v.VolumeStatus
                    ProtectionStatus = [string]$v.ProtectionStatus
                    EncryptionPct    = [string]$v.EncryptionPercentage
                    RecoveryKeys     = @($protKeys)
                })
            }
            return [PSCustomObject]@{ Supported = $true; Volumes = @($volumes); Note = if ($volumes.Count -eq 0) { "BitLocker birimi bulunamadı." } else { "" } }
        } catch {
            $note = $_.Exception.Message
        }
    }

    # Fallback: manage-bde.exe
    $bdeExe = Join-Path $env:SystemRoot "System32\manage-bde.exe"
    if (-not (Test-Path -LiteralPath $bdeExe)) {
        return [PSCustomObject]@{ Supported = $false; Volumes = @(); Note = "Bu Windows sürümünde (ör. Home) manage-bde.exe veya BitLocker modülü bulunamadı." }
    }

    try {
        $fixedDrives = @([System.IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq "Fixed" -and $_.IsReady })
        foreach ($d in $fixedDrives) {
            $mp = $d.Name.TrimEnd('\')
            $outTxt = ""
            if (Get-Command Invoke-DiagExternalCmd -ErrorAction SilentlyContinue) {
                $r = Invoke-DiagExternalCmd -FilePath $bdeExe -Arguments "-protectors -get $mp" -TimeoutMs 10000
                $outTxt = $r.StdOut
            } else {
                $outTxt = (& $bdeExe -protectors -get $mp 2>&1) -join "`n"
            }
            $matches = [regex]::Matches($outTxt, '\d{6}-\d{6}-\d{6}-\d{6}-\d{6}-\d{6}-\d{6}-\d{6}')
            $protKeys = New-Object System.Collections.ArrayList
            foreach ($m in $matches) {
                [void]$protKeys.Add([PSCustomObject]@{
                    ProtectorId      = "manage-bde"
                    ProtectorType    = "RecoveryPassword"
                    RecoveryPassword = $m.Value
                })
            }
            [void]$volumes.Add([PSCustomObject]@{
                MountPoint       = $mp
                VolumeStatus     = if ($protKeys.Count -gt 0) { "Kurtarma Anahtarı Mevcut" } else { "Anahtar Yok / Şifresiz" }
                ProtectionStatus = if ($protKeys.Count -gt 0) { "On/Protected" } else { "Off" }
                EncryptionPct    = "-"
                RecoveryKeys     = @($protKeys)
            })
        }
    } catch {
        $note = "BitLocker sorgulama uyarısı: $($_.Exception.Message)"
    }

    return [PSCustomObject]@{ Supported = $true; Volumes = @($volumes); Note = $note }
}

function Export-LicenseBitLockerBackup {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [Parameter(Mandatory)]$LicenseInfo,
        [Parameter(Mandatory)]$BitLockerReport
    )

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("======================================================================")
    [void]$sb.AppendLine("WINLAB — WINDOWS LİSANS & BITLOCKER KURTARMA YEDEĞİ")
    [void]$sb.AppendLine("Oluşturulma: $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss')) | Bilgisayar: $env:COMPUTERNAME")
    [void]$sb.AppendLine("GÜVENLİK UYARISI: Bu dosyayı güvenli ve çevrimdışı bir ortamda saklayın!")
    [void]$sb.AppendLine("======================================================================")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("[WINDOWS LİSANS BİLGİLERİ]")
    [void]$sb.AppendLine("Sürüm / Ürün      : $($LicenseInfo.Edition)")
    [void]$sb.AppendLine("Lisans Durumu     : $($LicenseInfo.LicenseStatus)")
    [void]$sb.AppendLine("Kanal / Açıklama  : $($LicenseInfo.Channel)")
    [void]$sb.AppendLine("Kısmi Anahtar     : $($LicenseInfo.PartialKey)")
    [void]$sb.AppendLine("Anakart OEM (OA3x): $(if ($LicenseInfo.OemKey) { $LicenseInfo.OemKey } else { '(Anakartta gömülü OA3x anahtarı yok)' })")
    if ($LicenseInfo.OemDescription) { [void]$sb.AppendLine("OEM Açıklama      : $($LicenseInfo.OemDescription)") }
    if ($LicenseInfo.BackupKey)      { [void]$sb.AppendLine("Yedek Kayıt Anaht.: $($LicenseInfo.BackupKey)") }
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("[BITLOCKER KURTARMA ANAHTARLARI]")
    if ($BitLockerReport.Note) { [void]$sb.AppendLine("Not: $($BitLockerReport.Note)") }
    if (@($BitLockerReport.Volumes).Count -eq 0) {
        [void]$sb.AppendLine("Kayıtlı BitLocker kurtarma anahtarı bulunamadı.")
    } else {
        foreach ($v in @($BitLockerReport.Volumes)) {
            [void]$sb.AppendLine("Sürücü: $($v.MountPoint) | Durum: $($v.VolumeStatus) | Koruma: $($v.ProtectionStatus)")
            if (@($v.RecoveryKeys).Count -eq 0) {
                [void]$sb.AppendLine("  Kurtarma Anahtarı: Yok")
            } else {
                foreach ($k in @($v.RecoveryKeys)) {
                    [void]$sb.AppendLine("  Kurtarma Anahtarı ($($k.ProtectorId)): $($k.RecoveryPassword)")
                }
            }
        }
    }

    Set-Content -LiteralPath $FilePath -Value $sb.ToString() -Encoding UTF8
    return [PSCustomObject]@{ Success = $true; FilePath = $FilePath; Message = "Lisans ve BitLocker yedeği kaydedildi: $FilePath" }
}

# ==============================================================================
# 12. GİZLİ WINDOWS ÇEKMECESİ (GOD MODE PANELİ)
# ==============================================================================
function Get-HiddenWindowsToolsCatalog {
    $hasGpedit = (Test-Path -LiteralPath (Join-Path $env:SystemRoot "System32\gpedit.msc"))
    return @(
        [PSCustomObject]@{ Id = "relmon";    Title = "Güvenilirlik İzleyicisi";       Category = "Teşhis";     Desc = "Uygulama çökmeleri ve Windows kararlılık zaman çizelgesi (perfmon /rel)"; File = "perfmon.exe"; Args = "/rel"; Available = $true },
        [PSCustomObject]@{ Id = "resmon";    Title = "Kaynak İzleyicisi";             Category = "Performans"; Desc = "Canlı CPU, Disk G/Ç, Ağ ve Bellek izleyici (resmon)"; File = "resmon.exe"; Args = ""; Available = $true },
        [PSCustomObject]@{ Id = "diskmgmt";  Title = "Disk Yönetimi";                 Category = "Depolama";   Desc = "Bölümleme, sürücü harfi ve disk başlatma konsolu (diskmgmt.msc)"; File = "mmc.exe"; Args = "diskmgmt.msc"; Available = $true },
        [PSCustomObject]@{ Id = "gpedit";    Title = "Yerel Grup İlkesi (GPEdit)";    Category = "Sistem";     Desc = "Windows Pro/Enterprise grup ilkesi düzenleyicisi (gpedit.msc)"; File = "mmc.exe"; Args = "gpedit.msc"; Available = $hasGpedit },
        [PSCustomObject]@{ Id = "services";  Title = "Hizmetler (Services)";          Category = "Sistem";     Desc = "Windows arka plan servisleri yönetim konsolu (services.msc)"; File = "mmc.exe"; Args = "services.msc"; Available = $true },
        [PSCustomObject]@{ Id = "devmgmt";   Title = "Aygıt Yöneticisi";              Category = "Donanım";    Desc = "Sürücü ve donanım aygıt ağacı (devmgmt.msc)"; File = "mmc.exe"; Args = "devmgmt.msc"; Available = $true },
        [PSCustomObject]@{ Id = "eventvwr";  Title = "Olay Görüntüleyici";            Category = "Teşhis";     Desc = "Sistem, Güvenlik ve Uygulama olay günlükleri (eventvwr.msc)"; File = "mmc.exe"; Args = "eventvwr.msc"; Available = $true },
        [PSCustomObject]@{ Id = "regedit";   Title = "Kayıt Defteri Düzenleyicisi";   Category = "Sistem";     Desc = "Windows Registry düzenleme aracı (regedit.exe)"; File = "regedit.exe"; Args = ""; Available = $true },
        [PSCustomObject]@{ Id = "taskschd";  Title = "Görev Zamanlayıcı";             Category = "Sistem";     Desc = "Zamanlanmış Windows ve uygulama görevleri (taskschd.msc)"; File = "mmc.exe"; Args = "taskschd.msc"; Available = $true },
        [PSCustomObject]@{ Id = "msinfo32";  Title = "Sistem Bilgisi (msinfo32)";     Category = "Donanım";    Desc = "Anakart, BIOS, sürücü ve donanım kaynak özeti"; File = "msinfo32.exe"; Args = ""; Available = $true },
        [PSCustomObject]@{ Id = "perfmon";   Title = "Performans İzleyici";           Category = "Performans"; Desc = "Sayaçlar ve veri toplayıcı kümeleri (perfmon.exe)"; File = "perfmon.exe"; Args = ""; Available = $true },
        [PSCustomObject]@{ Id = "sysadv";    Title = "Gelişmiş Sistem Ayarları";      Category = "Sistem";     Desc = "Ortam değişkenleri, performans seçenekleri ve başlangıç/kurtarma"; File = "SystemPropertiesAdvanced.exe"; Args = ""; Available = $true },
        [PSCustomObject]@{ Id = "control";   Title = "Klasik Denetim Masası";         Category = "Kısayol";    Desc = "Geleneksel Windows Denetim Masası (control.exe)"; File = "control.exe"; Args = ""; Available = $true },
        [PSCustomObject]@{ Id = "godmode";   Title = "God Mode (Tüm Ayarlar)";        Category = "Kısayol";    Desc = "Windows'un 200+ gizli yönetim ayarını tek klasörde aç"; File = "explorer.exe"; Args = "shell:::{ED7BA470-8E54-465E-825C-99712043E01C}"; Available = $true }
    )
}

function Invoke-HiddenWindowsTool {
    param([Parameter(Mandatory)][string]$ToolId)
    $cat = Get-HiddenWindowsToolsCatalog
    $tool = $cat | Where-Object { $_.Id -eq $ToolId } | Select-Object -First 1
    if (-not $tool) {
        return [PSCustomObject]@{ Success = $false; Message = "Araç bulunamadı: $ToolId" }
    }
    if (-not $tool.Available) {
        return [PSCustomObject]@{ Success = $false; Message = "$($tool.Title) bu Windows sürümünde (ör. Home) kurulu değil." }
    }
    try {
        if ([string]::IsNullOrWhiteSpace($tool.Args)) {
            Start-Process -FilePath $tool.File -ErrorAction Stop
        } else {
            Start-Process -FilePath $tool.File -ArgumentList $tool.Args -ErrorAction Stop
        }
        return [PSCustomObject]@{ Success = $true; Message = "Başlatıldı: $($tool.Title)" }
    } catch {
        return [PSCustomObject]@{ Success = $false; Message = "Başlatılamadı ($($tool.Title)): $($_.Exception.Message)" }
    }
}

function New-GodModeDesktopShortcut {
    $desktop = [Environment]::GetFolderPath("Desktop")
    $folder  = Join-Path $desktop "GodMode.{ED7BA470-8E54-465E-825C-99712043E01C}"
    if (Test-Path -LiteralPath $folder) {
        return [PSCustomObject]@{ Success = $true; Path = $folder; Message = "Masaüstünde God Mode kısayolu zaten mevcut." }
    }
    try {
        New-Item -Path $folder -ItemType Directory -Force -ErrorAction Stop | Out-Null
        return [PSCustomObject]@{ Success = $true; Path = $folder; Message = "Masaüstüne God Mode klasörü eklendi." }
    } catch {
        return [PSCustomObject]@{ Success = $false; Path = $folder; Message = "God Mode oluşturulamadı: $($_.Exception.Message)" }
    }
}
