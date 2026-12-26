function Get-AppliedHistoryFilePath {
    return (Join-Path $sync.LogDir "applied-history.json")
}

function Get-AppliedHistory {
    $result = @{}
    $file = Get-AppliedHistoryFilePath
    if (-not (Test-Path -LiteralPath $file)) { return $result }

    [System.Threading.Monitor]::Enter($sync)
    try {
        $raw = Get-Content -LiteralPath $file -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        if (-not [string]::IsNullOrWhiteSpace($raw)) {
            $parsed = $raw | ConvertFrom-Json -ErrorAction Stop
            $entriesObj = $null
            if ($parsed -and ($parsed.PSObject.Properties.Name -contains "entries")) {
                $entriesObj = $parsed.entries
            } elseif ($parsed) {
                $entriesObj = $parsed
            }
            if ($entriesObj) {
                foreach ($prop in $entriesObj.PSObject.Properties) {
                    $k = [string]$prop.Name
                    $v = $prop.Value
                    if ([string]::IsNullOrWhiteSpace($k) -or $null -eq $v) { continue }
                    $result[$k] = @{
                        appliedAt = if ($v.PSObject.Properties.Name -contains "appliedAt") { [string]$v.appliedAt } else { "" }
                        name      = if ($v.PSObject.Properties.Name -contains "name")      { [string]$v.name }      else { $k }
                        tab       = if ($v.PSObject.Properties.Name -contains "tab")       { [string]$v.tab }       else { "" }
                    }
                }
            }
        }
    }
    catch { }
    finally {
        [System.Threading.Monitor]::Exit($sync)
    }
    return $result
}

function Save-AppliedHistoryMap {
    param([hashtable]$HistoryMap)
    $file = Get-AppliedHistoryFilePath
    [System.Threading.Monitor]::Enter($sync)
    try {
        [void][System.IO.Directory]::CreateDirectory($sync.LogDir)
        $entriesOrdered = [ordered]@{}
        foreach ($k in ($HistoryMap.Keys | Sort-Object)) {
            $v = $HistoryMap[$k]
            $entriesOrdered[$k] = [ordered]@{
                appliedAt = [string]$v.appliedAt
                name      = [string]$v.name
                tab       = [string]$v.tab
            }
        }
        $payload = [ordered]@{
            version   = 1
            updatedAt = (Get-Date -Format "o")
            entries   = $entriesOrdered
        }
        $json = $payload | ConvertTo-Json -Depth 6
        Set-Content -LiteralPath $file -Value $json -Encoding UTF8
    }
    catch { }
    finally {
        [System.Threading.Monitor]::Exit($sync)
    }
}

function Update-AppliedHistory {
    param([array]$Tweaks = @())
    if (-not $Tweaks -or $Tweaks.Count -eq 0) { return }
    $map = Get-AppliedHistory
    $now = Get-Date -Format "o"
    foreach ($tw in $Tweaks) {
        if ($null -eq $tw -or [string]::IsNullOrWhiteSpace("$($tw.id)")) { continue }
        $id = [string]$tw.id
        $map[$id] = @{
            appliedAt = $now
            name      = [string]$tw.name
            tab       = [string]$tw.tab
        }
    }
    Save-AppliedHistoryMap -HistoryMap $map
}

function Remove-AppliedHistoryIds {
    param([array]$Ids = @())
    if (-not $Ids -or $Ids.Count -eq 0) { return }
    $map = Get-AppliedHistory
    $changed = $false
    foreach ($id in $Ids) {
        $s = [string]$id
        if ($map.ContainsKey($s)) {
            $map.Remove($s)
            $changed = $true
        }
    }
    if ($changed) { Save-AppliedHistoryMap -HistoryMap $map }
}
