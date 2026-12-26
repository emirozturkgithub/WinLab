function Invoke-WPFTaskManager {
    $protectedTaskRegex = 'Windows Defender|SystemRestore|Time Synchronization|Plug and Play|Power Efficiency|TextServicesFramework|Wininet|Registry|Security|CertificateServices'

    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Canlı Zamanlanmış Görev Yöneticisi"
        Width="840" Height="580" MinWidth="680" MinHeight="480"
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
            <TextBlock Text="Canlı Zamanlanmış Görev (Task Scheduler) Yöneticisi" FontSize="18" FontWeight="SemiBold" Foreground="#FFFFFF"/>
            <TextBlock Text="Arka planda gizlice tetiklenen telemetri, güncelleyici (Edge, Chrome, NVIDIA, Adobe, Office) ve bakım görevlerini inceleyip tek tıkla kapatabilirsiniz."
                       FontSize="12" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,4,0,0"/>
        </StackPanel>

        <DockPanel Grid.Row="1" Margin="0,0,0,10">
            <TextBox Name="TaskSearch" DockPanel.Dock="Left" Width="220" Height="30" Padding="8,4"
                     Background="#141414" Foreground="#F3F3F3" BorderBrush="#333333" BorderThickness="1"
                     VerticalContentAlignment="Center"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <CheckBox Name="TaskActiveOnly" Content="Sadece Aktifler" IsChecked="True" Foreground="#C8C8C8"
                          VerticalAlignment="Center" Margin="0,0,10,0" FontSize="12"/>
                <Button Name="TaskSortBtn" Content="Sırala: Önerilen" Padding="9,5" Margin="0,0,6,0"
                        Background="#282828" Foreground="#FBBF24" BorderBrush="#3A3A3A" Cursor="Hand"
                        ToolTip="Sıralama değiştir: Önerilen Üstte / A-Z Alfabetik / Aktifler Üstte / Seçili Üstte"/>
                <Button Name="TaskRefresh" Content="Yenile" Padding="9,5"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
            </StackPanel>
            <TextBlock Name="TaskCountTxt" Text="Taranıyor..." Foreground="#8A8A8A" FontSize="12"
                       VerticalAlignment="Center" Margin="10,0,0,0"/>
        </DockPanel>

        <Border Grid.Row="2" Background="#141414" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6">
            <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="8">
                <StackPanel Name="TaskListPanel"/>
            </ScrollViewer>
        </Border>

        <DockPanel Grid.Row="3" Margin="0,12,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                <Button Name="TaskEnableBtn" Content="Etkinleştir" Padding="11,7" Margin="0,0,6,0"
                        Background="#282828" Foreground="#4ADE80" BorderBrush="#3A3A3A" Cursor="Hand"/>
                <Button Name="TaskDisableBtn" Content="Devre Dışı Bırak" Padding="12,7" Margin="0,0,8,0"
                        Background="#C42B1C" Foreground="#FFFFFF" BorderThickness="0" FontWeight="SemiBold" Cursor="Hand"/>
                <Button Name="TaskCloseBtn" Content="Kapat" Padding="12,7"
                        Background="#282828" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
            </StackPanel>
            <TextBlock Name="TaskStatusTxt" Text="Kritik Defender, Geri Yükleme ve Sistem görevleri korunur."
                       Foreground="#888888" FontSize="11.5" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $searchBox  = $dlg.FindName("TaskSearch")
    $activeCb   = $dlg.FindName("TaskActiveOnly")
    $listPanel  = $dlg.FindName("TaskListPanel")
    $countTxt   = $dlg.FindName("TaskCountTxt")
    $statusTxt  = $dlg.FindName("TaskStatusTxt")
    $sortBtn    = $dlg.FindName("TaskSortBtn")
    $refreshBtn = $dlg.FindName("TaskRefresh")
    $enableBtn  = $dlg.FindName("TaskEnableBtn")
    $disableBtn = $dlg.FindName("TaskDisableBtn")
    $closeBtn   = $dlg.FindName("TaskCloseBtn")

    $brushConv = New-Object System.Windows.Media.BrushConverter
    $recTaskRegex = 'Customer Experience|Application Experience|Feedback|Compatibility Appraiser|ProgramDataUpdater|Consolidator|UsbCeip|Proxy|DmClient|MicrosoftEdgeUpdate|GoogleUpdate|Adobe|Telemetry|OneDrive'
    $state = @{ Items = @(); SortMode = "Recommended" }

    $applyTaskSort = {
        $ordered = switch ($state.SortMode) {
            "AZ"       { $state.Items | Sort-Object { $_.Task.TaskName } }
            "Active"   { $state.Items | Sort-Object @{ Expression = { if ($_.State -ne "Disabled") { 0 } else { 1 } } }, @{ Expression = { $_.Task.TaskName } } }
            "Selected" { $state.Items | Sort-Object @{ Expression = { if ($_.CheckBox.IsChecked) { 0 } else { 1 } } }, @{ Expression = { $_.Task.TaskName } } }
            default    { $state.Items | Sort-Object @{ Expression = { if ($_.IsRec) { 0 } else { 1 } } }, @{ Expression = { if ($_.State -ne "Disabled") { 0 } else { 1 } } }, @{ Expression = { $_.Task.TaskName } } }
        }
        $listPanel.Children.Clear()
        foreach ($it in @($ordered)) { [void]$listPanel.Children.Add($it.Border) }
    }

    $filterTasks = {
        $q = $searchBox.Text.Trim().ToLower()
        $onlyAct = [bool]$activeCb.IsChecked
        $vis = 0
        foreach ($it in $state.Items) {
            $okAct = (-not $onlyAct) -or ($it.State -ne "Disabled")
            $okTxt = [string]::IsNullOrEmpty($q) -or $it.Search.Contains($q)
            if ($okAct -and $okTxt) {
                $it.Border.Visibility = [System.Windows.Visibility]::Visible
                $vis++
            } else {
                $it.Border.Visibility = [System.Windows.Visibility]::Collapsed
            }
        }
        $countTxt.Text = "$vis / $($state.Items.Count) görev"
    }

    $loadTasks = {
        $listPanel.Children.Clear()
        $state.Items = @()
        $countTxt.Text = "Taranıyor..."
        $enableBtn.IsEnabled = $false; $disableBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $refreshBtn -StatusLabel $statusTxt -BusyText "Zamanlanmış görevler arka planda taranıyor..." -RawOutput -Variables @{ ProtectedTaskRegex = $protectedTaskRegex } -WorkScript {
            $tasks = @(Get-ScheduledTask -ErrorAction SilentlyContinue |
                Where-Object {
                    ($_.TaskPath -eq "\" -or $_.TaskPath -match "Customer Experience|Application Experience|Feedback|CloudExperienceHost|DiskDiagnostic|Maps|Speech|UpdateOrchestrator|WindowsUpdate|Edge|Chrome|Google|Adobe|NVIDIA|Intel|Office|OneDrive|Mozilla|Opera|Maintenance|PI|Autochk|Diagnosis|NetTrace") -and
                    ("$($_.TaskPath)$($_.TaskName)" -notmatch $ProtectedTaskRegex)
                } | Sort-Object State, TaskPath, TaskName |
                ForEach-Object { [PSCustomObject]@{ TaskName = $_.TaskName; TaskPath = $_.TaskPath; State = "$($_.State)" } })
            return ,$tasks
        } -OnCompleted {
            param($res, $err)
            $enableBtn.IsEnabled = $true; $disableBtn.IsEnabled = $true
            $listPanel.Children.Clear()
            $state.Items = @()
            if ($err -and (-not $res)) {
                $statusTxt.Text = "Görev tarama hatası: $err"
                return
            }
            foreach ($t in @($res)) {
                $isRec = ("$($t.TaskPath)$($t.TaskName)" -match $recTaskRegex)
                $b = New-Object System.Windows.Controls.Border
                $b.Background      = $brushConv.ConvertFromString("#222222")
                $b.CornerRadius    = New-Object System.Windows.CornerRadius(5)
                $b.Padding         = New-Object System.Windows.Thickness(10, 6, 10, 6)
                $b.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 4)
                $b.BorderBrush     = $brushConv.ConvertFromString("#2E2E2E")
                $b.BorderThickness = New-Object System.Windows.Thickness(1)

                $g = New-Object System.Windows.Controls.Grid
                $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = [System.Windows.GridLength]::Auto
                [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)

                $sp = New-Object System.Windows.Controls.StackPanel
                $t1 = New-Object System.Windows.Controls.TextBlock
                $t1.Text         = $t.TaskName
                $t1.Foreground   = $brushConv.ConvertFromString("#F3F3F3")
                $t1.FontSize     = 12.5
                $t1.FontWeight   = "Medium"
                $t1.TextWrapping = "Wrap"

                $stTxt = if ($t.State -eq "Disabled") { "Kapalı" } else { "Aktif ($($t.State))" }
                $t2 = New-Object System.Windows.Controls.TextBlock
                $t2.Text         = "$($t.TaskPath)  ·  $stTxt"
                $t2.Foreground   = if ($t.State -eq "Disabled") { $brushConv.ConvertFromString("#8A8A8A") } else { $brushConv.ConvertFromString("#FBBF24") }
                $t2.FontSize     = 11
                $t2.TextWrapping = "Wrap"
                $t2.Margin       = New-Object System.Windows.Thickness(0, 2, 0, 0)

                [void]$sp.Children.Add($t1)
                [void]$sp.Children.Add($t2)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.HorizontalAlignment        = "Stretch"
                $cb.HorizontalContentAlignment = "Stretch"
                $cb.Content = $sp
                [System.Windows.Controls.Grid]::SetColumn($cb, 0)
                [void]$g.Children.Add($cb)

                if ($isRec) {
                    $tagB = New-Object System.Windows.Controls.Border
                    $tagB.Background = $brushConv.ConvertFromString("#362A14"); $tagB.CornerRadius = New-Object System.Windows.CornerRadius(4)
                    $tagB.Padding = New-Object System.Windows.Thickness(6, 2, 6, 2); $tagB.VerticalAlignment = "Center"
                    $tagT = New-Object System.Windows.Controls.TextBlock
                    $tagT.Text = "Önerilen"; $tagT.FontSize = 10; $tagT.Foreground = $brushConv.ConvertFromString("#FBBF24")
                    $tagB.Child = $tagT
                    [System.Windows.Controls.Grid]::SetColumn($tagB, 1)
                    [void]$g.Children.Add($tagB)
                }

                $b.Child = $g
                $state.Items += @{
                    Border   = $b
                    CheckBox = $cb
                    Task     = $t
                    State    = "$($t.State)"
                    IsRec    = $isRec
                    Search   = "$($t.TaskName) $($t.TaskPath)".ToLower()
                }
            }
            & $applyTaskSort
            & $filterTasks
            $statusTxt.Text = "Kritik Defender, Geri Yükleme ve Sistem görevleri korunur."
        }
    }

    $setTaskState = {
        param([bool]$Enable)
        $chosen = @($state.Items | Where-Object { $_.CheckBox.IsChecked })
        if ($chosen.Count -eq 0) { $statusTxt.Text = "Önce en az bir görev seçin."; return }
        $hiddenCnt = @($chosen | Where-Object { $_.Border.Visibility -ne [System.Windows.Visibility]::Visible }).Count
        if ($hiddenCnt -gt 0) {
            $act = if ($Enable) { "etkinleştirilecek" } else { "devre dışı bırakılacak" }
            $ans = [System.Windows.MessageBox]::Show("Seçili $($chosen.Count) görev $act.`n(Dikkat: Aktif filtre nedeniyle gizli kalan $hiddenCnt işaretli görev de dahildir.)`n`nDevam edilsin mi?", "Görev Değişikliği Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
            if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        }
        $taskList = @($chosen | ForEach-Object { $_.Task })
        $enableBtn.IsEnabled = $false; $disableBtn.IsEnabled = $false; $refreshBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -StatusLabel $statusTxt -BusyText "Seçili $($taskList.Count) görev güncelleniyor..." -RawOutput -Variables @{ TaskList = $taskList; Enable = $Enable } -WorkScript {
            $ok = 0; $logs = @()
            foreach ($tk in $TaskList) {
                try {
                    if ($Enable) {
                        Enable-ScheduledTask -TaskPath $tk.TaskPath -TaskName $tk.TaskName -ErrorAction Stop | Out-Null
                        $logs += @{ Level = "OK"; Msg = "Görev açıldı: $($tk.TaskName)" }
                    } else {
                        Disable-ScheduledTask -TaskPath $tk.TaskPath -TaskName $tk.TaskName -ErrorAction Stop | Out-Null
                        $logs += @{ Level = "OK"; Msg = "Görev kapatıldı: $($tk.TaskName)" }
                    }
                    $ok++
                } catch {
                    $logs += @{ Level = "WARN"; Msg = "Görev değiştirilemedi ($($tk.TaskName)): $($_.Exception.Message)" }
                }
            }
            return [PSCustomObject]@{ Ok = $ok; Logs = $logs }
        } -OnCompleted {
            param($res, $err)
            $enableBtn.IsEnabled = $true; $disableBtn.IsEnabled = $true; $refreshBtn.IsEnabled = $true
            if ($res) {
                foreach ($lg in @($res.Logs)) { Write-DebloatLog -Level $lg.Level -Message $lg.Msg }
                $statusTxt.Text = if ($Enable) { "$($res.Ok) görev etkinleştirildi." } else { "$($res.Ok) görev devre dışı bırakıldı." }
                & $loadTasks
            } else {
                $statusTxt.Text = "Görev güncelleme hatası: $err"
            }
        }
    }

    $sortBtn.Add_Click({
        $modes = @("Recommended", "AZ", "Active", "Selected")
        $labels = @{ "Recommended" = "Sırala: Önerilen"; "AZ" = "Sırala: A-Z"; "Active" = "Sırala: Aktifler"; "Selected" = "Sırala: Seçili" }
        $idx = [array]::IndexOf($modes, $state.SortMode)
        $state.SortMode = $modes[($idx + 1) % $modes.Count]
        $sortBtn.Content = $labels[$state.SortMode]
        & $applyTaskSort
    })
    $dlg.Add_ContentRendered({ & $loadTasks })
    $searchBox.Add_TextChanged({ & $filterTasks })
    $activeCb.Add_Checked({ & $filterTasks })
    $activeCb.Add_Unchecked({ & $filterTasks })
    $refreshBtn.Add_Click({ & $loadTasks })
    $enableBtn.Add_Click({ & $setTaskState $true })
    $disableBtn.Add_Click({ & $setTaskState $false })
    $closeBtn.Add_Click({ $dlg.Close() })

    [void]$dlg.ShowDialog()
}
