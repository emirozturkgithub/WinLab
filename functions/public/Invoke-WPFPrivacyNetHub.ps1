function Invoke-WPFPrivacyNetHub {
    param(
        [int]$InitialTab = 0
    )

    $pal = $sync.ThemePal
    if (-not $pal) {
        $pal = @{ WinBg = "#1C1C1C"; SideBg = "#141414"; Border = "#2A2A2A"; RowBg = "#242424"; RowHover = "#2B2B2B"; RowBd = "#323232"; Text = "#F3F3F3"; Sub = "#9A9A9A"; LogFg = "#CFCFCF" }
    }
    $isLight  = ($sync.CurrentTheme -eq "Light")
    $isAmoled = ($sync.CurrentTheme -eq "AMOLED")

    $t = @{
        WinBg       = $pal.WinBg
        SurfaceBg   = $pal.SideBg
        CardBg      = $pal.RowBg
        CardBd      = $pal.RowBd
        Border      = $pal.Border
        Text        = $pal.Text
        Sub         = $pal.Sub
        LogFg       = $pal.LogFg
        InputBg     = if ($isLight) { "#FFFFFF" } elseif ($isAmoled) { "#050505" } else { "#0E0E0E" }
        InputBd     = if ($isLight) { "#CBD5E1" } else { "#353535" }
        TabBg       = if ($isLight) { "#E2E8F0" } elseif ($isAmoled) { "#0C0C0C" } else { "#1D1D1D" }
        BtnBg       = if ($isLight) { "#E5E7EB" } elseif ($isAmoled) { "#141414" } else { "#272727" }
        BtnHover    = if ($isLight) { "#D1D5DB" } else { "#343434" }
        BtnBd       = if ($isLight) { "#CBD5E1" } else { "#3A3A3A" }
        ComboPopBg  = if ($isLight) { "#FFFFFF" } elseif ($isAmoled) { "#0A0A0A" } else { "#1C1C1C" }
        ComboHover  = if ($isLight) { "#F3E8FF" } else { "#2A1F38" }
        Accent      = if ($isLight) { "#7E22CE" } else { "#C084FC" }
        AccentHover = if ($isLight) { "#6B21A8" } else { "#D8B4FE" }
        AccentFg    = if ($isLight) { "#FFFFFF" } else { "#0A0A0A" }
        OkBg        = if ($isLight) { "#DCFCE7" } else { "#122B1E" }
        OkBd        = if ($isLight) { "#86EFAC" } else { "#1E5238" }
        OkFg        = if ($isLight) { "#15803D" } else { "#4ADE80" }
        WarnBg      = if ($isLight) { "#FEF3C7" } else { "#2B2110" }
        WarnBd      = if ($isLight) { "#FCD34D" } else { "#594218" }
        WarnFg      = if ($isLight) { "#B45309" } else { "#FBBF24" }
        ErrBg       = if ($isLight) { "#FEE2E2" } else { "#2E1414" }
        ErrBd       = if ($isLight) { "#FCA5A5" } else { "#5C2424" }
        ErrFg       = if ($isLight) { "#B91C1C" } else { "#F87171" }
        InfoBg      = if ($isLight) { "#E0F2FE" } else { "#132430" }
        InfoBd      = if ($isLight) { "#7DD3FC" } else { "#22485E" }
        InfoFg      = if ($isLight) { "#0369A1" } else { "#38BDF8" }
    }

    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Gizlilik, Adli Denetim &amp; Ağ Güvenlik Merkezi"
        Width="1080" Height="740" MinWidth="900" MinHeight="620"
        WindowStartupLocation="CenterOwner" Background="$($t.WinBg)" Foreground="$($t.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
        <Style x:Key="SecPrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="$($t.Accent)"/>
            <Setter Property="Foreground" Value="$($t.AccentFg)"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Padding" Value="13,7"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="$($t.AccentHover)"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="SecBtn" TargetType="Button">
            <Setter Property="Background" Value="$($t.BtnBg)"/>
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="BorderBrush" Value="$($t.BtnBd)"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="11.5"/>
            <Setter Property="Padding" Value="11,6"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="$($t.BtnHover)"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="SecDangerBtn" TargetType="Button" BasedOn="{StaticResource SecBtn}">
            <Setter Property="Background" Value="$($t.ErrBg)"/>
            <Setter Property="Foreground" Value="$($t.ErrFg)"/>
            <Setter Property="BorderBrush" Value="$($t.ErrBd)"/>
        </Style>

        <Style TargetType="TextBox">
            <Setter Property="Background" Value="$($t.InputBg)"/>
            <Setter Property="Foreground" Value="$($t.LogFg)"/>
            <Setter Property="BorderBrush" Value="$($t.InputBd)"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="CaretBrush" Value="$($t.Accent)"/>
            <Setter Property="Padding" Value="8,5"/>
            <Setter Property="FontSize" Value="12"/>
        </Style>

        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>

        <Style TargetType="ComboBoxItem">
            <Setter Property="Background" Value="$($t.ComboPopBg)"/>
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="Padding" Value="8,6"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBoxItem">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="Bd" Property="Background" Value="$($t.ComboHover)"/></Trigger>
                            <Trigger Property="IsSelected" Value="True"><Setter TargetName="Bd" Property="Background" Value="$($t.ComboHover)"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="ComboBox">
            <Setter Property="Background" Value="$($t.InputBg)"/>
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="BorderBrush" Value="$($t.InputBd)"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="8,5"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBox">
                        <Grid>
                            <ToggleButton x:Name="ToggleButton" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}"
                                          Focusable="False" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}" ClickMode="Press">
                                <ToggleButton.Template>
                                    <ControlTemplate TargetType="ToggleButton">
                                        <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5">
                                            <Grid>
                                                <Grid.ColumnDefinitions>
                                                    <ColumnDefinition Width="*"/>
                                                    <ColumnDefinition Width="24"/>
                                                </Grid.ColumnDefinitions>
                                                <TextBlock Grid.Column="1" Text="▾" Foreground="$($t.Sub)" HorizontalAlignment="Center" VerticalAlignment="Center" FontSize="11"/>
                                            </Grid>
                                        </Border>
                                    </ControlTemplate>
                                </ToggleButton.Template>
                            </ToggleButton>
                            <ContentPresenter x:Name="ContentSite" IsHitTestVisible="False" Content="{TemplateBinding SelectionBoxItem}"
                                              ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" Margin="9,4,26,4" VerticalAlignment="Center" HorizontalAlignment="Left"/>
                            <Popup x:Name="Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Fade">
                                <Grid MinWidth="{TemplateBinding ActualWidth}" MaxHeight="{TemplateBinding MaxDropDownHeight}">
                                    <Border Background="$($t.ComboPopBg)" BorderBrush="$($t.InputBd)" BorderThickness="1" CornerRadius="5">
                                        <ScrollViewer Margin="2" SnapsToDevicePixels="True">
                                            <StackPanel IsItemsHost="True"/>
                                        </ScrollViewer>
                                    </Border>
                                </Grid>
                            </Popup>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="TabControl">
            <Setter Property="Background" Value="$($t.SurfaceBg)"/>
            <Setter Property="BorderBrush" Value="$($t.Border)"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="TabStripPlacement" Value="Left"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabControl">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="198"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>
                            <Border Grid.Column="0" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1,1,0,1" CornerRadius="8,0,0,8" Padding="6">
                                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                                    <StackPanel IsItemsHost="True"/>
                                </ScrollViewer>
                            </Border>
                            <Border Grid.Column="1" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="0,8,8,0" Padding="14">
                                <ContentPresenter ContentSource="SelectedContent"/>
                            </Border>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="TabItem">
            <Setter Property="Foreground" Value="$($t.Sub)"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="Medium"/>
            <Setter Property="Padding" Value="10,7"/>
            <Setter Property="Margin" Value="0,0,0,2"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border x:Name="TabBd" Background="{TemplateBinding Background}" BorderBrush="Transparent" BorderThickness="1" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter ContentSource="Header" HorizontalAlignment="Left" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="TabBd" Property="Background" Value="$($t.CardBg)"/>
                                <Setter TargetName="TabBd" Property="BorderBrush" Value="$($t.Accent)"/>
                                <Setter Property="Foreground" Value="$($t.Accent)"/>
                                <Setter Property="FontWeight" Value="SemiBold"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="TabBd" Property="Background" Value="$($t.TabBg)"/>
                                <Setter Property="Foreground" Value="$($t.Text)"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="ListBoxItem">
            <Setter Property="Background" Value="$($t.CardBg)"/>
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="Padding" Value="8,6"/>
            <Setter Property="Margin" Value="0,0,0,4"/>
            <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ListBoxItem">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Bd" Property="BorderBrush" Value="$($t.Accent)"/>
                                <Setter TargetName="Bd" Property="Background" Value="$($t.ComboHover)"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" Margin="0,0,0,10">
            <TextBlock Text="Gizlilik, Adli Denetim &amp; Ağ Güvenlik Merkezi" FontSize="19" FontWeight="SemiBold" Foreground="$($t.Accent)"/>
            <TextBlock Text="Gizlilik skoru, Uygulama izinleri, İmzasız .exe &amp; SHA-256/VT, Firewall, DoH, Ağ profilleri, Hosts kalkanı, Tarayıcılar, USBSTOR, Event 4625, Derin Kalıcılık, Port/SMB, Wi-Fi Kanal &amp; MTR."
                       FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,2,0,0"/>
        </StackPanel>

        <TabControl Name="PrivTabControl" Grid.Row="1">
            <!-- TAB 0: GİZLİLİK SKORU -->
            <TabItem Header="Gizlilik Skoru">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10">
                        <TextBlock Name="PrivScoreBadge" DockPanel.Dock="Right" Text="Skor: -- / 100" FontSize="15" FontWeight="Bold" Foreground="$($t.Accent)" VerticalAlignment="Center" Margin="12,0,0,0"/>
                        <WrapPanel>
                            <Button Name="PrivAuditBtn" Content="Yenile" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,6,4"/>
                            <Button Name="PrivSelectAllBtn" Content="Tümünü Seç" Style="{StaticResource SecBtn}" Margin="0,0,6,4"/>
                            <Button Name="PrivClearSelBtn" Content="Seçimi Temizle" Style="{StaticResource SecBtn}" Margin="0,0,6,4"/>
                            <Button Name="PrivFixAllBtn" Content="Seçilenleri Kapat" Style="{StaticResource SecBtn}" Foreground="$($t.OkFg)" Margin="0,0,6,4"/>
                            <Button Name="PrivUndoAllBtn" Content="Seçilenleri Geri Al" Style="{StaticResource SecBtn}" Foreground="$($t.WarnFg)" Margin="0,0,0,4"/>
                        </WrapPanel>
                    </DockPanel>
                    <Border Grid.Row="1" Background="$($t.InputBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10">
                        <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                            <StackPanel Name="PrivItemsPanel"/>
                        </ScrollViewer>
                    </Border>
                </Grid>
            </TabItem>

            <!-- TAB 1: UYGULAMA İZİN MERKEZİ & KAMERA/MİKROFON GEÇMİŞİ (FAZ 4 #4) -->
            <TabItem Header="Uygulama İzinleri">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                    <!-- ÜST: İZİN YÖNETİM KARTI -->
                    <Border Grid.Row="0" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,0,0,10">
                        <StackPanel>
                            <DockPanel Margin="0,0,0,8" LastChildFill="False">
                                <TextBlock DockPanel.Dock="Left" Text="Uygulama İzin Merkezi (Konum, Bildirim, Arka Plan, Kamera, Mikrofon)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Text)" VerticalAlignment="Center"/>
                                <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                    <Button Name="PermRefreshBtn" Content="Yenile" Style="{StaticResource SecBtn}" Margin="0,0,6,0"/>
                                    <Button Name="PermDisableBtn" Content="Seçilen İzinleri Kapat" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,6,0"/>
                                    <Button Name="PermRestoreBtn" Content="Varsayılana Döndür" Style="{StaticResource SecBtn}"/>
                                </StackPanel>
                            </DockPanel>
                            <StackPanel Name="AppPermsPanel"/>
                        </StackPanel>
                    </Border>

                    <!-- ORTA: KAMERA/MİKROFON GEÇMİŞİ -->
                    <StackPanel Grid.Row="1" Orientation="Horizontal" Margin="0,0,0,8">
                        <Button Name="CamMicScanBtn" Content="Kamera, Mikrofon &amp; Konum Erişim Geçmişini Oku" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,8,0"/>
                        <Button Name="OpenPrivSettingsBtn" Content="Windows Gizlilik İzinlerini Aç" Style="{StaticResource SecBtn}"/>
                    </StackPanel>
                    <TextBox Name="CamMicBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                             Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 2: İMZASIZ .EXE & SHA-256 / VIRUSTOTAL (FAZ 4 #5) -->
            <TabItem Header="İmzasız &amp; SHA-256">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <WrapPanel Grid.Row="0" Margin="0,0,0,8">
                        <Button Name="UnsignedScanBtn" Content="İmzasız İşlem &amp; Temp/AppData Tara" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,6,4"/>
                        <Button Name="HashSelectedProcBtn" Content="Seçili Süreç SHA-256" Style="{StaticResource SecBtn}" Margin="0,0,6,4"/>
                        <Button Name="HashAnyFileBtn" Content="Herhangi Bir Dosya Seç (SHA-256)" Style="{StaticResource SecBtn}" Margin="0,0,0,4"/>
                    </WrapPanel>

                    <ListBox Name="UnsignedProcList" Grid.Row="1" Background="Transparent" BorderThickness="0" ScrollViewer.HorizontalScrollBarVisibility="Disabled"/>

                    <Border Grid.Row="2" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,10,0,0">
                        <StackPanel>
                            <DockPanel Margin="0,0,0,6" LastChildFill="False">
                                <TextBlock Name="ShaFileTitleTxt" DockPanel.Dock="Left" Text="SHA-256 Hash &amp; VirusTotal (Dosya Yüklemeden Sorgu)" FontSize="13" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center"/>
                                <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                    <Button Name="CopyShaBtn" Content="Hash Kopyala" Style="{StaticResource SecBtn}" Margin="0,0,6,0" IsEnabled="False"/>
                                    <Button Name="OpenVtBtn" Content="VirusTotal'da Sorgula ↗" Style="{StaticResource SecPrimaryBtn}" IsEnabled="False"/>
                                </StackPanel>
                            </DockPanel>
                            <TextBlock Name="ShaSigTxt" Text="Yukarıdaki listeden bir süreç seçip 'Seçili Süreç SHA-256'ya basın veya herhangi bir dosya seçin." FontSize="11" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,6"/>
                            <TextBox Name="ShaHashBox" IsReadOnly="True" FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Text=""/>
                        </StackPanel>
                    </Border>
                </Grid>
            </TabItem>

            <!-- TAB 3: CANLI AĞ & FİREWALL -->
            <TabItem Header="Canlı Ağ &amp; Firewall">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,8">
                        <Button Name="LiveNetRefreshBtn" Content="İnternete Bağlı Uygulamaları Listele" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,8,0"/>
                        <Button Name="BlockExeFwBtn" Content="Seçili .exe İnternetini Engelle" Style="{StaticResource SecDangerBtn}" Margin="0,0,8,0"/>
                        <Button Name="UnblockExeFwBtn" Content="Engeli Kaldır" Style="{StaticResource SecBtn}" Foreground="$($t.OkFg)"/>
                    </StackPanel>
                    <ListBox Name="LiveNetList" Grid.Row="1" Background="Transparent" BorderThickness="0" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                    <TextBlock Name="FwActionTxt" Grid.Row="2" Text="Bir uygulama seçip Firewall'dan tek tıkla internet çıkışını engelleyebilir veya geri açabilirsin."
                               FontSize="11.5" Foreground="$($t.Sub)" Margin="0,8,0,0"/>
                </Grid>
            </TabItem>

            <!-- TAB 4: DoH ŞİFRELİ DNS & WI-FI ŞİFRELERİ -->
            <TabItem Header="DoH DNS &amp; Wi-Fi">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <Border Grid.Row="0" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,0,0,8">
                        <StackPanel>
                            <TextBlock Text="DNS-over-HTTPS (DoH) Tek Tık Şifreli DNS Kurulumu" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.InfoFg)"/>
                            <WrapPanel Margin="0,8,0,0">
                                <Button Name="DohCloudflareBtn" Content="Cloudflare (1.1.1.1 DoH)" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,8,4"/>
                                <Button Name="DohQuad9Btn" Content="Quad9 Güvenlik (9.9.9.9 DoH)" Style="{StaticResource SecBtn}" Margin="0,0,8,4"/>
                                <Button Name="DohAdguardBtn" Content="AdGuard Reklam Engel (94.140.14.14)" Style="{StaticResource SecBtn}" Margin="0,0,8,4"/>
                                <Button Name="DohResetBtn" Content="Otomatik (DHCP) Varsayılan" Style="{StaticResource SecBtn}" Margin="0,0,0,4"/>
                            </WrapPanel>
                        </StackPanel>
                    </Border>
                    <StackPanel Grid.Row="1" Orientation="Horizontal" Margin="0,0,0,8">
                        <Button Name="WifiScanBtn" Content="Kayıtlı Wi-Fi Profilleri &amp; Şifreleri Göster" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,8,0"/>
                        <Button Name="WifiExportBtn" Content="Wi-Fi Şifrelerini TXT Yedekle" Style="{StaticResource SecBtn}"/>
                    </StackPanel>
                    <TextBox Name="DohWifiBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 5: ORTAM BAZLI AĞ PROFİLLERİ (FAZ 4 #1) -->
            <TabItem Header="Ağ Profilleri">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8" LastChildFill="False">
                                    <TextBlock DockPanel.Dock="Left" Text="Ortam Bazlı Tek Tık Ağ Profilleri" FontSize="14.5" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center"/>
                                    <Border Name="NetProfBackupBadge" DockPanel.Dock="Right" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="4" Padding="8,3">
                                        <TextBlock Name="NetProfBackupTxt" Text="Yedek: Henüz yok" FontSize="11" Foreground="$($t.Sub)"/>
                                    </Border>
                                </DockPanel>
                                <TextBlock Text="İlk profil geçişinde mevcut DNS, Private/Public kategori ve SMB/Ağ Keşfi kurallarınız otomatik yedeklenir; istediğiniz zaman tek tıkla eski profile dönebilirsiniz."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,12"/>

                                <Grid Margin="0,0,0,10">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="10"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="10"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <Border Grid.Column="0" Background="$($t.SurfaceBg)" BorderBrush="$($t.OkBd)" BorderThickness="1" CornerRadius="7" Padding="11">
                                        <StackPanel>
                                            <TextBlock Text="🎮 Oyun Modu" FontSize="13.5" FontWeight="Bold" Foreground="$($t.OkFg)"/>
                                            <TextBlock Text="• Cloudflare + Google DNS (1.1.1.1 / 8.8.8.8)&#x0a;• Private ağ kategorisi&#x0a;• SMB &amp; Ağ Keşfi kapalı (düşük broadcast)" FontSize="11" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                            <Button Name="NetProfGamingBtn" Content="Oyun Modunu Uygula" Style="{StaticResource SecPrimaryBtn}"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Grid.Column="2" Background="$($t.SurfaceBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="7" Padding="11">
                                        <StackPanel>
                                            <TextBlock Text="🏠 Ev Modu" FontSize="13.5" FontWeight="Bold" Foreground="$($t.InfoFg)"/>
                                            <TextBlock Text="• Otomatik (DHCP) DNS&#x0a;• Private (Ev) ağ kategorisi&#x0a;• Dosya/Yazıcı Paylaşımı &amp; Ağ Keşfi açık" FontSize="11" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                            <Button Name="NetProfHomeBtn" Content="Ev Modunu Uygula" Style="{StaticResource SecBtn}"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Grid.Column="4" Background="$($t.SurfaceBg)" BorderBrush="$($t.WarnBd)" BorderThickness="1" CornerRadius="7" Padding="11">
                                        <StackPanel>
                                            <TextBlock Text="☕ Güvenli Kafe Modu" FontSize="13.5" FontWeight="Bold" Foreground="$($t.WarnFg)"/>
                                            <TextBlock Text="• Quad9 + Cloudflare DoH DNS&#x0a;• Public (Ortak) ağ kategorisi&#x0a;• SMB &amp; Ağ Keşfi tamamen kilitli" FontSize="11" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                            <Button Name="NetProfCafeBtn" Content="Güvenli Kafe Uygula" Style="{StaticResource SecBtn}"/>
                                        </StackPanel>
                                    </Border>
                                </Grid>

                                <DockPanel LastChildFill="False">
                                    <Button Name="NetProfRefreshBtn" DockPanel.Dock="Left" Content="Mevcut Ağ Durumunu Yenile" Style="{StaticResource SecBtn}"/>
                                    <Button Name="NetProfRestoreBtn" DockPanel.Dock="Right" Content="↩ Eski Profile Dön (Yedekten)" Style="{StaticResource SecDangerBtn}" IsEnabled="False"/>
                                </DockPanel>
                            </StackPanel>
                        </Border>

                        <TextBox Name="NetProfLogBox" Height="220" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 6: SEÇMELİ HOSTS REKLAM & TELEMETRİ KALKANI (FAZ 4 #2) -->
            <TabItem Header="Hosts Kalkanı">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                            <TextBlock Text="ℹ İlk uygulamada orijinal hosts dosyanız %LOCALAPPDATA%\WinLab\hosts.original.bak olarak kalıcı yedeklenir. Kendi özel hosts satırlarınıza dokunulmaz; Windows Update ve Microsoft Store alan adları hariç tutulur."
                                       Foreground="$($t.InfoFg)" FontSize="11.5" TextWrapping="Wrap"/>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,10" LastChildFill="False">
                                    <TextBlock DockPanel.Dock="Left" Text="Seçmeli hosts Kalkanı" FontSize="14.5" FontWeight="SemiBold" Foreground="$($t.Text)" VerticalAlignment="Center"/>
                                    <TextBlock Name="HostsBackupTxt" DockPanel.Dock="Right" Text="Yedek: Henüz yok" FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                                </DockPanel>

                                <Border Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="11" Margin="0,0,0,8">
                                    <DockPanel LastChildFill="False">
                                        <StackPanel DockPanel.Dock="Left" MaxWidth="560">
                                            <CheckBox Name="ChkHostsTelemetry" Content="Telemetri Kalkanı (Microsoft, NVIDIA, Adobe, Office telemetri sunucuları — ~30 alan adı)" IsChecked="False" FontWeight="SemiBold"/>
                                            <TextBlock Text="Windows Update, Store ve giriş sunucularını etkilemeden yalnızca veri toplama uç noktalarını 0.0.0.0'a yönlendirir." FontSize="11" Foreground="$($t.Sub)" Margin="22,2,0,0" TextWrapping="Wrap"/>
                                        </StackPanel>
                                        <Border Name="HostsTelBadge" DockPanel.Dock="Right" CornerRadius="4" Padding="8,3" BorderThickness="1" VerticalAlignment="Center">
                                            <TextBlock Name="HostsTelBadgeTxt" Text="Kapalı" FontSize="11" FontWeight="SemiBold"/>
                                        </Border>
                                    </DockPanel>
                                </Border>

                                <Border Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="11" Margin="0,0,0,12">
                                    <DockPanel LastChildFill="False">
                                        <StackPanel DockPanel.Dock="Left" MaxWidth="560">
                                            <CheckBox Name="ChkHostsAds" Content="Reklam &amp; Takipçi Kalkanı (DoubleClick, Taboola, Outbrain, Criteo, Analytics vb. — ~40 alan adı)" IsChecked="False" FontWeight="SemiBold"/>
                                            <TextBlock Text="Sistem genelinde tüm tarayıcı ve uygulamalardaki temel reklam ve izleyici ağlarını DNS seviyesinde keser." FontSize="11" Foreground="$($t.Sub)" Margin="22,2,0,0" TextWrapping="Wrap"/>
                                        </StackPanel>
                                        <Border Name="HostsAdsBadge" DockPanel.Dock="Right" CornerRadius="4" Padding="8,3" BorderThickness="1" VerticalAlignment="Center">
                                            <TextBlock Name="HostsAdsBadgeTxt" Text="Kapalı" FontSize="11" FontWeight="SemiBold"/>
                                        </Border>
                                    </DockPanel>
                                </Border>

                                <DockPanel LastChildFill="False">
                                    <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                                        <Button Name="HostsApplyBtn" Content="Seçili Kalkanları Uygula" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,8,0"/>
                                        <Button Name="HostsClearBlocksBtn" Content="Blokları Kaldır" Style="{StaticResource SecBtn}" Margin="0,0,8,0"/>
                                        <Button Name="HostsOpenFileBtn" Content="hosts Dosyasını Aç" Style="{StaticResource SecBtn}"/>
                                    </StackPanel>
                                    <Button Name="HostsRestoreOrigBtn" DockPanel.Dock="Right" Content="↩ Orijinal hosts'a Dön" Style="{StaticResource SecDangerBtn}" IsEnabled="False"/>
                                </DockPanel>
                            </StackPanel>
                        </Border>

                        <TextBox Name="HostsLogBox" Height="160" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 7: TARAYICI GİZLİLİK & ÖNBELLEK MERKEZİ (FAZ 4 #3) -->
            <TabItem Header="Tarayıcı Merkezi">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="120"/>
                    </Grid.RowDefinitions>
                    <WrapPanel Grid.Row="0" Margin="0,0,0,10">
                        <Button Name="BrwScanBtn" Content="Tarayıcıları Tara" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,6,4"/>
                        <Button Name="BrwApplyPolBtn" Content="Seçilenlere Politika Uygula" Style="{StaticResource SecBtn}" Foreground="$($t.OkFg)" Margin="0,0,6,4"/>
                        <Button Name="BrwUndoPolBtn" Content="Politikaları Geri Al (deleteOnUndo)" Style="{StaticResource SecBtn}" Foreground="$($t.WarnFg)" Margin="0,0,6,4"/>
                        <Button Name="BrwClearCacheBtn" Content="Seçili Önbellekleri Temizle" Style="{StaticResource SecDangerBtn}" Margin="0,0,0,4"/>
                    </WrapPanel>
                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <StackPanel Name="BrwListPanel"/>
                    </ScrollViewer>
                    <TextBox Name="BrwLogBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                             Margin="0,8,0,0" Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"
                             Text="Not: Önbellek temizliği yalnızca geçici önbellek dosyalarını (Cache/Code Cache/GPUCache/cache2) siler; şifre, çerez ve yer imlerinize dokunmaz."/>
                </Grid>
            </TabItem>

            <!-- TAB 8: USB GEÇMİŞİ DEDEKTÖRÜ (USBSTOR) (FAZ 4 #6) -->
            <TabItem Header="USB Geçmişi">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <Button Name="UsbScanBtn" Content="USBSTOR Geçmişini Tara" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,6,0"/>
                            <Button Name="UsbExportCsvBtn" Content="CSV Dışa Aktar" Style="{StaticResource SecBtn}" Margin="0,0,6,0"/>
                            <Button Name="UsbExportTxtBtn" Content="TXT Dışa Aktar" Style="{StaticResource SecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="UsbSummaryTxt" DockPanel.Dock="Right" Text="Salt-okunur USBSTOR taraması" FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                    </DockPanel>
                    <TextBox Name="UsbReportBox" Grid.Row="1" IsReadOnly="True" TextWrapping="NoWrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"
                             Text="Bu bilgisayara daha önce takılmış flash bellek ve harici diskleri görmek için 'USBSTOR Geçmişini Tara'ya tıklayın."/>
                </Grid>
            </TabItem>

            <!-- TAB 9: BAŞARISIZ GİRİŞ & RDP DENEMESİ (EVENT 4625) (FAZ 4 #7) -->
            <TabItem Header="Giriş &amp; RDP (4625)">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <ComboBox Name="LogonFilterCombo" Width="175" Margin="0,0,8,0"/>
                            <Button Name="LogonScanBtn" Content="Event 4625 Tara (Son 30 Gün)" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,6,0"/>
                            <Button Name="LogonExportBtn" Content="TXT Dışa Aktar" Style="{StaticResource SecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="LogonSummaryTxt" DockPanel.Dock="Right" Text="Tarama bekleniyor" FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                    </DockPanel>
                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <StackPanel Name="LogonListPanel"/>
                    </ScrollViewer>
                </Grid>
            </TabItem>

            <!-- TAB 10: DERİN KALICILIK (PERSISTENCE) TARAYICISI (FAZ 4 #8) -->
            <TabItem Header="Derin Kalıcılık">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <Button Name="PersScanBtn" Content="WMI / IFEO / AppInit_DLLs Tara" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,6,0"/>
                            <Button Name="PersExportBtn" Content="Raporu TXT Kaydet" Style="{StaticResource SecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="PersSummaryTxt" DockPanel.Dock="Right" Text="Salt-okunur derin kalıcılık taraması" FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                    </DockPanel>
                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <StackPanel Name="PersListPanel"/>
                    </ScrollViewer>
                </Grid>
            </TabItem>

            <!-- TAB 11: AÇIK PORT / SMB & CANLI LOCALHOST PORT YÖNETİCİSİ (FAZ 4 #9) -->
            <TabItem Header="Açık Port &amp; SMB">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="130"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <ComboBox Name="PortFilterCombo" Width="185" Margin="0,0,8,0"/>
                            <Button Name="PortScanBtn" Content="Port &amp; SMB Tara" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,8,0"/>
                        </StackPanel>
                        <Button Name="PortKillProcBtn" DockPanel.Dock="Right" Content="Seçili Süreci Sonlandır" Style="{StaticResource SecDangerBtn}" IsEnabled="False"/>
                    </DockPanel>
                    <ListBox Name="PortListBox" Grid.Row="1" Background="Transparent" BorderThickness="0" ScrollViewer.HorizontalScrollBarVisibility="Disabled"/>
                    <TextBlock Grid.Row="2" Text="Paylaşılan SMB Klasörleri (Get-SmbShare):" FontSize="12" FontWeight="SemiBold" Foreground="$($t.Sub)" Margin="2,8,0,4"/>
                    <TextBox Name="SmbSharesBox" Grid.Row="3" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                             Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 12: WI-FI KANAL ÇAKIŞMASI & 5/6 GHZ ANALİZCİSİ (FAZ 4 #10) -->
            <TabItem Header="Wi-Fi Kanal &amp; Bant">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                    <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                        <Button Name="WifiChScanBtn" DockPanel.Dock="Left" Content="Çevredeki Wi-Fi Kanallarını Analiz Et" Style="{StaticResource SecPrimaryBtn}"/>
                        <TextBlock Name="WifiChRecTxt" DockPanel.Dock="Right" Text="Öneri: Tarama bekleniyor" FontSize="12" FontWeight="SemiBold" Foreground="$($t.OkFg)" VerticalAlignment="Center"/>
                    </DockPanel>

                    <Border Grid.Row="1" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="7" Padding="11" Margin="0,0,0,8">
                        <DockPanel LastChildFill="False">
                            <StackPanel DockPanel.Dock="Left" Orientation="Horizontal" VerticalAlignment="Center">
                                <TextBlock Name="WifiBandLabelTxt" Text="Wi-Fi Tercih Edilen Bant (Preferred Band):" FontSize="12" Foreground="$($t.Text)" VerticalAlignment="Center" Margin="0,0,8,0"/>
                                <ComboBox Name="CmbWifiBand" Width="210" IsEnabled="False"/>
                            </StackPanel>
                            <Button Name="BtnApplyWifiBand" DockPanel.Dock="Right" Content="Bant Tercihini Uygula" Style="{StaticResource SecBtn}" IsEnabled="False"/>
                        </DockPanel>
                    </Border>

                    <TextBox Name="WifiChReportBox" Grid.Row="2" IsReadOnly="True" TextWrapping="NoWrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"
                             Text="netsh wlan show networks mode=bssid ile 2.4 / 5 / 6 GHz kanal yoğunluğunu görmek için yukarıdaki butona tıklayın."/>
                </Grid>
            </TabItem>

            <!-- TAB 13: MTR HOP / BUFFERBLOAT & DNS/VPN SIZINTI TESTİ (FAZ 4 #11) -->
            <TabItem Header="MTR / Bloat / Sızıntı">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <TextBlock Text="Hedef:" FontSize="12" Foreground="$($t.Sub)" VerticalAlignment="Center" Margin="0,0,6,0"/>
                            <TextBox Name="TxtMtrTarget" Width="160" Text="1.1.1.1" Margin="0,0,6,0"/>
                            <Button Name="BtnStartMtr" Content="MTR Hop Tara" Style="{StaticResource SecPrimaryBtn}" Margin="0,0,6,0"/>
                            <Button Name="BtnStopMtr" Content="Durdur" Style="{StaticResource SecDangerBtn}" Visibility="Collapsed" Margin="0,0,6,0"/>
                        </StackPanel>
                        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                            <Button Name="BtnBufferbloat" Content="Bufferbloat Testi" Style="{StaticResource SecBtn}" Margin="0,0,6,0"/>
                            <Button Name="BtnDnsLeak" Content="DNS / VPN Sızıntı Kontrolü" Style="{StaticResource SecBtn}"/>
                        </StackPanel>
                    </DockPanel>

                    <ProgressBar Name="MtrProgressBar" Grid.Row="1" Height="4" Minimum="0" Maximum="100" Value="0" Background="$($t.CardBg)" Foreground="$($t.Accent)" BorderThickness="0" Margin="0,0,0,8"/>

                    <TextBox Name="MtrReportBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"
                             Text="MTR Hop analizi, Bufferbloat gecikme yük testi veya DNS/VPN IPv4-IPv6 sızıntı kontrolü için yukarıdaki butonlardan birini seçin."/>

                    <TextBlock Name="MtrSummaryTxt" Grid.Row="3" Text="Hazır" FontSize="11.5" Foreground="$($t.Sub)" Margin="2,6,0,0"/>
                </Grid>
            </TabItem>
        </TabControl>

        <DockPanel Grid.Row="2" Margin="0,10,0,0">
            <Button Name="PrivCloseBtn" DockPanel.Dock="Right" Content="Kapat" Style="{StaticResource SecBtn}" Padding="16,7" Margin="10,0,0,0"/>
            <TextBlock Name="PrivStatusTxt" Text="Hazır — Gizlilik, Adli Denetim &amp; Ağ Güvenlik Merkezi" FontSize="12" Foreground="$($t.Sub)" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $bConv = New-Object System.Windows.Media.BrushConverter
    $br = @{}
    foreach ($k in $t.Keys) {
        $b = $bConv.ConvertFromString($t[$k])
        if ($b.CanFreeze) { $b.Freeze() }
        $br[$k] = $b
    }

    $tabCtrl        = $dlg.FindName("PrivTabControl")
    $privItemsPanel = $dlg.FindName("PrivItemsPanel")
    $privScoreBadge = $dlg.FindName("PrivScoreBadge")
    $camMicBox      = $dlg.FindName("CamMicBox")
    $liveNetList    = $dlg.FindName("LiveNetList")
    $fwActionTxt    = $dlg.FindName("FwActionTxt")
    $dohWifiBox     = $dlg.FindName("DohWifiBox")
    $statusTxt      = $dlg.FindName("PrivStatusTxt")

    $netProfBakFile = Join-Path $sync.LogDir "net-profile-backup.json"
    $hostsBakFile   = Join-Path $sync.LogDir "hosts.original.bak"

    if ($InitialTab -ge 0 -and $InitialTab -lt $tabCtrl.Items.Count) {
        $tabCtrl.SelectedIndex = $InitialTab
    }

    $packFuncs = {
        param([string[]]$Names)
        $map = @{}
        foreach ($n in $Names) {
            $ci = Get-Item "function:$n" -ErrorAction SilentlyContinue
            if ($ci) { $map[$n] = $ci.Definition }
        }
        return $map
    }

    # --- TAB 0: GİZLİLİK DENETİM SKORU ---
    $privItems = @(
        @{ Id = "Telemetry"; Name = "Windows Telemetri (AllowTelemetry = 0)"; Type = "Reg"; Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"; Key = "AllowTelemetry"; Good = 0; UndoMode = "Remove"; UndoVal = $null; Pts = 20 },
        @{ Id = "AdId"; Name = "Reklam Kimliği (AdvertisingInfo = 0)"; Type = "Reg"; Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo"; Key = "Enabled"; Good = 0; UndoMode = "Set"; UndoVal = 1; Pts = 15 },
        @{ Id = "Activity"; Name = "Aktivite Geçmişi (PublishUserActivities = 0)"; Type = "Reg"; Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Key = "PublishUserActivities"; Good = 0; UndoMode = "Remove"; UndoVal = $null; Pts = 15 },
        @{ Id = "Copilot"; Name = "Windows Copilot Politikası (TurnOffWindowsCopilot = 1)"; Type = "Reg"; Path = "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot"; Key = "TurnOffWindowsCopilot"; Good = 1; UndoMode = "Remove"; UndoVal = $null; Pts = 10 },
        @{ Id = "Recall"; Name = "Windows Recall Ekran Kaydı (DisableAIDataAnalysis = 1)"; Type = "Reg"; Path = "HKCU:\Software\Policies\Microsoft\Windows\WindowsAI"; Key = "DisableAIDataAnalysis"; Good = 1; UndoMode = "Remove"; UndoVal = $null; Pts = 15 },
        @{ Id = "Tailored"; Name = "Özel Deneyimler (TailoredExperiences = 0)"; Type = "Reg"; Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy"; Key = "TailoredExperiencesWithDiagnosticDataEnabled"; Good = 0; UndoMode = "Set"; UndoVal = 1; Pts = 10 },
        @{ Id = "DiagTrack"; Name = "DiagTrack Telemetri Servisi"; Type = "Svc"; Service = "DiagTrack"; Pts = 15 }
    )
    $privCheckMap = @{}

    $runPrivacyAudit = {
        $prevStates = @{}
        foreach ($k in $privCheckMap.Keys) { $prevStates[$k] = [bool]$privCheckMap[$k].IsChecked }
        $privItemsPanel.Children.Clear()
        $privCheckMap.Clear()
        $score = 0

        foreach ($item in $privItems) {
            $ok = $false
            if ($item.Type -eq "Reg") {
                $val = $null
                try { if (Test-Path -LiteralPath $item.Path) { $val = (Get-ItemProperty -LiteralPath $item.Path -Name $item.Key -ErrorAction SilentlyContinue).($item.Key) } } catch {}
                $ok = ($null -ne $val -and ([int]$val -eq $item.Good))
            } else {
                $dt = Get-Service -Name $item.Service -ErrorAction SilentlyContinue
                $ok = ($null -ne $dt -and "$($dt.StartType)" -eq "Disabled")
            }
            if ($ok) { $score += $item.Pts }

            $rowBorder = New-Object System.Windows.Controls.Border
            $rowBorder.Background = $br["CardBg"]; $rowBorder.BorderBrush = $br["CardBd"]
            $rowBorder.BorderThickness = New-Object System.Windows.Thickness(1); $rowBorder.CornerRadius = New-Object System.Windows.CornerRadius(6)
            $rowBorder.Padding = New-Object System.Windows.Thickness(10, 8, 10, 8); $rowBorder.Margin = New-Object System.Windows.Thickness(0, 0, 0, 6)

            $dock = New-Object System.Windows.Controls.DockPanel; $dock.LastChildFill = $true
            $badgeBorder = New-Object System.Windows.Controls.Border
            $badgeBorder.CornerRadius = New-Object System.Windows.CornerRadius(4); $badgeBorder.BorderThickness = New-Object System.Windows.Thickness(1)
            $badgeBorder.Padding = New-Object System.Windows.Thickness(8, 3, 8, 3); $badgeBorder.VerticalAlignment = "Center"
            [System.Windows.Controls.DockPanel]::SetDock($badgeBorder, "Right")

            $badgeTxt = New-Object System.Windows.Controls.TextBlock; $badgeTxt.FontSize = 11.5; $badgeTxt.FontWeight = "SemiBold"
            if ($ok) {
                $badgeBorder.Background = $br["OkBg"]; $badgeBorder.BorderBrush = $br["OkBd"]; $badgeTxt.Foreground = $br["OkFg"]
                $badgeTxt.Text = "✓ Kapalı (+$($item.Pts) puan)"
            } else {
                $badgeBorder.Background = $br["ErrBg"]; $badgeBorder.BorderBrush = $br["ErrBd"]; $badgeTxt.Foreground = $br["ErrFg"]
                $badgeTxt.Text = "✗ Açık (0/$($item.Pts) puan)"
            }
            $badgeBorder.Child = $badgeTxt
            [void]$dock.Children.Add($badgeBorder)

            $chk = New-Object System.Windows.Controls.CheckBox
            $chk.Content = $item.Name; $chk.Foreground = $br["Text"]; $chk.FontSize = 12.5; $chk.VerticalAlignment = "Center"
            $chk.IsChecked = if ($prevStates.ContainsKey($item.Id)) { $prevStates[$item.Id] } else { $false }
            $chk.Tag = $item
            $privCheckMap[$item.Id] = $chk
            [void]$dock.Children.Add($chk)

            $rowBorder.Child = $dock
            [void]$privItemsPanel.Children.Add($rowBorder)
        }
        $privScoreBadge.Text = "Skor: $score / 100"
        $statusTxt.Text = "Gizlilik skoru hesaplandı: $score / 100"
    }
    $dlg.FindName("PrivAuditBtn").Add_Click($runPrivacyAudit)
    $dlg.FindName("PrivSelectAllBtn").Add_Click({ foreach ($chk in $privCheckMap.Values) { $chk.IsChecked = $true } })
    $dlg.FindName("PrivClearSelBtn").Add_Click({ foreach ($chk in $privCheckMap.Values) { $chk.IsChecked = $false } })
    $dlg.FindName("PrivFixAllBtn").Add_Click({
        $selected = @($privCheckMap.Values | Where-Object { $_.IsChecked -eq $true } | ForEach-Object { $_.Tag })
        if ($selected.Count -eq 0) { [System.Windows.MessageBox]::Show("Önce en az bir gizlilik ayarı seçin.", "Seçim Yok", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null; return }
        $ans = [System.Windows.MessageBox]::Show("Seçilen $($selected.Count) gizlilik ayarı kapatılacak. Uygulamak istiyor musunuz?", "Onay", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        foreach ($item in $selected) {
            try {
                if ($item.Type -eq "Reg") {
                    if (-not (Test-Path -LiteralPath $item.Path)) { New-Item -Path $item.Path -Force -ErrorAction Stop | Out-Null }
                    Set-ItemProperty -LiteralPath $item.Path -Name $item.Key -Value $item.Good -Type DWord -ErrorAction Stop
                } else {
                    Stop-Service -Name $item.Service -Force -ErrorAction SilentlyContinue
                    Set-Service -Name $item.Service -StartupType Disabled -ErrorAction SilentlyContinue
                }
            } catch { Write-DebloatLog -Level "WARN" -Message "Gizlilik ayarı uygulanamadı ($($item.Name)): $($_.Exception.Message)" }
        }
        & $runPrivacyAudit
        Write-DebloatLog -Level "OK" -Message "Gizlilik Merkezi: $($selected.Count) ayar kapatıldı."
    })
    $dlg.FindName("PrivUndoAllBtn").Add_Click({
        $selected = @($privCheckMap.Values | Where-Object { $_.IsChecked -eq $true } | ForEach-Object { $_.Tag })
        if ($selected.Count -eq 0) { [System.Windows.MessageBox]::Show("Önce geri alınacak ayarları seçin.", "Seçim Yok", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null; return }
        $ans = [System.Windows.MessageBox]::Show("Seçilen $($selected.Count) gizlilik ayarı Windows varsayılanına geri alınacak. Devam edilsin mi?", "Onay", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        foreach ($item in $selected) {
            if ($item.Type -eq "Reg") {
                if ($item.UndoMode -eq "Remove") { Remove-ItemProperty -LiteralPath $item.Path -Name $item.Key -ErrorAction SilentlyContinue }
                elseif (Test-Path -LiteralPath $item.Path) { Set-ItemProperty -LiteralPath $item.Path -Name $item.Key -Value $item.UndoVal -Type DWord -ErrorAction SilentlyContinue }
            } else {
                try { Set-Service -Name $item.Service -StartupType Automatic -ErrorAction SilentlyContinue; Start-Service -Name $item.Service -ErrorAction SilentlyContinue } catch {}
            }
        }
        & $runPrivacyAudit
        Write-DebloatLog -Level "INFO" -Message "Gizlilik Merkezi: $($selected.Count) ayar varsayılana geri alındı."
    })

    # --- TAB 1: UYGULAMA İZİN MERKEZİ & KAMERA/MİKROFON GEÇMİŞİ (FAZ 4 #4) ---
    $appPermsPanel  = $dlg.FindName("AppPermsPanel")
    $permRefreshBtn = $dlg.FindName("PermRefreshBtn")
    $permDisableBtn = $dlg.FindName("PermDisableBtn")
    $permRestoreBtn = $dlg.FindName("PermRestoreBtn")
    $permCheckMap   = @{}

    $refreshAppPerms = {
        $prev = @{}
        foreach ($k in $permCheckMap.Keys) { $prev[$k] = [bool]$permCheckMap[$k].IsChecked }
        $appPermsPanel.Children.Clear()
        $permCheckMap.Clear()
        foreach ($pm in @(Get-AppPermissionStates)) {
            $dock = New-Object System.Windows.Controls.DockPanel; $dock.Margin = New-Object System.Windows.Thickness(0, 0, 0, 5)
            $bd = New-Object System.Windows.Controls.Border
            $bd.CornerRadius = New-Object System.Windows.CornerRadius(4); $bd.BorderThickness = New-Object System.Windows.Thickness(1)
            $bd.Padding = New-Object System.Windows.Thickness(8, 2, 8, 2); $bd.VerticalAlignment = "Center"
            [System.Windows.Controls.DockPanel]::SetDock($bd, "Right")
            $bt = New-Object System.Windows.Controls.TextBlock; $bt.FontSize = 11; $bt.FontWeight = "SemiBold"; $bt.Text = $pm.StatusText
            if ($pm.IsBlocked) { $bd.Background = $br["OkBg"]; $bd.BorderBrush = $br["OkBd"]; $bt.Foreground = $br["OkFg"] }
            else { $bd.Background = $br["WarnBg"]; $bd.BorderBrush = $br["WarnBd"]; $bt.Foreground = $br["WarnFg"] }
            $bd.Child = $bt
            [void]$dock.Children.Add($bd)

            $cb = New-Object System.Windows.Controls.CheckBox
            $cb.Content = $pm.Name; $cb.Foreground = $br["Text"]; $cb.VerticalAlignment = "Center"
            $cb.IsChecked = if ($prev.ContainsKey($pm.Id)) { $prev[$pm.Id] } else { $false }
            $permCheckMap[$pm.Id] = $cb
            [void]$dock.Children.Add($cb)
            [void]$appPermsPanel.Children.Add($dock)
        }
    }

    $permRefreshBtn.Add_Click({ & $refreshAppPerms; $statusTxt.Text = "Uygulama izinleri yenilendi." })
    $permDisableBtn.Add_Click({
        $ids = @($permCheckMap.Keys | Where-Object { $permCheckMap[$_].IsChecked })
        if ($ids.Count -eq 0) { $statusTxt.Text = "Önce kapatılacak izinleri seçin."; return }
        try {
            $logs = @(Set-AppPermissionStates -PermissionIds $ids -Mode "Disable")
            & $refreshAppPerms
            $statusTxt.Text = "İzinler kapatıldı: " + ($logs -join " · ")
            Write-DebloatLog -Level "OK" -Message "[İzin Merkezi] " + ($logs -join " | ")
        } catch { $statusTxt.Text = "İzin hatası: $($_.Exception.Message)" }
    })
    $permRestoreBtn.Add_Click({
        $ids = @($permCheckMap.Keys | Where-Object { $permCheckMap[$_].IsChecked })
        if ($ids.Count -eq 0) { $statusTxt.Text = "Önce varsayılana döndürülecek izinleri seçin."; return }
        try {
            $logs = @(Set-AppPermissionStates -PermissionIds $ids -Mode "RestoreDefault")
            & $refreshAppPerms
            $statusTxt.Text = "İzinler varsayılana döndürüldü: " + ($logs -join " · ")
            Write-DebloatLog -Level "INFO" -Message "[İzin Merkezi] Varsayılana döndürüldü: " + ($logs -join " | ")
        } catch { $statusTxt.Text = "İzin hatası: $($_.Exception.Message)" }
    })

    $dlg.FindName("CamMicScanBtn").Add_Click({
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("=== KAMERA, MİKROFON & KONUM ERİŞİM GEÇMİŞİ (ZAMAN DAMGALI) ===")
        foreach ($dev in @(@{ Key="webcam"; Label="KAMERA" }, @{ Key="microphone"; Label="MİKROFON" }, @{ Key="location"; Label="KONUM" })) {
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[$($dev.Label) KULLANAN UYGULAMALAR]")
            $base = "HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\$($dev.Key)"
            $hits = New-Object System.Collections.ArrayList
            if (Test-Path -LiteralPath $base) {
                foreach ($sub in @(Get-ChildItem -LiteralPath $base -Recurse -ErrorAction SilentlyContinue)) {
                    $p = Get-ItemProperty -LiteralPath $sub.PSPath -ErrorAction SilentlyContinue
                    if ($p -and $p.LastUsedTimeStart -and [long]$p.LastUsedTimeStart -gt 0) {
                        try {
                            $dt = [DateTime]::FromFileTime([long]$p.LastUsedTimeStart)
                            $app = ($sub.PSChildName -replace '#', '\')
                            $active = if ($p.LastUsedTimeStop -eq 0) { " [ŞU AN AKTİF!]" } else { "" }
                            [void]$hits.Add([PSCustomObject]@{ Time = $dt; App = "$app$active" })
                        } catch {}
                    }
                }
            }
            $sorted = $hits | Sort-Object Time -Descending | Select-Object -First 15
            if ($sorted.Count -eq 0) { [void]$sb.AppendLine("  Kayıt bulunamadı.") }
            foreach ($h in $sorted) { [void]$sb.AppendLine(("  • {0}  —  {1}" -f $h.Time.ToString("dd.MM.yyyy HH:mm:ss"), $h.App)) }
        }
        $camMicBox.Text = $sb.ToString()
        $statusTxt.Text = "Kamera, Mikrofon ve Konum erişim geçmişi okundu."
    })
    $dlg.FindName("OpenPrivSettingsBtn").Add_Click({ Start-Process "ms-settings:privacy-webcam" })

    # --- TAB 2: İMZASIZ .EXE & SHA-256 / VIRUSTOTAL (FAZ 4 #5) ---
    $unsignBtn       = $dlg.FindName("UnsignedScanBtn")
    $unsignList      = $dlg.FindName("UnsignedProcList")
    $hashSelProcBtn  = $dlg.FindName("HashSelectedProcBtn")
    $hashAnyFileBtn  = $dlg.FindName("HashAnyFileBtn")
    $shaFileTitleTxt = $dlg.FindName("ShaFileTitleTxt")
    $shaSigTxt       = $dlg.FindName("ShaSigTxt")
    $shaHashBox      = $dlg.FindName("ShaHashBox")
    $copyShaBtn      = $dlg.FindName("CopyShaBtn")
    $openVtBtn       = $dlg.FindName("OpenVtBtn")
    $vtState         = @{ Url = ""; Sha = "" }

    $runSha256Async = {
        param([string]$TargetPath)
        if ([string]::IsNullOrWhiteSpace($TargetPath) -or (-not (Test-Path -LiteralPath $TargetPath))) {
            $shaSigTxt.Text = "Dosya bulunamadı: $TargetPath"
            return
        }
        $shaFileTitleTxt.Text = "SHA-256 hesaplanıyor..."
        $shaHashBox.Text = ""
        $copyShaBtn.IsEnabled = $false
        $openVtBtn.IsEnabled  = $false
        $fnMap = & $packFuncs @("Get-FileSha256Report")

        Invoke-UiAsyncTask -OwnerWindow $dlg -StatusLabel $statusTxt -BusyText "SHA-256 hash hesaplanıyor..." -RawOutput -Variables @{
            FnMap      = $fnMap
            TargetPath = $TargetPath
        } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-FileSha256Report -FilePath $TargetPath)
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $vtState.Sha = $res.Sha256
                $vtState.Url = $res.VtUrl
                $shaFileTitleTxt.Text = "SHA-256: $($res.FileName) ($($res.SizeKB) KB)"
                $shaSigTxt.Text       = "Yol: $($res.FilePath)  |  İmza: $($res.Signature)"
                $shaHashBox.Text      = $res.Sha256
                $copyShaBtn.IsEnabled = $true
                $openVtBtn.IsEnabled  = $true
                $statusTxt.Text       = "SHA-256 hesaplandı: $($res.FileName)"
            } else {
                $shaFileTitleTxt.Text = "SHA-256 hesaplanamadı"
                $shaSigTxt.Text       = "$err"
            }
        }
    }

    $unsignBtn.Add_Click({
        $unsignList.Items.Clear()
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $unsignBtn -StatusLabel $statusTxt -BusyText "İmzasız .exe ve Temp/AppData arka planda taranıyor..." -RawOutput -WorkScript {
            $checked = @{}
            $items = New-Object System.Collections.ArrayList
            foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
                $path = $null
                try { $path = $p.Path } catch {}
                if (-not $path -or $checked.ContainsKey($path)) { continue }
                $checked[$path] = $true
                $inSuspDir = ($path -match '\\Temp\\|\\AppData\\Local\\Temp|\\AppData\\Roaming\\')
                $sig = $null
                try { $sig = Get-AuthenticodeSignature -LiteralPath $path -ErrorAction SilentlyContinue } catch {}
                $sigBad = (-not $sig -or "$($sig.Status)" -ne "Valid")
                if ($sigBad -or $inSuspDir) {
                    $tag = if ($sigBad -and $inSuspDir) { "İMZASIZ + TEMP/APPDATA" } elseif ($sigBad) { "İMZASIZ" } else { "TEMP/APPDATA" }
                    [void]$items.Add([PSCustomObject]@{ Tag = $tag; Name = $p.ProcessName; Pid = $p.Id; Path = $path; HighRisk = ($sigBad -and $inSuspDir) })
                }
            }
            return [PSCustomObject]@{ Items = @($items) }
        } -OnCompleted {
            param($res, $err)
            if (-not $res) { $statusTxt.Text = "Tarama hatası: $err"; return }
            $arr = @($res.Items)
            if ($arr.Count -eq 0) {
                $lbi = New-Object System.Windows.Controls.ListBoxItem
                $lbi.Content = "✓ Çalışan işlemler arasında imzasız veya şüpheli konumda .exe bulunmadı."
                [void]$unsignList.Items.Add($lbi)
            } else {
                foreach ($it in $arr) {
                    $lbi = New-Object System.Windows.Controls.ListBoxItem
                    $lbi.Tag = $it
                    $sp = New-Object System.Windows.Controls.StackPanel
                    $t1 = New-Object System.Windows.Controls.TextBlock
                    $t1.Text = "⚠ [$($it.Tag)] $($it.Name) (PID $($it.Pid))"
                    $t1.FontWeight = "SemiBold"
                    $t1.Foreground = if ($it.HighRisk) { $br["ErrFg"] } else { $br["WarnFg"] }
                    $t2 = New-Object System.Windows.Controls.TextBlock
                    $t2.Text = $it.Path; $t2.FontSize = 11; $t2.Foreground = $br["Sub"]; $t2.FontFamily = New-Object System.Windows.Media.FontFamily("Cascadia Mono, Consolas")
                    [void]$sp.Children.Add($t1); [void]$sp.Children.Add($t2)
                    $lbi.Content = $sp
                    [void]$unsignList.Items.Add($lbi)
                }
            }
            $statusTxt.Text = "İmza taraması tamamlandı ($($arr.Count) işaretli süreç)."
        }
    })

    $hashSelProcBtn.Add_Click({
        $sel = $unsignList.SelectedItem
        if (-not $sel -or -not $sel.Tag -or (-not $sel.Tag.Path)) {
            [System.Windows.MessageBox]::Show("Önce listeden bir süreç satırı seçin veya 'Herhangi Bir Dosya Seç' butonunu kullanın.", "SHA-256", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            return
        }
        & $runSha256Async $sel.Tag.Path
    })
    $hashAnyFileBtn.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog
        $ofd.Filter = "Tüm Dosyalar (*.*)|*.*|Çalıştırılabilir (*.exe;*.dll;*.msi)|*.exe;*.dll;*.msi"
        if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            & $runSha256Async $ofd.FileName
        }
    })
    $copyShaBtn.Add_Click({
        if ($vtState.Sha) {
            try { [System.Windows.Clipboard]::SetText($vtState.Sha); $statusTxt.Text = "SHA-256 panoya kopyalandı." } catch { }
        }
    })
    $openVtBtn.Add_Click({
        if ($vtState.Url) {
            try { Start-Process $vtState.Url; $statusTxt.Text = "VirusTotal hash sorgusu tarayıcıda açıldı (dosya yüklenmedi)." } catch { }
        }
    })

    # --- TAB 3: CANLI AĞ & FİREWALL ---
    $protectedFwProcs = '^(System|Idle|svchost|lsass|csrss|wininit|services|smss|dwm|MsMpEng|NisSrv|SecurityHealthService|spoolsv|dns|explorer|SearchHost|StartMenuExperienceHost)$'
    $refreshLiveNet = {
        $liveNetList.Items.Clear()
        $blockedCount = 0
        try {
            $fwRules = @()
            foreach ($fwPat in @("WinLab_Block_*", "MiniDebloat_Block_*")) {
                $fwRules += @(Get-NetFirewallRule -DisplayName $fwPat -ErrorAction SilentlyContinue)
            }
            foreach ($r in $fwRules) {
                $bName = $r.DisplayName -replace '^(?:WinLab|MiniDebloat)_Block_', ''
                $bProg = ""
                try {
                    $af = Get-NetFirewallApplicationFilter -AssociatedNetFirewallRule $r -ErrorAction SilentlyContinue | Select-Object -First 1
                    if ($af -and $af.Program) { $bProg = $af.Program }
                } catch {}
                [void]$liveNetList.Items.Add("[ENGELLİ] $bName  |  $bProg")
                $blockedCount++
            }
        } catch {}

        $conns = @(Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue | Select-Object -Unique OwningProcess)
        $seen = @{}; $activeCount = 0
        foreach ($c in $conns) {
            try {
                $pr = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
                if ($pr -and $pr.Path -and (-not $seen.ContainsKey($pr.Path))) {
                    $seen[$pr.Path] = $true
                    $tag = if ($pr.ProcessName -match $protectedFwProcs) { "[SİSTEM] " } else { "" }
                    [void]$liveNetList.Items.Add("$tag$($pr.ProcessName)  |  $($pr.Path)")
                    $activeCount++
                }
            } catch {}
        }
        $statusTxt.Text = "$activeCount aktif bağlantılı uygulama + $blockedCount engelli Firewall kuralı listelendi."
    }
    $dlg.FindName("LiveNetRefreshBtn").Add_Click($refreshLiveNet)
    $dlg.FindName("BlockExeFwBtn").Add_Click({
        if (-not $liveNetList.SelectedItem) { return }
        $rawItem = $liveNetList.SelectedItem.ToString()
        if ($rawItem.StartsWith("[ENGELLİ]")) { $fwActionTxt.Text = "Bu uygulama zaten engelli."; return }
        $parts = $rawItem.Split('|')
        $pName = ($parts[0] -replace '^\[SİSTEM\]\s*', '').Trim()
        $pPath = if ($parts.Count -gt 1) { $parts[1].Trim() } else { "" }
        if ($pName -match $protectedFwProcs) { $fwActionTxt.Text = "⛔ Kritik Windows sistem süreci engellenemez: $pName"; return }
        if (-not $pPath -or (-not (Test-Path -LiteralPath $pPath))) { $fwActionTxt.Text = "Geçerli uygulama yolu bulunamadı."; return }
        $ruleName = "WinLab_Block_$pName"
        try {
            if ((Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue) -or (Get-NetFirewallRule -DisplayName "MiniDebloat_Block_$pName" -ErrorAction SilentlyContinue)) { $fwActionTxt.Text = "ℹ $pName için Firewall engeli zaten mevcut."; return }
            New-NetFirewallRule -DisplayName $ruleName -Direction Outbound -Program $pPath -Action Block -ErrorAction Stop | Out-Null
            $fwActionTxt.Text = "✓ Firewall'da engellendi: $pName ($pPath)"
            & $refreshLiveNet
        } catch { $fwActionTxt.Text = "Hata: $($_.Exception.Message)" }
    })
    $dlg.FindName("UnblockExeFwBtn").Add_Click({
        if (-not $liveNetList.SelectedItem) { return }
        $rawItem = $liveNetList.SelectedItem.ToString()
        $pName = (($rawItem.Split('|')[0]) -replace '^\[(ENGELLİ|SİSTEM)\]\s*', '').Trim()
        try {
            Remove-NetFirewallRule -DisplayName "WinLab_Block_$pName" -ErrorAction SilentlyContinue
            Remove-NetFirewallRule -DisplayName "MiniDebloat_Block_$pName" -ErrorAction SilentlyContinue
            $fwActionTxt.Text = "✓ Firewall engeli kaldırıldı: $pName"
            & $refreshLiveNet
        } catch { $fwActionTxt.Text = "Hata: $($_.Exception.Message)" }
    })

    # --- TAB 4: DoH & WI-FI ŞİFRELERİ ---
    function Set-SystemDoH([string]$Name, [string[]]$Ips, [string]$DohTemplate = "") {
        Invoke-UiAsyncTask -OwnerWindow $dlg -StatusLabel $statusTxt -BusyText "DNS / DoH ayarlanıyor: $Name..." -Variables @{ Name = $Name; Ips = $Ips; DohTemplate = $DohTemplate } -WorkScript {
            $nics = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" })
            $build = [System.Environment]::OSVersion.Version.Build
            $dnscacheKey = "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters"
            foreach ($n in $nics) {
                if ($Ips.Count -eq 0) { Set-DnsClientServerAddress -InterfaceIndex $n.ifIndex -ResetServerAddresses -ErrorAction SilentlyContinue }
                else { Set-DnsClientServerAddress -InterfaceIndex $n.ifIndex -ServerAddresses $Ips -ErrorAction SilentlyContinue }
            }
            if ($build -ge 22000) {
                try {
                    if ($Ips.Count -eq 0) {
                        if (Test-Path -LiteralPath $dnscacheKey) { Set-ItemProperty -LiteralPath $dnscacheKey -Name "EnableAutoDoh" -Value 0 -Type DWord -ErrorAction SilentlyContinue }
                    } else {
                        if (-not (Test-Path -LiteralPath $dnscacheKey)) { New-Item -Path $dnscacheKey -Force | Out-Null }
                        Set-ItemProperty -LiteralPath $dnscacheKey -Name "EnableAutoDoh" -Value 2 -Type DWord -ErrorAction SilentlyContinue
                        if ($DohTemplate) {
                            foreach ($ip in $Ips) { netsh dns add encryption server=$ip dohtemplate=$DohTemplate autoupgrade=yes udpfallback=no 2>&1 | Out-Null }
                        }
                    }
                } catch {}
            }
            if ($Ips.Count -eq 0) { return "✓ DNS ayarları otomatik (DHCP) varsayılana döndürüldü." }
            return "✓ $Name DNS ($($Ips -join ', ')) aktif fiziksel adaptörlere uygulandı."
        } -OnCompleted {
            param($res, $err)
            $dohWifiBox.Text = if ($err -and (-not $res)) { "DNS hatası: $err" } else { "$res" }
            $statusTxt.Text = "DNS güncellendi: $Name"
        }
    }
    $dlg.FindName("DohCloudflareBtn").Add_Click({ Set-SystemDoH "Cloudflare DoH" @("1.1.1.1", "1.0.0.1") "https://cloudflare-dns.com/dns-query" })
    $dlg.FindName("DohQuad9Btn").Add_Click({ Set-SystemDoH "Quad9 DoH" @("9.9.9.9", "149.112.112.112") "https://dns.quad9.net/dns-query" })
    $dlg.FindName("DohAdguardBtn").Add_Click({ Set-SystemDoH "AdGuard DoH" @("94.140.14.14", "94.140.15.15") "https://dns.adguard-dns.com/dns-query" })
    $dlg.FindName("DohResetBtn").Add_Click({ Set-SystemDoH "DHCP Varsayılan" @() "" })

    $wifiScanBtn = $dlg.FindName("WifiScanBtn")
    $wifiScanBtn.Add_Click({
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $wifiScanBtn -StatusLabel $statusTxt -BusyText "Kayıtlı Wi-Fi profilleri ve şifreleri okunuyor..." -WorkScript {
            $prevEnc = [Console]::OutputEncoding
            try { $oemCp = [System.Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage; if ($oemCp -gt 0) { [Console]::OutputEncoding = [System.Text.Encoding]::GetEncoding($oemCp) } } catch {}
            try {
                $sb = New-Object System.Text.StringBuilder
                [void]$sb.AppendLine("=== KAYITLI WI-FI PROFİLLERİ & ŞİFRELERİ ===")
                $out = netsh wlan show profiles 2>$null
                $names = @($out | Select-String ":\s*(.+)$" | ForEach-Object { $_.Matches[0].Groups[1].Value.Trim() } | Where-Object { $_ -and $_ -notmatch 'User profiles|Kullanıcı profilleri|Profils utilisateurs' })
                if ($names.Count -eq 0) { [void]$sb.AppendLine("  Kayıtlı Wi-Fi profili bulunamadı.") }
                else {
                    foreach ($n in $names) {
                        $det = netsh wlan show profile name="$n" key=clear 2>$null
                        $keyLine = ($det | Select-String "Key Content|Anahtar İçeriği|Contenu de la clé" | Select-Object -First 1)
                        $pwd = if ($keyLine) { ($keyLine.ToString() -split ":", 2)[1].Trim() } else { "(Şifre yok / Açık ağ)" }
                        [void]$sb.AppendLine(("  • {0,-28}  Şifre: {1}" -f $n, $pwd))
                    }
                }
                return $sb.ToString()
            } finally { try { [Console]::OutputEncoding = $prevEnc } catch {} }
        } -OnCompleted {
            param($res, $err)
            $dohWifiBox.Text = if ($err -and (-not $res)) { "Wi-Fi okuma hatası: $err" } else { "$res" }
            $statusTxt.Text = "Wi-Fi profilleri okundu."
        }
    })
    $dlg.FindName("WifiExportBtn").Add_Click({
        if (-not $dohWifiBox.Text) { return }
        $warn = [System.Windows.MessageBox]::Show("Wi-Fi şifreleriniz düz metin TXT olarak kaydedilecektir. Devam edilsin mi?", "Hassas Veri Uyarısı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($warn -ne [System.Windows.MessageBoxResult]::Yes) { return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog; $sfd.Filter = "Metin Dosyası (*.txt)|*.txt"; $sfd.FileName = "WiFi_Sifre_Yedek_$(Get-Date -Format 'yyyyMMdd').txt"
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try { $dohWifiBox.Text | Set-Content -LiteralPath $sfd.FileName -Encoding UTF8 -ErrorAction Stop; $statusTxt.Text = "Wi-Fi yedek kaydedildi." } catch { $statusTxt.Text = "Hata: $($_.Exception.Message)" }
        }
    })

    # ==========================================================================
    # TAB 5: ORTAM BAZLI AĞ PROFİLLERİ (FAZ 4 #1)
    # ==========================================================================
    $netProfBackupBadge = $dlg.FindName("NetProfBackupBadge")
    $netProfBackupTxt   = $dlg.FindName("NetProfBackupTxt")
    $netProfGamingBtn   = $dlg.FindName("NetProfGamingBtn")
    $netProfHomeBtn     = $dlg.FindName("NetProfHomeBtn")
    $netProfCafeBtn     = $dlg.FindName("NetProfCafeBtn")
    $netProfRefreshBtn  = $dlg.FindName("NetProfRefreshBtn")
    $netProfRestoreBtn  = $dlg.FindName("NetProfRestoreBtn")
    $netProfLogBox      = $dlg.FindName("NetProfLogBox")

    $refreshNetProfileState = {
        $fnMap = & $packFuncs @("Get-CurrentNetEnvironmentState")
        Invoke-UiAsyncTask -OwnerWindow $dlg -RawOutput -Variables @{ FnMap = $fnMap; BakFile = $netProfBakFile } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-CurrentNetEnvironmentState -BackupFilePath $BakFile)
        } -OnCompleted {
            param($st, $err)
            if (-not $st) { return }
            if ($st.HasBackup) {
                $netProfBackupTxt.Text = "Yedek: $($st.BackupDisplayTime)"
                $netProfBackupBadge.Background = $br["OkBg"]; $netProfBackupBadge.BorderBrush = $br["OkBd"]; $netProfBackupTxt.Foreground = $br["OkFg"]
                $netProfRestoreBtn.IsEnabled = $true
            } else {
                $netProfBackupTxt.Text = "Yedek: İlk geçişte alınacak"
                $netProfRestoreBtn.IsEnabled = $false
            }
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== MEVCUT AĞ ORTAMI DURUMU ===")
            foreach ($ad in $st.Adapters) {
                $dMode = if ($ad.IsDhcpDns) { "DHCP" } else { "Statik" }
                [void]$sb.AppendLine("  Adaptör  : $($ad.InterfaceAlias) — DNS ($dMode): $($ad.DnsServers -join ', ')")
            }
            foreach ($pr in $st.Profiles) {
                [void]$sb.AppendLine("  Profil   : $($pr.Name) [$($pr.InterfaceAlias)] -> Kategori: $($pr.NetworkCategory)")
            }
            [void]$sb.AppendLine("  SMB Dosya/Yazıcı Paylaşımı : $($st.SmbEnabledCount)/$($st.SmbTotalCount) kural aktif")
            [void]$sb.AppendLine("  Ağ Keşfi (Discovery)       : $($st.DiscEnabledCount)/$($st.DiscTotalCount) kural aktif")
            $netProfLogBox.Text = $sb.ToString()
        }
    }

    $applyNetProfileAsync = {
        param([string]$ProfName, [string]$Label, $Btn)
        $fnMap = & $packFuncs @("Invoke-DiagExternalCmd", "Get-CurrentNetEnvironmentState", "Save-NetProfileBackup", "Apply-NetEnvironmentProfile")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $Btn -StatusLabel $statusTxt -BusyText "$Label uygulanıyor..." -RawOutput -Variables @{
            FnMap   = $fnMap
            Prof    = $ProfName
            BakFile = $netProfBakFile
        } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $logs = @(Apply-NetEnvironmentProfile -ProfileName $Prof -BackupFilePath $BakFile)
            return [PSCustomObject]@{ Logs = $logs }
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $netProfLogBox.Text = "=== $Label UYGULANDI ===`r`n  ✓ " + ($res.Logs -join "`r`n  ✓ ")
                $statusTxt.Text = "$Label uygulandı."
                Write-DebloatLog -Level "OK" -Message "[Ağ Profili] $Label uygulandı."
                & $refreshNetProfileState
            } else {
                $netProfLogBox.Text = "Profil uygulama hatası: $err"
            }
        }
    }

    $netProfGamingBtn.Add_Click({ & $applyNetProfileAsync "Gaming" "Oyun Modu" $netProfGamingBtn })
    $netProfHomeBtn.Add_Click({ & $applyNetProfileAsync "Home" "Ev Modu" $netProfHomeBtn })
    $netProfCafeBtn.Add_Click({ & $applyNetProfileAsync "SafeCafe" "Güvenli Kafe Modu" $netProfCafeBtn })
    $netProfRefreshBtn.Add_Click({ & $refreshNetProfileState })
    $netProfRestoreBtn.Add_Click({
        $ans = [System.Windows.MessageBox]::Show("İlk profil değişikliği öncesinde kaydedilen eski DNS, ağ kategorisi ve Firewall kurallarına dönmek istiyor musunuz?", "Eski Ağ Profiline Dön", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        $fnMap = & $packFuncs @("Invoke-DiagExternalCmd", "Restore-NetProfileBackup")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $netProfRestoreBtn -StatusLabel $statusTxt -BusyText "Eski ağ profili geri yükleniyor..." -RawOutput -Variables @{
            FnMap   = $fnMap
            BakFile = $netProfBakFile
        } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return [PSCustomObject]@{ Logs = @(Restore-NetProfileBackup -BackupFilePath $BakFile) }
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $netProfLogBox.Text = "=== ESKİ PROFİLE DÖNÜLDÜ ===`r`n  ✓ " + ($res.Logs -join "`r`n  ✓ ")
                $statusTxt.Text = "Eski ağ profili geri yüklendi."
                Write-DebloatLog -Level "OK" -Message "[Ağ Profili] Eski yedekten geri yüklendi."
                & $refreshNetProfileState
            } else { $netProfLogBox.Text = "Geri yükleme hatası: $err" }
        }
    })

    # ==========================================================================
    # TAB 6: SEÇMELİ HOSTS REKLAM & TELEMETRİ KALKANI (FAZ 4 #2)
    # ==========================================================================
    $hostsBackupTxt      = $dlg.FindName("HostsBackupTxt")
    $chkHostsTelemetry   = $dlg.FindName("ChkHostsTelemetry")
    $chkHostsAds         = $dlg.FindName("ChkHostsAds")
    $hostsTelBadge       = $dlg.FindName("HostsTelBadge")
    $hostsTelBadgeTxt    = $dlg.FindName("HostsTelBadgeTxt")
    $hostsAdsBadge       = $dlg.FindName("HostsAdsBadge")
    $hostsAdsBadgeTxt    = $dlg.FindName("HostsAdsBadgeTxt")
    $hostsApplyBtn       = $dlg.FindName("HostsApplyBtn")
    $hostsClearBlocksBtn = $dlg.FindName("HostsClearBlocksBtn")
    $hostsOpenFileBtn    = $dlg.FindName("HostsOpenFileBtn")
    $hostsRestoreOrigBtn = $dlg.FindName("HostsRestoreOrigBtn")
    $hostsLogBox         = $dlg.FindName("HostsLogBox")

    $refreshHostsState = {
        $st = Get-HostsShieldState -BackupFilePath $hostsBakFile
        if ($st.HasBackup) {
            $hostsBackupTxt.Text = "Orijinal Yedek: $($st.BackupDate)"
            $hostsRestoreOrigBtn.IsEnabled = $true
        } else {
            $hostsBackupTxt.Text = "Orijinal Yedek: İlk uygulamada alınır"
            $hostsRestoreOrigBtn.IsEnabled = $false
        }
        if ($st.TelemetryActive) {
            $hostsTelBadge.Background = $br["OkBg"]; $hostsTelBadge.BorderBrush = $br["OkBd"]; $hostsTelBadgeTxt.Foreground = $br["OkFg"]
            $hostsTelBadgeTxt.Text = "Aktif ($($st.TelemetryCount) kayıt)"
        } else {
            $hostsTelBadge.Background = $br["SurfaceBg"]; $hostsTelBadge.BorderBrush = $br["Border"]; $hostsTelBadgeTxt.Foreground = $br["Sub"]
            $hostsTelBadgeTxt.Text = "Kapalı"
        }
        if ($st.AdsActive) {
            $hostsAdsBadge.Background = $br["OkBg"]; $hostsAdsBadge.BorderBrush = $br["OkBd"]; $hostsAdsBadgeTxt.Foreground = $br["OkFg"]
            $hostsAdsBadgeTxt.Text = "Aktif ($($st.AdsCount) kayıt)"
        } else {
            $hostsAdsBadge.Background = $br["SurfaceBg"]; $hostsAdsBadge.BorderBrush = $br["Border"]; $hostsAdsBadgeTxt.Foreground = $br["Sub"]
            $hostsAdsBadgeTxt.Text = "Kapalı"
        }
    }

    $hostsApplyBtn.Add_Click({
        $enTel = [bool]$chkHostsTelemetry.IsChecked
        $enAds = [bool]$chkHostsAds.IsChecked
        if (-not ($enTel -or $enAds)) {
            [System.Windows.MessageBox]::Show("Lütfen etkinleştirmek için Telemetri veya Reklam Kalkanı kutucuğundan en az birini işaretleyin. Kaldırmak için 'Blokları Kaldır'ı kullanın.", "Hosts Kalkanı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            return
        }
        try {
            $st = Set-HostsShieldState -EnableTelemetry $enTel -EnableAds $enAds -BackupFilePath $hostsBakFile
            & $refreshHostsState
            $hostsLogBox.Text = "✓ hosts kalkanı güncellendi ve DNS önbelleği temizlendi.`r`n  Telemetri Bloğu: $(if ($st.TelemetryActive) { "Aktif ($($st.TelemetryCount) kayıt)" } else { "Kapalı" })`r`n  Reklam Bloğu   : $(if ($st.AdsActive) { "Aktif ($($st.AdsCount) kayıt)" } else { "Kapalı" })"
            $statusTxt.Text = "hosts kalkanı uygulandı."
            Write-DebloatLog -Level "OK" -Message "[Hosts Kalkanı] Güncellendi (Telemetri=$($st.TelemetryCount), Reklam=$($st.AdsCount))."
        } catch {
            $hostsLogBox.Text = "hosts yazılamadı: $($_.Exception.Message)"
        }
    })
    $hostsClearBlocksBtn.Add_Click({
        try {
            [void](Set-HostsShieldState -EnableTelemetry $false -EnableAds $false -BackupFilePath $hostsBakFile)
            & $refreshHostsState
            $hostsLogBox.Text = "✓ WinLab telemetri/reklam blokları hosts dosyasından temizlendi (özel satırlarınız korundu)."
            $statusTxt.Text = "hosts blokları temizlendi."
        } catch { $hostsLogBox.Text = "Temizleme hatası: $($_.Exception.Message)" }
    })
    $hostsRestoreOrigBtn.Add_Click({
        $ans = [System.Windows.MessageBox]::Show("hosts dosyası ilk kullanımda yedeklenen orijinal haline ($hostsBakFile) döndürülecek. Onaylıyor musunuz?", "Orijinal hosts'a Dön", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        try {
            [void](Restore-OriginalHostsFile -BackupFilePath $hostsBakFile)
            & $refreshHostsState
            $hostsLogBox.Text = "✓ Orijinal hosts dosyası geri yüklendi ve DNS önbelleği temizlendi."
            $statusTxt.Text = "Orijinal hosts geri yüklendi."
            Write-DebloatLog -Level "OK" -Message "[Hosts Kalkanı] Orijinal hosts geri yüklendi."
        } catch { $hostsLogBox.Text = "Geri yükleme hatası: $($_.Exception.Message)" }
    })
    $hostsOpenFileBtn.Add_Click({
        $hp = Join-Path $env:SystemRoot "System32\drivers\etc\hosts"
        if (Test-Path -LiteralPath $hp) { Start-Process notepad.exe "`"$hp`"" }
    })

    # ==========================================================================
    # TAB 7: TARAYICI GİZLİLİK & ÖNBELLEK MERKEZİ (FAZ 4 #3)
    # ==========================================================================
    $brwScanBtn       = $dlg.FindName("BrwScanBtn")
    $brwApplyPolBtn   = $dlg.FindName("BrwApplyPolBtn")
    $brwUndoPolBtn    = $dlg.FindName("BrwUndoPolBtn")
    $brwClearCacheBtn = $dlg.FindName("BrwClearCacheBtn")
    $brwListPanel     = $dlg.FindName("BrwListPanel")
    $brwLogBox        = $dlg.FindName("BrwLogBox")
    $brwRowsData      = @{ Rows = @() }

    $scanBrowsersAsync = {
        $brwListPanel.Children.Clear()
        $brwRowsData.Rows = @()
        $fnMap = & $packFuncs @("Get-BrowserPolicyCatalog", "Get-BrowserCacheFolders", "Get-BrowserCenterStatus")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $brwScanBtn -StatusLabel $statusTxt -BusyText "Kurulu tarayıcılar ve önbellek boyutları taranıyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return [PSCustomObject]@{ Items = @(Get-BrowserCenterStatus) }
        } -OnCompleted {
            param($res, $err)
            if (-not $res) { $brwLogBox.Text = "Tarama hatası: $err"; return }
            $list = New-Object System.Collections.ArrayList
            foreach ($b in @($res.Items)) {
                $card = New-Object System.Windows.Controls.Border
                $card.Background = $br["CardBg"]; $card.BorderBrush = $br["CardBd"]; $card.BorderThickness = New-Object System.Windows.Thickness(1)
                $card.CornerRadius = New-Object System.Windows.CornerRadius(6); $card.Padding = New-Object System.Windows.Thickness(12, 9, 12, 9); $card.Margin = New-Object System.Windows.Thickness(0, 0, 0, 6)

                $dock = New-Object System.Windows.Controls.DockPanel; $dock.LastChildFill = $true
                $rightSp = New-Object System.Windows.Controls.StackPanel; $rightSp.Orientation = "Horizontal"; $rightSp.VerticalAlignment = "Center"
                [System.Windows.Controls.DockPanel]::SetDock($rightSp, "Right")

                $polBd = New-Object System.Windows.Controls.Border; $polBd.CornerRadius = New-Object System.Windows.CornerRadius(4); $polBd.BorderThickness = New-Object System.Windows.Thickness(1); $polBd.Padding = New-Object System.Windows.Thickness(7, 2, 7, 2); $polBd.Margin = New-Object System.Windows.Thickness(0, 0, 6, 0)
                $polTxt = New-Object System.Windows.Controls.TextBlock; $polTxt.FontSize = 11; $polTxt.FontWeight = "SemiBold"
                if ($b.AppliedCount -eq $b.TotalCount) {
                    $polBd.Background = $br["OkBg"]; $polBd.BorderBrush = $br["OkBd"]; $polTxt.Foreground = $br["OkFg"]; $polTxt.Text = "Politika: $($b.AppliedCount)/$($b.TotalCount)"
                } elseif ($b.AppliedCount -gt 0) {
                    $polBd.Background = $br["WarnBg"]; $polBd.BorderBrush = $br["WarnBd"]; $polTxt.Foreground = $br["WarnFg"]; $polTxt.Text = "Kısmi: $($b.AppliedCount)/$($b.TotalCount)"
                } else {
                    $polBd.Background = $br["SurfaceBg"]; $polBd.BorderBrush = $br["Border"]; $polTxt.Foreground = $br["Sub"]; $polTxt.Text = "Varsayılan"
                }
                $polBd.Child = $polTxt
                [void]$rightSp.Children.Add($polBd)

                $cBd = New-Object System.Windows.Controls.Border; $cBd.CornerRadius = New-Object System.Windows.CornerRadius(4); $cBd.BorderThickness = New-Object System.Windows.Thickness(1); $cBd.Padding = New-Object System.Windows.Thickness(7, 2, 7, 2)
                $cBd.Background = $br["InfoBg"]; $cBd.BorderBrush = $br["InfoBd"]
                $cTxt = New-Object System.Windows.Controls.TextBlock; $cTxt.FontSize = 11; $cTxt.FontWeight = "SemiBold"; $cTxt.Foreground = $br["InfoFg"]; $cTxt.Text = "Önbellek: $($b.CacheMB) MB"
                $cBd.Child = $cTxt
                [void]$rightSp.Children.Add($cBd)
                [void]$dock.Children.Add($rightSp)

                $sp = New-Object System.Windows.Controls.StackPanel
                $instNote = if (-not $b.IsInstalled) { " (Kurulu Değil)" } elseif ($b.IsRunning) { " [ŞU AN AÇIK]" } else { " (Kurulu)" }
                $t1 = New-Object System.Windows.Controls.TextBlock; $t1.Text = "$($b.Name)$instNote"; $t1.FontWeight = "SemiBold"; $t1.Foreground = $br["Text"]
                $t2 = New-Object System.Windows.Controls.TextBlock; $t2.Text = "Politika Yolu: $($b.RegPath)"; $t2.FontSize = 10.5; $t2.Foreground = $br["Sub"]
                [void]$sp.Children.Add($t1); [void]$sp.Children.Add($t2)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.IsChecked = $false
                $cb.Content   = $sp
                $cb.VerticalContentAlignment = "Center"
                [void]$dock.Children.Add($cb)
                $card.Child = $dock
                [void]$brwListPanel.Children.Add($card)
                [void]$list.Add(@{ Info = $b; CheckBox = $cb })
            }
            $brwRowsData.Rows = @($list)
            $statusTxt.Text = "Tarayıcı durumu tarandı."
        }
    }

    $brwScanBtn.Add_Click({ & $scanBrowsersAsync })
    $brwApplyPolBtn.Add_Click({
        $ids = @($brwRowsData.Rows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Info.Id })
        if ($ids.Count -eq 0) { $brwLogBox.Text = "Önce en az bir tarayıcı seçin."; return }
        try {
            $logs = @(Set-BrowserPrivacyPolicies -BrowserIds $ids)
            $brwLogBox.Text = "✓ " + ($logs -join "`r`n✓ ")
            Write-DebloatLog -Level "OK" -Message "[Tarayıcılar] " + ($logs -join " | ")
            & $scanBrowsersAsync
        } catch { $brwLogBox.Text = "Politika hatası: $($_.Exception.Message)" }
    })
    $brwUndoPolBtn.Add_Click({
        $ids = @($brwRowsData.Rows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Info.Id })
        if ($ids.Count -eq 0) { $brwLogBox.Text = "Önce geri alınacak tarayıcıları seçin."; return }
        try {
            $logs = @(Set-BrowserPrivacyPolicies -BrowserIds $ids -Undo)
            $brwLogBox.Text = "✓ " + ($logs -join "`r`n✓ ")
            Write-DebloatLog -Level "INFO" -Message "[Tarayıcılar] Geri Alındı: " + ($logs -join " | ")
            & $scanBrowsersAsync
        } catch { $brwLogBox.Text = "Geri alma hatası: $($_.Exception.Message)" }
    })
    $brwClearCacheBtn.Add_Click({
        $picked = @($brwRowsData.Rows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Info })
        if ($picked.Count -eq 0) { $brwLogBox.Text = "Önce önbelleği temizlenecek tarayıcıları seçin."; return }
        $running = @($picked | Where-Object { $_.IsRunning } | ForEach-Object { $_.Name })
        if ($running.Count -gt 0) {
            $w = [System.Windows.MessageBox]::Show("Şu tarayıcılar şu an açık: $($running -join ', '). Açıkken kilitli önbellek dosyaları atlanacaktır. Yine de devam edilsin mi?", "Açık Tarayıcı Uyarısı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
            if ($w -ne [System.Windows.MessageBoxResult]::Yes) { return }
        }
        $ids = @($picked | ForEach-Object { $_.Id })
        $fnMap = & $packFuncs @("Get-BrowserPolicyCatalog", "Get-BrowserCacheFolders", "Clear-BrowserCaches")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $brwClearCacheBtn -StatusLabel $statusTxt -BusyText "Seçili tarayıcı önbellekleri temizleniyor..." -RawOutput -Variables @{ FnMap = $fnMap; Ids = $ids } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Clear-BrowserCaches -BrowserIds $Ids)
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $brwLogBox.Text = "✓ Önbellek temizlendi: $($res.FreedMB) MB açıldı ($($res.DeletedFiles) dosya silindi, $($res.SkippedLocked) kilitli dosya atlandı). Şifre ve çerezler korundu."
                Write-DebloatLog -Level "OK" -Message "[Tarayıcı Önbellek] $($res.FreedMB) MB temizlendi."
                & $scanBrowsersAsync
            } else { $brwLogBox.Text = "Temizlik hatası: $err" }
        }
    })

    # ==========================================================================
    # TAB 8: USB GEÇMİŞİ DEDEKTÖRÜ (USBSTOR) (FAZ 4 #6)
    # ==========================================================================
    $usbScanBtn      = $dlg.FindName("UsbScanBtn")
    $usbExportCsvBtn = $dlg.FindName("UsbExportCsvBtn")
    $usbExportTxtBtn = $dlg.FindName("UsbExportTxtBtn")
    $usbSummaryTxt   = $dlg.FindName("UsbSummaryTxt")
    $usbReportBox    = $dlg.FindName("UsbReportBox")
    $usbCache        = @{ Items = @() }

    $usbScanBtn.Add_Click({
        $usbReportBox.Text = "HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR arka planda taranıyor..."
        $fnMap = & $packFuncs @("Get-UsbHistoryReport")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $usbScanBtn -StatusLabel $statusTxt -BusyText "USB geçmişi (USBSTOR) taranıyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return [PSCustomObject]@{ Items = @(Get-UsbHistoryReport) }
        } -OnCompleted {
            param($res, $err)
            if (-not $res) { $usbReportBox.Text = "USB tarama hatası: $err"; return }
            $arr = @($res.Items)
            $usbCache.Items = $arr
            $usbSummaryTxt.Text = "Toplam $($arr.Count) USB depolama kaydı"
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== USB GEÇMİŞİ DEDEKTÖRÜ (HKLM\SYSTEM\CurrentControlSet\Enum\USBSTOR) ===")
            [void]$sb.AppendLine(("{0,-36} {1,-26} {2}" -f "Cihaz Adı", "Seri Numarası", "Son Bağlantı Zamanı"))
            [void]$sb.AppendLine(("-" * 92))
            if ($arr.Count -eq 0) {
                [void]$sb.AppendLine("  Kayıtlı USB depolama cihazı bulunmadı.")
            } else {
                foreach ($u in $arr) {
                    $nm = if ($u.DeviceName.Length -gt 34) { $u.DeviceName.Substring(0, 34) + ".." } else { $u.DeviceName }
                    $sn = if ($u.Serial.Length -gt 24) { $u.Serial.Substring(0, 24) + ".." } else { $u.Serial }
                    [void]$sb.AppendLine(("{0,-36} {1,-26} {2}" -f $nm, $sn, $u.LastSeen))
                }
            }
            $usbReportBox.Text = $sb.ToString()
            $statusTxt.Text = "USBSTOR geçmişi okundu ($($arr.Count) cihaz)."
        }
    })
    $usbExportCsvBtn.Add_Click({
        if ($usbCache.Items.Count -eq 0) { return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog; $sfd.Filter = "CSV Dosyası (*.csv)|*.csv"; $sfd.FileName = "USB_Gecmisi_$(Get-Date -Format 'yyyyMMdd').csv"
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try { $usbCache.Items | Select-Object DeviceName, Serial, LastSeen, InstanceId | Export-Csv -LiteralPath $sfd.FileName -NoTypeInformation -Encoding UTF8; $statusTxt.Text = "USB geçmişi CSV kaydedildi." } catch { $statusTxt.Text = "Hata: $($_.Exception.Message)" }
        }
    })
    $usbExportTxtBtn.Add_Click({
        if (-not $usbReportBox.Text) { return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog; $sfd.Filter = "Metin Dosyası (*.txt)|*.txt"; $sfd.FileName = "USB_Gecmisi_$(Get-Date -Format 'yyyyMMdd').txt"
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try { $usbReportBox.Text | Set-Content -LiteralPath $sfd.FileName -Encoding UTF8; $statusTxt.Text = "USB geçmişi TXT kaydedildi." } catch { $statusTxt.Text = "Hata: $($_.Exception.Message)" }
        }
    })

    # ==========================================================================
    # TAB 9: BAŞARISIZ GİRİŞ & RDP DENEMESİ (EVENT 4625) (FAZ 4 #7)
    # ==========================================================================
    $logonFilterCombo = $dlg.FindName("LogonFilterCombo")
    $logonScanBtn     = $dlg.FindName("LogonScanBtn")
    $logonExportBtn   = $dlg.FindName("LogonExportBtn")
    $logonSummaryTxt  = $dlg.FindName("LogonSummaryTxt")
    $logonListPanel   = $dlg.FindName("LogonListPanel")
    foreach ($lf in @("Tüm Başarısız Girişler", "Yalnızca RDP (Tip 10)", "Ağ & RDP (Tip 3 / 10)")) { [void]$logonFilterCombo.Items.Add($lf) }
    $logonFilterCombo.SelectedIndex = 0
    $logonCache = @{ Data = $null }

    $renderLogonEvents = {
        $logonListPanel.Children.Clear()
        $d = $logonCache.Data
        if (-not $d) { return }
        if ($d.ErrorNote) {
            $errTb = New-Object System.Windows.Controls.TextBlock; $errTb.Text = $d.ErrorNote; $errTb.Foreground = $br["WarnFg"]; $errTb.TextWrapping = "Wrap"; $errTb.Margin = New-Object System.Windows.Thickness(4, 12, 4, 0)
            [void]$logonListPanel.Children.Add($errTb); return
        }
        $evs = @($d.Events)
        if ($logonFilterCombo.SelectedIndex -eq 1) { $evs = @($evs | Where-Object { $_.IsRdp }) }
        elseif ($logonFilterCombo.SelectedIndex -eq 2) { $evs = @($evs | Where-Object { $_.LogonType -in @("3", "10") }) }

        if ($evs.Count -eq 0) {
            $okTb = New-Object System.Windows.Controls.TextBlock; $okTb.Text = "✓ Seçili filtrede son 30 günde başarısız giriş (Event 4625) kaydı bulunmadı."; $okTb.Foreground = $br["OkFg"]; $okTb.Margin = New-Object System.Windows.Thickness(4, 14, 4, 0)
            [void]$logonListPanel.Children.Add($okTb); return
        }
        foreach ($ev in $evs) {
            $card = New-Object System.Windows.Controls.Border
            $card.Background = $br["CardBg"]; $card.BorderBrush = if ($ev.IsRdp) { $br["ErrBd"] } else { $br["CardBd"] }
            $card.BorderThickness = New-Object System.Windows.Thickness(1); $card.CornerRadius = New-Object System.Windows.CornerRadius(6)
            $card.Padding = New-Object System.Windows.Thickness(11, 8, 11, 8); $card.Margin = New-Object System.Windows.Thickness(0, 0, 0, 5)

            $sp = New-Object System.Windows.Controls.StackPanel
            $t1 = New-Object System.Windows.Controls.TextBlock
            $t1.Text = "[$($ev.Date)]  $($ev.LogonLabel)  |  Kullanıcı: $($ev.User)"
            $t1.FontWeight = "SemiBold"; $t1.Foreground = if ($ev.IsRdp) { $br["ErrFg"] } else { $br["Text"] }
            $t2 = New-Object System.Windows.Controls.TextBlock
            $t2.Text = "Kaynak IP: $($ev.SourceIp)  ·  PC: $($ev.Workstation)  ·  Sebep: $($ev.Reason)"
            $t2.FontSize = 11.5; $t2.Foreground = $br["Sub"]; $t2.TextWrapping = "Wrap"; $t2.Margin = New-Object System.Windows.Thickness(0, 2, 0, 0)
            [void]$sp.Children.Add($t1); [void]$sp.Children.Add($t2)
            $card.Child = $sp
            [void]$logonListPanel.Children.Add($card)
        }
    }

    $logonFilterCombo.Add_SelectionChanged({ & $renderLogonEvents })
    $logonScanBtn.Add_Click({
        $fnMap = & $packFuncs @("Get-FailedLogonEvents")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $logonScanBtn -StatusLabel $statusTxt -BusyText "Security Event ID 4625 kayıtları taranıyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-FailedLogonEvents -Days 30 -MaxEvents 100)
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $logonCache.Data = $res
                $logonSummaryTxt.Text = "Toplam: $($res.Total) · RDP Denemesi: $($res.RdpCount)"
                & $renderLogonEvents
                $statusTxt.Text = "Event 4625 taraması tamamlandı."
            } else { $logonSummaryTxt.Text = "Hata: $err" }
        }
    })
    $logonExportBtn.Add_Click({
        if (-not $logonCache.Data -or $logonCache.Data.Events.Count -eq 0) { return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog; $sfd.Filter = "Metin Dosyası (*.txt)|*.txt"; $sfd.FileName = "Event4625_Giris_$(Get-Date -Format 'yyyyMMdd').txt"
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $lines = @($logonCache.Data.Events | ForEach-Object { "[$($_.Date)] [$($_.LogonLabel)] User=$($_.User) IP=$($_.SourceIp) PC=$($_.Workstation) -> $($_.Reason)" })
            try { $lines | Set-Content -LiteralPath $sfd.FileName -Encoding UTF8; $statusTxt.Text = "Event 4625 raporu kaydedildi." } catch { }
        }
    })

    # ==========================================================================
    # TAB 10: DERİN KALICILIK (PERSISTENCE) TARAYICISI (FAZ 4 #8)
    # ==========================================================================
    $persScanBtn    = $dlg.FindName("PersScanBtn")
    $persExportBtn  = $dlg.FindName("PersExportBtn")
    $persSummaryTxt = $dlg.FindName("PersSummaryTxt")
    $persListPanel  = $dlg.FindName("PersListPanel")
    $persCache      = @{ Data = $null }

    $persScanBtn.Add_Click({
        $persListPanel.Children.Clear()
        $fnMap = & $packFuncs @("Get-DeepPersistenceReport")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $persScanBtn -StatusLabel $statusTxt -BusyText "WMI Event Subscriptions, IFEO Debugger ve AppInit_DLLs taranıyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-DeepPersistenceReport)
        } -OnCompleted {
            param($res, $err)
            if (-not $res) { $persSummaryTxt.Text = "Tarama hatası: $err"; return }
            $persCache.Data = $res
            $persSummaryTxt.Text = "Şüpheli: $($res.Suspicious) · Toplam Bulgu: $($res.TotalFindings) (Standart WMI atlandı: $($res.StdWmiSkipped))"
            if ($res.Findings.Count -eq 0) {
                $ok = New-Object System.Windows.Controls.TextBlock
                $ok.Text = "✓ Temiz! Standart dışı WMI Event Subscription, IFEO Debugger veya AppInit_DLLs kaydı bulunmadı."
                $ok.Foreground = $br["OkFg"]; $ok.FontSize = 12.5; $ok.Margin = New-Object System.Windows.Thickness(4, 14, 4, 0)
                [void]$persListPanel.Children.Add($ok)
                $statusTxt.Text = "Derin kalıcılık taraması temiz çıktı."
                return
            }
            foreach ($f in $res.Findings) {
                $isHigh = ($f.Severity -eq "YÜKSEK RİSK")
                $isInfo = ($f.Severity -eq "BİLGİ")
                $card = New-Object System.Windows.Controls.Border
                $card.Background = $br["CardBg"]
                $card.BorderBrush = if ($isHigh) { $br["ErrBd"] } elseif ($isInfo) { $br["Border"] } else { $br["WarnBd"] }
                $card.BorderThickness = New-Object System.Windows.Thickness(1); $card.CornerRadius = New-Object System.Windows.CornerRadius(6)
                $card.Padding = New-Object System.Windows.Thickness(11, 8, 11, 8); $card.Margin = New-Object System.Windows.Thickness(0, 0, 0, 6)

                $sp = New-Object System.Windows.Controls.StackPanel
                $t1 = New-Object System.Windows.Controls.TextBlock
                $t1.Text = "[$($f.Severity)]  $($f.Vector)  —  $($f.Name)"
                $t1.FontWeight = "SemiBold"
                $t1.Foreground = if ($isHigh) { $br["ErrFg"] } elseif ($isInfo) { $br["InfoFg"] } else { $br["WarnFg"] }
                $t2 = New-Object System.Windows.Controls.TextBlock
                $t2.Text = $f.Detail; $t2.FontSize = 11.5; $t2.Foreground = $br["Sub"]; $t2.TextWrapping = "Wrap"; $t2.Margin = New-Object System.Windows.Thickness(0, 3, 0, 0)
                [void]$sp.Children.Add($t1); [void]$sp.Children.Add($t2)
                $card.Child = $sp
                [void]$persListPanel.Children.Add($card)
            }
            $statusTxt.Text = "Derin kalıcılık taraması tamamlandı ($($res.Suspicious) şüpheli)."
        }
    })
    $persExportBtn.Add_Click({
        if (-not $persCache.Data) { return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog; $sfd.Filter = "Metin Dosyası (*.txt)|*.txt"; $sfd.FileName = "Derin_Kalicilik_$(Get-Date -Format 'yyyyMMdd').txt"
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $lines = @($persCache.Data.Findings | ForEach-Object { "[$($_.Severity)] $($_.Vector) :: $($_.Name) -> $($_.Detail)" })
            if ($lines.Count -eq 0) { $lines = @("Temiz — Şüpheli WMI/IFEO/AppInit_DLLs kaydı bulunmadı.") }
            try { $lines | Set-Content -LiteralPath $sfd.FileName -Encoding UTF8; $statusTxt.Text = "Kalıcılık raporu kaydedildi." } catch { }
        }
    })

    # ==========================================================================
    # TAB 11: AÇIK PORT / SMB & CANLI LOCALHOST PORT YÖNETİCİSİ (FAZ 4 #9)
    # ==========================================================================
    $portFilterCombo = $dlg.FindName("PortFilterCombo")
    $portScanBtn     = $dlg.FindName("PortScanBtn")
    $portKillProcBtn = $dlg.FindName("PortKillProcBtn")
    $portListBox     = $dlg.FindName("PortListBox")
    $smbSharesBox    = $dlg.FindName("SmbSharesBox")
    foreach ($pf in @("Tüm Dinleyen Portlar", "Dışa Açık (0.0.0.0 / ::)", "Localhost & Dev Portları")) { [void]$portFilterCombo.Items.Add($pf) }
    $portFilterCombo.SelectedIndex = 0
    $portCache = @{ Data = $null }

    $renderPortList = {
        $portListBox.Items.Clear()
        $portKillProcBtn.IsEnabled = $false
        $d = $portCache.Data
        if (-not $d) { return }
        $arr = @($d.Ports)
        if ($portFilterCombo.SelectedIndex -eq 1) { $arr = @($arr | Where-Object { $_.IsExternal }) }
        elseif ($portFilterCombo.SelectedIndex -eq 2) { $arr = @($arr | Where-Object { (-not $_.IsExternal) -or $_.IsDevPort }) }

        foreach ($p in $arr) {
            $lbi = New-Object System.Windows.Controls.ListBoxItem
            $lbi.Tag = $p
            $dock = New-Object System.Windows.Controls.DockPanel
            $right = New-Object System.Windows.Controls.TextBlock
            $right.FontSize = 11; $right.VerticalAlignment = "Center"
            if ($p.Policy -eq "Protected") { $right.Text = "🔒 Sistem Korumalı"; $right.Foreground = $br["Sub"] }
            else { $right.Text = "Kullanıcı Süreci"; $right.Foreground = $br["OkFg"] }
            [System.Windows.Controls.DockPanel]::SetDock($right, "Right")
            [void]$dock.Children.Add($right)

            $left = New-Object System.Windows.Controls.TextBlock
            $devTag = if ($p.IsDevPort) { " [DEV]" } else { "" }
            $left.Text = "Port $($p.Port)$devTag   |   $($p.Scope)   |   $($p.ProcessName) (PID $($p.ProcessId))"
            $left.FontFamily = New-Object System.Windows.Media.FontFamily("Cascadia Mono, Consolas"); $left.FontSize = 11.5
            $left.Foreground = if ($p.IsDevPort) { $br["InfoFg"] } elseif ($p.IsExternal) { $br["WarnFg"] } else { $br["Text"] }
            [void]$dock.Children.Add($left)
            $lbi.Content = $dock
            [void]$portListBox.Items.Add($lbi)
        }
    }

    $portFilterCombo.Add_SelectionChanged({ & $renderPortList })
    $portListBox.Add_SelectionChanged({
        $sel = $portListBox.SelectedItem
        $portKillProcBtn.IsEnabled = ($null -ne $sel -and $null -ne $sel.Tag -and $sel.Tag.Policy -eq "KillOrRestart")
    })

    $scanPortsAsync = {
        $fnMap = & $packFuncs @("Test-ProtectedSystemProcess", "Get-OpenPortsAndSmbReport")
        $curPid = $PID
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $portScanBtn -StatusLabel $statusTxt -BusyText "Dinleyen portlar ve SMB paylaşımları taranıyor..." -RawOutput -Variables @{ FnMap = $fnMap; CurPid = $curPid } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-OpenPortsAndSmbReport -CurrentPid $CurPid)
        } -OnCompleted {
            param($res, $err)
            if (-not $res) { $smbSharesBox.Text = "Tarama hatası: $err"; return }
            $portCache.Data = $res
            & $renderPortList
            $sb = New-Object System.Text.StringBuilder
            if ($res.Shares.Count -eq 0) { [void]$sb.AppendLine("Aktif SMB paylaşımı bulunmadı.") }
            else {
                foreach ($s in $res.Shares) {
                    $tag = if ($s.IsCustom) { "[ÖZEL PAYLAŞIM ⚠]" } else { "[Varsayılan]" }
                    [void]$sb.AppendLine("$tag $($s.Name)  ->  $($s.Path)  ($($s.Description))")
                }
            }
            $smbSharesBox.Text = $sb.ToString()
            $statusTxt.Text = "$($res.Ports.Count) dinleyen port ve $($res.Shares.Count) SMB paylaşımı tarandı."
        }
    }
    $portScanBtn.Add_Click({ & $scanPortsAsync })
    $portKillProcBtn.Add_Click({
        $sel = $portListBox.SelectedItem
        if (-not $sel -or -not $sel.Tag -or $sel.Tag.Policy -ne "KillOrRestart") { return }
        $it = $sel.Tag
        $ans = [System.Windows.MessageBox]::Show("Port $($it.Port) dinleyen '$($it.ProcessName)' (PID $($it.ProcessId)) sürecini sonlandırmak istiyor musunuz?", "Süreç Sonlandırma Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        try {
            Stop-Process -Id $it.ProcessId -Force -ErrorAction Stop
            $statusTxt.Text = "Süreç sonlandırıldı: $($it.ProcessName) (Port $($it.Port))"
            Write-DebloatLog -Level "OK" -Message "[Port Yöneticisi] Sonlandırıldı: $($it.ProcessName) PID $($it.ProcessId) (Port $($it.Port))"
            & $scanPortsAsync
        } catch {
            [System.Windows.MessageBox]::Show("Süreç sonlandırılamadı: $($_.Exception.Message)", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
        }
    })

    # ==========================================================================
    # TAB 12: WI-FI KANAL ÇAKIŞMASI & 5/6 GHZ ANALİZCİSİ (FAZ 4 #10)
    # ==========================================================================
    $wifiChScanBtn    = $dlg.FindName("WifiChScanBtn")
    $wifiChRecTxt     = $dlg.FindName("WifiChRecTxt")
    $wifiBandLabelTxt = $dlg.FindName("WifiBandLabelTxt")
    $cmbWifiBand      = $dlg.FindName("CmbWifiBand")
    $btnApplyWifiBand = $dlg.FindName("BtnApplyWifiBand")
    $wifiChReportBox  = $dlg.FindName("WifiChReportBox")
    $wifiBandState    = @{ Adapter = ""; PropName = "" }

    $wifiChScanBtn.Add_Click({
        $wifiChReportBox.Text = "Çevredeki Wi-Fi ağları (BSSID) ve kart bant tercihleri taranıyor..."
        $fnMap = & $packFuncs @("Invoke-DiagExternalCmd", "Get-WifiChannelAnalysis", "Get-WifiPreferredBandState")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $wifiChScanBtn -StatusLabel $statusTxt -BusyText "Wi-Fi kanal çakışması analiz ediliyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $ch = Get-WifiChannelAnalysis
            $bd = Get-WifiPreferredBandState
            return [PSCustomObject]@{ Channels = $ch; Band = $bd }
        } -OnCompleted {
            param($res, $err)
            if (-not $res) { $wifiChReportBox.Text = "Wi-Fi analiz hatası: $err"; return }
            $c = $res.Channels; $b = $res.Band
            if ($c.TotalBssid -gt 0) {
                $wifiChRecTxt.Text = "En Boş Öneri -> 2.4 GHz: Kanal $($c.Best24Channel)  |  5 GHz: Kanal $($c.Best5Channel)"
            } else {
                $wifiChRecTxt.Text = "Çevrede Wi-Fi ağı algılanmadı"
            }

            $cmbWifiBand.Items.Clear()
            if ($b.Supported -and $b.ValidValues.Count -gt 0) {
                $wifiBandState.Adapter  = $b.AdapterName
                $wifiBandState.PropName = $b.DisplayName
                $wifiBandLabelTxt.Text  = "$($b.AdapterName) — $($b.DisplayName):"
                foreach ($v in $b.ValidValues) { [void]$cmbWifiBand.Items.Add($v) }
                $cmbWifiBand.SelectedItem = $b.CurrentValue
                $cmbWifiBand.IsEnabled = $true
                $btnApplyWifiBand.IsEnabled = $true
            } else {
                $wifiBandLabelTxt.Text = "Preferred Band: Bu sistemde destekleyen aktif Wi-Fi kartı bulunmadı"
                $cmbWifiBand.IsEnabled = $false
                $btnApplyWifiBand.IsEnabled = $false
            }

            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== WI-FI KANAL ÇAKIŞMASI & 5/6 GHZ ANALİZİ ===")
            if ($c.Note) {
                [void]$sb.AppendLine("  ℹ $($c.Note)")
            } else {
                [void]$sb.AppendLine("  Algılanan BSSID : $($c.TotalBssid)  (2.4 GHz: $($c.Count24) · 5/6 GHz: $($c.Count5))")
                [void]$sb.AppendLine("  2.4 GHz Çakışma Skorları -> Kanal 1: $($c.Scores24[1]) · Kanal 6: $($c.Scores24[6]) · Kanal 11: $($c.Scores24[11])  ==> ÖNERİ: Kanal $($c.Best24Channel)")
                [void]$sb.AppendLine("  5 GHz Önerilen En Boş Kanal ==> Kanal $($c.Best5Channel)")
                [void]$sb.AppendLine("")
                [void]$sb.AppendLine(("{0,-26} {1,-9} {2,6} {3,8}  {4}" -f "SSID", "Bant", "Kanal", "Sinyal", "BSSID"))
                [void]$sb.AppendLine(("-" * 74))
                foreach ($n in $c.Networks) {
                    $sName = if ($n.Ssid.Length -gt 24) { $n.Ssid.Substring(0, 24) + ".." } else { $n.Ssid }
                    [void]$sb.AppendLine(("{0,-26} {1,-9} {2,6} {3,7}%  {4}" -f $sName, $n.Band, $n.Channel, $n.Signal, $n.Bssid))
                }
            }
            $wifiChReportBox.Text = $sb.ToString()
            $statusTxt.Text = "Wi-Fi kanal analizi tamamlandı."
        }
    })
    $btnApplyWifiBand.Add_Click({
        if (-not $wifiBandState.Adapter -or (-not $cmbWifiBand.SelectedItem)) { return }
        try {
            $val = [string]$cmbWifiBand.SelectedItem
            [void](Set-WifiPreferredBand -AdapterName $wifiBandState.Adapter -DisplayName $wifiBandState.PropName -DisplayValue $val)
            $statusTxt.Text = "Wi-Fi bant tercihi güncellendi: $val"
            Write-DebloatLog -Level "OK" -Message "[Wi-Fi] $($wifiBandState.Adapter) Preferred Band -> $val"
        } catch {
            [System.Windows.MessageBox]::Show("Bant tercihi uygulanamadı: $($_.Exception.Message)", "Wi-Fi Bant", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
        }
    })

    # ==========================================================================
    # TAB 13: MTR HOP (ConcurrentQueue) / BUFFERBLOAT & DNS/VPN SIZINTI (FAZ 4 #11)
    # ==========================================================================
    $txtMtrTarget   = $dlg.FindName("TxtMtrTarget")
    $btnStartMtr    = $dlg.FindName("BtnStartMtr")
    $btnStopMtr     = $dlg.FindName("BtnStopMtr")
    $btnBufferbloat = $dlg.FindName("BtnBufferbloat")
    $btnDnsLeak     = $dlg.FindName("BtnDnsLeak")
    $mtrProgBar     = $dlg.FindName("MtrProgressBar")
    $mtrReportBox   = $dlg.FindName("MtrReportBox")
    $mtrSummaryTxt  = $dlg.FindName("MtrSummaryTxt")

    $mtrState = [hashtable]::Synchronized(@{
        Running    = $false
        CancelFlag = $false
        Queue      = (New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]')
        WorkerPS   = $null
        WorkerRS   = $null
        Timer      = $null
    })

    $btnStartMtr.Add_Click({
        if ($mtrState.Running) { return }
        $target = $txtMtrTarget.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($target)) { $target = "1.1.1.1"; $txtMtrTarget.Text = $target }

        $mtrState.Running    = $true
        $mtrState.CancelFlag = $false
        $dummy = $null; while ($mtrState.Queue.TryDequeue([ref]$dummy)) { }
        $btnStartMtr.IsEnabled = $false
        $btnStopMtr.Visibility = [System.Windows.Visibility]::Visible
        $mtrProgBar.Value      = 0
        $mtrReportBox.Text     = "=== MTR HOP GECİKME & PAKET KAYBI ANALİZİ ($target) ===`r`n" + ("{0,-5} {1,-18} {2,10} {3,10}  {4}" -f "Hop", "IP Adresi", "Ort. ms", "Kayıp %", "Durum") + "`r`n" + ("-" * 62) + "`r`n"
        $mtrSummaryTxt.Text    = "Hop düğümleri izleniyor (TTL 1..20)..."

        $rs = [runspacefactory]::CreateRunspace($Host)
        $rs.ApartmentState = "STA"
        $rs.ThreadOptions  = "ReuseThread"
        $rs.Open()
        $rs.SessionStateProxy.SetVariable("mtrState", $mtrState)
        $rs.SessionStateProxy.SetVariable("targetHost", $target)

        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        $mtrState.WorkerPS = $ps
        $mtrState.WorkerRS = $rs

        [void]$ps.AddScript({
            $pinger = New-Object System.Net.NetworkInformation.Ping
            $buf = [System.Text.Encoding]::ASCII.GetBytes("WinLabMTRTestPacket1234567890123")
            try {
                $targetIp = $targetHost
                try {
                    $ips = [System.Net.Dns]::GetHostAddresses($targetHost) | Where-Object { $_.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork } | Select-Object -First 1
                    if ($ips) { $targetIp = $ips.IPAddressToString }
                } catch { }

                for ($ttl = 1; $ttl -le 20; $ttl++) {
                    if ($mtrState.CancelFlag) {
                        $mtrState.Queue.Enqueue([PSCustomObject]@{ Kind = "Line"; Text = "[İPTAL] Kullanıcı tarafından durduruldu." })
                        break
                    }
                    $opts = New-Object System.Net.NetworkInformation.PingOptions($ttl, $true)
                    $hopIp = "*"; $reached = $false; $rtts = New-Object System.Collections.ArrayList; $lost = 0
                    for ($p = 0; $p -lt 3; $p++) {
                        if ($mtrState.CancelFlag) { break }
                        try {
                            $rep = $pinger.Send($targetIp, 1200, $buf, $opts)
                            if ($rep.Status -eq "TtlExpired" -or $rep.Status -eq "Success") {
                                if ($rep.Address) { $hopIp = $rep.Address.ToString() }
                                [void]$rtts.Add([double]$rep.RoundtripTime)
                                if ($rep.Status -eq "Success") { $reached = $true }
                            } else {
                                $lost++
                            }
                        } catch { $lost++ }
                    }
                    $avgTxt  = if ($rtts.Count -gt 0) { "$([math]::Round((($rtts | Measure-Object -Average).Average), 1)) ms" } else { "—" }
                    $lossPct = [math]::Round(($lost / 3.0) * 100, 0)
                    $stTxt   = if ($reached) { "HEDEF ULAŞILDI" } elseif ($lossPct -eq 100) { "Yanıt Yok (ICMP kapalı olabilir)" } elseif ($lossPct -gt 0) { "⚠ Paket Kaybı!" } else { "OK" }
                    $line = ("{0,-5} {1,-18} {2,10} {3,9}%  {4}" -f $ttl, $hopIp, $avgTxt, $lossPct, $stTxt)
                    $mtrState.Queue.Enqueue([PSCustomObject]@{ Kind = "Line"; Text = $line })
                    $pct = if ($reached) { 100 } else { [int]([math]::Round(($ttl / 20.0) * 100)) }
                    $mtrState.Queue.Enqueue([PSCustomObject]@{ Kind = "Pct"; Value = $pct })
                    if ($reached) { break }
                }
            } catch {
                $mtrState.Queue.Enqueue([PSCustomObject]@{ Kind = "Line"; Text = "[HATA] MTR çalışamadı: $($_.Exception.Message)" })
            } finally {
                try { $pinger.Dispose() } catch { }
            }
        })

        $handle = $ps.BeginInvoke()
        $mTimer = New-Object System.Windows.Threading.DispatcherTimer
        $mTimer.Interval = [TimeSpan]::FromMilliseconds(100)
        $mtrState.Timer  = $mTimer
        $mCtx = @{ PS = $ps; RS = $rs; Handle = $handle; Timer = $mTimer }

        $mTimer.Add_Tick({
            $ev = $null
            $sbM = $null
            while ($mtrState.Queue.TryDequeue([ref]$ev)) {
                if ($ev.Kind -eq "Line") {
                    if ($null -eq $sbM) { $sbM = New-Object System.Text.StringBuilder }
                    [void]$sbM.AppendLine($ev.Text)
                } elseif ($ev.Kind -eq "Pct") {
                    $mtrProgBar.Value = $ev.Value
                }
            }
            if ($null -ne $sbM) {
                $mtrReportBox.AppendText($sbM.ToString())
                $mtrReportBox.ScrollToEnd()
            }
            if ($mCtx.Handle.IsCompleted -or $dlg.Dispatcher.HasShutdownStarted) {
                $mCtx.Timer.Stop()
                try { $null = $mCtx.PS.EndInvoke($mCtx.Handle) } catch { }
                try { $mCtx.PS.Dispose() } catch { }
                try { $mCtx.RS.Close(); $mCtx.RS.Dispose() } catch { }
                $mtrState.WorkerPS = $null; $mtrState.WorkerRS = $null; $mtrState.Timer = $null
                $mtrState.Running  = $false
                if (-not $dlg.Dispatcher.HasShutdownStarted) {
                    $btnStartMtr.IsEnabled = $true
                    $btnStopMtr.Visibility = [System.Windows.Visibility]::Collapsed
                    $mtrSummaryTxt.Text    = "MTR hop analizi tamamlandı."
                    $statusTxt.Text        = "MTR hop analizi tamamlandı."
                }
            }
        }.GetNewClosure())
        $mTimer.Start()
    })
    $btnStopMtr.Add_Click({ $mtrState.CancelFlag = $true; $mtrSummaryTxt.Text = "Durduruluyor..." })

    $btnBufferbloat.Add_Click({
        $mtrReportBox.Text  = "Bufferbloat testi çalışıyor (boşta ping vs indirme yükü altında ping — ~8 sn)..."
        $mtrProgBar.IsIndeterminate = $true
        $fnMap = & $packFuncs @("Invoke-BufferbloatTest")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $btnBufferbloat -StatusLabel $statusTxt -BusyText "Bufferbloat testi çalışıyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Invoke-BufferbloatTest)
        } -OnCompleted {
            param($res, $err)
            $mtrProgBar.IsIndeterminate = $false; $mtrProgBar.Value = 100
            if ($res) {
                $mtrReportBox.Text  = "=== BUFFERBLOAT GECİKME TESTİ SONUCU ===`r`n`r`n  $($res.Message)`r`n`r`nNot: Yük altında ping artışı (+Δ ms) 30 ms altındaysa çevrimiçi oyunlarda ağ şişmesi (bufferbloat) yaşamazsınız."
                $mtrSummaryTxt.Text = $res.Message
            } else { $mtrReportBox.Text = "Bufferbloat test hatası: $err" }
        }
    })

    $btnDnsLeak.Add_Click({
        $mtrReportBox.Text  = "Aktif DNS sunucuları, VPN adaptörleri ve genel IPv4/IPv6 sızıntısı kontrol ediliyor..."
        $mtrProgBar.IsIndeterminate = $true
        $fnMap = & $packFuncs @("Get-DnsVpnLeakReport")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $btnDnsLeak -StatusLabel $statusTxt -BusyText "DNS / VPN / IPv6 sızıntı kontrolü yapılıyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-DnsVpnLeakReport)
        } -OnCompleted {
            param($res, $err)
            $mtrProgBar.IsIndeterminate = $false; $mtrProgBar.Value = 100
            if (-not $res) { $mtrReportBox.Text = "Sızıntı kontrol hatası: $err"; return }
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== DNS / VPN & IPv4/IPv6 SIZINTI RAPORU ===")
            [void]$sb.AppendLine("  Genel IPv4        : $($res.PublicIPv4)")
            [void]$sb.AppendLine("  Genel IPv6        : $($res.PublicIPv6)")
            [void]$sb.AppendLine("  VPN Adaptörü      : $(if ($res.VpnActive) { 'AKTİF (' + ($res.VpnAdapters -join ', ') + ')' } else { 'Algılanmadı' })")
            [void]$sb.AppendLine("  IPv6 Etkin Kart   : $(if ($res.Ipv6EnabledNics.Count -gt 0) { $res.Ipv6EnabledNics -join ', ' } else { 'Yok' })")
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[AKTİF ADAPTÖR DNS SUNUCULARI]")
            foreach ($d in $res.DnsSummary) { [void]$sb.AppendLine("  • $d") }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[DEĞERLENDİRME]")
            foreach ($w in $res.Warnings) { [void]$sb.AppendLine("  $w") }
            $mtrReportBox.Text  = $sb.ToString()
            $mtrSummaryTxt.Text = "DNS/VPN sızıntı kontrolü tamamlandı."
        }
    })

    # --- KAPANIŞ & BAŞLANGIÇ OLAYLARI ---
    $dlg.FindName("PrivCloseBtn").Add_Click({ $dlg.Close() })
    $dlg.Add_Closing({
        $mtrState.CancelFlag = $true
        if ($mtrState.Timer) { try { $mtrState.Timer.Stop() } catch { } }
        if ($mtrState.WorkerPS) { try { $mtrState.WorkerPS.BeginStop($null, $null) | Out-Null; $mtrState.WorkerPS.Dispose() } catch { } }
        if ($mtrState.WorkerRS) { try { $mtrState.WorkerRS.Close(); $mtrState.WorkerRS.Dispose() } catch { } }
        $mtrState.Running = $false
    })

    $dlg.Add_ContentRendered({
        & $runPrivacyAudit
        & $refreshAppPerms
        & $refreshHostsState
        if ($InitialTab -eq 5) { & $refreshNetProfileState }
        elseif ($InitialTab -eq 7) { & $scanBrowsersAsync }
    })

    [void]$dlg.ShowDialog()
}
