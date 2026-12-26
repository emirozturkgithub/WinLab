function Get-TweakRiskPalette {
    param(
        [ValidateSet("Green", "Yellow", "Red")]
        [string]$Level,
        [string]$ThemeName = "Dark"
    )
    $isLight = ($ThemeName -eq "Light")
    switch ($Level) {
        "Red" {
            if ($isLight) { return @{ Bg = "#FEE2E2"; Bd = "#FCA5A5"; Fg = "#B91C1C" } }
            return @{ Bg = "#2E1414"; Bd = "#5C2424"; Fg = "#F87171" }
        }
        "Yellow" {
            if ($isLight) { return @{ Bg = "#FEF3C7"; Bd = "#FCD34D"; Fg = "#B45309" } }
            return @{ Bg = "#2B2110"; Bd = "#594218"; Fg = "#FBBF24" }
        }
        default {
            if ($isLight) { return @{ Bg = "#DCFCE7"; Bd = "#86EFAC"; Fg = "#15803D" } }
            return @{ Bg = "#122B1E"; Bd = "#1E5238"; Fg = "#4ADE80" }
        }
    }
}

function Get-TweakRiskInfo {
    param(
        [Parameter(Mandatory)]$Tweak,
        [string]$ThemeName = "Dark"
    )

    $id   = "$($Tweak.id)".ToLower()
    $tab  = "$($Tweak.tab)"
    $tier = "$($Tweak.tier)"
    $hasSvc  = ($Tweak.PSObject.Properties.Name -contains "services")   -and $Tweak.services   -and (@($Tweak.services).Count -gt 0)
    $hasAppx = ($Tweak.PSObject.Properties.Name -contains "appx")       -and $Tweak.appx       -and (@($Tweak.appx).Count -gt 0)
    $hasCmd  = ($Tweak.PSObject.Properties.Name -contains "commands")   -and $Tweak.commands   -and (@($Tweak.commands).Count -gt 0)
    $hasPs   = ($Tweak.PSObject.Properties.Name -contains "psCommands") -and $Tweak.psCommands -and (@($Tweak.psCommands).Count -gt 0)
    $isCustom = ($Tweak.PSObject.Properties.Name -contains "isCustom")  -and [bool]$Tweak.isCustom
    $restartExp = ($Tweak.PSObject.Properties.Name -contains "restartExplorer") -and [bool]$Tweak.restartExplorer

    $redRegex = 'defender|smartscreen|uac|firewall|winre|bitlocker|vbs|hvci|spectre|meltdown|edge-full-uninstall|wu-disable|windowsupdate|msstore|store.*remove|onedrive-full-nuke|bcd|hpet|dynamictick|tscsync|kernel|csrss|compactos|wsearch|spooler|bluetooth-disable|ipv6-disable|hyperv-host|dism-|memory-compression'

    $level    = "Green"
    $labelTR  = "Güvenli"
    $labelEN  = "Safe"
    $revTR    = "Tam Geri Alınabilir"
    $revEN    = "Fully Reversible"
    $tipTR    = "Yeşil (Tam Güvenli): Sistem kararlılığını etkilemez; tek tıkla Geri Al veya Zaman Makinesi ile eski haline döner."
    $tipEN    = "Green (Safe): Safe setting with full 1-click Undo / Time Machine reversibility."

    if (($tier -eq "Ultra") -or ($id -match $redRegex) -or ($isCustom -and $hasPs) -or ($hasPs -and $tab -ne "Bakım" -and $id -notmatch 'shader-cache|temp|clean|trim')) {
        $level   = "Red"
        $labelTR = "İleri Seviye"
        $labelEN = "Advanced"
        if ($hasAppx -or $id -match 'uninstall|nuke|dism') {
            $revTR = "Kısmi / Manuel Geri Alım"
            $revEN = "Partial / Manual Undo"
        } else {
            $revTR = "Dikkatli / Yedek Önerilir"
            $revEN = "Caution / Backup Advised"
        }
        $tipTR = "Kırmızı (İleri Seviye): Güvenlik, çekirdek, uygulama kaldırma veya sistem betiği içerir ($revTR)."
        $tipEN = "Red (Advanced): Modifies security, kernel, system script or removes packages ($revEN)."
    }
    elseif ($restartExp -or $hasSvc -or $hasAppx -or $hasCmd -or ($tab -in @("GPU", "Güç & İşlemci", "Disk & Bellek", "Ağ & Güncelleme", "Uygulamalar", "Servisler", "Sistem & Güvenlik")) -or ($tier -in @("High", "Özel"))) {
        $level = "Yellow"
        if ($hasAppx) {
            $labelTR = "Özellik Etkiler"
            $labelEN = "Feature Impact"
            $revTR   = "Store'dan Geri Kurulur"
            $revEN   = "Reinstall via Store"
            $tipTR   = "Sarı (Özellik Etkiler): AppX paketini kaldırır; gerekirse Microsoft Store üzerinden tekrar kurulabilir."
            $tipEN   = "Yellow (Feature Impact): Removes AppX package; can be reinstalled from Microsoft Store."
        } elseif ($restartExp -or $hasSvc -or ($tab -in @("GPU", "Güç & İşlemci", "Disk & Bellek", "Ağ & Güncelleme"))) {
            $labelTR = "Yeniden Başlatma"
            $labelEN = "Restart / Impact"
            $revTR   = "Geri Alınabilir"
            $revEN   = "Reversible"
            $tipTR   = "Sarı (Özellik / Yeniden Başlatma): Servis, donanım veya kabuk davranışını etkiler; tam etki için yeniden başlatma gerekebilir ($revTR)."
            $tipEN   = "Yellow (Feature / Restart): Affects services, hardware or shell; reboot may be needed ($revEN)."
        } else {
            $labelTR = "Özellik Etkiler"
            $labelEN = "Feature Impact"
            $revTR   = "Geri Alınabilir"
            $revEN   = "Reversible"
            $tipTR   = "Sarı (Özellik Etkiler): Bazı Windows özelliklerinin davranışını değiştirir; Geri Al ile eski haline döner."
            $tipEN   = "Yellow (Feature Impact): Changes Windows feature behavior; reversible via Undo."
        }
    }

    $pal = Get-TweakRiskPalette -Level $level -ThemeName $ThemeName
    return [PSCustomObject]@{
        Level           = $level
        LabelTR         = $labelTR
        LabelEN         = $labelEN
        ReversibilityTR = $revTR
        ReversibilityEN = $revEN
        TooltipTR       = $tipTR
        TooltipEN       = $tipEN
        Bg              = $pal.Bg
        Bd              = $pal.Bd
        Fg              = $pal.Fg
    }
}
