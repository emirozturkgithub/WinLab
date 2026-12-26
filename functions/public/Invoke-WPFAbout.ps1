function New-WPFAboutWindow {
    $pal = if ($sync -and $sync.ThemePal) { $sync.ThemePal } else {
        @{ WinBg = "#181818"; SideBg = "#121212"; Border = "#2E2E2E"; RowBg = "#242424"; Text = "#F3F3F3"; Sub = "#9A9A9A"; LogFg = "#E5E5E5" }
    }
    $accent  = if ($sync -and $sync.AccentHex) { [string]$sync.AccentHex } else { "#60CDFF" }
    $isLight = ($sync -and $sync.CurrentTheme -eq "Light")
    $isEn    = ($sync -and $sync.CurrentLang -eq "EN")

    $appVer = if ($sync -and $sync.configs -and $sync.configs['update'] -and $sync.configs['update'].currentVersion) {
        ([string]$sync.configs['update'].currentVersion).Trim().TrimStart('v', 'V')
    } else {
        "0.1.0-beta"
    }
    $buildDate = if ($sync -and $sync.BuildDate) { [string]$sync.BuildDate } else { (Get-Date -Format "yy.MM.dd") }
    $dataDir   = if ($sync -and $sync.LogDir) { [string]$sync.LogDir } else { (Join-Path $env:LOCALAPPDATA "WinLab") }

    $warnBg    = if ($isLight) { "#FEF3C7" } else { "#241B0C" }
    $warnBd    = if ($isLight) { "#D97706" } else { "#F59E0B" }
    $warnTitle = if ($isLight) { "#B45309" } else { "#FBBF24" }
    $warnFg    = if ($isLight) { "#78350F" } else { "#F3E8D0" }

    $btnBg     = if ($isLight) { "#E5E7EB" } else { "#2A2A2A" }
    $btnHover  = if ($isLight) { "#D1D5DB" } else { "#363636" }
    $btnBd     = if ($isLight) { "#CBD5E1" } else { "#3A3A3A" }

    $winTitle    = if ($isEn) { "WinLab — About" } else { "WinLab — Hakkında" }
    $winTitleXml = [System.Security.SecurityElement]::Escape($winTitle)

    $subLine     = if ($isEn) {
        "Version v$appVer  ·  Build $buildDate  ·  Windows 10 / 11"
    } else {
        "Sürüm v$appVer  ·  Derleme $buildDate  ·  Windows 10 / 11"
    }

    $devLabel    = if ($isEn) { "Developer" } else { "Geliştirici" }
    $verLabel    = if ($isEn) { "Version / Build" } else { "Sürüm / Derleme" }
    $envLabel    = if ($isEn) { "Runtime" } else { "Çalışma Ortamı" }
    $dirLabel    = if ($isEn) { "Data & Backups" } else { "Veri ve Yedekler" }

    $warnHeadTxt = if ($isEn) {
        "Warning: WinLab is currently under active development."
    } else {
        "Uyarı: WinLab henüz aktif geliştirme aşamasındadır."
    }
    $warnBodyTxt = if ($isEn) {
        "Features, tweak definitions, and interface panels may change between releases. If anything behaves unexpectedly, use per-tweak Undo or Time Machine snapshots to revert changes."
    } else {
        "Özellikler, ayar tanımları ve arayüz bölümleri sürümler arasında değişebilir. Beklenmeyen bir durum yaşarsanız her ayar için Geri Al (Undo) veya Zaman Makinesi oturum yedeklerini kullanabilirsiniz."
    }

    $discHeadTxt = if ($isEn) { "Disclaimer (AS-IS)" } else { "Sorumluluk Reddi (AS-IS)" }
    $discP1Txt   = if ($isEn) {
        "WinLab makes changes to the Windows Registry, system services, scheduled tasks, network configuration, and system files. Creating a System Restore Point, .reg backup, and Time Machine snapshot (session-snapshot.json) before applying tweaks is strongly recommended."
    } else {
        "WinLab; Windows kayıt defteri (Registry), sistem servisleri, zamanlanmış görevler, ağ yapılandırması ve sistem dosyaları üzerinde değişiklik yapar. İşlem öncesinde Sistem Geri Yükleme Noktası, .reg yedeği ve Zaman Makinesi (session-snapshot.json) kaydı almanız önerilir."
    }
    $discP2Txt   = if ($isEn) {
        "This software is provided `"as is`" (AS-IS) without warranty of any kind, express or implied. All outcomes resulting from its use, including data loss or system instability, remain the sole responsibility of the user."
    } else {
        "Bu yazılım `"olduğu gibi`" (AS-IS) sunulur; açık veya zımni herhangi bir garanti verilmez. Kullanımdan doğabilecek veri kaybı, sistem kararsızlığı veya diğer sonuçların sorumluluğu tamamen kullanıcıya aittir."
    }

    $closeTxt    = if ($isEn) { "Close" } else { "Kapat" }
    $footTxt     = "© 2026 Emir Öztürk  ·  WinLab"

    $xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="$winTitleXml" Height="560" Width="620" MinHeight="500" MinWidth="540"
        WindowStartupLocation="CenterOwner" ResizeMode="CanMinimize"
        Background="$($pal.WinBg)" Foreground="$($pal.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Window.Resources>
        <Style x:Key="AboutBtnStyle" TargetType="Button">
            <Setter Property="Background" Value="$btnBg"/>
            <Setter Property="Foreground" Value="$($pal.Text)"/>
            <Setter Property="BorderBrush" Value="$btnBd"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="18,7"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="$btnHover"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>
    <Grid Margin="20">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" Margin="0,0,0,14">
            <TextBlock Name="AboutAppTitle" Text="WinLab" FontSize="22" FontWeight="SemiBold" Foreground="$accent"/>
            <TextBlock Name="AboutSubTxt" FontSize="12" Foreground="$($pal.Sub)" Margin="0,3,0,0" TextWrapping="Wrap"/>
        </StackPanel>

        <Border Grid.Row="1" Background="$($pal.RowBg)" BorderBrush="$($pal.Border)" BorderThickness="1" CornerRadius="6" Padding="14,11" Margin="0,0,0,12">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="136"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>

                <TextBlock Name="AboutDevLbl" Grid.Row="0" Grid.Column="0" FontSize="12" Foreground="$($pal.Sub)" Margin="0,0,8,5"/>
                <TextBlock Name="AboutDevVal" Grid.Row="0" Grid.Column="1" Text="Emir Öztürk" FontSize="12.5" FontWeight="SemiBold" Foreground="$($pal.Text)" Margin="0,0,0,5"/>

                <TextBlock Name="AboutGhLbl" Grid.Row="1" Grid.Column="0" Text="GitHub" FontSize="12" Foreground="$($pal.Sub)" Margin="0,0,8,5"/>
                <TextBlock Grid.Row="1" Grid.Column="1" FontSize="12" FontFamily="Cascadia Mono, Consolas" Margin="0,0,0,5">
                    <Hyperlink Name="AboutGitHubLink" NavigateUri="https://github.com/emirozturkgithub" Foreground="$accent" ToolTip="https://github.com/emirozturkgithub">github.com/emirozturkgithub</Hyperlink>
                </TextBlock>

                <TextBlock Name="AboutVerLbl" Grid.Row="2" Grid.Column="0" FontSize="12" Foreground="$($pal.Sub)" Margin="0,0,8,5"/>
                <TextBlock Name="AboutVerVal" Grid.Row="2" Grid.Column="1" FontSize="12" FontFamily="Cascadia Mono, Consolas" Foreground="$($pal.Text)" Margin="0,0,0,5"/>

                <TextBlock Name="AboutEnvLbl" Grid.Row="3" Grid.Column="0" FontSize="12" Foreground="$($pal.Sub)" Margin="0,0,8,5"/>
                <TextBlock Name="AboutEnvVal" Grid.Row="3" Grid.Column="1" Text="Windows 10 / 11 · PowerShell 5.1 + WPF" FontSize="12" Foreground="$($pal.Text)" Margin="0,0,0,5"/>

                <TextBlock Name="AboutDirLbl" Grid.Row="4" Grid.Column="0" FontSize="12" Foreground="$($pal.Sub)" Margin="0,0,8,0"/>
                <TextBlock Name="AboutDirVal" Grid.Row="4" Grid.Column="1" FontSize="11.5" FontFamily="Cascadia Mono, Consolas" Foreground="$($pal.Sub)" TextWrapping="Wrap"/>
            </Grid>
        </Border>

        <Border Grid.Row="2" Background="$warnBg" BorderBrush="$warnBd" BorderThickness="1.5" CornerRadius="6" Padding="14,11" Margin="0,0,0,12">
            <StackPanel>
                <TextBlock Name="AboutWarnHead" FontSize="13" FontWeight="SemiBold" Foreground="$warnTitle" TextWrapping="Wrap"/>
                <TextBlock Name="AboutWarnBody" FontSize="11.8" Foreground="$warnFg" Margin="0,5,0,0" TextWrapping="Wrap" LineHeight="17.5"/>
            </StackPanel>
        </Border>

        <Border Grid.Row="3" Background="$($pal.RowBg)" BorderBrush="$($pal.Border)" BorderThickness="1" CornerRadius="6" Padding="14,11">
            <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel>
                    <TextBlock Name="AboutDiscHead" FontSize="12.5" FontWeight="SemiBold" Foreground="$($pal.Text)"/>
                    <TextBlock Name="AboutDiscP1" FontSize="11.8" Foreground="$($pal.Sub)" Margin="0,6,0,0" TextWrapping="Wrap" LineHeight="17.5"/>
                    <TextBlock Name="AboutDiscP2" FontSize="11.8" Foreground="$($pal.Sub)" Margin="0,8,0,0" TextWrapping="Wrap" LineHeight="17.5"/>
                </StackPanel>
            </ScrollViewer>
        </Border>

        <DockPanel Grid.Row="4" Margin="0,14,0,0" LastChildFill="False">
            <TextBlock Name="AboutFooterTxt" DockPanel.Dock="Left" VerticalAlignment="Center" FontSize="11.5" Foreground="$($pal.Sub)"/>
            <Button Name="AboutCloseBtn" DockPanel.Dock="Right" Style="{StaticResource AboutBtnStyle}"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$doc = $xaml
    $win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $doc))

    if ($sync -and $sync.Window -and ($sync.Window -is [System.Windows.Window])) {
        try {
            if ($sync.Window.IsLoaded) { $win.Owner = $sync.Window }
            else { $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen }
        }
        catch {
            $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
        }
    }
    else {
        $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    }

    if (Get-Command Set-WindowAppIcon -ErrorAction SilentlyContinue) {
        Set-WindowAppIcon -Window $win
    }

    $win.FindName("AboutSubTxt").Text    = $subLine
    $win.FindName("AboutDevLbl").Text    = $devLabel
    $win.FindName("AboutVerLbl").Text    = $verLabel
    $win.FindName("AboutVerVal").Text    = "v$appVer ($buildDate)"
    $win.FindName("AboutEnvLbl").Text    = $envLabel
    $win.FindName("AboutDirLbl").Text    = $dirLabel
    $win.FindName("AboutDirVal").Text    = $dataDir
    $win.FindName("AboutWarnHead").Text  = $warnHeadTxt
    $win.FindName("AboutWarnBody").Text  = $warnBodyTxt
    $win.FindName("AboutDiscHead").Text  = $discHeadTxt
    $win.FindName("AboutDiscP1").Text    = $discP1Txt
    $win.FindName("AboutDiscP2").Text    = $discP2Txt
    $win.FindName("AboutFooterTxt").Text = $footTxt

    $ghLink = $win.FindName("AboutGitHubLink")
    if ($ghLink) {
        $ghLink.Add_RequestNavigate({
            param($sender, $e)
            try {
                $targetUrl = if ($e -and $e.Uri) { $e.Uri.AbsoluteUri } else { "https://github.com/emirozturkgithub" }
                if ($targetUrl -match '^https://') {
                    Start-Process -FilePath $targetUrl
                }
            }
            catch { }
            if ($e) { $e.Handled = $true }
        })
    }

    $closeBtn = $win.FindName("AboutCloseBtn")
    $closeBtn.Content = $closeTxt
    $closeBtn.Add_Click({
        $win.Close()
    }.GetNewClosure())

    $win.Add_KeyDown({
        param($sender, $e)
        if ($e.Key -eq [System.Windows.Input.Key]::Escape) {
            $sender.Close()
        }
    })

    return $win
}

function Invoke-WPFAbout {
    $win = New-WPFAboutWindow
    if ($win) {
        $win.ShowDialog() | Out-Null
    }
}
