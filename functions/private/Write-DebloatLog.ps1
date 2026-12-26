function Write-DebloatLog {
    param(
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet("INFO", "OK", "WARN", "ERROR", "DRYRUN")]
        [string]$Level = "INFO"
    )

    $timestamp = Get-Date -Format "HH:mm:ss"
    $line = "[$timestamp] [$Level] $Message"

    $color = switch ($Level) {
        "OK"     { "Green" }
        "WARN"   { "Yellow" }
        "ERROR"  { "Red" }
        "DRYRUN" { "Magenta" }
        default  { "Cyan" }
    }
    try {
        Write-Host $line -ForegroundColor $color
    } catch { }

    try {
        [System.Threading.Monitor]::Enter($sync)
        try {
            Add-Content -LiteralPath $sync.LogFile -Value $line -Encoding UTF8
        } finally {
            [System.Threading.Monitor]::Exit($sync)
        }
    } catch { }

    if ($sync.Window -and $sync.LogBox -and (-not $sync.Window.Dispatcher.HasShutdownStarted)) {
        try {
            if ($sync.Window.Dispatcher.CheckAccess()) {
                # Zaten UI thread üzerindeyiz; doğrudan güncelle
                $sync.LogBox.AppendText("$line`r`n")
                $sync.LogBox.ScrollToEnd()
                if ($sync.StatusLineText) {
                    $sync.StatusLineText.Text = $Message
                }
            }
            elseif ($null -ne $sync.LogQueue) {
                # Arka plan runspace'inden UI thread'e kilitlenmesiz kuyruk ile aktar
                $sync.LogQueue.Enqueue([PSCustomObject]@{ Line = $line; Msg = $Message })
            }
            else {
                # Fallback: PowerShell 5.1'de BeginInvoke arka plan closure'ını yanlış thread'de çalıştırabildiği için Invoke kullan
                $sync.Window.Dispatcher.Invoke([action]{
                    try {
                        $sync.LogBox.AppendText("$line`r`n")
                        $sync.LogBox.ScrollToEnd()
                        if ($sync.StatusLineText) {
                            $sync.StatusLineText.Text = $Message
                        }
                    } catch { }
                })
            }
        } catch { }
    }
}
