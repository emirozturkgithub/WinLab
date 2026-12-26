function New-WinLabStartupDisclaimerWindow {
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

    $warnBg    = if ($isLight) { "#FEF3C7" } else { "#241B0C" }
    $warnBd    = if ($isLight) { "#D97706" } else { "#F59E0B" }
    $warnTitle = if ($isLight) { "#B45309" } else { "#FBBF24" }
    $warnFg    = if ($isLight) { "#78350F" } else { "#F3E8D0" }

    $btnBg     = if ($isLight) { "#E5E7EB" } else { "#2A2A2A" }
    $btnHover  = if ($isLight) { "#D1D5DB" } else { "#363636" }
    $btnBd     = if ($isLight) { "#CBD5E1" } else { "#3A3A3A" }

    $winTitle    = if ($isEn) { "WinLab v$appVer — Beta Build & Disclaimer" } else { "WinLab v$appVer — Deneme Sürümü & Sorumluluk Reddi" }
    $winTitleXml = [System.Security.SecurityElement]::Escape($winTitle)

    $subLine     = if ($isEn) {
        "Beta Build & Disclaimer  ·  Developer: Emir Öztürk"
    } else {
        "Deneme Sürümü & Sorumluluk Reddi  ·  Geliştirici: Emir Öztürk"
    }

    $warnHeadTxt = if ($isEn) {
        "Notice: WinLab v$appVer is a beta build currently under active development."
    } else {
        "Uyarı: WinLab v$appVer henüz geliştirme aşamasında bir deneme (beta) sürümüdür."
    }
    $warnBodyTxt = if ($isEn) {
        "Features, tweak definitions, and behavior may change between updates. Review changes carefully before applying them."
    } else {
        "Özellikler, ayar tanımları ve davranışlar sürümler arasında değişebilir. Değişiklikleri uygulamadan önce dikkatle inceleyin."
    }

    $discHeadTxt = if ($isEn) { "System Changes & Liability" } else { "Sistem Değişiklikleri ve Sorumluluk" }
    $discP1Txt   = if ($isEn) {
        "WinLab makes system-level changes including the Windows Registry, Windows services, network settings, disk and leftover cleanup, and ISO customization."
    } else {
        "WinLab; Kayıt Defteri, Windows hizmetleri, ağ ayarları, disk ve kalıntı temizliği ile ISO özelleştirme gibi sistem düzeyinde değişiklikler yapar."
    }
    $discP2Txt   = if ($isEn) {
        "The developer (Emir Öztürk) cannot be held responsible for any data loss, system instability, or other issues that may arise from using this software. Creating a System Restore Point and backing up important data before making changes is strongly recommended."
    } else {
        "Bu yazılımın kullanımından doğabilecek veri kaybı, sistem kararsızlığı veya diğer sorunlardan geliştirici (Emir Öztürk) sorumlu tutulamaz. İşlem öncesinde sistem geri yükleme noktası ve yedek almanız önerilir."
    }

    $chkLabelTxt = if ($isEn) {
        "I have read and accept that this application is a beta build and that the developer is not responsible for any changes made."
    } else {
        "Bu uygulamanın bir deneme sürümü olduğunu ve yapılacak değişikliklerden geliştiricinin sorumlu olmadığını okudum, kabul ediyorum."
    }

    $acceptBtnTxt = if ($isEn) { "Accept & Continue" } else { "Kabul Et ve Devam Et" }
    $exitBtnTxt   = if ($isEn) { "Exit" } else { "Çıkış" }

    $xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="$winTitleXml" Height="490" Width="610" MinHeight="450" MinWidth="520"
        WindowStartupLocation="CenterScreen" ResizeMode="CanMinimize"
        Background="$($pal.WinBg)" Foreground="$($pal.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Window.Resources>
        <Style x:Key="DiscSecondaryBtn" TargetType="Button">
            <Setter Property="Background" Value="$btnBg"/>
            <Setter Property="Foreground" Value="$($pal.Text)"/>
            <Setter Property="BorderBrush" Value="$btnBd"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="18,8"/>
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
        <Style x:Key="DiscPrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="$accent"/>
            <Setter Property="Foreground" Value="#0A0A0A"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Padding" Value="18,8"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}"
                                CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Bd" Property="Opacity" Value="0.4"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Opacity" Value="0.88"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>
    <Grid Margin="22">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" Margin="0,0,0,14">
            <TextBlock Name="DisclaimerAppTitle" Text="WinLab v$appVer" FontSize="20" FontWeight="SemiBold" Foreground="$accent"/>
            <TextBlock Name="DisclaimerSubTxt" FontSize="12" Foreground="$($pal.Sub)" Margin="0,3,0,0" TextWrapping="Wrap"/>
        </StackPanel>

        <Border Grid.Row="1" Background="$warnBg" BorderBrush="$warnBd" BorderThickness="1.5" CornerRadius="6" Padding="14,11" Margin="0,0,0,12">
            <StackPanel>
                <TextBlock Name="DisclaimerWarnHead" FontSize="13" FontWeight="SemiBold" Foreground="$warnTitle" TextWrapping="Wrap"/>
                <TextBlock Name="DisclaimerWarnBody" FontSize="11.8" Foreground="$warnFg" Margin="0,5,0,0" TextWrapping="Wrap" LineHeight="17.5"/>
            </StackPanel>
        </Border>

        <Border Grid.Row="2" Background="$($pal.RowBg)" BorderBrush="$($pal.Border)" BorderThickness="1" CornerRadius="6" Padding="14,12">
            <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel>
                    <TextBlock Name="DisclaimerBodyHead" FontSize="12.5" FontWeight="SemiBold" Foreground="$($pal.Text)"/>
                    <TextBlock Name="DisclaimerBodyP1" FontSize="12" Foreground="$($pal.Sub)" Margin="0,7,0,0" TextWrapping="Wrap" LineHeight="18"/>
                    <TextBlock Name="DisclaimerBodyP2" FontSize="12" Foreground="$($pal.Sub)" Margin="0,9,0,0" TextWrapping="Wrap" LineHeight="18"/>
                </StackPanel>
            </ScrollViewer>
        </Border>

        <Border Grid.Row="3" Margin="0,14,0,0" Padding="12,10" Background="$($pal.RowBg)" BorderBrush="$($pal.Border)" BorderThickness="1" CornerRadius="6">
            <CheckBox Name="DisclaimerAcceptChk" IsChecked="False" VerticalContentAlignment="Center" Cursor="Hand" Foreground="$($pal.Text)">
                <TextBlock Name="DisclaimerAcceptLbl" FontSize="12" Foreground="$($pal.Text)" TextWrapping="Wrap" Margin="4,0,0,0" LineHeight="17"/>
            </CheckBox>
        </Border>

        <DockPanel Grid.Row="4" Margin="0,16,0,0" LastChildFill="False">
            <Button Name="DisclaimerExitBtn" DockPanel.Dock="Left" Style="{StaticResource DiscSecondaryBtn}"/>
            <Button Name="DisclaimerAcceptBtn" DockPanel.Dock="Right" Style="{StaticResource DiscPrimaryBtn}" IsEnabled="False"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$doc = $xaml
    $win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $doc))

    if (Get-Command Set-WindowAppIcon -ErrorAction SilentlyContinue) {
        Set-WindowAppIcon -Window $win
    }

    $win.FindName("DisclaimerSubTxt").Text    = $subLine
    $win.FindName("DisclaimerWarnHead").Text  = $warnHeadTxt
    $win.FindName("DisclaimerWarnBody").Text  = $warnBodyTxt
    $win.FindName("DisclaimerBodyHead").Text  = $discHeadTxt
    $win.FindName("DisclaimerBodyP1").Text    = $discP1Txt
    $win.FindName("DisclaimerBodyP2").Text    = $discP2Txt
    $win.FindName("DisclaimerAcceptLbl").Text = $chkLabelTxt

    $chk       = $win.FindName("DisclaimerAcceptChk")
    $acceptBtn = $win.FindName("DisclaimerAcceptBtn")
    $exitBtn   = $win.FindName("DisclaimerExitBtn")

    $acceptBtn.Content = $acceptBtnTxt
    $exitBtn.Content   = $exitBtnTxt

    $chk.Add_Checked({
        $acceptBtn.IsEnabled = $true
    }.GetNewClosure())
    $chk.Add_Unchecked({
        $acceptBtn.IsEnabled = $false
    }.GetNewClosure())

    $acceptBtn.Add_Click({
        if ($chk.IsChecked -eq $true) {
            $win.DialogResult = $true
            $win.Close()
        }
    }.GetNewClosure())
    $exitBtn.Add_Click({
        $win.DialogResult = $false
        $win.Close()
    }.GetNewClosure())
    $win.Add_KeyDown({
        param($sender, $e)
        if ($e.Key -eq [System.Windows.Input.Key]::Escape) {
            $sender.DialogResult = $false
            $sender.Close()
        }
    })

    return $win
}

function Show-WinLabStartupDisclaimer {
    $win = New-WinLabStartupDisclaimerWindow
    if (-not $win) { return $false }
    $res = $win.ShowDialog()
    return [bool]($res -eq $true)
}
