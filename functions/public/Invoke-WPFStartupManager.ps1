function Invoke-WPFStartupManager {
    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Başlangıç (Startup) Yöneticisi"
        Width="760" Height="540" MinWidth="620" MinHeight="440"
        WindowStartupLocation="CenterOwner" Background="#1A1A1A" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI">
    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="Windows Başlangıç (Startup) Yöneticisi" FontSize="18" FontWeight="SemiBold" Foreground="#FFFFFF"/>
            <TextBlock Text="Açılışta otomatik başlayıp RAM ve işlemci tüketen gereksiz kayıt defteri (Run) ve Başlangıç klasörü öğelerini tek tıkla temizleyin."
                       FontSize="12" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,4,0,0"/>
        </StackPanel>

        <DockPanel Grid.Row="1" Margin="0,0,0,10">
            <Button Name="StartRefresh" DockPanel.Dock="Right" Content="Yenile" Padding="10,5" Margin="10,0,0,0"
                    Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
            <TextBlock Name="StartCountTxt" Text="Taranıyor..." Foreground="#8A8A8A" FontSize="12" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>

        <Border Grid.Row="2" Background="#141414" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6">
            <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="8">
                <StackPanel Name="StartListPanel"/>
            </ScrollViewer>
        </Border>

        <DockPanel Grid.Row="3" Margin="0,12,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                <Button Name="StartCloseBtn" Content="Kapat" Padding="14,7" Margin="0,0,8,0"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
                <Button Name="StartRemoveBtn" Content="Seçilenleri Başlangıçtan Kaldır" Padding="14,7"
                        Background="#C42B1C" Foreground="#FFFFFF" BorderThickness="0" FontWeight="SemiBold" Cursor="Hand"/>
            </StackPanel>
            <TextBlock Name="StartStatusTxt" Text="Kaldırılan girdiler işlem günlüğüne kaydedilir."
                       Foreground="#888888" FontSize="11.5" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $listPanel  = $dlg.FindName("StartListPanel")
    $countTxt   = $dlg.FindName("StartCountTxt")
    $statusTxt  = $dlg.FindName("StartStatusTxt")
    $refreshBtn = $dlg.FindName("StartRefresh")
    $removeBtn  = $dlg.FindName("StartRemoveBtn")
    $closeBtn   = $dlg.FindName("StartCloseBtn")

    $brushConv = New-Object System.Windows.Media.BrushConverter
    $protectedStartupRegex = '^(SecurityHealth|WindowsDefender|MSASCuiL)$'
    $state = @{ Items = @() }

    $loadStartup = {
        $listPanel.Children.Clear()
        $state.Items = @()

        $entries = @()
        $regSources = @(
            @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"; Label = "Kullanıcı (HKCU)" },
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; Label = "Sistem (HKLM)" },
            @{ Path = "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"; Label = "Sistem 32-bit" }
        )

        foreach ($src in $regSources) {
            if (Test-Path $src.Path) {
                $item = Get-ItemProperty -Path $src.Path -ErrorAction SilentlyContinue
                foreach ($prop in $item.PSObject.Properties) {
                    if ($prop.Name -in @("PSPath","PSParentPath","PSChildName","PSDrive","PSProvider")) { continue }
                    if ($prop.Name -match $protectedStartupRegex) { continue }
                    $entries += [pscustomobject]@{
                        Kind   = "Registry"
                        Source = $src.Label
                        Path   = $src.Path
                        Name   = $prop.Name
                        Value  = "$($prop.Value)"
                    }
                }
            }
        }

        $folderSources = @(
            @{ Path = [Environment]::GetFolderPath("Startup"); Label = "Başlangıç Klasörü (Kullanıcı)" },
            @{ Path = [Environment]::GetFolderPath("CommonStartup"); Label = "Başlangıç Klasörü (Ortak)" }
        )
        foreach ($fs in $folderSources) {
            if ($fs.Path -and (Test-Path $fs.Path)) {
                Get-ChildItem -Path $fs.Path -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne "desktop.ini" } | ForEach-Object {
                    $entries += [pscustomobject]@{
                        Kind   = "File"
                        Source = $fs.Label
                        Path   = $_.FullName
                        Name   = $_.Name
                        Value  = $_.FullName
                    }
                }
            }
        }

        foreach ($e in $entries) {
            $b = New-Object System.Windows.Controls.Border
            $b.Background      = $brushConv.ConvertFromString("#222222")
            $b.CornerRadius    = New-Object System.Windows.CornerRadius(5)
            $b.Padding         = New-Object System.Windows.Thickness(10, 7, 10, 7)
            $b.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 5)
            $b.BorderBrush     = $brushConv.ConvertFromString("#2E2E2E")
            $b.BorderThickness = New-Object System.Windows.Thickness(1)

            $sp = New-Object System.Windows.Controls.StackPanel
            $t1 = New-Object System.Windows.Controls.TextBlock
            $t1.Text         = "$($e.Name)   [$($e.Source)]"
            $t1.Foreground   = $brushConv.ConvertFromString("#F3F3F3")
            $t1.FontSize     = 12.5
            $t1.FontWeight   = "Medium"
            $t1.TextWrapping = "Wrap"

            $t2 = New-Object System.Windows.Controls.TextBlock
            $t2.Text         = $e.Value
            $t2.Foreground   = $brushConv.ConvertFromString("#8C8C8C")
            $t2.FontSize     = 11
            $t2.TextWrapping = "Wrap"
            $t2.Margin       = New-Object System.Windows.Thickness(0, 2, 0, 0)

            [void]$sp.Children.Add($t1)
            [void]$sp.Children.Add($t2)

            $cb = New-Object System.Windows.Controls.CheckBox
            $cb.HorizontalAlignment        = "Stretch"
            $cb.HorizontalContentAlignment = "Stretch"
            $cb.Content = $sp
            $b.Child    = $cb
            [void]$listPanel.Children.Add($b)
            $state.Items += @{ CheckBox = $cb; Entry = $e }
        }
        $countTxt.Text = "$($entries.Count) başlangıç öğesi bulundu"
    }

    & $loadStartup
    $refreshBtn.Add_Click({ & $loadStartup })
    $closeBtn.Add_Click({ $dlg.Close() })

    $removeBtn.Add_Click({
        $chosen = @($state.Items | Where-Object { $_.CheckBox.IsChecked })
        if ($chosen.Count -eq 0) { $statusTxt.Text = "Önce kaldırılacak en az bir öğe seçin."; return }
        $ans = [System.Windows.MessageBox]::Show("Seçili $($chosen.Count) başlangıç öğesi yedeklendikten sonra kaldırılacak. Devam edilsin mi?", "Başlangıç Temizliği", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        try {
            $bkFile = Join-Path $sync.LogDir ("backup-startup-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".json")
            ConvertTo-Json -InputObject @($chosen | ForEach-Object { $_.Entry }) -Depth 3 | Set-Content -Path $bkFile -Encoding UTF8
        } catch {}

        $done = 0
        foreach ($it in $chosen) {
            $e = $it.Entry
            try {
                if ($e.Kind -eq "Registry") {
                    Remove-ItemProperty -LiteralPath $e.Path -Name $e.Name -Force -ErrorAction Stop
                } else {
                    Remove-Item -LiteralPath $e.Path -Force -ErrorAction Stop
                }
                Write-DebloatLog -Level "OK" -Message "Başlangıçtan kaldırıldı (yedek alındı): $($e.Name) ($($e.Source))"
                $done++
            } catch {
                Write-DebloatLog -Level "WARN" -Message "Kaldırılamadı ($($e.Name)): $($_.Exception.Message)"
            }
        }
        $statusTxt.Text = "$done başlangıç öğesi yedeklenerek temizlendi."
        & $loadStartup
    })

    [void]$dlg.ShowDialog()
}
