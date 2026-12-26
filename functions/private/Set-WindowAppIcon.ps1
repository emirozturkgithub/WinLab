function Get-AppIconImageSource {
    if ($sync -and $sync.AppIconImage) {
        return $sync.AppIconImage
    }

    [byte[]]$iconBytes = $null
    try {
        if ($sync -and $sync.AppIconBase64) {
            $iconBytes = [System.Convert]::FromBase64String([string]$sync.AppIconBase64)
        }
        else {
            $candidates = @()
            if ($sync -and $sync.ScriptRoot) {
                $candidates += (Join-Path $sync.ScriptRoot "assets\winlab.ico")
                $parentDir = Split-Path -Path $sync.ScriptRoot -Parent
                if ($parentDir) {
                    $candidates += (Join-Path $parentDir "assets\winlab.ico")
                }
            }
            foreach ($cand in $candidates) {
                if ($cand -and (Test-Path -LiteralPath $cand)) {
                    $iconBytes = [System.IO.File]::ReadAllBytes($cand)
                    break
                }
            }
        }
    }
    catch {
        $iconBytes = $null
    }

    if (-not $iconBytes -or $iconBytes.Length -lt 22) {
        return $null
    }

    $ms = $null
    try {
        $ms = New-Object System.IO.MemoryStream(, $iconBytes)
        $decoder = New-Object System.Windows.Media.Imaging.IconBitmapDecoder(
            $ms,
            [System.Windows.Media.Imaging.BitmapCreateOptions]::PreservePixelFormat,
            [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
        )
        if ($decoder.Frames.Count -eq 0) {
            return $null
        }
        foreach ($frame in $decoder.Frames) {
            if ($frame.CanFreeze) {
                $frame.Freeze()
            }
        }
        # IconBitmapDecoder çoklu çözünürlüklü frame listesini korur; WPF görev çubuğu ve başlık için en uygun boyutu seçer
        $selectedFrame = $decoder.Frames[0]
        if ($sync) {
            $sync.AppIconImage = $selectedFrame
        }
        return $selectedFrame
    }
    catch {
        return $null
    }
    finally {
        if ($ms) { $ms.Dispose() }
    }
}

function Set-WindowAppIcon {
    param(
        [System.Windows.Window]$Window,
        [switch]$RegisterGlobalHandler
    )

    $iconSource = Get-AppIconImageSource
    if ($Window -and $iconSource) {
        try {
            $Window.Icon = $iconSource
        }
        catch { }
    }

    if ($RegisterGlobalHandler -and $iconSource -and $sync -and (-not $sync.AppIconHandlerRegistered)) {
        try {
            $handler = [System.Windows.RoutedEventHandler]{
                param($sender, $e)
                try {
                    if ($sender -is [System.Windows.Window] -and $null -eq $sender.Icon) {
                        $ico = Get-AppIconImageSource
                        if ($ico) {
                            $sender.Icon = $ico
                        }
                    }
                }
                catch { }
            }
            [System.Windows.EventManager]::RegisterClassHandler(
                [System.Windows.Window],
                [System.Windows.FrameworkElement]::LoadedEvent,
                $handler
            )
            $sync.AppIconHandlerRegistered = $true
        }
        catch { }
    }
}
