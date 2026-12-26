@echo off
chcp 65001 >nul
setlocal EnableExtensions
cd /d "%~dp0"

set "ROOT_DIR=%~dp0"
set "ICON_FILE=%~dp0assets\winlab.ico"
set "ICON_BUILDER=%~dp0scripts\Build-AppIcon.ps1"
set "DIST_DIR=%~dp0dist"
set "DIST_PS1=%~dp0dist\winlab.ps1"
set "OUT_EXE=%~dp0dist\WinLab.exe"
set "UPDATE_JSON=%~dp0config\update.json"
set "NO_PAUSE=0"
if /i "%~1"=="/nopause" set "NO_PAUSE=1"
if /i "%~1"=="--no-pause" set "NO_PAUSE=1"

if not exist "%DIST_DIR%" mkdir "%DIST_DIR%"

echo [1/3] Marka ikonu ve kaynak guncelligi kontrol ediliyor...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
 "$root = $env:ROOT_DIR; $ico = $env:ICON_FILE; $icoBuild = $env:ICON_BUILDER; $out = $env:DIST_PS1; " ^
 "$needIco = -not (Test-Path -LiteralPath $ico); " ^
 "if (-not $needIco -and (Test-Path -LiteralPath $icoBuild)) { if ((Get-Item -LiteralPath $icoBuild).LastWriteTimeUtc -gt (Get-Item -LiteralPath $ico).LastWriteTimeUtc) { $needIco = $true } }; " ^
 "if ($needIco) { Write-Host '[ICON] assets\winlab.ico uretiliyor...' -ForegroundColor Cyan; & $icoBuild -OutputPath $ico }; " ^
 "$needCompile = -not (Test-Path -LiteralPath $out); " ^
 "if (-not $needCompile) { $outTime = (Get-Item -LiteralPath $out).LastWriteTimeUtc; " ^
 "  $cmp = Get-Item -LiteralPath (Join-Path $root 'Compile.ps1') -ErrorAction SilentlyContinue; " ^
 "  if ($cmp -and $cmp.LastWriteTimeUtc -gt $outTime) { $needCompile = $true }; " ^
 "  if (-not $needCompile) { $watch = @('config','xaml','scripts','functions','assets') | ForEach-Object { Join-Path $root $_ } | Where-Object { Test-Path -LiteralPath $_ }; " ^
 "    if (Get-ChildItem -LiteralPath $watch -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTimeUtc -gt $outTime } | Select-Object -First 1) { $needCompile = $true } } }; " ^
 "if ($needCompile) { Write-Host '[DERLEME] Kaynaklar degismis veya cikti yok, Compile.ps1 calistiriliyor...' -ForegroundColor Cyan; & (Join-Path $root 'Compile.ps1') } " ^
 "else { Write-Host '[OK] dist\winlab.ps1 zaten guncel.' -ForegroundColor Green }"
if errorlevel 1 (
    echo [HATA] Ikon uretimi veya Compile.ps1 basarisiz oldu.
    if "%NO_PAUSE%"=="0" pause
    exit /b 1
)

if not exist "%ICON_FILE%" (
    echo [HATA] Ikon dosyasi bulunamadi: %ICON_FILE%
    if "%NO_PAUSE%"=="0" pause
    exit /b 1
)

set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" (
    echo [HATA] .NET Framework C# derleyicisi bulunamadi.
    if "%NO_PAUSE%"=="0" pause
    exit /b 1
)

echo [2/3] UAC manifest ve AssemblyInfo kaynaklari olusturuluyor...
set "TMP_CS=%TEMP%\WinLabLauncher.cs"
set "TMP_MANIFEST=%TEMP%\WinLab.manifest"

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\New-ExeLauncherSource.ps1" -CsOutPath "%TMP_CS%" -ManifestOutPath "%TMP_MANIFEST%" -UpdateConfigPath "%UPDATE_JSON%"
if errorlevel 1 (
    echo [HATA] Exe kaynak dosyalari hazirlanamadi.
    if "%NO_PAUSE%"=="0" pause
    exit /b 1
)

echo [3/3] dist\WinLab.exe derleniyor (/win32icon + requireAdministrator)...
"%CSC%" /nologo /optimize+ /codepage:65001 /utf8output /target:winexe /win32icon:"%ICON_FILE%" /win32manifest:"%TMP_MANIFEST%" /r:System.Windows.Forms.dll /out:"%OUT_EXE%" "%TMP_CS%"
set "CSC_ERR=%errorlevel%"

del /q "%TMP_CS%" 2>nul
del /q "%TMP_MANIFEST%" 2>nul

if not "%CSC_ERR%"=="0" (
    echo [HATA] csc.exe derlemesi basarisiz oldu ^(Kod: %CSC_ERR%^).
    if "%NO_PAUSE%"=="0" pause
    exit /b %CSC_ERR%
)

if exist "%OUT_EXE%" (
    echo.
    echo [OK] WinLab.exe basariyla olusturuldu!
    echo      Konum    : %OUT_EXE%
    echo      Ikon     : %ICON_FILE%
    echo      Yetki    : requireAdministrator ^(UAC Manifest^)
    echo      Konsol   : -NoExit canli islem konsolu aktif
) else (
    echo [HATA] WinLab.exe olusturulamadi.
    if "%NO_PAUSE%"=="0" pause
    exit /b 1
)

if "%NO_PAUSE%"=="0" pause
exit /b 0
