function Get-EffectiveUpdateConfig {
    $cfg = [ordered]@{
        appName         = "WinLab"
        currentVersion  = "0.1.0-beta"
        buildDate       = if ($sync -and $sync.BuildDate) { [string]$sync.BuildDate } else { (Get-Date -Format "yyyy-MM-dd") }
        channel         = "stable"
        allowPrerelease = $false
        repoUrl         = ""
        manifestUrl     = ""
        timeoutSec      = 10
        overrideSource  = ""
    }

    if ($sync -and $sync.configs -and $sync.configs['update']) {
        $emb = $sync.configs['update']
        if ($emb.appName)        { $cfg.appName        = [string]$emb.appName }
        if ($emb.currentVersion) { $cfg.currentVersion = [string]$emb.currentVersion }
        if ($emb.buildDate)      { $cfg.buildDate      = [string]$emb.buildDate }
        if ($emb.channel)        { $cfg.channel        = [string]$emb.channel }
        if ($null -ne $emb.allowPrerelease) { $cfg.allowPrerelease = [bool]$emb.allowPrerelease }
        if ($emb.repoUrl)        { $cfg.repoUrl        = [string]$emb.repoUrl }
        if ($emb.manifestUrl)    { $cfg.manifestUrl    = [string]$emb.manifestUrl }
        if ($emb.timeoutSec)     { $cfg.timeoutSec     = [int]$emb.timeoutSec }
    }

    # Harici update.json (proje config/ veya %LOCALAPPDATA%\WinLab\update.json) sadece bağlantı/kanal ayarlarını geçersiz kılabilir
    $candidates = New-Object System.Collections.ArrayList
    if ($sync -and $sync.ScriptRoot) {
        [void]$candidates.Add((Join-Path $sync.ScriptRoot "config\update.json"))
        $parentDir = Split-Path -Path $sync.ScriptRoot -Parent
        if ($parentDir) {
            [void]$candidates.Add((Join-Path $parentDir "config\update.json"))
        }
    }
    if ($sync -and $sync.LogDir) {
        [void]$candidates.Add((Join-Path $sync.LogDir "update.json"))
    }

    foreach ($cand in $candidates) {
        if ($cand -and (Test-Path -LiteralPath $cand)) {
            try {
                $ext = Get-Content -LiteralPath $cand -Raw -Encoding UTF8 | ConvertFrom-Json
                if ($ext) {
                    if ($null -ne $ext.repoUrl -and [string]::IsNullOrWhiteSpace([string]$ext.repoUrl) -eq $false) {
                        $cfg.repoUrl = [string]$ext.repoUrl
                    }
                    if ($null -ne $ext.manifestUrl -and [string]::IsNullOrWhiteSpace([string]$ext.manifestUrl) -eq $false) {
                        $cfg.manifestUrl = [string]$ext.manifestUrl
                    }
                    if ($ext.channel) { $cfg.channel = [string]$ext.channel }
                    if ($null -ne $ext.allowPrerelease) { $cfg.allowPrerelease = [bool]$ext.allowPrerelease }
                    if ($ext.timeoutSec) { $cfg.timeoutSec = [int]$ext.timeoutSec }
                    $cfg.overrideSource = $cand
                }
            }
            catch { }
        }
    }

    if ($cfg.timeoutSec -lt 3 -or $cfg.timeoutSec -gt 60) {
        $cfg.timeoutSec = 10
    }
    return [pscustomobject]$cfg
}

function Resolve-UpdateTargetScriptPath {
    if ($sync -and $sync.ScriptPath -and (Test-Path -LiteralPath $sync.ScriptPath)) {
        return [string]$sync.ScriptPath
    }
    if ($sync -and $sync.ScriptRoot) {
        $c1 = Join-Path $sync.ScriptRoot "winlab.ps1"
        if (Test-Path -LiteralPath $c1) { return $c1 }
        $c2 = Join-Path $sync.ScriptRoot "dist\winlab.ps1"
        if (Test-Path -LiteralPath $c2) { return $c2 }
    }
    return ""
}

function Show-AppUpdateDialog {
    param(
        [Parameter(Mandatory = $true)]$CheckResult
    )

    $pal = $sync.ThemePal
    if (-not $pal) {
        $pal = @{ WinBg = "#181818"; SideBg = "#121212"; Border = "#2E2E2E"; RowBg = "#242424"; Text = "#F3F3F3"; Sub = "#9A9A9A"; LogFg = "#E5E5E5" }
    }
    $accent  = if ($sync.AccentHex) { $sync.AccentHex } else { "#60CDFF" }
    $isLight = ($sync.CurrentTheme -eq "Light")
    $isEn    = ($sync.CurrentLang -eq "EN")
    $boxBg   = if ($isLight) { "#FFFFFF" } else { "#101010" }
    $btnBg   = if ($isLight) { "#E5E7EB" } else { "#2A2A2A" }
    $btnBd   = if ($isLight) { "#CBD5E1" } else { "#3A3A3A" }

    $statusKind  = [string]$CheckResult.Status
    $winTitle    = if ($isEn) { "WinLab — Version & Updater" } else { "WinLab — Sürüm & Güncelleyici" }
    $winTitleXml = [System.Security.SecurityElement]::Escape($winTitle)

    $headerTitle = ""
    $headerColor = $accent
    switch ($statusKind) {
        "UpdateAvailable" {
            $headerTitle = if ($isEn) { "New Version Available: v$($CheckResult.RemoteVersion)" } else { "Yeni Sürüm Mevcut: v$($CheckResult.RemoteVersion)" }
            $headerColor = "#4ADE80"
        }
        "UpToDate" {
            $headerTitle = if ($isEn) { "You Are Up To Date (v$($CheckResult.CurrentVersion))" } else { "Uygulama Güncel (v$($CheckResult.CurrentVersion))" }
            $headerColor = "#4ADE80"
        }
        "NotConfigured" {
            $headerTitle = if ($isEn) { "Local Build Active — v$($CheckResult.CurrentVersion)" } else { "Yerel Kurulum Aktif — v$($CheckResult.CurrentVersion)" }
            $headerColor = $accent
        }
        default {
            $headerTitle = if ($isEn) { "Update Check Could Not Complete" } else { "Sürüm Kontrolü Tamamlanamadı" }
            $headerColor = "#FBBF24"
        }
    }

    $subLine = if ($isEn) {
        "Current: v$($CheckResult.CurrentVersion)  ·  Build: $($CheckResult.BuildDate)  ·  Channel: $($CheckResult.Channel)  ·  Modules: $($CheckResult.ModuleCount) tweaks + 8 Pro Hubs"
    } else {
        "Mevcut: v$($CheckResult.CurrentVersion)  ·  Derleme: $($CheckResult.BuildDate)  ·  Kanal: $($CheckResult.Channel)  ·  Modül: $($CheckResult.ModuleCount) ayar + 8 Pro Hub"
    }

    $ux = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="$winTitleXml" Height="520" Width="680" MinHeight="440" MinWidth="580"
        WindowStartupLocation="CenterOwner" Background="$($pal.WinBg)" Foreground="$($pal.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI" TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,10">
            <TextBlock Name="UpdHeaderTxt" FontSize="18" FontWeight="SemiBold" Foreground="$headerColor"/>
            <TextBlock Name="UpdSubTxt" FontSize="12" Foreground="$($pal.Sub)" Margin="0,4,0,0" TextWrapping="Wrap"/>
        </StackPanel>
        <Border Grid.Row="1" Background="$($pal.RowBg)" BorderBrush="$($pal.Border)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
            <TextBlock Name="UpdMetaTxt" FontSize="11.5" Foreground="$($pal.Text)" TextWrapping="Wrap"/>
        </Border>
        <TextBox Name="UpdBodyBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                 Background="$boxBg" Foreground="$($pal.LogFg)" BorderBrush="$($pal.Border)" BorderThickness="1"
                 Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
        <TextBlock Name="UpdProgressTxt" Grid.Row="3" FontSize="11.5" Foreground="$accent" Margin="0,8,0,0" TextWrapping="Wrap" Visibility="Collapsed"/>
        <DockPanel Grid.Row="4" Margin="0,12,0,0" LastChildFill="False">
            <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                <Button Name="UpdOpenConfigBtn" Content="config Klasörünü Aç" Padding="12,7" Margin="0,0,6,0" Background="$btnBg" Foreground="$($pal.Text)" BorderBrush="$btnBd" Cursor="Hand"/>
                <Button Name="UpdOpenRepoBtn" Content="GitHub / Yayın Sayfası" Padding="12,7" Background="$btnBg" Foreground="$($pal.Text)" BorderBrush="$btnBd" Cursor="Hand" Visibility="Collapsed"/>
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button Name="UpdCloseBtn" Content="Kapat" Padding="15,7" Margin="0,0,8,0" Background="$btnBg" Foreground="$($pal.Text)" BorderBrush="$btnBd" Cursor="Hand"/>
                <Button Name="UpdInstallBtn" Content="Yedek Al &amp; Güncelle (SHA-256)" Padding="15,7" Background="$accent" Foreground="#0A0A0A" FontWeight="SemiBold" BorderThickness="0" Cursor="Hand" Visibility="Collapsed"/>
            </StackPanel>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$uDoc = $ux
    $uWin = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $uDoc))
    $uWin.Owner = $sync.Window
    if (Get-Command Set-WindowAppIcon -ErrorAction SilentlyContinue) {
        Set-WindowAppIcon -Window $uWin
    }

    $hdrTxt   = $uWin.FindName("UpdHeaderTxt")
    $subTxt   = $uWin.FindName("UpdSubTxt")
    $metaTxt  = $uWin.FindName("UpdMetaTxt")
    $bodyBox  = $uWin.FindName("UpdBodyBox")
    $progTxt  = $uWin.FindName("UpdProgressTxt")
    $cfgBtn   = $uWin.FindName("UpdOpenConfigBtn")
    $repoBtn  = $uWin.FindName("UpdOpenRepoBtn")
    $closeBtn = $uWin.FindName("UpdCloseBtn")
    $instBtn  = $uWin.FindName("UpdInstallBtn")

    $hdrTxt.Text = $headerTitle
    $subTxt.Text = $subLine
    if ($isEn) {
        $cfgBtn.Content   = "Open config Folder"
        $repoBtn.Content  = "Open Release Page"
        $closeBtn.Content = "Close"
        $instBtn.Content  = "Backup & Update (SHA-256)"
    }

    $targetPathDisplay = if ($CheckResult.TargetScriptPath) { $CheckResult.TargetScriptPath } else { "(derlenmemiş / bellek modu)" }
    $openUrl = if ($CheckResult.ReleasePageUrl) { [string]$CheckResult.ReleasePageUrl } elseif ($CheckResult.RepoUrl) { [string]$CheckResult.RepoUrl } else { "" }
    if ($openUrl -and ($openUrl -match '^https://')) {
        $repoBtn.Visibility = [System.Windows.Visibility]::Visible
    }

    if ($statusKind -eq "NotConfigured") {
        $metaTxt.Text = if ($isEn) {
            "Active Script: $targetPathDisplay`nRemote manifestUrl is not configured yet (standalone local installation)."
        } else {
            "Aktif Betik: $targetPathDisplay`nUzak güncelleme adresi (manifestUrl) henüz tanımlanmamış — yerel kurulum güvenle çalışıyor."
        }
        $bodyBox.Text = if ($isEn) {
@"
How to connect GitHub / HTTPS Automatic Updates:

1. Open config\update.json (or %LOCALAPPDATA%\WinLab\update.json).
2. Set "repoUrl" and "manifestUrl" to your HTTPS release manifest:

{
  "appName": "WinLab",
  "currentVersion": "$($CheckResult.CurrentVersion)",
  "buildDate": "$($CheckResult.BuildDate)",
  "channel": "stable",
  "allowPrerelease": false,
  "repoUrl": "https://github.com/<user>/<repo>",
  "manifestUrl": "https://raw.githubusercontent.com/<user>/<repo>/main/release-manifest.json",
  "timeoutSec": 10
}

3. Expected remote manifest JSON format (SHA-256 required):

{
  "version": "0.2.0",
  "releaseDate": "2026-12-30",
  "notes": "- Improvements and bug fixes",
  "downloadUrl": "https://github.com/<user>/<repo>/releases/download/v0.2.0/winlab.ps1",
  "sha256": "<64-char-hex-sha256>",
  "releasePageUrl": "https://github.com/<user>/<repo>/releases/tag/v0.2.0"
}
"@
        } else {
@"
GitHub / HTTPS Otomatik Güncelleme Nasıl Bağlanır?

1. config\update.json (veya %LOCALAPPDATA%\WinLab\update.json) dosyasını düzenle.
2. "repoUrl" ve "manifestUrl" alanlarına kendi HTTPS adresini gir:

{
  "appName": "WinLab",
  "currentVersion": "$($CheckResult.CurrentVersion)",
  "buildDate": "$($CheckResult.BuildDate)",
  "channel": "stable",
  "allowPrerelease": false,
  "repoUrl": "https://github.com/<kullanici>/<repo>",
  "manifestUrl": "https://raw.githubusercontent.com/<kullanici>/<repo>/main/release-manifest.json",
  "timeoutSec": 10
}

3. Uzak manifest JSON şeması (güvenlik için 64 karakter SHA-256 zorunludur):

{
  "version": "0.2.0",
  "releaseDate": "2026-12-30",
  "notes": "- Yeni özellikler ve hata düzeltmeleri",
  "downloadUrl": "https://github.com/<kullanici>/<repo>/releases/download/v0.2.0/winlab.ps1",
  "sha256": "<64-karakter-hex-sha256>",
  "releasePageUrl": "https://github.com/<kullanici>/<repo>/releases/tag/v0.2.0"
}

Not: Güncelleme sırasında mevcut dist\winlab.ps1 dosyasının zaman damgalı yedeği
otomatik alınır, indirilen dosyanın SHA-256 özeti ve PowerShell 5.1 AST sözdizimi
doğrulanmadan hiçbir dosya değiştirilmez.
"@
        }
    }
    elseif ($statusKind -eq "UpdateAvailable") {
        $metaTxt.Text = if ($isEn) {
            "Current: v$($CheckResult.CurrentVersion)  ->  New: v$($CheckResult.RemoteVersion) (Released: $($CheckResult.ReleaseDate))`nTarget: $targetPathDisplay`nSHA-256: $($CheckResult.Sha256)"
        } else {
            "Mevcut: v$($CheckResult.CurrentVersion)  ->  Yeni: v$($CheckResult.RemoteVersion) (Yayın: $($CheckResult.ReleaseDate))`nHedef Dosya: $targetPathDisplay`nSHA-256: $($CheckResult.Sha256)"
        }
        $notesTxt = if ($CheckResult.Notes) { [string]$CheckResult.Notes } else { if ($isEn) { "(No release notes provided.)" } else { "(Sürüm notu belirtilmemiş.)" } }
        $bodyBox.Text = $notesTxt
        if ($CheckResult.CanSelfUpdate) {
            $instBtn.Visibility = [System.Windows.Visibility]::Visible
        }
        else {
            $progTxt.Visibility = [System.Windows.Visibility]::Visible
            $progTxt.Text = if ($isEn) {
                "Self-update disabled: valid HTTPS downloadUrl, 64-char SHA-256 hash, and writable dist\winlab.ps1 are required."
            } else {
                "Otomatik değiştirme devre dışı: geçerli HTTPS downloadUrl, 64 karakter SHA-256 ve yazılabilir dist\winlab.ps1 gerekir."
            }
        }
    }
    elseif ($statusKind -eq "UpToDate") {
        $metaTxt.Text = if ($isEn) {
            "Manifest: $($CheckResult.ManifestUrl)`nLatest Remote Version: v$($CheckResult.RemoteVersion) ($($CheckResult.ReleaseDate))"
        } else {
            "Manifest: $($CheckResult.ManifestUrl)`nUzak En Son Sürüm: v$($CheckResult.RemoteVersion) ($($CheckResult.ReleaseDate))"
        }
        $bodyBox.Text = if ($CheckResult.Notes) {
            [string]$CheckResult.Notes
        } else {
            if ($isEn) { "Your installation is already running the latest available release." } else { "Kurulumunuz yayınlanan en güncel sürümü kullanıyor." }
        }
    }
    else {
        $metaTxt.Text = if ($isEn) {
            "Manifest URL: $($CheckResult.ManifestUrl)`nActive Script: $targetPathDisplay"
        } else {
            "Manifest Adresi: $($CheckResult.ManifestUrl)`nAktif Betik: $targetPathDisplay"
        }
        $bodyBox.Text = if ($isEn) {
            "Error details:`n$($CheckResult.ErrorMessage)`n`nVerify your internet connection and config\update.json manifestUrl."
        } else {
            "Hata ayrıntısı:`n$($CheckResult.ErrorMessage)`n`nİnternet bağlantınızı ve config\update.json içindeki manifestUrl adresini kontrol edin."
        }
    }

    $cfgBtn.Add_Click({
        $openDir = $null
        if ($sync -and $sync.ScriptRoot) {
            $c1 = Join-Path $sync.ScriptRoot "config"
            $p1 = Split-Path -Path $sync.ScriptRoot -Parent
            $c2 = if ($p1) { Join-Path $p1 "config" } else { $null }
            if (Test-Path -LiteralPath $c1) { $openDir = $c1 }
            elseif ($c2 -and (Test-Path -LiteralPath $c2)) { $openDir = $c2 }
        }
        if (-not $openDir -and $sync -and $sync.LogDir) {
            [void][System.IO.Directory]::CreateDirectory($sync.LogDir)
            $openDir = $sync.LogDir
        }
        if ($openDir) {
            Start-Process explorer.exe -ArgumentList "`"$openDir`""
        }
    })

    $repoBtn.Add_Click({
        if ($openUrl -and ($openUrl -match '^https://')) {
            Start-Process $openUrl
        }
    })

    $closeBtn.Add_Click({ $uWin.Close() })

    $instBtn.Add_Click({
        $progTxt.Visibility = [System.Windows.Visibility]::Visible
        $progTxt.Text = if ($isEn) {
            "Downloading update, verifying SHA-256 & PS 5.1 AST, and creating backup..."
        } else {
            "Güncelleme indiriliyor, SHA-256 ve PS 5.1 sözdizimi doğrulanıp yedek alınıyor..."
        }

        $dlUrl    = [string]$CheckResult.DownloadUrl
        $expHash  = ([string]$CheckResult.Sha256).Trim().ToUpperInvariant()
        $tgtPath  = [string]$CheckResult.TargetScriptPath
        $timeout  = [int]$CheckResult.TimeoutSec

        Invoke-UiAsyncTask -OwnerWindow $uWin -TriggerButton $instBtn -RawOutput -Variables @{
            DlUrl   = $dlUrl
            ExpHash = $expHash
            TgtPath = $tgtPath
            Timeout = $timeout
        } -WorkScript {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

            if ([string]::IsNullOrWhiteSpace($TgtPath) -or -not (Test-Path -LiteralPath $TgtPath)) {
                throw "Hedef betik dosyası bulunamadı: $TgtPath"
            }
            if ($DlUrl -notmatch '^(https://|http://(localhost|127\.0\.0\.1)(:|/))') {
                throw "Güvenlik engeli: İndirme adresi HTTPS olmalıdır ($DlUrl)."
            }
            if ($ExpHash -notmatch '^[0-9A-F]{64}$') {
                throw "Güvenlik engeli: Geçerli 64 karakter SHA-256 özeti eksik."
            }

            $ts = Get-Date -Format "yyyyMMdd-HHmmss"
            $stageFile  = "$TgtPath.new.$ts.tmp"
            $backupFile = "$TgtPath.bak.$ts"

            try {
                $req = [System.Net.HttpWebRequest]::Create($DlUrl)
                $req.Method = "GET"
                $req.UserAgent = "WinLab-Updater/0.1.0-beta"
                $req.Timeout = ($Timeout * 1000)
                $req.ReadWriteTimeout = ($Timeout * 3000)
                $req.AllowAutoRedirect = $true

                $resp = $req.GetResponse()
                try {
                    $inStream = $resp.GetResponseStream()
                    $outStream = [System.IO.File]::Create($stageFile)
                    try {
                        $inStream.CopyTo($outStream)
                    }
                    finally {
                        $outStream.Dispose()
                        if ($inStream) { $inStream.Dispose() }
                    }
                }
                finally {
                    $resp.Close()
                }

                if (-not (Test-Path -LiteralPath $stageFile) -or (Get-Item -LiteralPath $stageFile).Length -lt 1024) {
                    throw "İndirilen dosya beklenenden küçük veya boş."
                }

                # 1. SHA-256 Doğrulaması
                $actualHash = (Get-FileHash -LiteralPath $stageFile -Algorithm SHA256).Hash.ToUpperInvariant()
                if ($actualHash -ne $ExpHash) {
                    throw "SHA-256 doğrulaması başarısız!`nBeklenen: $ExpHash`nGerçek:   $actualHash"
                }

                # 2. PowerShell 5.1 AST Doğrulaması (bozuk/HTML dosyanın betiği ezmesini engeller)
                $tokens = $null
                $errors = $null
                $null = [System.Management.Automation.Language.Parser]::ParseFile($stageFile, [ref]$tokens, [ref]$errors)
                if ($errors -and $errors.Count -gt 0) {
                    throw "İndirilen dosya geçerli bir PowerShell 5.1 betiği değil ($($errors.Count) AST hatası)."
                }

                # 3. Mevcut dist\winlab.ps1 yedeğini al
                [System.IO.File]::Copy($TgtPath, $backupFile, $true)
                if (-not (Test-Path -LiteralPath $backupFile) -or (Get-Item -LiteralPath $backupFile).Length -le 0) {
                    throw "Mevcut sürüm yedeği oluşturulamadı."
                }

                # 4. Atomik değiştirme (hata halinde yedekten geri dön)
                try {
                    [System.IO.File]::Copy($stageFile, $TgtPath, $true)
                    Remove-Item -LiteralPath $stageFile -Force -ErrorAction SilentlyContinue
                }
                catch {
                    if (Test-Path -LiteralPath $backupFile) {
                        [System.IO.File]::Copy($backupFile, $TgtPath, $true)
                    }
                    throw
                }

                return [pscustomobject]@{
                    Success    = $true
                    BackupPath = $backupFile
                    TargetPath = $TgtPath
                    ActualHash = $actualHash
                }
            }
            catch {
                if (Test-Path -LiteralPath $stageFile) {
                    Remove-Item -LiteralPath $stageFile -Force -ErrorAction SilentlyContinue
                }
                throw
            }
        } -OnCompleted {
            param($res, $err)
            if ($err -or -not $res -or -not $res.Success) {
                $msgErr = if ($err) { "$err" } else { "Bilinmeyen güncelleme hatası." }
                $progTxt.Text = if ($isEn) { "Update failed: $msgErr" } else { "Güncelleme başarısız: $msgErr" }
                Write-DebloatLog -Level "WARN" -Message "Otomatik güncelleme hatası: $msgErr"
                [System.Windows.MessageBox]::Show($msgErr, $winTitle, [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
                return
            }

            $instBtn.IsEnabled = $false
            $progTxt.Text = if ($isEn) {
                "Update verified (SHA-256 OK) and applied! Backup: $($res.BackupPath)"
            } else {
                "Güncelleme doğrulandı (SHA-256 OK) ve uygulandı! Yedek: $($res.BackupPath)"
            }
            Write-DebloatLog -Level "OK" -Message "Güncelleme uygulandı (SHA-256 doğrulandı). Yedek: $($res.BackupPath)"

            $restartPrompt = if ($isEn) {
                "WinLab has been updated successfully.`nBackup saved to:`n$($res.BackupPath)`n`nRestart now to launch the new version?"
            } else {
                "WinLab başarıyla güncellendi.`nYedek dosyası:`n$($res.BackupPath)`n`nYeni sürümü açmak için şimdi yeniden başlatılsın mı?"
            }
            $ans = [System.Windows.MessageBox]::Show($restartPrompt, $winTitle, [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Information)
            if ($ans -eq [System.Windows.MessageBoxResult]::Yes) {
                try {
                    Start-Process -FilePath "powershell.exe" -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-NoExit", "-File", "`"$($res.TargetPath)`"") -Verb RunAs
                    $uWin.Close()
                    if ($sync -and $sync.Window) { $sync.Window.Close() }
                }
                catch {
                    [System.Windows.MessageBox]::Show("Yeni sürüm başlatılamadı: $($_.Exception.Message)", $winTitle, [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
                }
            }
        }
    })

    $uWin.ShowDialog() | Out-Null
}

function Start-AppUpdateCheck {
    $cfg        = Get-EffectiveUpdateConfig
    $modCount   = if ($sync -and $sync.TweakCheckboxes) { $sync.TweakCheckboxes.Count } else { 0 }
    $targetPath = Resolve-UpdateTargetScriptPath

    Invoke-UiAsyncTask -OwnerWindow $sync.Window -TriggerButton $sync.UpdateCheckBtn -RawOutput -Variables @{
        Cfg        = $cfg
        ModCount   = $modCount
        TargetPath = $targetPath
    } -WorkScript {
        $manifestUrl = if ($Cfg.manifestUrl) { ([string]$Cfg.manifestUrl).Trim() } else { "" }
        $repoUrl     = if ($Cfg.repoUrl) { ([string]$Cfg.repoUrl).Trim() } else { "" }

        $result = [ordered]@{
            Status           = "NotConfigured"
            CurrentVersion   = [string]$Cfg.currentVersion
            BuildDate        = [string]$Cfg.buildDate
            Channel          = [string]$Cfg.channel
            ModuleCount      = $ModCount
            RepoUrl          = $repoUrl
            ManifestUrl      = $manifestUrl
            TargetScriptPath = $TargetPath
            TimeoutSec       = [int]$Cfg.timeoutSec
            RemoteVersion    = ""
            ReleaseDate      = ""
            Notes            = ""
            DownloadUrl      = ""
            Sha256           = ""
            ReleasePageUrl   = ""
            CanSelfUpdate    = $false
            ErrorMessage     = ""
        }

        $isPlaceholder = [string]::IsNullOrWhiteSpace($manifestUrl) -or ($manifestUrl -match 'example\.com|example\.org|YOUR_USER|YOUR_REPO|<.*>|PLACEHOLDER|TODO')
        if ($isPlaceholder) {
            return [pscustomobject]$result
        }

        if ($manifestUrl -notmatch '^(https://|http://(localhost|127\.0\.0\.1)(:|/))') {
            $result.Status = "Error"
            $result.ErrorMessage = "Güvenlik engeli: manifestUrl yalnızca HTTPS (veya yerel test için localhost) olabilir."
            return [pscustomobject]$result
        }

        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

            $req = [System.Net.HttpWebRequest]::Create($manifestUrl)
            $req.Method = "GET"
            $req.UserAgent = "WinLab-Updater/0.1.0-beta"
            $req.Timeout = ([int]$Cfg.timeoutSec * 1000)
            $req.ReadWriteTimeout = ([int]$Cfg.timeoutSec * 1500)
            $req.AllowAutoRedirect = $true

            $rawText = ""
            $resp = $req.GetResponse()
            try {
                $stream = $resp.GetResponseStream()
                $sr = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::UTF8, $true)
                try {
                    $rawText = $sr.ReadToEnd()
                }
                finally {
                    $sr.Dispose()
                    if ($stream) { $stream.Dispose() }
                }
            }
            finally {
                $resp.Close()
            }

            $manifest = $rawText.TrimStart([char]0xFEFF) | ConvertFrom-Json
            if (-not $manifest -or -not $manifest.version) {
                throw "Uzak manifest JSON içinde 'version' alanı bulunamadı."
            }

            $curRaw   = ([string]$Cfg.currentVersion).Trim().TrimStart('v', 'V').Split('+')[0]
            $remRaw   = ([string]$manifest.version).Trim().TrimStart('v', 'V').Split('+')[0]
            $curParts = $curRaw -split '-', 2
            $remParts = $remRaw -split '-', 2
            $curCore  = $curParts[0]
            $remCore  = $remParts[0]
            $curPre   = if ($curParts.Count -gt 1) { $curParts[1].Trim() } else { "" }
            $remPre   = if ($remParts.Count -gt 1) { $remParts[1].Trim() } else { "" }

            $curVerObj = $null
            $remVerObj = $null
            if (-not [version]::TryParse($curCore, [ref]$curVerObj)) { $curVerObj = [version]"0.1.0" }
            if (-not [version]::TryParse($remCore, [ref]$remVerObj)) {
                throw "Uzak manifest geçersiz sürüm biçimi içeriyor: $($manifest.version)"
            }

            $result.RemoteVersion  = $remRaw
            $result.ReleaseDate    = if ($manifest.releaseDate) { [string]$manifest.releaseDate } else { "-" }
            $result.Notes          = if ($manifest.notes) { [string]$manifest.notes } else { "" }
            $result.DownloadUrl    = if ($manifest.downloadUrl) { ([string]$manifest.downloadUrl).Trim() } else { "" }
            $result.Sha256         = if ($manifest.sha256) { ([string]$manifest.sha256).Trim().ToUpperInvariant() } else { "" }
            $result.ReleasePageUrl = if ($manifest.releasePageUrl) { ([string]$manifest.releasePageUrl).Trim() } else { $repoUrl }

            $isPre = ($null -ne $manifest.prerelease -and [bool]$manifest.prerelease) -or (-not [string]::IsNullOrWhiteSpace($remPre))
            if ($isPre -and (-not [bool]$Cfg.allowPrerelease)) {
                $result.Status = "UpToDate"
                return [pscustomobject]$result
            }

            $isNewer = $false
            if ($remVerObj -gt $curVerObj) {
                $isNewer = $true
            }
            elseif ($remVerObj -eq $curVerObj) {
                if ((-not [string]::IsNullOrWhiteSpace($curPre)) -and [string]::IsNullOrWhiteSpace($remPre)) {
                    $isNewer = $true
                }
                elseif ((-not [string]::IsNullOrWhiteSpace($curPre)) -and (-not [string]::IsNullOrWhiteSpace($remPre))) {
                    if ([string]::Compare($remPre, $curPre, $true) -gt 0) {
                        $isNewer = $true
                    }
                }
            }

            if ($isNewer) {
                $result.Status = "UpdateAvailable"
                $hasValidDl   = ($result.DownloadUrl -match '^(https://|http://(localhost|127\.0\.0\.1)(:|/))')
                $hasValidHash = ($result.Sha256 -match '^[0-9A-F]{64}$')
                $hasTarget    = (-not [string]::IsNullOrWhiteSpace($TargetPath)) -and (Test-Path -LiteralPath $TargetPath)
                $result.CanSelfUpdate = ($hasValidDl -and $hasValidHash -and $hasTarget)
            }
            else {
                $result.Status = "UpToDate"
            }
        }
        catch {
            $result.Status = "Error"
            $result.ErrorMessage = $_.Exception.Message
        }

        return [pscustomobject]$result
    } -OnCompleted {
        param($res, $err)
        if ($err -and -not $res) {
            [System.Windows.MessageBox]::Show("Sürüm kontrolü hatası: $err", "WinLab — Sürüm & Güncelleyici", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        Show-AppUpdateDialog -CheckResult $res
    }
}
