@echo off
chcp 65001 >nul
cd /d "%~dp0"

set "ROOT_DIR=%~dp0"
set "TARGET_PS1=%~dp0dist\winlab.ps1"

echo [WinLab] Dosya degisiklikleri kontrol ediliyor...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$root = $env:ROOT_DIR; $out = $env:TARGET_PS1; $needBuild = -not (Test-Path -LiteralPath $out); if (-not $needBuild) { $outTime = (Get-Item -LiteralPath $out).LastWriteTimeUtc; $cmp = Get-Item -LiteralPath (Join-Path $root 'Compile.ps1') -ErrorAction SilentlyContinue; if ($cmp -and $cmp.LastWriteTimeUtc -gt $outTime) { $needBuild = $true }; if (-not $needBuild) { $watchDirs = @('config','xaml','scripts','functions','assets') | ForEach-Object { Join-Path $root $_ } | Where-Object { Test-Path -LiteralPath $_ }; $newer = Get-ChildItem -LiteralPath $watchDirs -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTimeUtc -gt $outTime } | Select-Object -First 1; if ($newer) { $needBuild = $true } } }; if ($needBuild) { Write-Host '[DERLEME] Degisiklik algilandi, yeniden derleniyor...' -ForegroundColor Cyan; & (Join-Path $root 'Compile.ps1') }"
if errorlevel 1 (
    echo [HATA] Derleme basarisiz oldu:
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Compile.ps1"
    if "%~1"=="" pause
    exit /b 1
)

if not "%~1"=="" goto :CLI_MODE

echo [WinLab] Canli konsol ile Yonetici olarak baslatiliyor...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-File', ([char]34 + $env:TARGET_PS1 + [char]34)) -Verb RunAs -ErrorAction Stop } catch { Write-Host '[UYARI] Yonetici izni reddedildi veya baslatilamadi.' -ForegroundColor Yellow; exit 1 }"
if errorlevel 1 exit /b 1
exit /b 0

:CLI_MODE
echo [WinLab] CLI / Profil modu baslatiliyor...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%TARGET_PS1%" %*
exit /b %errorlevel%
