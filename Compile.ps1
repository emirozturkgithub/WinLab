<#
.SYNOPSIS
    WinLab projesini tek bir çalıştırılabilir PowerShell betiğine derler.
.EXAMPLE
    .\Compile.ps1
    .\Compile.ps1 -Run
#>
param(
    [switch]$Run
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$distDir = Join-Path $root "dist"
$outFile = Join-Path $distDir "winlab.ps1"

if (-not (Test-Path -LiteralPath $distDir)) {
    New-Item -ItemType Directory -Path $distDir | Out-Null
}

$buildDate = Get-Date -Format "yy.MM.dd"
$sb = New-Object System.Text.StringBuilder

# 1. Başlangıç betiği (start.ps1)
$startContent = (Get-Content -LiteralPath (Join-Path $root "scripts\start.ps1") -Raw -Encoding UTF8) -replace '#\{BUILD_DATE\}', $buildDate
[void]$sb.AppendLine($startContent)

# 2. Yardımcı ve arayüz fonksiyonları (functions/private ve functions/public)
foreach ($folder in @("functions\private", "functions\public")) {
    $dirPath = Join-Path $root $folder
    if (Test-Path -LiteralPath $dirPath) {
        Get-ChildItem -LiteralPath $dirPath -Filter "*.ps1" | Sort-Object Name | ForEach-Object {
            [void]$sb.AppendLine("# --- $($_.Name) ---")
            [void]$sb.AppendLine((Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8))
        }
    }
}

# 3. JSON yapılandırma dosyalarını $sync.configs içine göm
$configDir = Join-Path $root "config"
Get-ChildItem -LiteralPath $configDir -Filter "*.json" | Sort-Object Name | ForEach-Object {
    $key = $_.BaseName
    $rawJson = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8
    # Derleme anında JSON geçerliliğini doğrula
    $parsedJson = $rawJson | ConvertFrom-Json
    if ($key -eq "tweaks") {
        $seenIds = @{}
        $dupIds = @()
        foreach ($item in @($parsedJson)) {
            if ($item.id) {
                if ($seenIds.ContainsKey($item.id)) { $dupIds += $item.id }
                else { $seenIds[$item.id] = $true }
            }
        }
        if ($dupIds.Count -gt 0) {
            throw "tweaks.json içinde yinelenen ID tespit edildi: $($dupIds -join ', ')"
        }
    }
    elseif ($key -eq "update") {
        if ($parsedJson.currentVersion) {
            $verCheck = $null
            $verText = ([string]$parsedJson.currentVersion).Trim().TrimStart('v', 'V').Split('-')[0].Split('+')[0]
            if (-not [version]::TryParse($verText, [ref]$verCheck)) {
                throw "update.json içinde geçersiz currentVersion değeri: $($parsedJson.currentVersion)"
            }
        }
    }
    if ($rawJson -match "(?m)^'@\r?$") {
        throw "$($_.Name) içinde satır başı '@ tespit edildi (here-string çakışması)."
    }
    [void]$sb.AppendLine("`$sync.configs['$key'] = @'")
    [void]$sb.AppendLine($rawJson.TrimEnd())
    [void]$sb.AppendLine("'@ | ConvertFrom-Json")
}

# 3b. Çoklu çözünürlüklü uygulama ikonunu (.ico) Base64 olarak $sync.AppIconBase64 içine göm
$iconBuilderPath = Join-Path $root "scripts\Build-AppIcon.ps1"
$iconFilePath    = Join-Path $root "assets\winlab.ico"
$needIconBuild   = -not (Test-Path -LiteralPath $iconFilePath)
if (-not $needIconBuild -and (Test-Path -LiteralPath $iconBuilderPath)) {
    if ((Get-Item -LiteralPath $iconBuilderPath).LastWriteTimeUtc -gt (Get-Item -LiteralPath $iconFilePath).LastWriteTimeUtc) {
        $needIconBuild = $true
    }
}
if ($needIconBuild -and (Test-Path -LiteralPath $iconBuilderPath)) {
    Write-Host "[ICON] Uygulama ikonu üretiliyor..." -ForegroundColor Cyan
    & $iconBuilderPath -OutputPath $iconFilePath
}
if (Test-Path -LiteralPath $iconFilePath) {
    $iconBytes = [System.IO.File]::ReadAllBytes($iconFilePath)
    $iconB64   = [System.Convert]::ToBase64String($iconBytes)
    $b64Lines  = New-Object System.Collections.ArrayList
    for ($idx = 0; $idx -lt $iconB64.Length; $idx += 120) {
        $chunkLen = [Math]::Min(120, $iconB64.Length - $idx)
        [void]$b64Lines.Add($iconB64.Substring($idx, $chunkLen))
    }
    [void]$sb.AppendLine("`$sync.AppIconBase64 = @'")
    [void]$sb.AppendLine(($b64Lines -join "`r`n"))
    [void]$sb.AppendLine("'@")
}

# 4. XAML arayüzünü $inputXML içine göm
$xamlContent = Get-Content -LiteralPath (Join-Path $root "xaml\ui.xaml") -Raw -Encoding UTF8
if ($xamlContent -match "(?m)^'@\r?$") {
    throw "xaml\ui.xaml içinde satır başı '@ tespit edildi (here-string çakışması)."
}
[void]$sb.AppendLine("`$inputXML = @'")
[void]$sb.AppendLine($xamlContent.TrimEnd())
[void]$sb.AppendLine("'@")

# 5. Ana giriş noktası (main.ps1)
$mainContent = Get-Content -LiteralPath (Join-Path $root "scripts\main.ps1") -Raw -Encoding UTF8
[void]$sb.AppendLine($mainContent)

# Windows PowerShell 5.1 Türkçe karakter uyumluluğu için UTF-8 BOM ile kaydet
$utf8Bom = New-Object System.Text.UTF8Encoding($true)
[System.IO.File]::WriteAllText($outFile, $sb.ToString(), $utf8Bom)

# Derleme sonrası PowerShell 5.1 AST sözdizimi doğrulaması
$parseTokens = $null
$parseErrors = $null
$null = [System.Management.Automation.Language.Parser]::ParseFile($outFile, [ref]$parseTokens, [ref]$parseErrors)
if ($parseErrors -and $parseErrors.Count -gt 0) {
    $errSummary = ($parseErrors | Select-Object -First 5 | ForEach-Object { "Satır $($_.Extent.StartLineNumber): $($_.Message)" }) -join "`n"
    throw "Derlenen betikte $($parseErrors.Count) PS 5.1 sözdizimi hatası bulundu:`n$errSummary"
}

Write-Host "[OK] Derleme tamamlandı: $outFile (Sürüm: $buildDate | AST Hata: 0)" -ForegroundColor Green

if ($Run) {
    Write-Host "[INFO] Uygulama başlatılıyor..." -ForegroundColor Cyan
    & $outFile
}
