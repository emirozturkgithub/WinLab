function Invoke-WPFSmartWizard {
    # Donanımı bir kez algıla (ana pencere önbelleğini kullan veya oluştur)
    if (-not $sync.HardwareCache) {
        $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
        $gpuText = ($gpus -join " ").ToUpper()
        $sync.HardwareCache = @{
            HasNvidia = ($gpuText -match "NVIDIA|GEFORCE|RTX|GTX")
            HasAmd    = ($gpuText -match "AMD|RADEON")
            HasIntel  = ($gpuText -match "INTEL")
            IsLaptop  = ($null -ne (Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1))
        }
    }
    $hw = $sync.HardwareCache
    $gpuLabel = @(if ($hw.HasNvidia) { "NVIDIA" }; if ($hw.HasAmd) { "AMD" }; if ($hw.HasIntel) { "Intel" }) -join "+"
    if (-not $gpuLabel) { $gpuLabel = "Genel GPU" }
    $devLabel = if ($hw.IsLaptop) { "Laptop (Pil Korumalı)" } else { "Masaüstü PC" }

    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Akıllı Kurulum Sihirbazı"
        Width="820" Height="680" MinWidth="720" MinHeight="580"
        WindowStartupLocation="CenterOwner" Background="#1A1A1A" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
        <Style x:Key="WizRadio" TargetType="RadioButton">
            <Setter Property="Foreground" Value="#E2E2E2"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Margin" Value="0,0,10,0"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="RadioButton">
                        <Border x:Name="Bd" Background="#222222" BorderBrush="#363636" BorderThickness="1"
                                CornerRadius="5" Padding="11,5">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#2D2D2D"/>
                            </Trigger>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#143242"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#60CDFF"/>
                                <Setter Property="Foreground" Value="#60CDFF"/>
                                <Setter Property="FontWeight" Value="SemiBold"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="WizPrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#60CDFF"/>
            <Setter Property="Foreground" Value="#0A0A0A"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Padding" Value="15,8"/>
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
                                <Setter TargetName="Bd" Property="Background" Value="#7AD6FF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="WizGreenBtn" TargetType="Button">
            <Setter Property="Background" Value="#4ADE80"/>
            <Setter Property="Foreground" Value="#0A0A0A"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Padding" Value="15,8"/>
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
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="WizSecBtn" TargetType="Button">
            <Setter Property="Background" Value="#282828"/>
            <Setter Property="Foreground" Value="#E5E5E5"/>
            <Setter Property="BorderBrush" Value="#3A3A3A"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Padding" Value="14,8"/>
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
                                <Setter TargetName="Bd" Property="Background" Value="#343434"/>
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
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- HEADER -->
        <DockPanel Grid.Row="0" Margin="0,0,0,14">
            <Border DockPanel.Dock="Right" Background="#142630" BorderBrush="#264E63" BorderThickness="1" CornerRadius="6" Padding="10,5" VerticalAlignment="Top">
                <TextBlock Name="WizHardwareBadge" Text="Donanım okunuyor..." FontSize="11.5" Foreground="#60CDFF" FontWeight="Medium"/>
            </Border>
            <StackPanel Margin="0,0,14,0">
                <TextBlock Text="Akıllı Kurulum Sihirbazı" FontSize="20" FontWeight="SemiBold" Foreground="#FFFFFF"/>
                <TextBlock Text="Bilgisayarınızı nasıl kullandığınızı birkaç hızlı soruda belirtin; kullandığınız özellikleri koruyup size en uygun ayarları otomatik seçelim."
                           FontSize="12.5" Foreground="#9A9A9A" TextWrapping="Wrap" LineHeight="18" Margin="0,4,0,0"/>
            </StackPanel>
        </DockPanel>

        <!-- QUESTIONS LIST -->
        <Border Grid.Row="1" Background="#141414" BorderBrush="#2A2A2A" BorderThickness="1" CornerRadius="8">
            <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="14">
                <StackPanel>
                    <!-- Q1: TEMİZLİK YOĞUNLUĞU -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QLevelSafe" GroupName="GLevel" Content="Hafif" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QLevelBalanced" GroupName="GLevel" Content="Dengeli (Önerilen)" IsChecked="True" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QLevelMax" GroupName="GLevel" Content="Agresif" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="1. Ne kadar derin bir temizlik istiyorsunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Hafif: Sadece risksiz temel temizlik · Dengeli: Günlük en iyi denge · Agresif: Derin servis &amp; sistem temizliği" FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q2: OYUN -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QGamingYes" GroupName="GGaming" Content="Evet" IsChecked="True" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QGamingNo" GroupName="GGaming" Content="Hayır" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="2. Bilgisayarda oyun oynuyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Evet derseniz ekran kartınıza özel GPU, düşük gecikme, ses ve ağ performans ayarları eklenir." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q3: XBOX -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QXboxYes" GroupName="GXbox" Content="Evet (Koru)" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QXboxNo" GroupName="GXbox" Content="Hayır (Temizle)" IsChecked="True" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="3. Xbox uygulaması, Game Pass veya Game Bar kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Evet derseniz Xbox servisleri, oturum açma ve Game Bar kesinlikle korunur." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q4: MICROSOFT STORE -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QStoreYes" GroupName="GStore" Content="Evet (Koru)" IsChecked="True" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QStoreNo" GroupName="GStore" Content="Hayır (Kısıtla)" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="4. Microsoft Store (Mağaza) kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Evet derseniz Store uygulama güncellemeleri ve indirme bileşenlerine dokunulmaz." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q5: EDGE -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QEdgeYes" GroupName="GEdge" Content="Evet (Koru)" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QEdgeNo" GroupName="GEdge" Content="Hayır (Temizle)" IsChecked="True" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="5. Microsoft Edge tarayıcısını kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Evet derseniz Edge silinmez, sadece telemetri ve yan çubuk reklamları temizlenir." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q6: ONEDRIVE -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QOneDriveYes" GroupName="GOneDrive" Content="Evet (Koru)" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QOneDriveNo" GroupName="GOneDrive" Content="Hayır (Kaldır)" IsChecked="True" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="6. OneDrive bulut dosya yedeklemesi kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Hayır derseniz OneDrive arka plan yükü ve Dosya Gezgini bulut reklamları kaldırılır." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q7: YAZICI -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QPrintYes" GroupName="GPrint" Content="Evet (Koru)" IsChecked="True" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QPrintNo" GroupName="GPrint" Content="Hayır (Kapat)" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="7. Yazıcı, tarayıcı veya PDF'e Yazdır kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Hayır derseniz Yazdırma Biriktiricisi (Spooler), Faks ve XPS servisleri kapatılır." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q8: BLUETOOTH -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QBtYes" GroupName="GBt" Content="Evet (Koru)" IsChecked="True" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QBtNo" GroupName="GBt" Content="Hayır (Kapat)" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="8. Bluetooth cihaz (kulaklık, mouse, gamepad vb.) kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Evet derseniz tüm Bluetooth sürücü ve arka plan servisleri korunur." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q9: WINDOWS ARAMA -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QSearchYes" GroupName="GSearch" Content="Evet (Koru)" IsChecked="True" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QSearchNo" GroupName="GSearch" Content="Hayır (Kapat)" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="9. Windows dosya aramasını (Başlat / Gezgin arama) sık kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Evet derseniz yerel arama dizini (WSearch) korunur, sadece Bing web reklamları kapatılır." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q10: BİYOMETRİ / WINDOWS HELLO -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QBioYes" GroupName="GBio" Content="Evet (Koru)" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QBioNo" GroupName="GBio" Content="Hayır (Kapat)" IsChecked="True" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="10. Parmak izi veya yüz tanıma (Windows Hello) kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Hayır derseniz biyometri ve sensör arka plan servisleri kapatılır." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q11: AI & WIDGETS -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QAiYes" GroupName="GAi" Content="Evet (Koru)" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QAiNo" GroupName="GAi" Content="Hayır (Kapat)" IsChecked="True" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="11. Windows Copilot, Recall, Paint/Not Defteri AI veya Widgets kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Hayır derseniz tüm Windows yapay zeka bileşenleri ve haber/hava akışı kapatılır." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q12: PHONE LINK / RDP / HYPER-V -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11" Margin="0,0,0,8">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QExtraYes" GroupName="GExtra" Content="Evet (Koru)" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QExtraNo" GroupName="GExtra" Content="Hayır (Temizle)" IsChecked="True" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="12. Telefon Bağlantısı (Phone Link), Uzak Masaüstü veya Hyper-V kullanıyor musunuz?" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Hayır derseniz Phone Link, CrossDevice, RDP ve Hyper-V arka plan yükü temizlenir." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Q13: ARAYÜZ SADELEŞTİRME -->
                    <Border Background="#1B1B1B" BorderBrush="#2B2B2B" BorderThickness="1" CornerRadius="7" Padding="14,11">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <RadioButton Name="QUiYes" GroupName="GUi" Content="Evet" IsChecked="True" Style="{StaticResource WizRadio}"/>
                                <RadioButton Name="QUiNo" GroupName="GUi" Content="Hayır" Style="{StaticResource WizRadio}" Margin="0"/>
                            </StackPanel>
                            <StackPanel Margin="0,0,12,0">
                                <TextBlock Text="13. Arayüzü de sadeleştirelim mi? (Klasik sağ tık, reklam/öneri temizliği)" FontSize="13" FontWeight="SemiBold" Foreground="#F3F3F3" TextWrapping="Wrap"/>
                                <TextBlock Text="Kişisel tema veya görev çubuğu hizalama tercihlerinize dokunmadan yalnızca reklam ve kalabalıkları temizler." FontSize="11.5" Foreground="#8C8C8C" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>
                </StackPanel>
            </ScrollViewer>
        </Border>

        <!-- FOOTER -->
        <DockPanel Grid.Row="2" Margin="0,14,0,0">
            <StackPanel DockPanel.Dock="Left" VerticalAlignment="Center">
                <TextBlock Name="WizMatchCountTxt" Text="Hesaplanıyor..." FontSize="13.5" FontWeight="SemiBold" Foreground="#60CDFF"/>
                <TextBlock Text="Seçilen ayarları uygulamadan önce listeden tek tek inceleyebilirsiniz." FontSize="11" Foreground="#858585" Margin="0,2,0,0"/>
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                <Button Name="WizCancelBtn" Content="İptal" Style="{StaticResource WizSecBtn}" Margin="0,0,8,0"/>
                <Button Name="WizSelectOnlyBtn" Content="Ayarları Seç ve İncele" Style="{StaticResource WizPrimaryBtn}" Margin="0,0,8,0"/>
                <Button Name="WizApplyNowBtn" Content="Seç ve Hemen Uygula" Style="{StaticResource WizGreenBtn}"/>
            </StackPanel>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $hwBadge       = $dlg.FindName("WizHardwareBadge")
    $matchCountTxt = $dlg.FindName("WizMatchCountTxt")
    $cancelBtn     = $dlg.FindName("WizCancelBtn")
    $selectOnlyBtn = $dlg.FindName("WizSelectOnlyBtn")
    $applyNowBtn   = $dlg.FindName("WizApplyNowBtn")

    $qLevelSafe     = $dlg.FindName("QLevelSafe")
    $qLevelBalanced = $dlg.FindName("QLevelBalanced")
    $qLevelMax      = $dlg.FindName("QLevelMax")
    $qGamingYes     = $dlg.FindName("QGamingYes")
    $qXboxYes       = $dlg.FindName("QXboxYes")
    $qStoreYes      = $dlg.FindName("QStoreYes")
    $qEdgeYes       = $dlg.FindName("QEdgeYes")
    $qOneDriveYes   = $dlg.FindName("QOneDriveYes")
    $qPrintYes      = $dlg.FindName("QPrintYes")
    $qBtYes         = $dlg.FindName("QBtYes")
    $qSearchYes     = $dlg.FindName("QSearchYes")
    $qBioYes        = $dlg.FindName("QBioYes")
    $qBioNo         = $dlg.FindName("QBioNo")
    $qAiYes         = $dlg.FindName("QAiYes")
    $qExtraYes      = $dlg.FindName("QExtraYes")
    $qUiYes         = $dlg.FindName("QUiYes")

    $hwBadge.Text = "Algılanan: $gpuLabel · $devLabel"
    if ($hw.IsLaptop) {
        $qBioYes.IsChecked = $true
    } else {
        $qBioNo.IsChecked = $true
    }

    $computeMatchedIds = {
        $maxTierOrd = if ($qLevelSafe.IsChecked) { 1 } elseif ($qLevelBalanced.IsChecked) { 2 } else { 3 }
        $isAggr     = [bool]$qLevelMax.IsChecked
        $isGaming   = [bool]$qGamingYes.IsChecked
        $keepXbox   = [bool]$qXboxYes.IsChecked
        $keepStore  = [bool]$qStoreYes.IsChecked
        $keepEdge   = [bool]$qEdgeYes.IsChecked
        $keepOD     = [bool]$qOneDriveYes.IsChecked
        $keepPrint  = [bool]$qPrintYes.IsChecked
        $keepBt     = [bool]$qBtYes.IsChecked
        $keepSearch = [bool]$qSearchYes.IsChecked
        $keepBio    = [bool]$qBioYes.IsChecked
        $keepAi     = [bool]$qAiYes.IsChecked
        $keepExtra  = [bool]$qExtraYes.IsChecked
        $cleanUi    = [bool]$qUiYes.IsChecked

        $selectedIds = New-Object System.Collections.Generic.HashSet[string]
        $wizTierOrder = if ($sync.TierOrder) { $sync.TierOrder } else { @{ "Low" = 1; "Medium" = 2; "High" = 3; "Ultra" = 4; "Özel" = 99 } }

        foreach ($tw in $sync.configs.tweaks) {
            $id  = $tw.id
            $tab = $tw.tab
            $tOrd = if ($wizTierOrder.ContainsKey($tw.tier)) { $wizTierOrder[$tw.tier] } else { 99 }

            # Kişisel 'Özel' tercihler sihirbaz tarafından otomatik seçilmez
            if ($tOrd -eq 99) { continue }

            # 1) Temel dahil etme: seçilen yoğunluk seviyesine kadar
            $pick = ($tOrd -le $maxTierOrd)

            # Oyun oynuyorsa GPU + Oyun & Ses + Güç & İşlemci + Performans için High seviyesine kadar aç (Hafif modda max Medium)
            $gameCap = if ($maxTierOrd -eq 1) { 2 } else { 3 }
            if ($isGaming -and ($tab -in @("GPU", "Oyun & Ses", "Güç & İşlemci", "Performans")) -and $tOrd -le $gameCap) {
                $pick = $true
            }
            # Oyun oynamıyorsa GPU ve Oyun & Ses kategorilerindeki ağır oyun ayarlarını atla
            if ((-not $isGaming) -and ($tab -in @("GPU", "Oyun & Ses"))) {
                $pick = $false
            }

            # Arayüz sadeleştirme istenmiyorsa Arayüz sekmesini atla
            if ((-not $cleanUi) -and $tab -eq "Arayüz") {
                $pick = $false
            }

            # Kullanıcının "Hayır (Temizle/Kapat)" dediği modülleri dahil et (Hafif modda Ultra/High zorlamaz)
            if ($maxTierOrd -ge 2) {
                if ((-not $keepXbox)   -and ($id -match 'xbox|gamebar|game-dvr|gamedvr'))          { if ($tOrd -le 3) { $pick = $true } }
                if ((-not $keepOD)     -and ($id -match 'onedrive'))                               { if ($tOrd -le $maxTierOrd -or $isAggr) { $pick = $true } }
                if ((-not $keepPrint)  -and ($id -match 'print-spooler|print-fax|print-workflow|print-pdf|workfolders-xps-fax')) { if ($tOrd -le $maxTierOrd -or $isAggr) { $pick = $true } }
                if ((-not $keepBt)     -and ($id -match 'bluetooth'))                              { if ($tOrd -le $maxTierOrd -or $isAggr) { $pick = $true } }
                if ((-not $keepSearch) -and ($id -match 'wsearch'))                                { if ($isAggr) { $pick = $true } }
                if ((-not $keepBio)    -and ($id -match 'biometric'))                              { if ($isAggr) { $pick = $true } }
                if ((-not $keepAi)     -and ($id -match 'copilot|recall|click-to-do|studio-effects|semantic-search|paint-notepad-ai|widgets')) { $pick = $true }
                if ((-not $keepExtra)  -and ($id -match 'phone-link|yourphone|cross-?device|hyperv|remote-desktop|rdp')) { if ($tOrd -le 3) { $pick = $true } }
                if ((-not $keepEdge)   -and $isAggr -and ($id -eq 'app-edge-full-uninstall' -or $id -eq 'debloat-edge-update-services-kill')) { $pick = $true }
            }

            # --- KESİN KORUMA KURALLARI (Kullanıcının "Evet (Koru)" dediklerine ASLA dokunma) ---
            if ($keepXbox   -and ($id -match 'xbox|gamebar|game-dvr|gamedvr'))                                    { $pick = $false }
            if ($keepStore  -and ($id -match 'store|msstore|smartscreen-store|smartscreen-app-store'))            { $pick = $false }
            if ($keepEdge   -and ($id -match 'edge-full-uninstall|edge-update-services|edge-pdf-hijack'))         { $pick = $false }
            if ($keepOD     -and ($id -match 'onedrive'))                                                         { $pick = $false }
            if ($keepPrint  -and ($id -match 'print|spooler|fax|xps'))                                            { $pick = $false }
            if ($keepBt     -and ($id -match 'bluetooth'))                                                        { $pick = $false }
            if ($keepSearch -and ($id -match 'wsearch'))                                                          { $pick = $false }
            if ($keepBio    -and ($id -match 'biometric|hello'))                                                  { $pick = $false }
            if ($keepAi     -and ($id -match 'copilot|recall|click-to-do|studio-effects|semantic-search|paint-notepad-ai|widgets')) { $pick = $false }
            if ($keepExtra  -and ($id -match 'phone-link|yourphone|cross-?device|hyperv|remote-desktop|rdp'))      { $pick = $false }

            # SmartScreen tamamen kapatma gibi Ultra güvenlik risklerini sihirbaz otomatik seçmesin
            if ($id -match 'smartscreen-off-ultra|smartscreen-app-reputation-off|vbs-hvci|spectre') { $pick = $false }

            # Donanım korumaları: yanlış marka GPU ayarlarını ve Laptop pil tüketen kilitleri ele
            if ($pick -and $tab -eq "GPU") {
                if ($id -match 'nvidia' -and (-not $hw.HasNvidia)) { $pick = $false }
                if ($id -match 'amd'    -and (-not $hw.HasAmd))    { $pick = $false }
                if ($id -match 'intel'  -and (-not $hw.HasIntel))  { $pick = $false }
            }
            if ($pick -and $hw.IsLaptop -and ($id -match 'idle-disable|cstates|min-cpu-100|min-state-100|ultimate-power|core-parking|epp-zero|idle-demote|boost-aggressive|pcie-aspm|pci-express-link-state|wifi-max|hiber')) {
                $pick = $false
            }

            if ($pick) { [void]$selectedIds.Add($id) }
        }

        return $selectedIds
    }

    $updatePreview = {
        $ids = & $computeMatchedIds
        $matchCountTxt.Text = "Sana özel seçilecek ayar: $($ids.Count) / $($sync.TweakCheckboxes.Count)"
    }

    # Tüm RadioButton değişimlerinde canlı önizlemeyi güncelle
    $allRadios = @(
        "QLevelSafe","QLevelBalanced","QLevelMax",
        "QGamingYes","QGamingNo","QXboxYes","QXboxNo","QStoreYes","QStoreNo",
        "QEdgeYes","QEdgeNo","QOneDriveYes","QOneDriveNo","QPrintYes","QPrintNo",
        "QBtYes","QBtNo","QSearchYes","QSearchNo","QBioYes","QBioNo",
        "QAiYes","QAiNo","QExtraYes","QExtraNo","QUiYes","QUiNo"
    )
    foreach ($rName in $allRadios) {
        $rb = $dlg.FindName($rName)
        if ($rb) { $rb.Add_Checked($updatePreview) }
    }

    $applySelectionToMain = {
        $ids = & $computeMatchedIds
        $sync.SuppressCountUpdate = $true
        try {
            foreach ($k in $sync.TweakCheckboxes.Keys) {
                $sync.TweakCheckboxes[$k].IsChecked = $ids.Contains($k)
            }
        } finally {
            $sync.SuppressCountUpdate = $false
        }
        Set-ActivePresetVisual ""
        Update-SelectedCount
        Set-ActiveFilterVisual "Selected"
        Write-DebloatLog -Level "OK" -Message "Akıllı Kurulum Sihirbazı tamamlandı -> $($ids.Count) kişiselleştirilmiş ayar seçildi ($gpuLabel · $devLabel)."
        return $ids.Count
    }

    $selectOnlyBtn.Add_Click({
        $cnt = & $applySelectionToMain
        $dlg.Close()
        [System.Windows.MessageBox]::Show(
            "Yanıtlarınıza göre $cnt ayar otomatik seçildi ve yalnızca seçilenleri görmeniz için liste filtrelendi.`n`nİnceledikten sonra sağ alttaki 'Seçilenleri Uygula' butonuna basabilirsiniz.",
            "Sana Özel Ayarlar Hazır",
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Information
        ) | Out-Null
    })

    $applyNowBtn.Add_Click({
        $cnt = & $applySelectionToMain
        $dlg.Close()
        if ($cnt -gt 0) {
            Invoke-WPFApplyTweaks
        }
    })

    $cancelBtn.Add_Click({ $dlg.Close() })

    & $updatePreview
    [void]$dlg.ShowDialog()
}
