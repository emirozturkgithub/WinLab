function Invoke-SilentCliMode {
    param(
        [string]$ProfilePath,
        [ValidateSet("Apply", "Undo")]
        [string]$Mode = "Apply",
        [switch]$DryRun,
        [switch]$NoRestorePoint
    )

    Write-Host "[UYARI] WinLab v0.1.0-beta geliştirme aşamasında bir deneme sürümüdür (AS-IS); yapılacak sistem değişikliklerinin sorumluluğu kullanıcıya aittir." -ForegroundColor Yellow
    Write-DebloatLog -Level "INFO" -Message "Sessiz CLI / Profil Modu başlatıldı | Mod: $Mode | DryRun: $([bool]$DryRun)"

    if ([string]::IsNullOrWhiteSpace($ProfilePath)) {
        Write-DebloatLog -Level "ERROR" -Message "-Silent modu için -Profile <dosya.json> parametresi zorunludur."
        Write-Host "Kullanım: WinLab.bat -Profile `"profil.json`" -Silent [-Mode Apply|Undo] [-DryRun] [-NoRestorePoint]" -ForegroundColor Yellow
        return 1
    }

    try {
        $resolvedIds = @(Resolve-DebloatProfileIds -ProfilePath $ProfilePath)
    }
    catch {
        Write-DebloatLog -Level "ERROR" -Message "Profil okunamadı: $($_.Exception.Message)"
        return 1
    }

    if ($resolvedIds.Count -eq 0) {
        Write-DebloatLog -Level "WARN" -Message "Profil dosyasında uygulanacak ayar ID'si bulunamadı: $ProfilePath"
        return 1
    }

    $tweakIndex = @{}
    foreach ($tw in @($sync.configs.tweaks)) {
        if ($tw -and $tw.id) { $tweakIndex[[string]$tw.id] = $tw }
    }

    $selected = New-Object System.Collections.ArrayList
    $missing  = New-Object System.Collections.ArrayList
    foreach ($id in $resolvedIds) {
        if ($tweakIndex.ContainsKey($id)) {
            [void]$selected.Add($tweakIndex[$id])
        } else {
            [void]$missing.Add($id)
        }
    }

    if ($missing.Count -gt 0) {
        Write-DebloatLog -Level "WARN" -Message "Profildeki $($missing.Count) bilinmeyen ID atlandı: $($missing -join ', ')"
    }
    if ($selected.Count -eq 0) {
        Write-DebloatLog -Level "ERROR" -Message "Profildeki hiçbir ID mevcut ayarlarla eşleşmedi."
        return 1
    }

    Write-DebloatLog -Level "INFO" -Message "Profil yüklendi ($($selected.Count) ayar) -> $ProfilePath"

    $selectedArr = @($selected)
    if ($Mode -eq "Apply" -and (-not $DryRun) -and (-not $NoRestorePoint)) {
        New-DebloatRestorePoint -DryRun:$DryRun -SelectedTweaks $selectedArr -Note "Sessiz CLI Profili ($([System.IO.Path]::GetFileName($ProfilePath)))"
    }

    $okCount   = 0
    $failCount = 0
    $doneTweaks = New-Object System.Collections.ArrayList

    for ($i = 0; $i -lt $selectedArr.Count; $i++) {
        $tw = $selectedArr[$i]
        Write-DebloatLog -Level "INFO" -Message "[$($i + 1)/$($selectedArr.Count)] $($tw.name) ($($tw.id))"
        try {
            Invoke-DebloatTweak -Tweak $tw -Mode $Mode -DryRun:$DryRun
            $okCount++
            [void]$doneTweaks.Add($tw)
        }
        catch {
            $failCount++
            Write-DebloatLog -Level "ERROR" -Message "Hata ($($tw.id)): $($_.Exception.Message)"
        }
    }

    if (-not $DryRun -and $doneTweaks.Count -gt 0) {
        if ($Mode -eq "Apply") {
            Update-AppliedHistory -Tweaks @($doneTweaks)
        } else {
            $doneIds = @($doneTweaks | ForEach-Object { [string]$_.id })
            Remove-AppliedHistoryIds -Ids $doneIds
        }
    }

    $levelOut = if ($failCount -gt 0) { "WARN" } else { "OK" }
    Write-DebloatLog -Level $levelOut -Message "Sessiz CLI tamamlandı ($Mode) — Başarılı: $okCount | Hatalı: $failCount | Toplam: $($selectedArr.Count)"

    if ($failCount -gt 0) { return 1 }
    return 0
}
