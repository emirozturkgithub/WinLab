function Invoke-WPFUpdateManager {
    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Windows Update Ayarları"
        Width="960" Height="650" MinWidth="840" MinHeight="580"
        WindowStartupLocation="CenterOwner" Background="#1A1A1A" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
        <Style x:Key="CardBtnPrimary" TargetType="Button">
            <Setter Property="Background" Value="#4ADE80"/>
            <Setter Property="Foreground" Value="#0A0A0A"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Padding" Value="14,9"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#6EE79A"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#34D36E"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="CardBtnDefault" TargetType="Button">
            <Setter Property="Background" Value="#2A2A2A"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="BorderBrush" Value="#3E3E3E"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Padding" Value="14,9"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#353535"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#232323"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="CardBtnDanger" TargetType="Button">
            <Setter Property="Background" Value="#3B1D1D"/>
            <Setter Property="Foreground" Value="#FCA5A5"/>
            <Setter Property="BorderBrush" Value="#6B2B2B"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Padding" Value="14,9"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#4F2424"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#2F1616"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="UtilBtn" TargetType="Button">
            <Setter Property="Background" Value="#242424"/>
            <Setter Property="Foreground" Value="#D8D8D8"/>
            <Setter Property="BorderBrush" Value="#363636"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Padding" Value="11,6"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#303030"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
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
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- HEADER -->
        <StackPanel Grid.Row="0" Margin="0,0,0,14">
            <TextBlock Text="Windows Update Ayarları" FontSize="20" FontWeight="SemiBold" Foreground="#FFFFFF"/>
            <TextBlock Text="Chris Titus WinUtil tarzı 3 ana güncelleme profili. İstediğiniz zaman tek tıkla profiller arasında güvenle geçiş yapabilirsiniz."
                       FontSize="12.5" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,4,0,0"/>
        </StackPanel>

        <!-- LIVE STATUS BAR -->
        <Border Grid.Row="1" Background="#141414" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="8" Padding="14,10" Margin="0,0,0,14">
            <DockPanel LastChildFill="False">
                <StackPanel DockPanel.Dock="Left" Orientation="Horizontal" VerticalAlignment="Center">
                    <TextBlock Text="Mevcut Durum:" FontSize="12.5" Foreground="#9A9A9A" VerticalAlignment="Center" Margin="0,0,8,0"/>
                    <Border Name="WuModeBadge" Background="#1E293B" CornerRadius="5" Padding="9,3" VerticalAlignment="Center">
                        <TextBlock Name="WuModeText" Text="Okunuyor..." FontSize="12" FontWeight="SemiBold" Foreground="#60A5FA"/>
                    </Border>
                    <TextBlock Name="WuPauseInfoTxt" Text="" FontSize="11.5" Foreground="#FBBF24" VerticalAlignment="Center" Margin="12,0,0,0"/>
                </StackPanel>
                <TextBlock Name="WuServiceInfoTxt" DockPanel.Dock="Right" Text="Servisler okunuyor..." FontSize="11.5" Foreground="#888888"
                           VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
            </DockPanel>
        </Border>

        <!-- 3 WINUTIL MODE CARDS -->
        <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="12"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="12"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>

                <!-- CARD 1: DEFAULT (OUT OF BOX) -->
                <Border Name="CardDefault" Grid.Column="0" Background="#161616" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="16">
                    <DockPanel>
                        <Button Name="WuDefaultBtn" DockPanel.Dock="Bottom" Content="Varsayılana Sıfırla"
                                Style="{StaticResource CardBtnDefault}" Margin="0,14,0,0"/>
                        <StackPanel>
                            <DockPanel Margin="0,0,0,8">
                                <Border DockPanel.Dock="Right" Background="#1E293B" CornerRadius="4" Padding="7,2" VerticalAlignment="Center">
                                    <TextBlock Text="STANDART" FontSize="10" FontWeight="SemiBold" Foreground="#60A5FA"/>
                                </Border>
                                <TextBlock Text="Varsayılan (Out of Box)" FontSize="15" FontWeight="SemiBold" Foreground="#F5F5F5" TextWrapping="Wrap"/>
                            </DockPanel>
                            <TextBlock Text="Windows Update'i Microsoft'un fabrika çıkışı standart ayarlarına döndürür. Tüm özel erteleme ve engelleme ilkelerini temizler."
                                       FontSize="12" Foreground="#A0A0A0" TextWrapping="Wrap" LineHeight="18" Margin="0,0,0,12"/>
                            <Border Height="1" Background="#262626" Margin="0,0,0,10"/>
                            <TextBlock Text="• Tüm özel WindowsUpdate &amp; AU kayıt ilkelerini siler" FontSize="11.5" Foreground="#C8C8C8" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• Sürücü ve Delivery Optimization kısıtlamalarını kaldırır" FontSize="11.5" Foreground="#C8C8C8" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• BITS ve wuauserv servislerini Manuel, UsoSvc'yi Otomatik yapar" FontSize="11.5" Foreground="#C8C8C8" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• Tüm güncelleme zamanlanmış görevlerini tekrar etkinleştirir" FontSize="11.5" Foreground="#C8C8C8" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• Aktif güncelleme duraklatmasını kaldırır" FontSize="11.5" Foreground="#C8C8C8" TextWrapping="Wrap" LineHeight="17"/>
                        </StackPanel>
                    </DockPanel>
                </Border>

                <!-- CARD 2: SECURITY (RECOMMENDED) -->
                <Border Name="CardSecurity" Grid.Column="2" Background="#141C17" BorderBrush="#2E5B3E" BorderThickness="1.5" CornerRadius="8" Padding="16">
                    <DockPanel>
                        <Button Name="WuSecurityBtn" DockPanel.Dock="Bottom" Content="Güvenlik Modunu Uygula"
                                Style="{StaticResource CardBtnPrimary}" Margin="0,14,0,0"/>
                        <StackPanel>
                            <DockPanel Margin="0,0,0,8">
                                <Border DockPanel.Dock="Right" Background="#143521" CornerRadius="4" Padding="7,2" VerticalAlignment="Center">
                                    <TextBlock Text="ÖNERİLEN" FontSize="10" FontWeight="SemiBold" Foreground="#4ADE80"/>
                                </Border>
                                <TextBlock Text="Güvenlik (Önerilen)" FontSize="15" FontWeight="SemiBold" Foreground="#FFFFFF" TextWrapping="Wrap"/>
                            </DockPanel>
                            <TextBlock Text="Chris Titus'un günlük kullanım için önerdiği en dengeli profil. Güvenlik yamalarını alırken büyük sürüm dayatmalarını ve bozuk sürücüleri engeller."
                                       FontSize="12" Foreground="#B5D1BE" TextWrapping="Wrap" LineHeight="18" Margin="0,0,0,12"/>
                            <Border Height="1" Background="#243D2D" Margin="0,0,0,10"/>
                            <TextBlock Text="• Özellik (Feature) güncellemelerini 365 gün (1 yıl) erteler" FontSize="11.5" Foreground="#DCECE1" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• Güvenlik/Kalite yamalarını 4 gün erteler (hatalı yama koruması)" FontSize="11.5" Foreground="#DCECE1" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• Windows Update üzerinden otomatik sürücü yüklemeyi kapatır" FontSize="11.5" Foreground="#DCECE1" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• Oturum açıkken zorla otomatik yeniden başlatmayı engeller" FontSize="11.5" Foreground="#DCECE1" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• Delivery Optimization (P2P bant paylaşımı) kapatılır" FontSize="11.5" Foreground="#DCECE1" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• Güncelleme servislerini açık tutar (güvenlik yamaları aksamaz)" FontSize="11.5" Foreground="#DCECE1" TextWrapping="Wrap" LineHeight="17"/>
                        </StackPanel>
                    </DockPanel>
                </Border>

                <!-- CARD 3: DISABLE ALL UPDATES -->
                <Border Name="CardDisable" Grid.Column="4" Background="#1B1414" BorderBrush="#5C2B2B" BorderThickness="1" CornerRadius="8" Padding="16">
                    <DockPanel>
                        <Button Name="WuDisableBtn" DockPanel.Dock="Bottom" Content="Tüm Güncellemeleri Kapat"
                                Style="{StaticResource CardBtnDanger}" Margin="0,14,0,0"/>
                        <StackPanel>
                            <DockPanel Margin="0,0,0,8">
                                <Border DockPanel.Dock="Right" Background="#3B1818" CornerRadius="4" Padding="7,2" VerticalAlignment="Center">
                                    <TextBlock Text="ÖNERİLMEZ" FontSize="10" FontWeight="SemiBold" Foreground="#F87171"/>
                                </Border>
                                <TextBlock Text="Tümünü Kapat" FontSize="15" FontWeight="SemiBold" Foreground="#F5F5F5" TextWrapping="Wrap"/>
                            </DockPanel>
                            <TextBlock Text="Güvenlik yamaları dahil Windows Update'i tamamen durdurur. Yalnızca izole/test sistemleri veya tam kontrol isteyen ileri düzey kullanıcılar içindir."
                                       FontSize="12" Foreground="#C9A3A3" TextWrapping="Wrap" LineHeight="18" Margin="0,0,0,12"/>
                            <Border Height="1" Background="#382222" Margin="0,0,0,10"/>
                            <TextBlock Text="• NoAutoUpdate=1 ve AUOptions=1 kayıt ilkelerini yazar" FontSize="11.5" Foreground="#E2C8C8" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• BITS, wuauserv ve UsoSvc servislerini durdurup Devre Dışı yapar" FontSize="11.5" Foreground="#E2C8C8" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• SoftwareDistribution indirme klasörünü temizler" FontSize="11.5" Foreground="#E2C8C8" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• InstallService, UpdateOrchestrator, WaaSMedic görevlerini kapatır" FontSize="11.5" Foreground="#E2C8C8" TextWrapping="Wrap" LineHeight="17" Margin="0,0,0,5"/>
                            <TextBlock Text="• İstediğinizde 'Varsayılana Sıfırla' ile geri dönebilirsiniz" FontSize="11.5" Foreground="#E2C8C8" TextWrapping="Wrap" LineHeight="17"/>
                        </StackPanel>
                    </DockPanel>
                </Border>
            </Grid>
        </ScrollViewer>

        <!-- BOTTOM UTILITY BAR -->
        <Border Grid.Row="3" Background="#141414" BorderBrush="#282828" BorderThickness="1" CornerRadius="8" Padding="12,10" Margin="0,14,0,0">
            <DockPanel LastChildFill="False">
                <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                    <Button Name="WuPauseBtn" Content="35 Gün Duraklat" Style="{StaticResource UtilBtn}" Margin="0,0,8,0"
                            ToolTip="Tüm özellik ve kalite güncellemelerini bugünden itibaren 35 günlüğüne duraklatır"/>
                    <Button Name="WuUnpauseBtn" Content="Duraklatmayı Kaldır" Style="{StaticResource UtilBtn}" Margin="0,0,8,0"
                            ToolTip="Aktif güncelleme duraklatmasını hemen sonlandırır"/>
                    <Button Name="WuResetCacheBtn" Content="Update Önbelleğini Onar" Style="{StaticResource UtilBtn}"
                            ToolTip="Takılan güncellemeler için servisleri durdurup SoftwareDistribution\Download önbelleğini temizler"/>
                </StackPanel>
                <Button Name="WuCloseBtn" DockPanel.Dock="Right" Content="Kapat" Style="{StaticResource UtilBtn}" Padding="16,6"/>
            </DockPanel>
        </Border>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $modeBadge      = $dlg.FindName("WuModeBadge")
    $modeText       = $dlg.FindName("WuModeText")
    $pauseInfoTxt   = $dlg.FindName("WuPauseInfoTxt")
    $serviceInfoTxt = $dlg.FindName("WuServiceInfoTxt")
    $defaultBtn     = $dlg.FindName("WuDefaultBtn")
    $securityBtn    = $dlg.FindName("WuSecurityBtn")
    $disableBtn     = $dlg.FindName("WuDisableBtn")
    $pauseBtn       = $dlg.FindName("WuPauseBtn")
    $unpauseBtn     = $dlg.FindName("WuUnpauseBtn")
    $resetCacheBtn  = $dlg.FindName("WuResetCacheBtn")
    $closeBtn       = $dlg.FindName("WuCloseBtn")

    $brushConv = New-Object System.Windows.Media.BrushConverter

    $wuTasks = @(
        '\Microsoft\Windows\InstallService\*',
        '\Microsoft\Windows\UpdateOrchestrator\*',
        '\Microsoft\Windows\UpdateAssistant\*',
        '\Microsoft\Windows\WaaSMedic\*',
        '\Microsoft\Windows\WindowsUpdate\*',
        '\Microsoft\WindowsUpdate\*'
    )

    function Ensure-WuRegKey([string]$Path) {
        if (-not (Test-Path $Path)) {
            New-Item -Path $Path -Force -ErrorAction SilentlyContinue | Out-Null
        }
    }

    function Get-WuRegVal([string]$Path, [string]$Name) {
        if (Test-Path $Path) {
            $p = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
            if ($null -ne $p -and $null -ne $p.$Name) { return $p.$Name }
        }
        return $null
    }

    $refreshStatus = {
        $wua  = Get-Service -Name "wuauserv" -ErrorAction SilentlyContinue
        $uso  = Get-Service -Name "UsoSvc"   -ErrorAction SilentlyContinue
        $bits = Get-Service -Name "BITS"     -ErrorAction SilentlyContinue

        $wuaStart  = if ($wua)  { "$($wua.StartType)" }  else { "?" }
        $usoStart  = if ($uso)  { "$($uso.StartType)" }  else { "?" }
        $bitsStart = if ($bits) { "$($bits.StartType)" } else { "?" }

        $noAuto   = Get-WuRegVal "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" "NoAutoUpdate"
        $defFeat  = Get-WuRegVal "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferFeatureUpdatesPeriodInDays"
        $exclDrv  = Get-WuRegVal "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "ExcludeWUDriversInQualityUpdate"
        $doMode   = Get-WuRegVal "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config" "DODownloadMode"
        $pauseExp = Get-WuRegVal "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" "PauseUpdatesExpiryTime"

        if ($wuaStart -eq "Disabled" -or $noAuto -eq 1) {
            $modeText.Text        = "Tamamen Kapalı"
            $modeText.Foreground  = $brushConv.ConvertFromString("#F87171")
            $modeBadge.Background = $brushConv.ConvertFromString("#3B1818")
        } elseif ($defFeat -ge 300 -and $exclDrv -eq 1) {
            $modeText.Text        = "Güvenlik (Önerilen)"
            $modeText.Foreground  = $brushConv.ConvertFromString("#4ADE80")
            $modeBadge.Background = $brushConv.ConvertFromString("#143521")
        } elseif ($null -eq $noAuto -and $null -eq $defFeat -and $null -eq $exclDrv) {
            $modeText.Text        = "Varsayılan (Out of Box)"
            $modeText.Foreground  = $brushConv.ConvertFromString("#60A5FA")
            $modeBadge.Background = $brushConv.ConvertFromString("#1E293B")
        } else {
            $modeText.Text        = "Özel Yapılandırma"
            $modeText.Foreground  = $brushConv.ConvertFromString("#FBBF24")
            $modeBadge.Background = $brushConv.ConvertFromString("#362A14")
        }

        if ($pauseExp) {
            try {
                $dt = [DateTime]::Parse($pauseExp).ToLocalTime()
                if ($dt -gt (Get-Date)) {
                    $pauseInfoTxt.Text = "Duraklatıldı ($($dt.ToString('dd.MM.yyyy')) tarihine kadar)"
                } else {
                    $pauseInfoTxt.Text = ""
                }
            } catch { $pauseInfoTxt.Text = "" }
        } else {
            $pauseInfoTxt.Text = ""
        }

        $p2pLabel = if ($doMode -eq 0) { "Kapalı" } else { "Açık/Varsayılan" }
        $serviceInfoTxt.Text = "wuauserv: $wuaStart  ·  UsoSvc: $usoStart  ·  BITS: $bitsStart  ·  P2P: $p2pLabel"
    }

    $setWuButtonsEnabled = {
        param([bool]$En)
        $defaultBtn.IsEnabled = $En
        $securityBtn.IsEnabled = $En
        $disableBtn.IsEnabled = $En
        $resetCacheBtn.IsEnabled = $En
    }

    # 1) DEFAULT (OUT OF BOX) — Chris Titus WinUtil Invoke-WPFUpdatesdefault
    $defaultBtn.Add_Click({
        & $setWuButtonsEnabled $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -StatusLabel $serviceInfoTxt -BusyText "Windows Update varsayılana sıfırlanıyor..." -Variables @{ WuTasks = $wuTasks } -WorkScript {
            $regCleanup = @(
                @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"; Names = @("NoAutoUpdate", "AUOptions", "NoAutoRebootWithLoggedOnUsers", "AUPowerManagement", "AlwaysAutoRebootAtScheduledTime") },
                @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"; Names = @("ExcludeWUDriversInQualityUpdate", "DeferFeatureUpdates", "DeferFeatureUpdatesPeriodInDays", "DeferQualityUpdates", "DeferQualityUpdatesPeriodInDays") },
                @{ Path = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"; Names = @("BranchReadinessLevel", "DeferFeatureUpdatesPeriodInDays", "DeferQualityUpdatesPeriodInDays", "PauseFeatureUpdatesStartTime", "PauseFeatureUpdatesEndTime", "PauseQualityUpdatesStartTime", "PauseQualityUpdatesEndTime", "PauseUpdatesStartTime", "PauseUpdatesExpiryTime") },
                @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Device Metadata"; Names = @("PreventDeviceMetadataFromNetwork") },
                @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DriverSearching"; Names = @("DontPromptForWindowsUpdate", "DontSearchWindowsUpdate", "DriverUpdateWizardWuSearchEnabled") },
                @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config"; Names = @("DODownloadMode") }
            )
            foreach ($entry in $regCleanup) {
                if (Test-Path -LiteralPath $entry.Path) {
                    foreach ($vName in $entry.Names) {
                        Remove-ItemProperty -LiteralPath $entry.Path -Name $vName -ErrorAction SilentlyContinue
                    }
                }
            }
            $expPol = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"
            if (Test-Path -LiteralPath $expPol) {
                $vis = (Get-ItemProperty -LiteralPath $expPol -Name "SettingsPageVisibility" -ErrorAction SilentlyContinue).SettingsPageVisibility
                if ($vis -eq "hide:windowsupdate") { Remove-ItemProperty -LiteralPath $expPol -Name "SettingsPageVisibility" -ErrorAction SilentlyContinue }
            }
            Set-Service -Name "BITS"     -StartupType Manual    -ErrorAction SilentlyContinue
            Set-Service -Name "wuauserv" -StartupType Manual    -ErrorAction SilentlyContinue
            Set-Service -Name "UsoSvc"   -StartupType Automatic -ErrorAction SilentlyContinue
            Start-Service -Name "UsoSvc" -ErrorAction SilentlyContinue
            foreach ($tp in $WuTasks) {
                Get-ScheduledTask -TaskPath $tp -ErrorAction SilentlyContinue | Enable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null
            }
            return "OK"
        } -OnCompleted {
            param($res, $err)
            & $setWuButtonsEnabled $true
            & $refreshStatus
            if ($err -and (-not $res)) {
                Write-DebloatLog -Level "ERROR" -Message "Windows Update varsayılan sıfırlama hatası: $err"
                [System.Windows.MessageBox]::Show("İşlem sırasında hata oluştu:`n$err", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
            } else {
                Write-DebloatLog -Level "OK" -Message "Windows Update: Varsayılan (Out of Box) ayarları geri yüklendi."
                [System.Windows.MessageBox]::Show("Windows Update fabrika çıkışı varsayılan ayarlarına döndürüldü.`n`nTüm değişikliklerin tam oturması için bilgisayarınızı yeniden başlatmanız önerilir.", "Varsayılan Mod Uygulandı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            }
        }
    })

    # 2) SECURITY (RECOMMENDED) — Chris Titus WinUtil Invoke-WPFUpdatessecurity
    $securityBtn.Add_Click({
        & $setWuButtonsEnabled $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -StatusLabel $serviceInfoTxt -BusyText "Güvenlik (Önerilen) profili uygulanıyor..." -Variables @{ WuTasks = $wuTasks } -WorkScript {
            $wuPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
            $auPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
            $uxSet = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
            $doCfg = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config"
            foreach ($k in @($wuPol, $auPol, $uxSet, $doCfg)) { if (-not (Test-Path -LiteralPath $k)) { New-Item -Path $k -Force | Out-Null } }

            Remove-ItemProperty -LiteralPath $auPol -Name "NoAutoUpdate" -ErrorAction SilentlyContinue
            Set-ItemProperty -LiteralPath $auPol -Name "AUOptions" -Type DWord -Value 4
            Set-ItemProperty -LiteralPath $auPol -Name "NoAutoRebootWithLoggedOnUsers" -Type DWord -Value 1
            Set-ItemProperty -LiteralPath $auPol -Name "AlwaysAutoRebootAtScheduledTime" -Type DWord -Value 0
            Set-ItemProperty -LiteralPath $auPol -Name "AUPowerManagement" -Type DWord -Value 0

            Set-ItemProperty -LiteralPath $wuPol -Name "ExcludeWUDriversInQualityUpdate" -Type DWord -Value 1
            Set-ItemProperty -LiteralPath $wuPol -Name "DeferFeatureUpdates" -Type DWord -Value 1
            Set-ItemProperty -LiteralPath $wuPol -Name "DeferFeatureUpdatesPeriodInDays" -Type DWord -Value 365
            Set-ItemProperty -LiteralPath $wuPol -Name "DeferQualityUpdates" -Type DWord -Value 1
            Set-ItemProperty -LiteralPath $wuPol -Name "DeferQualityUpdatesPeriodInDays" -Type DWord -Value 4

            Set-ItemProperty -LiteralPath $uxSet -Name "BranchReadinessLevel" -Type DWord -Value 20
            Set-ItemProperty -LiteralPath $uxSet -Name "DeferFeatureUpdatesPeriodInDays" -Type DWord -Value 365
            Set-ItemProperty -LiteralPath $uxSet -Name "DeferQualityUpdatesPeriodInDays" -Type DWord -Value 4
            Set-ItemProperty -LiteralPath $doCfg -Name "DODownloadMode" -Type DWord -Value 0

            Set-Service -Name "BITS"     -StartupType Manual    -ErrorAction SilentlyContinue
            Set-Service -Name "wuauserv" -StartupType Manual    -ErrorAction SilentlyContinue
            Set-Service -Name "UsoSvc"   -StartupType Automatic -ErrorAction SilentlyContinue
            Start-Service -Name "UsoSvc" -ErrorAction SilentlyContinue
            foreach ($tp in $WuTasks) {
                Get-ScheduledTask -TaskPath $tp -ErrorAction SilentlyContinue | Enable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null
            }
            return "OK"
        } -OnCompleted {
            param($res, $err)
            & $setWuButtonsEnabled $true
            & $refreshStatus
            if ($err -and (-not $res)) {
                Write-DebloatLog -Level "ERROR" -Message "Windows Update güvenlik modu hatası: $err"
                [System.Windows.MessageBox]::Show("İşlem sırasında hata oluştu:`n$err", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
            } else {
                Write-DebloatLog -Level "OK" -Message "Windows Update: Güvenlik (Önerilen) profili uygulandı (Özellik +365g, Kalite +4g, Sürücü & Zorla Restart kapalı)."
                [System.Windows.MessageBox]::Show("Güvenlik (Önerilen) profili başarıyla uygulandı!`n`n• Özellik güncellemeleri: 365 gün ertelendi`n• Güvenlik/Kalite yamaları: 4 gün ertelendi`n• Otomatik sürücü yükleme & zorla yeniden başlatma: Kapalı`n• Delivery Optimization (P2P): Kapalı", "Güvenlik Modu Uygulandı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            }
        }
    })

    # 3) DISABLE ALL UPDATES — Chris Titus WinUtil Invoke-WPFUpdatesdisable
    $disableBtn.Add_Click({
        $ans = [System.Windows.MessageBox]::Show(
            "Windows Update'i tamamen kapatmak güncelleme servislerini (BITS, wuauserv, UsoSvc) durdurur, zamanlanmış görevleri kapatır ve indirilmiş güncelleme önbelleğini temizler.`n`nVarsayılan moda dönene kadar güvenlik güncellemeleri dahil hiçbir güncelleme alınmayacaktır. Devam edilsin mi?",
            "Tüm Windows Güncellemelerini Kapat?",
            [System.Windows.MessageBoxButton]::YesNo,
            [System.Windows.MessageBoxImage]::Warning
        )
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        & $setWuButtonsEnabled $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -StatusLabel $serviceInfoTxt -BusyText "Windows Update servis ve görevleri kapatılıyor..." -Variables @{ WuTasks = $wuTasks } -WorkScript {
            $auPol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
            $doCfg = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config"
            foreach ($k in @($auPol, $doCfg)) { if (-not (Test-Path -LiteralPath $k)) { New-Item -Path $k -Force | Out-Null } }

            Set-ItemProperty -LiteralPath $auPol -Name "NoAutoUpdate" -Type DWord -Value 1
            Set-ItemProperty -LiteralPath $auPol -Name "AUOptions" -Type DWord -Value 1
            Set-ItemProperty -LiteralPath $doCfg -Name "DODownloadMode" -Type DWord -Value 0

            foreach ($svc in @("BITS", "wuauserv", "UsoSvc")) {
                Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
                Set-Service  -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
            }
            $sdPath = Join-Path $env:SystemRoot "SoftwareDistribution\Download\*"
            Remove-Item -Path $sdPath -Recurse -Force -ErrorAction SilentlyContinue
            foreach ($tp in $WuTasks) {
                Get-ScheduledTask -TaskPath $tp -ErrorAction SilentlyContinue | Disable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null
            }
            return "OK"
        } -OnCompleted {
            param($res, $err)
            & $setWuButtonsEnabled $true
            & $refreshStatus
            if ($err -and (-not $res)) {
                Write-DebloatLog -Level "ERROR" -Message "Windows Update kapatma hatası: $err"
                [System.Windows.MessageBox]::Show("İşlem sırasında hata oluştu:`n$err", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
            } else {
                Write-DebloatLog -Level "WARN" -Message "Windows Update: Tüm güncellemeler devre dışı bırakıldı (servisler ve görevler kapatıldı)."
                [System.Windows.MessageBox]::Show("Tüm Windows güncellemeleri kapatıldı ve SoftwareDistribution\Download önbelleği temizlendi.`n`nDeğişikliklerin tam olarak geçerli olması için sistemi yeniden başlatmanız önerilir.", "Güncellemeler Kapatıldı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            }
        }
    })

    # BONUS 1: 35 GÜN DURAKLAT
    $pauseBtn.Add_Click({
        try {
            $uxSet = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
            Ensure-WuRegKey $uxSet
            $nowUtc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
            $endUtc = (Get-Date).AddDays(35).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

            Set-ItemProperty -Path $uxSet -Name "PauseFeatureUpdatesStartTime" -Type String -Value $nowUtc
            Set-ItemProperty -Path $uxSet -Name "PauseFeatureUpdatesEndTime"   -Type String -Value $endUtc
            Set-ItemProperty -Path $uxSet -Name "PauseQualityUpdatesStartTime" -Type String -Value $nowUtc
            Set-ItemProperty -Path $uxSet -Name "PauseQualityUpdatesEndTime"   -Type String -Value $endUtc
            Set-ItemProperty -Path $uxSet -Name "PauseUpdatesStartTime"        -Type String -Value $nowUtc
            Set-ItemProperty -Path $uxSet -Name "PauseUpdatesExpiryTime"       -Type String -Value $endUtc

            Write-DebloatLog -Level "OK" -Message "Windows Update 35 günlüğüne duraklatıldı (Bitiş: $((Get-Date).AddDays(35).ToString('dd.MM.yyyy')))."
            & $refreshStatus
        } catch {
            Write-DebloatLog -Level "ERROR" -Message "Güncelleme duraklatma hatası: $($_.Exception.Message)"
        }
    })

    # BONUS 2: DURAKLATMAYI KALDIR
    $unpauseBtn.Add_Click({
        $uxSet = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
        foreach ($n in @("PauseFeatureUpdatesStartTime", "PauseFeatureUpdatesEndTime", "PauseQualityUpdatesStartTime", "PauseQualityUpdatesEndTime", "PauseUpdatesStartTime", "PauseUpdatesExpiryTime")) {
            Remove-ItemProperty -Path $uxSet -Name $n -ErrorAction SilentlyContinue
        }
        Write-DebloatLog -Level "OK" -Message "Windows Update duraklatması kaldırıldı."
        & $refreshStatus
    })

    # BONUS 3: UPDATE ÖNBELLEĞİNİ ONAR
    $resetCacheBtn.Add_Click({
        & $setWuButtonsEnabled $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -StatusLabel $serviceInfoTxt -BusyText "Update indirme önbelleği onarılıyor..." -WorkScript {
            foreach ($s in @("wuauserv", "BITS", "CryptSvc")) {
                Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
            }
            $dlDir = Join-Path $env:SystemRoot "SoftwareDistribution\Download\*"
            Remove-Item -Path $dlDir -Recurse -Force -ErrorAction SilentlyContinue
            foreach ($s in @("CryptSvc", "BITS", "wuauserv")) {
                $svcObj = Get-Service -Name $s -ErrorAction SilentlyContinue
                if ($svcObj -and $svcObj.StartType -ne "Disabled") {
                    Start-Service -Name $s -ErrorAction SilentlyContinue
                }
            }
            return "OK"
        } -OnCompleted {
            param($res, $err)
            & $setWuButtonsEnabled $true
            & $refreshStatus
            if ($err -and (-not $res)) {
                Write-DebloatLog -Level "ERROR" -Message "Update önbellek onarım hatası: $err"
            } else {
                Write-DebloatLog -Level "OK" -Message "Windows Update indirme önbelleği temizlendi ve servisler yenilendi."
                [System.Windows.MessageBox]::Show("Windows Update indirme önbelleği (SoftwareDistribution\Download) temizlendi.", "Onarım Tamamlandı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            }
        }
    })

    $closeBtn.Add_Click({ $dlg.Close() })

    $dlg.Add_ContentRendered({ & $refreshStatus })
    [void]$dlg.ShowDialog()
}
