<#
    WinLab - Derlenmiş Sürüm: #{BUILD_DATE}
#>
param(
    [switch]$SkipAdminCheck,
    [string]$Profile,
    [switch]$Silent,
    [ValidateSet("Apply", "Undo")]
    [string]$Mode = "Apply",
    [switch]$DryRun,
    [switch]$NoRestorePoint
)

if (-not $SkipAdminCheck) {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator
    )
    if (-not $isAdmin) {
        if ($PSCommandPath) {
            $argList = New-Object System.Collections.ArrayList
            [void]$argList.Add("-NoProfile")
            [void]$argList.Add("-ExecutionPolicy")
            [void]$argList.Add("Bypass")
            if (-not $Silent) { [void]$argList.Add("-NoExit") }
            [void]$argList.Add("-File")
            [void]$argList.Add("`"$PSCommandPath`"")
            if ($Profile)        { [void]$argList.Add("-Profile"); [void]$argList.Add("`"$Profile`"") }
            if ($Silent)         { [void]$argList.Add("-Silent") }
            if ($Mode -and $Mode -ne "Apply") { [void]$argList.Add("-Mode"); [void]$argList.Add($Mode) }
            if ($DryRun)         { [void]$argList.Add("-DryRun") }
            if ($NoRestorePoint) { [void]$argList.Add("-NoRestorePoint") }
            try {
                if ($Silent) {
                    $proc = Start-Process -FilePath "powershell.exe" -ArgumentList @($argList) -Verb RunAs -Wait -PassThru -ErrorAction Stop
                    exit $proc.ExitCode
                } else {
                    Start-Process -FilePath "powershell.exe" -ArgumentList @($argList) -Verb RunAs -ErrorAction Stop
                }
            }
            catch {
                Write-Warning "Yönetici izni reddedildi veya başlatılamadı."
                exit 1
            }
            exit 0
        }
        else {
            Write-Warning "Bu araç Yönetici yetkisi gerektirir."
            return
        }
    }
}

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $Host.UI.RawUI.WindowTitle = "WinLab — Canlı İşlem Konsolu"
} catch { }

Write-Host "============================================================" -ForegroundColor DarkCyan
Write-Host "  WinLab — Canlı İşlem & Değişiklik Konsolu" -ForegroundColor Cyan
Write-Host "  Derleme: #{BUILD_DATE} | Loglar aşağıda canlı akar" -ForegroundColor DarkGray
Write-Host "============================================================" -ForegroundColor DarkCyan
Write-Host ""

$sync = [hashtable]::Synchronized(@{})
$sync.BuildDate       = "#{BUILD_DATE}"
$sync.ScriptRoot      = $PSScriptRoot
$sync.ScriptPath      = $PSCommandPath
$sync.IsWorkerRunning = $false
$sync.configs         = @{}
$sync.LogDir          = Join-Path $env:LOCALAPPDATA "WinLab"
$legacyLogDir         = Join-Path $env:LOCALAPPDATA "MiniDebloatPro"
if ((Test-Path -LiteralPath $legacyLogDir) -and (-not (Test-Path -LiteralPath $sync.LogDir))) {
    try {
        [void][System.IO.Directory]::CreateDirectory($sync.LogDir)
        Get-ChildItem -LiteralPath $legacyLogDir -Force -ErrorAction SilentlyContinue | ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination $sync.LogDir -Recurse -Force -ErrorAction SilentlyContinue
        }
        Write-Host "[INFO] Eski MiniDebloatPro verileri ve yedekleri %LOCALAPPDATA%\WinLab klasörüne aktarıldı." -ForegroundColor DarkCyan
    }
    catch { }
}
$sync.LogFile         = Join-Path $sync.LogDir "debloat.log"
$sync.TweakCheckboxes = @{}
$sync.StatusBadges    = @{}
$sync.CliOptions      = @{
    Profile        = $Profile
    Silent         = [bool]$Silent
    Mode           = $Mode
    DryRun         = [bool]$DryRun
    NoRestorePoint = [bool]$NoRestorePoint
}

[void][System.IO.Directory]::CreateDirectory($sync.LogDir)
