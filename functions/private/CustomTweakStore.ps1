function Get-CustomTweaksFilePath {
    return (Join-Path $sync.LogDir "custom-tweaks.json")
}

function Normalize-CustomTweakObject {
    param([Parameter(Mandatory)]$RawObj)

    if ($null -eq $RawObj) { return $null }

    $name = ""
    if ($RawObj.PSObject.Properties.Name -contains "name" -and $RawObj.name) { $name = "$($RawObj.name)".Trim() }
    if ([string]::IsNullOrWhiteSpace($name)) { return $null }

    $rawId = ""
    if ($RawObj.PSObject.Properties.Name -contains "id" -and $RawObj.id) { $rawId = "$($RawObj.id)".Trim() }
    if ([string]::IsNullOrWhiteSpace($rawId)) {
        $slug = ($name.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
        if ([string]::IsNullOrWhiteSpace($slug)) { $slug = "ayar" }
        $rawId = "custom-$slug-" + (Get-Date -Format "HHmmss")
    }
    if ($rawId -notmatch '^custom-') {
        $rawId = "custom-$rawId"
    }

    $tab = "Özel Ayarlar"
    if ($RawObj.PSObject.Properties.Name -contains "tab" -and -not [string]::IsNullOrWhiteSpace("$($RawObj.tab)")) {
        $tab = "$($RawObj.tab)".Trim()
    }

    $tier = "Özel"
    if ($RawObj.PSObject.Properties.Name -contains "tier" -and -not [string]::IsNullOrWhiteSpace("$($RawObj.tier)")) {
        $tier = "$($RawObj.tier)".Trim()
    }

    $desc = ""
    if ($RawObj.PSObject.Properties.Name -contains "description" -and $RawObj.description) {
        $desc = "$($RawObj.description)".Trim()
    }
    if ([string]::IsNullOrWhiteSpace($desc)) { $desc = "Kullanıcı tarafından oluşturulan özel ayar." }

    $regList = @()
    if ($RawObj.PSObject.Properties.Name -contains "registry" -and $RawObj.registry) {
        foreach ($r in @($RawObj.registry)) {
            if ($null -eq $r -or [string]::IsNullOrWhiteSpace("$($r.path)")) { continue }
            $rType = if ($r.PSObject.Properties.Name -contains "type" -and $r.type) { "$($r.type)" } else { "DWord" }
            $rDel  = ($r.PSObject.Properties.Name -contains "deleteOnUndo") -and [bool]$r.deleteOnUndo
            $rDelK = ($r.PSObject.Properties.Name -contains "deleteKeyOnUndo") -and [bool]$r.deleteKeyOnUndo
            $regItem = [ordered]@{
                path         = "$($r.path)".Trim()
                name         = if ($r.PSObject.Properties.Name -contains "name" -and $null -ne $r.name) { "$($r.name)".Trim() } else { "" }
                type         = $rType
                applyValue   = if ($r.PSObject.Properties.Name -contains "applyValue") { $r.applyValue } else { 1 }
                undoValue    = if ($r.PSObject.Properties.Name -contains "undoValue")  { $r.undoValue }  else { 0 }
                deleteOnUndo = $rDel
            }
            if ($rDelK) { $regItem["deleteKeyOnUndo"] = $true }
            $regList += [PSCustomObject]$regItem
        }
    }

    $svcList = @()
    if ($RawObj.PSObject.Properties.Name -contains "services" -and $RawObj.services) {
        $svcList = @($RawObj.services)
    }

    $tskList = @()
    if ($RawObj.PSObject.Properties.Name -contains "scheduledTasks" -and $RawObj.scheduledTasks) {
        $tskList = @($RawObj.scheduledTasks)
    }

    $appxList = @()
    if ($RawObj.PSObject.Properties.Name -contains "appx" -and $RawObj.appx) {
        $appxList = @($RawObj.appx)
    }

    $cmdList = @()
    if ($RawObj.PSObject.Properties.Name -contains "commands" -and $RawObj.commands) {
        $cmdList = @($RawObj.commands)
    }

    $psList = @()
    if ($RawObj.PSObject.Properties.Name -contains "psCommands" -and $RawObj.psCommands) {
        foreach ($p in @($RawObj.psCommands)) {
            if ($null -eq $p) { continue }
            $ap = if ($p.PSObject.Properties.Name -contains "apply" -and $p.apply) { "$($p.apply)".Trim() } else { "" }
            $un = if ($p.PSObject.Properties.Name -contains "undo"  -and $p.undo)  { "$($p.undo)".Trim() }  else { "" }
            if ($ap -or $un) {
                $psList += [PSCustomObject]@{ apply = $ap; undo = $un }
            }
        }
    }
    # Harici/eski JSON formatları için InvokeScript / UndoScript uyumluluğu
    $invScript = ""
    $undScript = ""
    if ($RawObj.PSObject.Properties.Name -contains "InvokeScript" -and $RawObj.InvokeScript) { $invScript = "$($RawObj.InvokeScript)".Trim() }
    elseif ($RawObj.PSObject.Properties.Name -contains "invokeScript" -and $RawObj.invokeScript) { $invScript = "$($RawObj.invokeScript)".Trim() }
    if ($RawObj.PSObject.Properties.Name -contains "UndoScript" -and $RawObj.UndoScript) { $undScript = "$($RawObj.UndoScript)".Trim() }
    elseif ($RawObj.PSObject.Properties.Name -contains "undoScript" -and $RawObj.undoScript) { $undScript = "$($RawObj.undoScript)".Trim() }
    if (($invScript -or $undScript) -and $psList.Count -eq 0) {
        $psList += [PSCustomObject]@{ apply = $invScript; undo = $undScript }
    }

    $restartExp = ($RawObj.PSObject.Properties.Name -contains "restartExplorer") -and [bool]$RawObj.restartExplorer

    return [PSCustomObject]@{
        id              = $rawId
        name            = $name
        tab             = $tab
        tier            = $tier
        description     = $desc
        registry        = @($regList)
        services        = @($svcList)
        scheduledTasks  = @($tskList)
        appx            = @($appxList)
        commands        = @($cmdList)
        psCommands      = @($psList)
        restartExplorer = $restartExp
        isCustom        = $true
    }
}

function Get-CustomTweaksList {
    $byId = [ordered]@{}

    # 1) Derlenmiş veya yerel config\custom-tweaks.json (varsa taban olarak yükle)
    if ($sync.configs -and $sync.configs.ContainsKey("custom-tweaks") -and $sync.configs["custom-tweaks"]) {
        foreach ($item in @($sync.configs["custom-tweaks"])) {
            $n = Normalize-CustomTweakObject -RawObj $item
            if ($n) { $byId[$n.id] = $n }
        }
    }

    $baseDir = if ($sync.ScriptRoot) { $sync.ScriptRoot } else { (Get-Location).Path }
    $localCandidates = @(
        (Join-Path $baseDir "config\custom-tweaks.json"),
        (Join-Path (Split-Path $baseDir -Parent) "config\custom-tweaks.json")
    )
    foreach ($cand in $localCandidates) {
        if ($cand -and (Test-Path -LiteralPath $cand)) {
            try {
                $raw = Get-Content -LiteralPath $cand -Raw -Encoding UTF8 -ErrorAction Stop
                if (-not [string]::IsNullOrWhiteSpace($raw)) {
                    $parsed = $raw | ConvertFrom-Json -ErrorAction Stop
                    foreach ($item in @($parsed)) {
                        $n = Normalize-CustomTweakObject -RawObj $item
                        if ($n) { $byId[$n.id] = $n }
                    }
                }
            } catch { }
            break
        }
    }

    # 2) Kullanıcı AppData custom-tweaks.json (en yüksek öncelik)
    $userFile = Get-CustomTweaksFilePath
    if (Test-Path -LiteralPath $userFile) {
        try {
            $rawU = Get-Content -LiteralPath $userFile -Raw -Encoding UTF8 -ErrorAction Stop
            if (-not [string]::IsNullOrWhiteSpace($rawU)) {
                $parsedU = $rawU | ConvertFrom-Json -ErrorAction Stop
                foreach ($item in @($parsedU)) {
                    $n = Normalize-CustomTweakObject -RawObj $item
                    if ($n) { $byId[$n.id] = $n }
                }
            }
        } catch { }
    }

    return @($byId.Values)
}

function Save-CustomTweaksList {
    param([array]$Tweaks = @())
    $userFile = Get-CustomTweaksFilePath
    [void][System.IO.Directory]::CreateDirectory($sync.LogDir)
    $clean = @()
    foreach ($tw in @($Tweaks)) {
        $n = Normalize-CustomTweakObject -RawObj $tw
        if ($n) { $clean += $n }
    }
    $json = ConvertTo-Json -InputObject @($clean) -Depth 8
    Set-Content -LiteralPath $userFile -Value $json -Encoding UTF8
    return $userFile
}

function Resolve-DebloatProfileIds {
    param([Parameter(Mandatory)][string]$ProfilePath)

    if (-not (Test-Path -LiteralPath $ProfilePath)) {
        throw "Profil dosyası bulunamadı: $ProfilePath"
    }
    $raw = Get-Content -LiteralPath $ProfilePath -Raw -Encoding UTF8 -ErrorAction Stop
    if ([string]::IsNullOrWhiteSpace($raw)) { return @() }
    $parsed = $raw | ConvertFrom-Json -ErrorAction Stop

    $items = @()
    if ($parsed -is [System.Array]) {
        $items = @($parsed)
    } elseif ($parsed -is [string]) {
        $items = @($parsed)
    } elseif ($null -ne $parsed) {
        $propNames = @($parsed.PSObject.Properties.Name)
        if ($propNames -contains "selectedTweaks" -and $parsed.selectedTweaks) {
            $items = @($parsed.selectedTweaks)
        } elseif ($propNames -contains "tweaks" -and $parsed.tweaks) {
            $items = @($parsed.tweaks)
        } elseif ($propNames -contains "ids" -and $parsed.ids) {
            $items = @($parsed.ids)
        }
    }

    $seen = New-Object 'System.Collections.Generic.HashSet[string]'
    $ids  = New-Object System.Collections.ArrayList
    foreach ($it in $items) {
        $idStr = ""
        if ($it -is [string]) {
            $idStr = $it.Trim()
        } elseif ($null -ne $it -and ($it.PSObject.Properties.Name -contains "id") -and $it.id) {
            $idStr = "$($it.id)".Trim()
        }
        if (-not [string]::IsNullOrWhiteSpace($idStr) -and $seen.Add($idStr)) {
            [void]$ids.Add($idStr)
        }
    }
    return @($ids)
}
