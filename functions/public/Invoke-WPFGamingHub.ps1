function Invoke-WPFGamingHub {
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
        ComboHover  = if ($isLight) { "#DCFCE7" } else { "#1E3326" }
        Accent      = if ($isLight) { "#16A34A" } else { "#4ADE80" }
        AccentHover = if ($isLight) { "#15803D" } else { "#6EE79A" }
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
        Title="WinLab — Oyuncu Stüdyosu &amp; Donanım Lab"
        Width="1040" Height="730" MinWidth="880" MinHeight="610"
        WindowStartupLocation="CenterOwner" Background="$($t.WinBg)" Foreground="$($t.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
        <Style x:Key="GamePrimaryBtn" TargetType="Button">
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

        <Style x:Key="GameSecBtn" TargetType="Button">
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
                                <ColumnDefinition Width="188"/>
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
            <Setter Property="Padding" Value="10,8"/>
            <Setter Property="Margin" Value="0,0,0,3"/>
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
    </Window.Resources>

    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" Margin="0,0,0,10">
            <TextBlock Text="Oyuncu Stüdyosu &amp; Donanım Test Lab" FontSize="19" FontWeight="SemiBold" Foreground="$($t.Accent)"/>
            <TextBlock Text="Redist/DirectX, Turbo Modu, Ping &amp; NIC, .exe/Defender, USB/Save, Gizli CPU Güç &amp; Sıcaklık Stüdyosu, Mouse Hz/Çift Tık ve Ölü Piksel/IPS Glow Testi."
                       FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,2,0,0"/>
        </StackPanel>

        <TabControl Name="GameTabControl" Grid.Row="1">
            <!-- TAB 0: REDIST & PLATFORMLAR -->
            <TabItem Header="Redist &amp; Platformlar">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <Button Name="GamePickRedistsBtn" Content="Tüm Redist &amp; DirectPlay" Style="{StaticResource GameSecBtn}" Foreground="$($t.OkFg)" Margin="0,0,6,0"/>
                            <Button Name="GamePickCoreLaunchersBtn" Content="Steam + Epic + Discord" Style="{StaticResource GameSecBtn}" Foreground="$($t.InfoFg)" Margin="0,0,6,0"/>
                            <Button Name="GameClearBtn" Content="Temizle" Style="{StaticResource GameSecBtn}"/>
                        </StackPanel>
                        <Button Name="GameInstallBtn" DockPanel.Dock="Right" Content="Seçilenleri Sessiz Kur" Style="{StaticResource GamePrimaryBtn}"/>
                    </DockPanel>
                    <Border Grid.Row="1" Background="$($t.InputBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6">
                        <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="10">
                            <StackPanel Name="GameItemsPanel"/>
                        </ScrollViewer>
                    </Border>
                    <ProgressBar Name="GameProgressBar" Grid.Row="2" Height="4" Minimum="0" Maximum="100" Value="0" Background="$($t.CardBg)" Foreground="$($t.Accent)" BorderThickness="0" Margin="0,8,0,0"/>
                </Grid>
            </TabItem>

            <!-- TAB 1: OYUN ÖNCESİ TURBO & GPU/SHADER -->
            <TabItem Header="Turbo &amp; GPU/Shader">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Oyun Öncesi Turbo / Oyun Bitti Anahtarı" FontSize="14" FontWeight="SemiBold" Foreground="$($t.OkFg)"/>
                                <TextBlock Text="Aşağıdan uygulamak istediğin adımları tek tek seçip Turbo'yu başlatabilirsin. Oyundan çıkınca eski güç planına dönebilirsin."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,8"/>
                                <StackPanel Margin="0,0,0,10">
                                    <CheckBox Name="TurboPowerChk" Content="Güç planını Yüksek Performans'a al (çıkışta eski plana döner)" IsChecked="False" Margin="0,0,0,4"/>
                                    <CheckBox Name="TurboProcsChk" Content="Gereksiz arka plan süreçlerini kapat (OneDrive, Teams, Widgets, GameBar vb.)" IsChecked="False" Margin="0,0,0,4"/>
                                    <CheckBox Name="TurboRamChk" Content="Boşta RAM çalışma kümesini temizle" IsChecked="False"/>
                                </StackPanel>
                                <StackPanel Orientation="Horizontal">
                                    <Button Name="TurboOnBtn" Content="⚡ Seçilenlerle Turbo'yu Aç" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,10,0"/>
                                    <Button Name="TurboOffBtn" Content="Oyun Bitti (Güç Planına Dön)" Style="{StaticResource GameSecBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Anlık GPU Sürücü &amp; Vulkan/DirectX Shader Önbellek Sıfırlama" FontSize="14" FontWeight="SemiBold" Foreground="$($t.InfoFg)"/>
                                <TextBlock Text="Oyun içi grafik bozulması, ani FPS düşüşü veya sürücü güncellemesi sonrası takılmalarda DXCache, D3DSCache, NVIDIA/AMD shader önbelleğini temizler ve grafik yığınını tazeler."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                <StackPanel Orientation="Horizontal">
                                    <Button Name="ClearShaderCacheBtn" Content="DX / Vulkan / NVIDIA / AMD Shader Temizle" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,10,0"/>
                                    <Button Name="RestartGpuStackBtn" Content="DWM / Ekran Sürücüsü Yığınını Tazele" Style="{StaticResource GameSecBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <TextBox Name="TurboLogBox" Height="185" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 2: PING & JITTER + CANLI NIC OPTİMİZASYONU -->
            <TabItem Header="Ping &amp; Jitter + NIC">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <WrapPanel Grid.Row="0" Margin="0,0,0,8">
                        <Button Name="RunPingTestBtn" Content="Oyun Sunucuları Ping &amp; Jitter Testi" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,8,6"/>
                        <Button Name="NicReadBtn" Content="Aktif NIC Özelliklerini Oku" Style="{StaticResource GameSecBtn}" Margin="0,0,8,6"/>
                        <Button Name="NicLowPingBtn" Content="Seçili NIC Ayarlarını Kapat" Style="{StaticResource GameSecBtn}" Foreground="$($t.OkFg)" Margin="0,0,8,6"/>
                        <Button Name="NicDefaultBtn" Content="Seçili NIC Ayarlarını Varsayılana Döndür" Style="{StaticResource GameSecBtn}" Foreground="$($t.WarnFg)" Margin="0,0,0,6"/>
                    </WrapPanel>
                    <Border Grid.Row="1" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,8">
                        <StackPanel>
                            <DockPanel Margin="0,0,0,4">
                                <TextBlock Name="NicEeeBadge" DockPanel.Dock="Right" Text="Okunuyor..." FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                                <CheckBox Name="NicEeeChk" Content="Enerji Tasarrufu / EEE / Green Ethernet" IsChecked="False" VerticalAlignment="Center"/>
                            </DockPanel>
                            <DockPanel Margin="0,0,0,4">
                                <TextBlock Name="NicIntModBadge" DockPanel.Dock="Right" Text="Okunuyor..." FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                                <CheckBox Name="NicIntModChk" Content="Interrupt Moderation (Kesme Birleştirme)" IsChecked="False" VerticalAlignment="Center"/>
                            </DockPanel>
                            <DockPanel>
                                <TextBlock Name="NicFlowBadge" DockPanel.Dock="Right" Text="Okunuyor..." FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                                <CheckBox Name="NicFlowChk" Content="Flow Control (Akış Kontrolü)" IsChecked="False" VerticalAlignment="Center"/>
                            </DockPanel>
                        </StackPanel>
                    </Border>
                    <TextBox Name="PingNicBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 3: OYUN .EXE UYUMLULUK & DEFENDER İSTİSNA -->
            <TabItem Header=".exe &amp; Defender">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Oyun .exe Uyumluluk Yöneticisi (FSO Kapat &amp; Yüksek DPI)" FontSize="14" FontWeight="SemiBold" Foreground="$($t.InfoFg)"/>
                                <TextBlock Text="Seçtiğin oyun .exe dosyaları için Tam Ekran İyileştirmelerini Kapat (DISABLEDXMAXIMIZEDWINDOWEDMODE) ve Yüksek DPI Ölçekleme (HIGHDPIAWARE) ayarlarını topluca uygular veya kaldırır."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                <StackPanel Orientation="Horizontal">
                                    <Button Name="PickGameExeBtn" Content="Oyun .exe Seç &amp; FSO/DPI Uygula" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,8,0"/>
                                    <Button Name="ClearGameExeBtn" Content="Seçili .exe Uyumluluğunu Sıfırla" Style="{StaticResource GameSecBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Oyun Klasörleri İçin Windows Defender İstisna Yöneticisi" FontSize="14" FontWeight="SemiBold" Foreground="$($t.OkFg)"/>
                                <TextBlock Text="Steam, Epic Games, Riot Games, XboxGames ve seçtiğin oyun klasörlerini Defender gerçek zamanlı taramasından hariç tutarak oyun içi ani disk/CPU takılmalarını (stutter) azaltır."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                <WrapPanel>
                                    <Button Name="DefAutoAddGamesBtn" Content="Otomatik Oyun Klasörlerini İstisnaya Ekle" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,8,6"/>
                                    <Button Name="DefPickFolderBtn" Content="Özel Klasör Ekle" Style="{StaticResource GameSecBtn}" Margin="0,0,8,6"/>
                                    <Button Name="DefRemoveBtn" Content="Klasör İstisnasını Kaldır (Undo)" Style="{StaticResource GameSecBtn}" Foreground="$($t.ErrFg)" Margin="0,0,8,6"/>
                                    <Button Name="DefListBtn" Content="Mevcut İstisnaları Listele" Style="{StaticResource GameSecBtn}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <TextBox Name="CompatDefBox" Height="210" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 4: KLAVYE/MOUSE, USB KOPMA & SAVE YEDEKLEYİCİ -->
            <TabItem Header="Giriş, USB &amp; Save">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Klavye &amp; Mouse Tepki Stüdyosu (1:1 Doğrusal + Hızlı Tekrar)" FontSize="14" FontWeight="SemiBold" Foreground="$($t.WarnFg)"/>
                                <TextBlock Text="Uygulamak veya varsayılana döndürmek istediğin giriş ayarlarını kutucuklardan tek tek seçebilirsin."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,8"/>
                                <StackPanel Margin="0,0,0,8">
                                    <DockPanel Margin="0,0,0,4">
                                        <TextBlock Name="InputMouse11Badge" DockPanel.Dock="Right" Text="Okunuyor..." FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                                        <CheckBox Name="InputMouse11Chk" Content="1:1 Doğrusal Mouse (İvmeyi kapat, hassasiyet 10/20)" IsChecked="False" VerticalAlignment="Center"/>
                                    </DockPanel>
                                    <DockPanel Margin="0,0,0,4">
                                        <TextBlock Name="InputKeyDelayBadge" DockPanel.Dock="Right" Text="Okunuyor..." FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                                        <CheckBox Name="InputKeyDelayChk" Content="Klavye Tekrar Gecikmesi = 0 (Varsayılan: 1)" IsChecked="False" VerticalAlignment="Center"/>
                                    </DockPanel>
                                    <DockPanel>
                                        <TextBlock Name="InputKeySpeedBadge" DockPanel.Dock="Right" Text="Okunuyor..." FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                                        <CheckBox Name="InputKeySpeedChk" Content="Klavye Tekrar Hızı = 31 (En hızlı)" IsChecked="False" VerticalAlignment="Center"/>
                                    </DockPanel>
                                </StackPanel>
                                <StackPanel Orientation="Horizontal" Margin="0,0,0,8">
                                    <Button Name="ApplyProInputBtn" Content="Seçilenleri Uygula" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,8,0"/>
                                    <Button Name="ResetInputBtn" Content="Seçilenleri Varsayılana Döndür" Style="{StaticResource GameSecBtn}"/>
                                </StackPanel>
                                <TextBox Name="KeyTestBox" Height="30" Padding="8,4"
                                         Text="Klavye tepki testi: Buraya bir tuşa basılı tutarak tekrar hızını hemen test et..."/>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="USB &amp; Mouse/Kulaklık Kopma Engelleyici" FontSize="14" FontWeight="SemiBold" Foreground="$($t.InfoFg)"/>
                                <TextBlock Text="Sistemdeki tüm USB Kök Hub'ları ve HID cihazlarında 'Güç kazanmak için aygıtı kapat' (Selective Suspend / Idle Power) ayarını tek tıkla kapatarak oyun içi kopmaları önler."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,8"/>
                                <WrapPanel>
                                    <Button Name="FixUsbPowerBtn" Content="Tüm USB / HID Güç Kesmesini Kapat" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,8,4"/>
                                    <Button Name="ResetUsbPowerBtn" Content="USB Güç Yönetimini Varsayılana Döndür" Style="{StaticResource GameSecBtn}" Margin="0,0,0,4"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Oyun Kayıt Dosyası (Save) Tek Tık ZIP Yedekleyici" FontSize="14" FontWeight="SemiBold" Foreground="$($t.OkFg)"/>
                                <TextBlock Text="Format öncesi Belgeler\My Games ve Saved Games klasörlerindeki oyun kayıt dosyalarını tek ZIP arşivine yedekler."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,8"/>
                                <Button Name="BackupSavesBtn" Content="Oyun Save Klasörlerini ZIP'e Yedekle" Style="{StaticResource GamePrimaryBtn}" HorizontalAlignment="Left"/>
                            </StackPanel>
                        </Border>

                        <TextBox Name="InputSaveLogBox" Height="110" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 5: GİZLİ CPU GÜÇ & SICAKLIK STÜDYOSU (FAZ 3 #6) -->
            <TabItem Header="CPU Güç &amp; Sıcaklık">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                            <TextBlock Text="ℹ Özellikle laptoplarda 90–100°C ısınma ve fan gürültüsünü düşürmek için Windows'un gizlediği CPU Boost Modu ('Verimli Agresif' veya 'Devre Dışı') ve Maksimum Frekans (MHz) sınırını dil-bağımsız powercfg GUID'leri ile canlı kontrol edin."
                                       Foreground="$($t.InfoFg)" FontSize="11.5" TextWrapping="Wrap"/>
                        </Border>

                        <!-- CANLI OKUMA KARTI -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8" LastChildFill="False">
                                    <TextBlock Name="CpuPlanBadgeTxt" DockPanel.Dock="Left" Text="Aktif Güç Planı: Okunuyor..." FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Text)" VerticalAlignment="Center"/>
                                    <Button Name="BtnCpuRead" DockPanel.Dock="Right" Content="Canlı Değerleri Oku" Style="{StaticResource GameSecBtn}"/>
                                </DockPanel>
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="10"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <Border Grid.Column="0" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10,7">
                                        <StackPanel>
                                            <TextBlock Text="Mevcut Boost Modu (Priz / Pil)" FontSize="11" Foreground="$($t.Sub)"/>
                                            <TextBlock Name="CpuCurBoostTxt" Text="Okunuyor..." FontSize="12" FontWeight="SemiBold" Foreground="$($t.OkFg)" Margin="0,2,0,0" TextWrapping="Wrap"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Grid.Column="2" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10,7">
                                        <StackPanel>
                                            <TextBlock Text="Mevcut Maks. Frekans (Priz / Pil)" FontSize="11" Foreground="$($t.Sub)"/>
                                            <TextBlock Name="CpuCurFreqTxt" Text="Okunuyor..." FontSize="12" FontWeight="SemiBold" Foreground="$($t.InfoFg)" Margin="0,2,0,0" TextWrapping="Wrap"/>
                                        </StackPanel>
                                    </Border>
                                </Grid>
                            </StackPanel>
                        </Border>

                        <!-- AYAR KARTI -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Processor Performance Boost Mode &amp; Maksimum Frekans (MHz)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,10"/>

                                <Grid Margin="0,0,0,10">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="12"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0">
                                        <TextBlock Text="Boost Modu — Prizde (AC)" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,0,0,4"/>
                                        <ComboBox Name="CmbBoostAC"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="2">
                                        <TextBlock Text="Boost Modu — Pilde (DC)" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,0,0,4"/>
                                        <ComboBox Name="CmbBoostDC"/>
                                    </StackPanel>
                                </Grid>

                                <Grid Margin="0,0,0,10">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="10"/>
                                        <ColumnDefinition Width="110"/>
                                        <ColumnDefinition Width="12"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="10"/>
                                        <ColumnDefinition Width="110"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0">
                                        <TextBlock Text="Maks. Frekans — Prizde (AC)" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,0,0,4"/>
                                        <ComboBox Name="CmbFreqAC"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="2">
                                        <TextBlock Text="Özel AC MHz" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,0,0,4"/>
                                        <TextBox Name="TxtCustomFreqAC" ToolTip="Boş bırakırsanız soldaki liste kullanılır; ör. 3600"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="4">
                                        <TextBlock Text="Maks. Frekans — Pilde (DC)" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,0,0,4"/>
                                        <ComboBox Name="CmbFreqDC"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="6">
                                        <TextBlock Text="Özel DC MHz" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,0,0,4"/>
                                        <TextBox Name="TxtCustomFreqDC" ToolTip="Boş bırakırsanız soldaki liste kullanılır; ör. 2800"/>
                                    </StackPanel>
                                </Grid>

                                <CheckBox Name="ChkCpuUnhide" Content="Bu gizli ayarları Windows Güç Seçenekleri gelişmiş menüsünde de görünür yap (Attributes = 2)" IsChecked="False" Margin="0,2,0,12"/>

                                <StackPanel Orientation="Horizontal">
                                    <Button Name="BtnCpuApply" Content="Güç &amp; Sıcaklık Ayarlarını Uygula" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,8,0"/>
                                    <Button Name="BtnCpuReset" Content="Varsayılana Döndür (Agresif / Limitsiz)" Style="{StaticResource GameSecBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <TextBox Name="CpuPowerLogBox" Height="110" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 6: MOUSE HZ (POLLING RATE) & ÇİFT TIK ARIZA TESTİ (FAZ 3 #8) -->
            <TabItem Header="Mouse Hz &amp; Çift Tık">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="10"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                    <!-- ÜST: MOUSE POLLING RATE (HZ) TESTİ -->
                    <Border Grid.Row="0" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12">
                        <Grid>
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>
                            <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                                <StackPanel DockPanel.Dock="Left" Orientation="Horizontal" VerticalAlignment="Center">
                                    <TextBlock Text="Mouse Raporlama Hızı (Polling Rate Hz)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Accent)" Margin="0,0,14,0" VerticalAlignment="Center"/>
                                    <TextBlock Name="TxtMouseCurHz" Text="Canlı: 0 Hz" FontSize="12.5" FontWeight="Bold" Foreground="$($t.Text)" Margin="0,0,12,0" VerticalAlignment="Center"/>
                                    <TextBlock Name="TxtMouseAvgHz" Text="Ort: 0 Hz" FontSize="12" Foreground="$($t.InfoFg)" Margin="0,0,12,0" VerticalAlignment="Center"/>
                                    <TextBlock Name="TxtMouseMaxHz" Text="Tepe: 0 Hz" FontSize="12.5" FontWeight="Bold" Foreground="$($t.OkFg)" Margin="0,0,12,0" VerticalAlignment="Center"/>
                                    <TextBlock Name="TxtMouseSamples" Text="(0 olay)" FontSize="11" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                                </StackPanel>
                                <Button Name="BtnResetMouseHz" DockPanel.Dock="Right" Content="Sıfırla" Style="{StaticResource GameSecBtn}" Padding="10,4"/>
                            </DockPanel>
                            <Border Name="MouseHzPad" Grid.Row="1" Background="$($t.InputBg)" BorderBrush="$($t.Accent)" BorderThickness="1" CornerRadius="6" Cursor="Cross">
                                <TextBlock Text="Farenizi bu alanın içinde hızlı ve dairesel şekilde hareket ettirin (125 / 500 / 1000 / 4000+ Hz canlı ölçülür)"
                                           Foreground="$($t.Sub)" FontSize="12" HorizontalAlignment="Center" VerticalAlignment="Center" IsHitTestVisible="False" TextWrapping="Wrap" Margin="12"/>
                            </Border>
                        </Grid>
                    </Border>

                    <!-- ALT: ÇİFT TIK ARIZA TESTİ (< 80 MS) -->
                    <Border Grid.Row="2" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12">
                        <Grid>
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>
                            <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                                <StackPanel DockPanel.Dock="Left" Orientation="Horizontal" VerticalAlignment="Center">
                                    <TextBlock Text="Çift Tık (Double-Click &lt;80 ms) Arıza Dedektifi" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.WarnFg)" Margin="0,0,12,0" VerticalAlignment="Center"/>
                                    <TextBlock Name="TxtClickFaultAlert" Text="Normal — Arıza tespit edilmedi" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.OkFg)" VerticalAlignment="Center"/>
                                </StackPanel>
                                <Button Name="BtnResetClickTest" DockPanel.Dock="Right" Content="Sayaçları Sıfırla" Style="{StaticResource GameSecBtn}" Padding="10,4"/>
                            </DockPanel>
                            <Grid Grid.Row="1">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="10"/>
                                    <ColumnDefinition Width="320"/>
                                </Grid.ColumnDefinitions>
                                <Border Name="MouseClickPad" Grid.Column="0" Background="$($t.InputBg)" BorderBrush="$($t.WarnBd)" BorderThickness="1" CornerRadius="6" Cursor="Hand">
                                    <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center" IsHitTestVisible="False" Margin="10">
                                        <TextBlock Text="SOL veya SAĞ tuşa tek tek tıklayın" FontSize="13" FontWeight="SemiBold" Foreground="$($t.Text)" HorizontalAlignment="Center"/>
                                        <TextBlock Text="Ardışık iki basış arası &lt; 80 ms ise switch çift tık arızası uyarısı verilir" FontSize="11" Foreground="$($t.Sub)" HorizontalAlignment="Center" Margin="0,3,0,8"/>
                                        <TextBlock Name="TxtLeftStats" Text="Sol Tık: 0  ·  Son: — ms  ·  Min: — ms  ·  Arıza: 0" FontSize="11.5" Foreground="$($t.InfoFg)" HorizontalAlignment="Center"/>
                                        <TextBlock Name="TxtRightStats" Text="Sağ Tık: 0  ·  Son: — ms  ·  Min: — ms  ·  Arıza: 0" FontSize="11.5" Foreground="$($t.OkFg)" HorizontalAlignment="Center" Margin="0,2,0,0"/>
                                    </StackPanel>
                                </Border>
                                <TextBox Name="MouseClickLogBox" Grid.Column="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                         FontFamily="Cascadia Mono, Consolas" FontSize="11" Text="Tıklama aralıkları burada canlı listelenir..."/>
                            </Grid>
                        </Grid>
                    </Border>
                </Grid>
            </TabItem>

            <!-- TAB 7: ÖLÜ PİKSEL & EKRAN IŞIK SIZMASI (IPS GLOW) TESTİ (FAZ 3 #9) -->
            <TabItem Header="Ölü Piksel &amp; IPS Glow">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="16">
                            <StackPanel>
                                <TextBlock Text="Tam Ekran Ölü Piksel &amp; Işık Sızması (IPS Glow) Testi" FontSize="15" FontWeight="SemiBold" Foreground="$($t.Accent)"/>
                                <TextBlock Text="Ekranınızı saf renklerle (Siyah, Beyaz, Kırmızı, Yeşil, Mavi, %25 Gri ve %50 Gri) tam ekran doldurarak ölü/takılı piksel, banding ve IPS ışık sızması kontrolü yapın."
                                           FontSize="12" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,14"/>

                                <!-- 7 RENK ÖNİZLEME ŞERİDİ -->
                                <Grid Height="44" Margin="0,0,0,14">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <Border Grid.Column="0" Background="#000000" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="5,0,0,5"><TextBlock Text="Siyah" Foreground="#FFFFFF" FontSize="10.5" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                                    <Border Grid.Column="1" Background="#FFFFFF" BorderBrush="$($t.Border)" BorderThickness="0,1,1,1"><TextBlock Text="Beyaz" Foreground="#000000" FontSize="10.5" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                                    <Border Grid.Column="2" Background="#FF0000" BorderBrush="$($t.Border)" BorderThickness="0,1,1,1"><TextBlock Text="Kırmızı" Foreground="#FFFFFF" FontSize="10.5" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                                    <Border Grid.Column="3" Background="#00FF00" BorderBrush="$($t.Border)" BorderThickness="0,1,1,1"><TextBlock Text="Yeşil" Foreground="#000000" FontSize="10.5" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                                    <Border Grid.Column="4" Background="#0000FF" BorderBrush="$($t.Border)" BorderThickness="0,1,1,1"><TextBlock Text="Mavi" Foreground="#FFFFFF" FontSize="10.5" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                                    <Border Grid.Column="5" Background="#404040" BorderBrush="$($t.Border)" BorderThickness="0,1,1,1"><TextBlock Text="%25 Gri" Foreground="#FFFFFF" FontSize="10.5" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                                    <Border Grid.Column="6" Background="#808080" BorderBrush="$($t.Border)" BorderThickness="0,1,1,1" CornerRadius="0,5,5,0"><TextBlock Text="%50 Gri" Foreground="#FFFFFF" FontSize="10.5" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                                </Grid>

                                <Border Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,14">
                                    <StackPanel>
                                        <TextBlock Text="Tam Ekran Kontrolleri:" FontSize="12" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,4"/>
                                        <TextBlock Text="  • Sol Tık / Boşluk (Space) / Sağ Ok (→) : Sonraki renk" FontSize="11.5" Foreground="$($t.Sub)"/>
                                        <TextBlock Text="  • Sağ Tık / Sol Ok (←)                  : Önceki renk" FontSize="11.5" Foreground="$($t.Sub)"/>
                                        <TextBlock Text="  • H Tuşu                                : Köşedeki ipucu bandını gizle / göster (3 sn sonra otomatik gizlenir)" FontSize="11.5" Foreground="$($t.Sub)"/>
                                        <TextBlock Text="  • ESC                                   : Testten anında çık" FontSize="11.5" Foreground="$($t.Sub)"/>
                                    </StackPanel>
                                </Border>

                                <WrapPanel>
                                    <Button Name="BtnStartPixelTest" Content="Tam Ekran Testi Başlat (Siyah → Tüm Renkler)" Style="{StaticResource GamePrimaryBtn}" Margin="0,0,8,6"/>
                                    <Button Name="BtnStartIpsGlow" Content="IPS Glow Testi (Siyah Başla)" Style="{StaticResource GameSecBtn}" Margin="0,0,8,6"/>
                                    <Button Name="BtnStartWhitePixel" Content="Ölü Piksel Testi (Beyaz Başla)" Style="{StaticResource GameSecBtn}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>
        </TabControl>

        <DockPanel Grid.Row="2" Margin="0,10,0,0">
            <Button Name="GameCloseBtn" DockPanel.Dock="Right" Content="Kapat" Style="{StaticResource GameSecBtn}" Padding="16,7" Margin="10,0,0,0"/>
            <TextBlock Name="GameStatusTxt" Text="Hazır — Oyuncu Stüdyosu &amp; Donanım Lab" FontSize="12" Foreground="$($t.Sub)" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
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

    $tabCtrl      = $dlg.FindName("GameTabControl")
    $itemsPanel   = $dlg.FindName("GameItemsPanel")
    $progressBar  = $dlg.FindName("GameProgressBar")
    $statusTxt    = $dlg.FindName("GameStatusTxt")
    $turboLogBox  = $dlg.FindName("TurboLogBox")
    $pingNicBox   = $dlg.FindName("PingNicBox")
    $compatDefBox = $dlg.FindName("CompatDefBox")
    $inputSaveBox = $dlg.FindName("InputSaveLogBox")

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

    # --- TAB 0: REDIST & PLATFORMLAR ---
    $catalog = @(
        @{ Group = "Windows Oyun Bileşenleri (DISM)"; Name = "DirectPlay Etkinleştir (Klasik Oyunlar)"; Desc = "GTA SA, NFS, Age of Empires gibi eski DirectX oyunları için gerekli bileşeni açar."; Kind = "DISM"; Target = "DirectPlay"; IsRedist = $true; IsCore = $false },
        @{ Group = "Windows Oyun Bileşenleri (DISM)"; Name = ".NET Framework 3.5 (2.0 & 3.0 Dahil)"; Desc = "2005–2015 arası pek çok klasik oyunun istediği .NET 3.5 çalışma zamanını açar."; Kind = "DISM"; Target = "NetFx3"; IsRedist = $true; IsCore = $false },
        @{ Group = "Zorunlu Oyun Redist & Çalışma Zamanları"; Name = "DirectX End-User Runtime"; Desc = "d3dx9_*.dll, xinput1_3.dll ve DirectX 9/10/11 kütüphanelerini WinGet ile sessiz kurar."; Kind = "WINGET"; Target = "Microsoft.DirectX"; IsRedist = $true; IsCore = $false },
        @{ Group = "Zorunlu Oyun Redist & Çalışma Zamanları"; Name = "Visual C++ Redistributable All-in-One (abbodi1406)"; Desc = "VC++ 2005–2022 (x86+x64) tüm paketleri tek seferde sessiz kurar."; Kind = "WINGET"; Target = "abbodi1406.vcredist"; IsRedist = $true; IsCore = $false },
        @{ Group = "Zorunlu Oyun Redist & Çalışma Zamanları"; Name = "NVIDIA PhysX System Software"; Desc = "Batman Arkham, Mafia II, Metro gibi oyunlarda PhysXLoader.dll hatasını çözer."; Kind = "WINGET"; Target = "Nvidia.PhysX"; IsRedist = $true; IsCore = $false },
        @{ Group = "Zorunlu Oyun Redist & Çalışma Zamanları"; Name = "Microsoft XNA Framework 4.0"; Desc = "Terraria, Stardew Valley ve XNA tabanlı oyunlar için çalışma zamanı."; Kind = "WINGET"; Target = "Microsoft.XNARedist"; IsRedist = $true; IsCore = $false },
        @{ Group = "Zorunlu Oyun Redist & Çalışma Zamanları"; Name = ".NET Desktop Runtime 8 (LTS)"; Desc = "Modern oyun mod yöneticileri ve C# oyunları için .NET 8 masaüstü çalışma zamanı."; Kind = "WINGET"; Target = "Microsoft.DotNet.DesktopRuntime.8"; IsRedist = $true; IsCore = $false },
        @{ Group = "Zorunlu Oyun Redist & Çalışma Zamanları"; Name = ".NET Desktop Runtime 9"; Desc = "En yeni oyun araçları için .NET 9 çalışma zamanı."; Kind = "WINGET"; Target = "Microsoft.DotNet.DesktopRuntime.9"; IsRedist = $false; IsCore = $false },
        @{ Group = "Zorunlu Oyun Redist & Çalışma Zamanları"; Name = "Java Runtime 21 (Eclipse Temurin)"; Desc = "Minecraft ve Java tabanlı oyunlar için açık kaynak JRE 21."; Kind = "WINGET"; Target = "EclipseAdoptium.Temurin.21.JRE"; IsRedist = $false; IsCore = $false },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "Steam"; Desc = "Valve Steam oyun istemcisi."; Kind = "WINGET"; Target = "Valve.Steam"; IsRedist = $false; IsCore = $true },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "Epic Games Launcher"; Desc = "Epic Games Store başlatıcısı."; Kind = "WINGET"; Target = "EpicGames.EpicGamesLauncher"; IsRedist = $false; IsCore = $true },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "Discord"; Desc = "Oyuncu iletişim uygulaması."; Kind = "WINGET"; Target = "Discord.Discord"; IsRedist = $false; IsCore = $true },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "EA App"; Desc = "Electronic Arts istemcisi."; Kind = "WINGET"; Target = "ElectronicArts.EADesktop"; IsRedist = $false; IsCore = $false },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "Ubisoft Connect"; Desc = "Ubisoft oyun istemcisi."; Kind = "WINGET"; Target = "Ubisoft.Connect"; IsRedist = $false; IsCore = $false },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "GOG Galaxy"; Desc = "GOG oyun kütüphanesi."; Kind = "WINGET"; Target = "GOG.Galaxy"; IsRedist = $false; IsCore = $false },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "MSI Afterburner + RTSS"; Desc = "FPS, frametime ve sıcaklık takibi."; Kind = "WINGET"; Target = "Guru3D.Afterburner"; IsRedist = $false; IsCore = $false },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "OBS Studio"; Desc = "Oyun içi video kaydı ve canlı yayın."; Kind = "WINGET"; Target = "OBSProject.OBSStudio"; IsRedist = $false; IsCore = $false },
        @{ Group = "Oyun Platformları & Araçlar"; Name = "7-Zip"; Desc = "Hızlı ve reklamsız arşiv yöneticisi."; Kind = "WINGET"; Target = "7zip.7zip"; IsRedist = $false; IsCore = $false }
    )

    $rows = @()
    $curGrp = ""
    foreach ($it in $catalog) {
        if ($it.Group -ne $curGrp) {
            $curGrp = $it.Group
            $hdr = New-Object System.Windows.Controls.TextBlock
            $hdr.Text = $curGrp; $hdr.FontSize = 12.5; $hdr.FontWeight = "SemiBold"
            $hdr.Foreground = $br["InfoFg"]
            $hdr.Margin = New-Object System.Windows.Thickness(2, $(if ($rows.Count -eq 0) { 2 } else { 10 }), 2, 5)
            [void]$itemsPanel.Children.Add($hdr)
        }
        $b = New-Object System.Windows.Controls.Border
        $b.Background = $br["CardBg"]; $b.CornerRadius = New-Object System.Windows.CornerRadius(5)
        $b.Padding = New-Object System.Windows.Thickness(10, 7, 10, 7); $b.Margin = New-Object System.Windows.Thickness(0, 0, 0, 4)
        $b.BorderBrush = $br["CardBd"]; $b.BorderThickness = New-Object System.Windows.Thickness(1)
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.IsChecked = $false
        $cb.Content = "$($it.Name)  —  $($it.Desc)"
        $cb.Foreground = $br["Text"]; $cb.FontSize = 12
        $b.Child = $cb
        [void]$itemsPanel.Children.Add($b)
        $rows += @{ Item = $it; Check = $cb }
    }

    $dlg.FindName("GamePickRedistsBtn").Add_Click({ foreach ($r in $rows) { $r.Check.IsChecked = [bool]$r.Item.IsRedist } })
    $dlg.FindName("GamePickCoreLaunchersBtn").Add_Click({ foreach ($r in $rows) { $r.Check.IsChecked = [bool]$r.Item.IsCore } })
    $dlg.FindName("GameClearBtn").Add_Click({ foreach ($r in $rows) { $r.Check.IsChecked = $false } })
    $gameInstallBtn = $dlg.FindName("GameInstallBtn")
    $gameInstallBtn.Add_Click({
        $picked = @($rows | Where-Object { $_.Check.IsChecked } | ForEach-Object { $_.Item })
        if ($picked.Count -eq 0) { $statusTxt.Text = "Önce kurulacak en az bir paket seçin."; return }
        $needsWinget = (@($picked | Where-Object { $_.Kind -eq "WINGET" }).Count -gt 0)
        if ($needsWinget -and (-not (Get-Command "winget.exe" -ErrorAction SilentlyContinue))) {
            [System.Windows.MessageBox]::Show("Bu sistemde winget.exe (App Installer) bulunamadı. Microsoft Store üzerinden 'App Installer' kurduktan sonra WinGet paketlerini yükleyebilirsiniz.", "WinGet Bulunamadı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            $picked = @($picked | Where-Object { $_.Kind -ne "WINGET" })
            if ($picked.Count -eq 0) { return }
        }
        $progressBar.IsIndeterminate = $true
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $gameInstallBtn -StatusLabel $statusTxt -BusyText "Seçilen $($picked.Count) paket arka planda kuruluyor..." -RawOutput -Variables @{ Picked = $picked } -WorkScript {
            $ok = 0; $fail = 0; $errs = @()
            foreach ($it in $Picked) {
                try {
                    if ($it.Kind -eq "DISM") {
                        $p = Start-Process dism.exe -ArgumentList "/Online /Enable-Feature /FeatureName:$($it.Target) /All /NoRestart" -WindowStyle Hidden -Wait -PassThru -ErrorAction Stop
                        if ($p.ExitCode -eq 0 -or $p.ExitCode -eq 3010) { $ok++ } else { $fail++; $errs += "$($it.Name) (DISM kod $($p.ExitCode))" }
                    } elseif ($it.Kind -eq "WINGET") {
                        $p = Start-Process winget.exe -ArgumentList "install --id $($it.Target) --exact --silent --accept-package-agreements --accept-source-agreements" -WindowStyle Hidden -Wait -PassThru -ErrorAction Stop
                        if ($p.ExitCode -eq 0 -or $p.ExitCode -eq -1978335189) { $ok++ } else { $fail++; $errs += "$($it.Name) (WinGet kod $($p.ExitCode))" }
                    }
                } catch {
                    $fail++; $errs += "$($it.Name): $($_.Exception.Message)"
                }
            }
            return [PSCustomObject]@{ Ok = $ok; Fail = $fail; Errors = $errs }
        } -OnCompleted {
            param($res, $err)
            $progressBar.IsIndeterminate = $false
            $progressBar.Value = 100
            if ($res) {
                $statusTxt.Text = "Kurulum tamamlandı: $($res.Ok) başarılı, $($res.Fail) hatalı."
                Write-DebloatLog -Level "OK" -Message "Oyuncu Stüdyosu kurulumu: $($res.Ok) başarılı, $($res.Fail) hatalı."
            } else {
                $statusTxt.Text = "Kurulum hatası: $err"
            }
        }
    })

    # --- TAB 1: TURBO MODU & GPU/SHADER ---
    $turboStateFile = Join-Path $sync.LogDir "turbo-prev-plan.txt"
    $turboPowerChk = $dlg.FindName("TurboPowerChk")
    $turboProcsChk = $dlg.FindName("TurboProcsChk")
    $turboRamChk   = $dlg.FindName("TurboRamChk")
    $dlg.FindName("TurboOnBtn").Add_Click({
        if (-not $turboPowerChk.IsChecked -and -not $turboProcsChk.IsChecked -and -not $turboRamChk.IsChecked) {
            $turboLogBox.Text = "Lütfen önce en az bir Turbo adımı seç."
            $statusTxt.Text = "Turbo adımı seçilmedi."
            return
        }
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("[TURBO MODU AÇILIYOR — SEÇİLİ ADIMLAR]")
        if ($turboPowerChk.IsChecked) {
            try {
                $hpGuid = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
                $mGuid = [regex]::Match(((powercfg /getactivescheme 2>$null) -join ' '), '([0-9a-fA-F]{8}-(?:[0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12})')
                if ($mGuid.Success) {
                    $curPlan = $mGuid.Groups[1].Value
                    if (($curPlan -ne $hpGuid) -and (-not (Test-Path -LiteralPath $turboStateFile))) {
                        [void][System.IO.Directory]::CreateDirectory($sync.LogDir)
                        $curPlan | Set-Content -LiteralPath $turboStateFile -Encoding UTF8
                    }
                }
                powercfg /setactive $hpGuid 2>&1 | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    [void]$sb.AppendLine("  ✓ Güç planı Yüksek Performans olarak ayarlandı.")
                } else {
                    [void]$sb.AppendLine("  ⚠ Yüksek Performans planı bu cihazda bulunamadı (Modern Standby laptop olabilir).")
                }
            } catch {
                [void]$sb.AppendLine("  ⚠ Güç planı değiştirilemedi: $($_.Exception.Message)")
            }
        }
        $killed = 0
        if ($turboProcsChk.IsChecked) {
            $bloatProcs = @("OneDrive", "Teams", "ms-teams", "Widgets", "WidgetService", "PhoneExperienceHost", "YourPhone", "Cortana", "SearchApp", "AdobeGCClient", "CCXProcess", "GameBarPresenceWriter")
            foreach ($pn in $bloatProcs) {
                $ps = @(Get-Process -Name $pn -ErrorAction SilentlyContinue)
                foreach ($p in $ps) {
                    try { Stop-Process -Id $p.Id -Force -ErrorAction Stop; $killed++; [void]$sb.AppendLine("  ✓ Durduruldu: $($p.ProcessName)") } catch {}
                }
            }
            [void]$sb.AppendLine("  ✓ Toplam $killed arka plan süreci kapatıldı.")
        }
        if ($turboRamChk.IsChecked) {
            try {
                if (-not ("MiniDebloatMem.NativeMethods" -as [type])) {
                    Add-Type -Namespace "MiniDebloatMem" -Name "NativeMethods" -MemberDefinition '[DllImport("psapi.dll", SetLastError = true)] public static extern bool EmptyWorkingSet(IntPtr hProcess);' -ErrorAction SilentlyContinue
                }
                $trimmed = 0
                foreach ($pr in (Get-Process -ErrorAction SilentlyContinue)) {
                    try { if ($pr.Handle -and $pr.Id -gt 4 -and [MiniDebloatMem.NativeMethods]::EmptyWorkingSet($pr.Handle)) { $trimmed++ } } catch {}
                }
                [System.GC]::Collect()
                [void]$sb.AppendLine("  ✓ $trimmed işlemin RAM çalışma kümesi (EmptyWorkingSet) temizlendi.")
            } catch {
                [void]$sb.AppendLine("  ⚠ RAM çalışma kümesi temizlenemedi: $($_.Exception.Message)")
            }
        }
        $turboLogBox.Text = $sb.ToString()
        $statusTxt.Text = "Seçili Oyun Öncesi Turbo adımları uygulandı!"
        Write-DebloatLog -Level "OK" -Message "Oyun Öncesi Turbo Modu seçili adımlarla etkinleştirildi ($killed süreç kapatıldı)."
    })

    $dlg.FindName("TurboOffBtn").Add_Click({
        $planGuid = "381b4222-f694-41f0-9685-ff5bb260df2e"
        if (Test-Path -LiteralPath $turboStateFile) {
            $saved = (Get-Content -LiteralPath $turboStateFile -Raw -Encoding UTF8).Trim()
            if ($saved -match '^[0-9a-fA-F-]+$') { $planGuid = $saved }
        }
        powercfg /setactive $planGuid 2>$null
        $turboLogBox.Text = "[NORMAL MODA DÖNÜLDÜ]`n  ✓ Önceki güç planı ($planGuid) geri yüklendi."
        $statusTxt.Text = "Normal günlük moda dönüldü."
    })

    $dlg.FindName("ClearShaderCacheBtn").Add_Click({
        $dirs = @(
            "$env:LOCALAPPDATA\D3DSCache",
            "$env:LOCALAPPDATA\NVIDIA\DXCache",
            "$env:LOCALAPPDATA\NVIDIA\GLCache",
            "$env:LOCALAPPDATA\AMD\DxCache",
            "$env:LOCALAPPDATA\AMD\GLCache",
            "$env:LOCALAPPDATA\Intel\ShaderCache"
        )
        $freed = 0L
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("[GPU & SHADER ÖNBELLEK TEMİZLİĞİ]")
        foreach ($d in $dirs) {
            if (Test-Path -LiteralPath $d) {
                $files = @(Get-ChildItem -LiteralPath $d -Recurse -File -Force -ErrorAction SilentlyContinue)
                $sz = ($files | Measure-Object -Property Length -Sum).Sum
                if ($sz) { $freed += [long]$sz }
                Get-ChildItem -LiteralPath $d -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
                [void]$sb.AppendLine("  ✓ Temizlendi: $d")
            }
        }
        $mb = [math]::Round($freed / 1MB, 1)
        [void]$sb.AppendLine("  Toplam açılan alan: ~$mb MB (Oyun ilk açılışta temiz shader derler).")
        $turboLogBox.Text = $sb.ToString()
        $statusTxt.Text = "GPU shader önbelleği temizlendi (~$mb MB)."
    })

    $dlg.FindName("RestartGpuStackBtn").Add_Click({
        try {
            Stop-Process -Name "dwm" -Force -ErrorAction SilentlyContinue
            $turboLogBox.Text = "[EKRAN YIĞINI TAZELENDİ]`n  ✓ Desktop Window Manager (DWM) güvenli biçimde yeniden başlatıldı."
            $statusTxt.Text = "DWM grafik yığını tazelendi."
        } catch {
            $turboLogBox.Text = "DWM tazelenemedi: $($_.Exception.Message)"
        }
    })

    # --- TAB 2: PING & JITTER + CANLI NIC ---
    $pingBtn = $dlg.FindName("RunPingTestBtn")
    $pingBtn.Add_Click({
        $pingNicBox.Text = "Oyun sunucularına canlı Ping & Jitter testi arka planda çalışıyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $pingBtn -StatusLabel $statusTxt -BusyText "Ping & Jitter testi arka planda çalışıyor..." -WorkScript {
            $targets = @(
                @{ Name = "Cloudflare (İstanbul / Anycast)"; Host = "1.1.1.1" },
                @{ Name = "Google DNS (Referans)"; Host = "8.8.8.8" },
                @{ Name = "Quad9 Güvenli DNS"; Host = "9.9.9.9" },
                @{ Name = "Riot / Valorant & LoL (Avrupa)"; Host = "162.249.72.1" },
                @{ Name = "Valve / CS2 Avrupa (Viyana)"; Host = "146.66.155.1" },
                @{ Name = "Riot / LoL EUW (Amsterdam)"; Host = "185.40.65.1" }
            )
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== OYUN SUNUCUSU PİNG & JİTTER TESTİ (4 Paket / Hedef) ===")
            [void]$sb.AppendLine(("{0,-36} {1,8} {2,9} {3,10}" -f "Sunucu", "Ort. ms", "Jitter", "Kayıp"))
            [void]$sb.AppendLine(("-" * 68))
            $pinger = New-Object System.Net.NetworkInformation.Ping
            try {
                foreach ($tg in $targets) {
                    $rtts = New-Object System.Collections.ArrayList
                    $lost = 0
                    for ($k = 0; $k -lt 4; $k++) {
                        try {
                            $rep = $pinger.Send($tg.Host, 1200)
                            if ($rep.Status -eq "Success") { [void]$rtts.Add([double]$rep.RoundtripTime) } else { $lost++ }
                        } catch { $lost++ }
                    }
                    if ($rtts.Count -gt 0) {
                        $avg = [math]::Round((($rtts | Measure-Object -Average).Average), 1)
                        $jit = 0.0
                        if ($rtts.Count -ge 2) {
                            $diffs = 0.0
                            for ($j = 1; $j -lt $rtts.Count; $j++) { $diffs += [math]::Abs($rtts[$j] - $rtts[$j - 1]) }
                            $jit = [math]::Round($diffs / ($rtts.Count - 1), 1)
                        }
                        $lossPct = [math]::Round(($lost / 4.0) * 100, 0)
                        [void]$sb.AppendLine(("{0,-36} {1,6} ms {2,6} ms {3,8}%" -f $tg.Name, $avg, $jit, $lossPct))
                    } else {
                        [void]$sb.AppendLine(("{0,-36} {1,8} {2,9} {3,10}" -f $tg.Name, "ZamanAşm", "-", "100%"))
                    }
                }
            } finally {
                try { $pinger.Dispose() } catch {}
            }
            return $sb.ToString()
        } -OnCompleted {
            param($res, $err)
            $pingNicBox.Text = if ($err) { "Ping test hatası: $err" } else { "$res" }
            $statusTxt.Text = "Ping & Jitter testi tamamlandı."
        }
    })

    $nicEeeChk      = $dlg.FindName("NicEeeChk")
    $nicIntModChk   = $dlg.FindName("NicIntModChk")
    $nicFlowChk     = $dlg.FindName("NicFlowChk")
    $nicEeeBadge    = $dlg.FindName("NicEeeBadge")
    $nicIntModBadge = $dlg.FindName("NicIntModBadge")
    $nicFlowBadge   = $dlg.FindName("NicFlowBadge")

    $setBadge = {
        param($tb, $text, $brKey)
        if ($tb) { $tb.Text = $text; $tb.Foreground = $br[$brKey] }
    }
    $nicDefs = @{
        EEE    = @{ Kw = '^(\*EEE|EEELinkAdvertisement|AdvancedEEE|EnableGreenEthernet|PowerSavingMode|UltraLowPowerMode)$'; Disp = 'Energy-Efficient|Enerji|EEE|Green Ethernet|Yeşil|Power Saving|Güç Tasarrufu' }
        IntMod = @{ Kw = '^(\*InterruptModeration)$'; Disp = 'Interrupt Moderation|Kesme Yönetimi|Kesme Denetimi' }
        Flow   = @{ Kw = '^(\*FlowControl)$'; Disp = 'Flow Control|Akış Denetimi|Akış Kontrolü' }
    }
    $matchNicProp = {
        param($prop, $def)
        return (($prop.RegistryKeyword -and $prop.RegistryKeyword -match $def.Kw) -or ($prop.DisplayName -and $prop.DisplayName -match $def.Disp))
    }

    $refreshNicBadges = {
        try {
            $nics = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" })
            $allProps = New-Object System.Collections.ArrayList
            foreach ($n in $nics) {
                foreach ($p in @(Get-NetAdapterAdvancedProperty -Name $n.Name -ErrorAction SilentlyContinue)) { [void]$allProps.Add($p) }
            }
            $checks = @(
                @{ Tb = $nicEeeBadge;    Def = $nicDefs.EEE },
                @{ Tb = $nicIntModBadge; Def = $nicDefs.IntMod },
                @{ Tb = $nicFlowBadge;   Def = $nicDefs.Flow }
            )
            foreach ($c in $checks) {
                $m = @($allProps | Where-Object { & $matchNicProp $_ $c.Def })
                if ($m.Count -eq 0) {
                    & $setBadge $c.Tb "— Kartta Yok" "Sub"
                } else {
                    $allOff = $true
                    foreach ($mp in $m) {
                        $rv = if ($mp.RegistryValue) { "$($mp.RegistryValue[0])" } else { "" }
                        $dv = "$($mp.DisplayValue)"
                        if ($rv -ne "0" -and $dv -notmatch 'Disabled|Devre|Off|Kapalı') { $allOff = $false; break }
                    }
                    if ($allOff) {
                        & $setBadge $c.Tb "✓ Kapalı (Düşük Ping)" "OkFg"
                    } else {
                        $vals = @($m | ForEach-Object { "$($_.DisplayValue)" } | Select-Object -Unique)
                        & $setBadge $c.Tb ("● Açık (" + ($vals -join ", ") + ")") "WarnFg"
                    }
                }
            }
        } catch {}
    }

    $dlg.FindName("NicReadBtn").Add_Click({
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("=== AKTİF AĞ KARTI (NIC) DONANIM ÖZELLİKLERİ ===")
        $nics = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" })
        foreach ($n in $nics) {
            [void]$sb.AppendLine("■ $($n.Name) — $($n.InterfaceDescription) ($($n.LinkSpeed))")
            $props = @(Get-NetAdapterAdvancedProperty -Name $n.Name -ErrorAction SilentlyContinue | Where-Object {
                ($_.RegistryKeyword -match 'EEE|Interrupt|Flow|Green|Power|Buffer|Offload|Coalescing') -or
                ($_.DisplayName -match 'Energy|Enerji|EEE|Interrupt|Kesme|Flow|Akış|Buffer|Power|Güç|Green|Offload|Coalescing')
            })
            foreach ($p in $props) {
                [void]$sb.AppendLine(("    • {0,-40} : {1} [{2}]" -f $p.DisplayName, $p.DisplayValue, $p.RegistryKeyword))
            }
        }
        $pingNicBox.Text = $sb.ToString()
        & $refreshNicBadges
        $statusTxt.Text = "Aktif NIC özellikleri okundu."
    })

    $getSelectedNicDefs = {
        $defs = @()
        if ($nicEeeChk.IsChecked)    { $defs += $nicDefs.EEE }
        if ($nicIntModChk.IsChecked) { $defs += $nicDefs.IntMod }
        if ($nicFlowChk.IsChecked)   { $defs += $nicDefs.Flow }
        return ,$defs
    }
    $dlg.FindName("NicLowPingBtn").Add_Click({
        $defs = & $getSelectedNicDefs
        if ($defs.Count -eq 0) { $pingNicBox.Text = "Lütfen önce kapatmak istediğin en az bir NIC ayarını seç."; return }
        $nics = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" })
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("[SEÇİLİ NIC AYARLARI KAPATILIYOR (Dil Bağımsız RegistryKeyword)]")
        $changed = 0
        foreach ($n in $nics) {
            [void]$sb.AppendLine("■ Adaptör: $($n.Name)")
            foreach ($p in @(Get-NetAdapterAdvancedProperty -Name $n.Name -ErrorAction SilentlyContinue)) {
                $hit = $false
                foreach ($d in $defs) { if (& $matchNicProp $p $d) { $hit = $true; break } }
                if ($hit) {
                    try {
                        if ($p.RegistryKeyword) { Set-NetAdapterAdvancedProperty -Name $n.Name -RegistryKeyword $p.RegistryKeyword -RegistryValue 0 -NoRestart -ErrorAction Stop }
                        else { Set-NetAdapterAdvancedProperty -Name $n.Name -DisplayName $p.DisplayName -RegistryValue 0 -NoRestart -ErrorAction Stop }
                        [void]$sb.AppendLine("  ✓ $($p.DisplayName) ($($p.RegistryKeyword)) -> Kapalı (0)")
                        $changed++
                    } catch { [void]$sb.AppendLine("  ⚠ $($p.DisplayName) değiştirilemedi: $($_.Exception.Message)") }
                }
            }
        }
        $pingNicBox.Text = $sb.ToString()
        & $refreshNicBadges
        $statusTxt.Text = "$changed NIC özelliği kapatıldı."
    })

    $dlg.FindName("NicDefaultBtn").Add_Click({
        $defs = & $getSelectedNicDefs
        if ($defs.Count -eq 0) { $pingNicBox.Text = "Lütfen önce varsayılana döndürmek istediğin en az bir NIC ayarını seç."; return }
        $nics = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" })
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("[SEÇİLİ NIC AYARLARI VARSAYILANA DÖNDÜRÜLÜYOR]")
        $changed = 0
        foreach ($n in $nics) {
            [void]$sb.AppendLine("■ Adaptör: $($n.Name)")
            foreach ($p in @(Get-NetAdapterAdvancedProperty -Name $n.Name -ErrorAction SilentlyContinue)) {
                $hit = $false
                foreach ($d in $defs) { if (& $matchNicProp $p $d) { $hit = $true; break } }
                if ($hit) {
                    try {
                        Reset-NetAdapterAdvancedProperty -Name $n.Name -DisplayName $p.DisplayName -NoRestart -ErrorAction Stop
                        [void]$sb.AppendLine("  ✓ $($p.DisplayName) -> Varsayılan")
                        $changed++
                    } catch { [void]$sb.AppendLine("  ⚠ $($p.DisplayName) sıfırlanamadı: $($_.Exception.Message)") }
                }
            }
        }
        $pingNicBox.Text = $sb.ToString()
        & $refreshNicBadges
        $statusTxt.Text = "$changed NIC özelliği varsayılana döndürüldü."
    })

    # --- TAB 3: .EXE UYUMLULUK & DEFENDER İSTİSNA ---
    $layersPath = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
    $dlg.FindName("PickGameExeBtn").Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog
        $ofd.Filter = "Oyun Çalıştırılabilir (*.exe)|*.exe"
        $ofd.Multiselect = $true
        if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try {
                if (-not (Test-Path -LiteralPath $layersPath)) { New-Item -Path $layersPath -Force | Out-Null }
                $sb = New-Object System.Text.StringBuilder
                foreach ($f in $ofd.FileNames) {
                    Set-ItemProperty -LiteralPath $layersPath -Name $f -Value "~ DISABLEDXMAXIMIZEDWINDOWEDMODE HIGHDPIAWARE" -Type String -ErrorAction Stop
                    [void]$sb.AppendLine("✓ FSO Kapat + Yüksek DPI uygulandı: $f")
                }
                $compatDefBox.Text = $sb.ToString()
                $statusTxt.Text = "$($ofd.FileNames.Count) oyun .exe optimize edildi."
            } catch { $compatDefBox.Text = "Uyumluluk uygulanamadı: $($_.Exception.Message)" }
        }
    })
    $dlg.FindName("ClearGameExeBtn").Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog
        $ofd.Filter = "Oyun Çalıştırılabilir (*.exe)|*.exe"
        $ofd.Multiselect = $true
        if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            foreach ($f in $ofd.FileNames) { Remove-ItemProperty -LiteralPath $layersPath -Name $f -ErrorAction SilentlyContinue }
            $compatDefBox.Text = "✓ Seçili $($ofd.FileNames.Count) .exe için uyumluluk bayrakları kaldırıldı."
        }
    })
    $dlg.FindName("DefAutoAddGamesBtn").Add_Click({
        $candidates = @(
            "${env:ProgramFiles(x86)}\Steam\steamapps", "$env:ProgramFiles\Epic Games", "$env:SystemDrive\Riot Games",
            "$env:SystemDrive\XboxGames", "D:\SteamLibrary\steamapps", "D:\Games", "E:\SteamLibrary\steamapps"
        )
        $added = New-Object System.Collections.ArrayList; $errors = New-Object System.Collections.ArrayList
        foreach ($c in $candidates) {
            if (Test-Path -LiteralPath $c) {
                try { Add-MpPreference -ExclusionPath $c -ErrorAction Stop; [void]$added.Add($c) }
                catch { [void]$errors.Add("$c ($($_.Exception.Message))") }
            }
        }
        if ($added.Count -gt 0) { $compatDefBox.Text = "✓ Defender istisnasına eklenen oyun klasörleri:`n  • " + ($added -join "`n  • ") }
        elseif ($errors.Count -gt 0) { $compatDefBox.Text = "⚠ Defender istisnası eklenemedi (Tamper Protection açık olabilir):`n  • " + ($errors -join "`n  • ") }
        else { $compatDefBox.Text = "Varsayılan yollarda oyun klasörü bulunamadı." }
        $statusTxt.Text = "$($added.Count) oyun klasörü Defender istisnasına eklendi."
    })
    $dlg.FindName("DefPickFolderBtn").Add_Click({
        $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
        if ($fbd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try { Add-MpPreference -ExclusionPath $fbd.SelectedPath -ErrorAction Stop; $compatDefBox.Text = "✓ Defender istisnasına eklendi: $($fbd.SelectedPath)" }
            catch { $compatDefBox.Text = "İstisna eklenemedi: $($_.Exception.Message)" }
        }
    })
    $dlg.FindName("DefRemoveBtn").Add_Click({
        $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
        $fbd.Description = "Defender istisnasından çıkarılacak klasörü seçin"
        if ($fbd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try { Remove-MpPreference -ExclusionPath $fbd.SelectedPath -ErrorAction Stop; $compatDefBox.Text = "✓ Defender istisnasından kaldırıldı: $($fbd.SelectedPath)" }
            catch { $compatDefBox.Text = "İstisna kaldırılamadı: $($_.Exception.Message)" }
        }
    })
    $dlg.FindName("DefListBtn").Add_Click({
        try {
            $ex = (Get-MpPreference -ErrorAction Stop).ExclusionPath
            $compatDefBox.Text = if ($ex) { "=== MEVCUT DEFENDER KLASÖR İSTİSNALARI ===`n  • " + ($ex -join "`n  • ") } else { "Şu an kayıtlı Defender klasör istisnası yok." }
        } catch { $compatDefBox.Text = "Defender istisnaları okunamadı: $($_.Exception.Message)" }
    })

    # --- TAB 4: KLAVYE/MOUSE, USB & SAVE YEDEK ---
    $inputMouse11Chk    = $dlg.FindName("InputMouse11Chk")
    $inputKeyDelayChk   = $dlg.FindName("InputKeyDelayChk")
    $inputKeySpeedChk   = $dlg.FindName("InputKeySpeedChk")
    $inputMouse11Badge  = $dlg.FindName("InputMouse11Badge")
    $inputKeyDelayBadge = $dlg.FindName("InputKeyDelayBadge")
    $inputKeySpeedBadge = $dlg.FindName("InputKeySpeedBadge")

    $refreshInputBadges = {
        try {
            $m = Get-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -ErrorAction SilentlyContinue
            $ms = "$($m.MouseSpeed)"; $sens = "$($m.MouseSensitivity)"
            if ($ms -eq "0" -and $sens -eq "10") { & $setBadge $inputMouse11Badge "✓ 1:1 Aktif (İvme Kapalı)" "OkFg" }
            else { & $setBadge $inputMouse11Badge "● Mevcut (İvme=$ms, Hass=$sens)" "WarnFg" }
            $kb = Get-ItemProperty -LiteralPath "HKCU:\Control Panel\Keyboard" -ErrorAction SilentlyContinue
            $kd = "$($kb.KeyboardDelay)"; $ks = "$($kb.KeyboardSpeed)"
            if ($kd -eq "0") { & $setBadge $inputKeyDelayBadge "✓ Gecikme: 0 (En Hızlı)" "OkFg" }
            else { & $setBadge $inputKeyDelayBadge "● Mevcut: $kd" "WarnFg" }
            if ($ks -eq "31") { & $setBadge $inputKeySpeedBadge "✓ Hız: 31 (Maks)" "OkFg" }
            else { & $setBadge $inputKeySpeedBadge "● Mevcut: $ks" "WarnFg" }
        } catch {}
    }

    if (-not ("MiniDebloatInput.NativeSpi" -as [type])) {
        try {
            Add-Type -Namespace "MiniDebloatInput" -Name "NativeSpi" -MemberDefinition @"
[DllImport("user32.dll", SetLastError = true)]
public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);
[DllImport("user32.dll", SetLastError = true)]
public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, int[] pvParam, uint fWinIni);
"@ -ErrorAction SilentlyContinue
        } catch {}
    }

    $dlg.FindName("ApplyProInputBtn").Add_Click({
        $done = New-Object System.Collections.ArrayList
        try {
            if ($inputMouse11Chk.IsChecked) {
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -Value "0" -ErrorAction Stop
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -Value "0" -ErrorAction Stop
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -Value "0" -ErrorAction Stop
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -Name "MouseSensitivity" -Value "10" -ErrorAction Stop
                try {
                    [void][MiniDebloatInput.NativeSpi]::SystemParametersInfo(0x0004, 0, [int[]]@(0, 0, 0), 3)
                    [void][MiniDebloatInput.NativeSpi]::SystemParametersInfo(0x0071, 0, [IntPtr]10, 3)
                } catch {}
                [void]$done.Add("1:1 Doğrusal Mouse")
            }
            if ($inputKeyDelayChk.IsChecked) {
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Keyboard" -Name "KeyboardDelay" -Value "0" -ErrorAction Stop
                try { [void][MiniDebloatInput.NativeSpi]::SystemParametersInfo(0x0017, 0, [IntPtr]::Zero, 3) } catch {}
                [void]$done.Add("Klavye Gecikme=0")
            }
            if ($inputKeySpeedChk.IsChecked) {
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Keyboard" -Name "KeyboardSpeed" -Value "31" -ErrorAction Stop
                try { [void][MiniDebloatInput.NativeSpi]::SystemParametersInfo(0x000B, 31, [IntPtr]::Zero, 3) } catch {}
                [void]$done.Add("Klavye Hız=31")
            }
            if ($done.Count -eq 0) { $inputSaveBox.Text = "Lütfen önce uygulamak istediğin en az bir ayarı seç."; return }
            $inputSaveBox.Text = "✓ Canlı olarak uygulandı: " + ($done -join ", ")
            & $refreshInputBadges
        } catch { $inputSaveBox.Text = "Giriş ayarları uygulanamadı: $($_.Exception.Message)" }
    })

    $dlg.FindName("ResetInputBtn").Add_Click({
        $done = New-Object System.Collections.ArrayList
        try {
            if ($inputMouse11Chk.IsChecked) {
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -Value "1" -ErrorAction Stop
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -Value "6" -ErrorAction Stop
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -Value "10" -ErrorAction Stop
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Mouse" -Name "MouseSensitivity" -Value "10" -ErrorAction Stop
                try {
                    [void][MiniDebloatInput.NativeSpi]::SystemParametersInfo(0x0004, 0, [int[]]@(6, 10, 1), 3)
                    [void][MiniDebloatInput.NativeSpi]::SystemParametersInfo(0x0071, 0, [IntPtr]10, 3)
                } catch {}
                [void]$done.Add("Mouse Varsayılan")
            }
            if ($inputKeyDelayChk.IsChecked) {
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Keyboard" -Name "KeyboardDelay" -Value "1" -ErrorAction Stop
                try { [void][MiniDebloatInput.NativeSpi]::SystemParametersInfo(0x0017, 1, [IntPtr]::Zero, 3) } catch {}
                [void]$done.Add("Klavye Gecikme=1")
            }
            if ($inputKeySpeedChk.IsChecked) {
                Set-ItemProperty -LiteralPath "HKCU:\Control Panel\Keyboard" -Name "KeyboardSpeed" -Value "25" -ErrorAction Stop
                try { [void][MiniDebloatInput.NativeSpi]::SystemParametersInfo(0x000B, 25, [IntPtr]::Zero, 3) } catch {}
                [void]$done.Add("Klavye Hız=25")
            }
            if ($done.Count -eq 0) { $inputSaveBox.Text = "Lütfen önce varsayılana döndürmek istediğin en az bir ayarı seç."; return }
            $inputSaveBox.Text = "✓ Varsayılana döndürüldü: " + ($done -join ", ")
            & $refreshInputBadges
        } catch { $inputSaveBox.Text = "Sıfırlama hatası: $($_.Exception.Message)" }
    })

    $fixUsbBtn = $dlg.FindName("FixUsbPowerBtn")
    $fixUsbBtn.Add_Click({
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $fixUsbBtn -StatusLabel $statusTxt -BusyText "USB/HID güç kesme ayarları kapatılıyor..." -WorkScript {
            $count = 0
            $usbKeys = Get-ChildItem -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Enum\USB" -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -eq "Device Parameters" }
            foreach ($k in $usbKeys) {
                try {
                    Set-ItemProperty -LiteralPath $k.PSPath -Name "EnhancedPowerManagementEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
                    Set-ItemProperty -LiteralPath $k.PSPath -Name "AllowIdleIrpInD3" -Value 0 -Type DWord -ErrorAction SilentlyContinue
                    Set-ItemProperty -LiteralPath $k.PSPath -Name "DeviceSelectiveSuspended" -Value 0 -Type DWord -ErrorAction SilentlyContinue
                    $count++
                } catch {}
            }
            powercfg /SETACVALUEINDEX SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 2>$null
            powercfg /SETACTIVE SCHEME_CURRENT 2>$null
            return "✓ $count adet USB/HID aygıtında güç tasarrufu (Selective Suspend) kapatıldı."
        } -OnCompleted {
            param($res, $err)
            $inputSaveBox.Text = if ($err -and (-not $res)) { "USB ayarı hatası: $err" } else { "$res" }
            $statusTxt.Text = "USB güç kesmesi kapatıldı."
        }
    })

    $resetUsbBtn = $dlg.FindName("ResetUsbPowerBtn")
    $resetUsbBtn.Add_Click({
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $resetUsbBtn -StatusLabel $statusTxt -BusyText "USB/HID güç yönetimi varsayılana döndürülüyor..." -WorkScript {
            $count = 0
            $usbKeys = Get-ChildItem -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Enum\USB" -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -eq "Device Parameters" }
            foreach ($k in $usbKeys) {
                try {
                    Set-ItemProperty -LiteralPath $k.PSPath -Name "EnhancedPowerManagementEnabled" -Value 1 -Type DWord -ErrorAction SilentlyContinue
                    Set-ItemProperty -LiteralPath $k.PSPath -Name "AllowIdleIrpInD3" -Value 1 -Type DWord -ErrorAction SilentlyContinue
                    Set-ItemProperty -LiteralPath $k.PSPath -Name "DeviceSelectiveSuspended" -Value 1 -Type DWord -ErrorAction SilentlyContinue
                    $count++
                } catch {}
            }
            powercfg /SETACVALUEINDEX SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1 2>$null
            powercfg /SETACTIVE SCHEME_CURRENT 2>$null
            return "✓ $count adet USB/HID aygıtında güç yönetimi Windows varsayılanına döndürüldü."
        } -OnCompleted {
            param($res, $err)
            $inputSaveBox.Text = if ($err -and (-not $res)) { "USB sıfırlama hatası: $err" } else { "$res" }
            $statusTxt.Text = "USB güç yönetimi varsayılana döndürüldü."
        }
    })

    $backupSavesBtn = $dlg.FindName("BackupSavesBtn")
    $backupSavesBtn.Add_Click({
        $sources = @(
            (Join-Path ([Environment]::GetFolderPath("MyDocuments")) "My Games"),
            (Join-Path $env:USERPROFILE "Saved Games")
        ) | Where-Object { Test-Path -LiteralPath $_ }
        if ($sources.Count -eq 0) { $inputSaveBox.Text = "Belgeler\My Games veya Saved Games klasörü bulunamadı."; return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog
        $sfd.Filter = "ZIP Arşivi (*.zip)|*.zip"
        $sfd.FileName = "OyunSaveYedek_$(Get-Date -Format 'yyyyMMdd').zip"
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $destZip = $sfd.FileName
            $inputSaveBox.Text = "Oyun save dosyaları arka planda ZIP arşivine paketleniyor..."
            Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $backupSavesBtn -StatusLabel $statusTxt -BusyText "Oyun save dosyaları ZIP arşivine paketleniyor..." -RawOutput -Variables @{ Sources = $sources; DestZip = $destZip } -WorkScript {
                Compress-Archive -Path $Sources -DestinationPath $DestZip -Force -ErrorAction Stop
                $sz = [math]::Round((Get-Item -LiteralPath $DestZip).Length / 1MB, 2)
                return [PSCustomObject]@{ SizeMB = $sz; Path = $DestZip }
            } -OnCompleted {
                param($res, $err)
                if ($err -and (-not $res)) { $inputSaveBox.Text = "ZIP yedekleme hatası: $err" }
                else { $inputSaveBox.Text = "✓ Oyun kayıtları yedeklendi ($($res.SizeMB) MB): $($res.Path)"; $statusTxt.Text = "Oyun save yedeği tamamlandı." }
            }
        }
    })

    # ==========================================================================
    # TAB 5: GİZLİ CPU GÜÇ & SICAKLIK STÜDYOSU (FAZ 3 #6)
    # ==========================================================================
    $cpuPlanBadgeTxt = $dlg.FindName("CpuPlanBadgeTxt")
    $btnCpuRead      = $dlg.FindName("BtnCpuRead")
    $cpuCurBoostTxt  = $dlg.FindName("CpuCurBoostTxt")
    $cpuCurFreqTxt   = $dlg.FindName("CpuCurFreqTxt")
    $cmbBoostAC      = $dlg.FindName("CmbBoostAC")
    $cmbBoostDC      = $dlg.FindName("CmbBoostDC")
    $cmbFreqAC       = $dlg.FindName("CmbFreqAC")
    $cmbFreqDC       = $dlg.FindName("CmbFreqDC")
    $txtCustomFreqAC = $dlg.FindName("TxtCustomFreqAC")
    $txtCustomFreqDC = $dlg.FindName("TxtCustomFreqDC")
    $chkCpuUnhide    = $dlg.FindName("ChkCpuUnhide")
    $btnCpuApply     = $dlg.FindName("BtnCpuApply")
    $btnCpuReset     = $dlg.FindName("BtnCpuReset")
    $cpuPowerLogBox  = $dlg.FindName("CpuPowerLogBox")

    $boostOpts = @(
        "Değiştirme",
        "0 — Devre Dışı (En Serin / Turbo Kapalı)",
        "1 — Etkin (Enabled)",
        "2 — Agresif (Windows Varsayılanı)",
        "3 — Verimli Etkin (Efficient Enabled)",
        "4 — Verimli Agresif (Laptop İçin Dengeli/Serin)",
        "5 — Garantili Agresif",
        "6 — Garantili Verimli Agresif"
    )
    foreach ($bo in $boostOpts) { [void]$cmbBoostAC.Items.Add($bo); [void]$cmbBoostDC.Items.Add($bo) }
    $cmbBoostAC.SelectedIndex = 0; $cmbBoostDC.SelectedIndex = 0

    $freqOpts = @("Değiştirme", "0 (Limitsiz — Varsayılan)", "2500 MHz", "3000 MHz", "3500 MHz", "4000 MHz", "4500 MHz")
    foreach ($fo in $freqOpts) { [void]$cmbFreqAC.Items.Add($fo); [void]$cmbFreqDC.Items.Add($fo) }
    $cmbFreqAC.SelectedIndex = 0; $cmbFreqDC.SelectedIndex = 0

    $readCpuPowerAsync = {
        $fnMap = & $packFuncs @("Invoke-DiagExternalCmd", "Get-HiddenCpuPowerSettings")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $btnCpuRead -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-HiddenCpuPowerSettings)
        } -OnCompleted {
            param($st, $err)
            if (-not $st) { $cpuPowerLogBox.Text = "CPU güç ayarları okunamadı: $err"; return }
            $cpuPlanBadgeTxt.Text = "Aktif Güç Planı: $($st.PlanName)"
            $cpuCurBoostTxt.Text  = "Priz (AC): $($st.BoostACLabel)`nPil  (DC): $($st.BoostDCLabel)"
            $fAc = if ($null -eq $st.MaxFreqAC) { "Okunamadı" } elseif ($st.MaxFreqAC -eq 0) { "Limitsiz (0 MHz)" } else { "$($st.MaxFreqAC) MHz" }
            $fDc = if ($null -eq $st.MaxFreqDC) { "Okunamadı" } elseif ($st.MaxFreqDC -eq 0) { "Limitsiz (0 MHz)" } else { "$($st.MaxFreqDC) MHz" }
            $cpuCurFreqTxt.Text   = "Priz (AC): $fAc`nPil  (DC): $fDc"
            $statusTxt.Text       = "Gizli CPU güç ayarları okundu ($($st.PlanName))."
        }
    }

    $parseFreqChoice = {
        param($Combo, $CustomBox)
        $rawC = $CustomBox.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($rawC)) {
            $n = 0
            if ([int]::TryParse($rawC, [ref]$n)) { return $n }
            throw "Geçersiz özel MHz değeri: $rawC"
        }
        $selTxt = "$($Combo.SelectedItem)"
        if ($selTxt -eq "Değiştirme") { return $null }
        if ($selTxt -match '^(\d+)') { return [int]$Matches[1] }
        return $null
    }

    $btnCpuRead.Add_Click({ & $readCpuPowerAsync })
    $btnCpuApply.Add_Click({
        try {
            $bAc = if ($cmbBoostAC.SelectedIndex -gt 0) { $cmbBoostAC.SelectedIndex - 1 } else { $null }
            $bDc = if ($cmbBoostDC.SelectedIndex -gt 0) { $cmbBoostDC.SelectedIndex - 1 } else { $null }
            $fAc = & $parseFreqChoice $cmbFreqAC $txtCustomFreqAC
            $fDc = & $parseFreqChoice $cmbFreqDC $txtCustomFreqDC
            $unh = [bool]$chkCpuUnhide.IsChecked

            if ($null -eq $bAc -and $null -eq $bDc -and $null -eq $fAc -and $null -eq $fDc -and (-not $unh)) {
                $cpuPowerLogBox.Text = "Değiştirmek istediğiniz en az bir Boost Modu, Frekans (MHz) veya Görünürlük seçeneği belirleyin."
                return
            }

            $applied = @(Set-HiddenCpuPowerSettings -BoostAC $bAc -BoostDC $bDc -MaxFreqAC $fAc -MaxFreqDC $fDc -UnhideInPowerOptions:$unh)
            $cpuPowerLogBox.Text = "[UYGULANDI — powercfg /setactive SCHEME_CURRENT]`n  ✓ " + ($applied -join "`n  ✓ ")
            $statusTxt.Text = "Gizli CPU güç/sıcaklık ayarları uygulandı."
            Write-DebloatLog -Level "OK" -Message ("[CPU Güç] " + ($applied -join " | "))
            & $readCpuPowerAsync
        } catch {
            $cpuPowerLogBox.Text = "Uygulama hatası: $($_.Exception.Message)"
        }
    })

    $btnCpuReset.Add_Click({
        try {
            $applied = @(Set-HiddenCpuPowerSettings -ResetToDefaults)
            $cmbBoostAC.SelectedIndex = 0; $cmbBoostDC.SelectedIndex = 0
            $cmbFreqAC.SelectedIndex  = 0; $cmbFreqDC.SelectedIndex  = 0
            $txtCustomFreqAC.Text = ""; $txtCustomFreqDC.Text = ""
            $cpuPowerLogBox.Text = "[VARSAYILANA DÖNDÜRÜLDÜ]`n  ✓ " + ($applied -join "`n  ✓ ")
            $statusTxt.Text = "CPU Boost ve Frekans sınırları varsayılana döndürüldü."
            Write-DebloatLog -Level "OK" -Message "[CPU Güç] Varsayılana döndürüldü (Boost=2 Agresif, Frekans=Limitsiz)."
            & $readCpuPowerAsync
        } catch {
            $cpuPowerLogBox.Text = "Sıfırlama hatası: $($_.Exception.Message)"
        }
    })

    # ==========================================================================
    # TAB 6: MOUSE HZ (POLLING RATE) & ÇİFT TIK ARIZA TESTİ (FAZ 3 #8 — SAF WPF)
    # ==========================================================================
    $mouseHzPad        = $dlg.FindName("MouseHzPad")
    $txtMouseCurHz     = $dlg.FindName("TxtMouseCurHz")
    $txtMouseAvgHz     = $dlg.FindName("TxtMouseAvgHz")
    $txtMouseMaxHz     = $dlg.FindName("TxtMouseMaxHz")
    $txtMouseSamples   = $dlg.FindName("TxtMouseSamples")
    $btnResetMouseHz   = $dlg.FindName("BtnResetMouseHz")

    $mouseClickPad     = $dlg.FindName("MouseClickPad")
    $txtClickFaultAlrt = $dlg.FindName("TxtClickFaultAlert")
    $txtLeftStats      = $dlg.FindName("TxtLeftStats")
    $txtRightStats     = $dlg.FindName("TxtRightStats")
    $mouseClickLogBox  = $dlg.FindName("MouseClickLogBox")
    $btnResetClickTest = $dlg.FindName("BtnResetClickTest")

    $hzState = @{
        Sw          = [System.Diagnostics.Stopwatch]::StartNew()
        WindowTimes = (New-Object 'System.Collections.Generic.Queue[double]')
        LastUiMs    = 0.0
        MaxHz       = 0
        SumHz       = 0L
        HzTicks     = 0
        TotalMoves  = 0
    }

    $mouseHzPad.Add_MouseMove({
        $nowMs = $hzState.Sw.Elapsed.TotalMilliseconds
        $hzState.TotalMoves++
        $hzState.WindowTimes.Enqueue($nowMs)
        $cutoff = $nowMs - 1000.0
        while ($hzState.WindowTimes.Count -gt 0 -and $hzState.WindowTimes.Peek() -lt $cutoff) {
            [void]$hzState.WindowTimes.Dequeue()
        }
        if (($nowMs - $hzState.LastUiMs) -ge 50.0) {
            $hzState.LastUiMs = $nowMs
            $curHz = $hzState.WindowTimes.Count
            if ($curHz -gt $hzState.MaxHz) { $hzState.MaxHz = $curHz }
            if ($curHz -gt 10) { $hzState.SumHz += $curHz; $hzState.HzTicks++ }
            $avgHz = if ($hzState.HzTicks -gt 0) { [int][math]::Round($hzState.SumHz / $hzState.HzTicks) } else { $curHz }
            $txtMouseCurHz.Text   = "Canlı: $curHz Hz"
            $txtMouseAvgHz.Text   = "Ort: $avgHz Hz"
            $txtMouseMaxHz.Text   = "Tepe: $($hzState.MaxHz) Hz"
            $txtMouseSamples.Text = "($($hzState.TotalMoves) olay)"
        }
    })

    $btnResetMouseHz.Add_Click({
        $hzState.WindowTimes.Clear()
        $hzState.MaxHz = 0; $hzState.SumHz = 0L; $hzState.HzTicks = 0; $hzState.TotalMoves = 0; $hzState.LastUiMs = 0.0
        $hzState.Sw.Restart()
        $txtMouseCurHz.Text = "Canlı: 0 Hz"; $txtMouseAvgHz.Text = "Ort: 0 Hz"; $txtMouseMaxHz.Text = "Tepe: 0 Hz"; $txtMouseSamples.Text = "(0 olay)"
    })

    $clkState = @{
        Sw        = [System.Diagnostics.Stopwatch]::StartNew()
        LeftLast  = -1.0; LeftCnt  = 0; LeftMin  = 999999.0; LeftFaults  = 0
        RightLast = -1.0; RightCnt = 0; RightMin = 999999.0; RightFaults = 0
    }

    $recordClick = {
        param([string]$Side)
        $nowMs = $clkState.Sw.Elapsed.TotalMilliseconds
        $delta = $null
        $isFault = $false
        if ($Side -eq "Sol") {
            $clkState.LeftCnt++
            if ($clkState.LeftLast -ge 0) {
                $delta = [math]::Round(($nowMs - $clkState.LeftLast), 1)
                if ($delta -lt $clkState.LeftMin) { $clkState.LeftMin = $delta }
                if ($delta -lt 80.0) { $clkState.LeftFaults++; $isFault = $true }
            }
            $clkState.LeftLast = $nowMs
        } else {
            $clkState.RightCnt++
            if ($clkState.RightLast -ge 0) {
                $delta = [math]::Round(($nowMs - $clkState.RightLast), 1)
                if ($delta -lt $clkState.RightMin) { $clkState.RightMin = $delta }
                if ($delta -lt 80.0) { $clkState.RightFaults++; $isFault = $true }
            }
            $clkState.RightLast = $nowMs
        }

        $lMin = if ($clkState.LeftMin -lt 999999.0) { "$($clkState.LeftMin)" } else { "—" }
        $rMin = if ($clkState.RightMin -lt 999999.0) { "$($clkState.RightMin)" } else { "—" }
        $lLastD = if ($Side -eq "Sol" -and $null -ne $delta) { "$delta" } else { "—" }
        $rLastD = if ($Side -eq "Sağ" -and $null -ne $delta) { "$delta" } else { "—" }

        if ($Side -eq "Sol") {
            $txtLeftStats.Text = "Sol Tık: $($clkState.LeftCnt)  ·  Son: $lLastD ms  ·  Min: $lMin ms  ·  Arıza: $($clkState.LeftFaults)"
        } else {
            $txtRightStats.Text = "Sağ Tık: $($clkState.RightCnt)  ·  Son: $rLastD ms  ·  Min: $rMin ms  ·  Arıza: $($clkState.RightFaults)"
        }

        $totFaults = $clkState.LeftFaults + $clkState.RightFaults
        if ($totFaults -gt 0) {
            $txtClickFaultAlrt.Text       = "⚠ Çift Tık Arızası Tespit Edildi! ($totFaults kez <80 ms)"
            $txtClickFaultAlrt.Foreground = $br["ErrFg"]
        }

        if ($mouseClickLogBox.Text.StartsWith("Tıklama")) { $mouseClickLogBox.Clear() }
        if ($null -ne $delta) {
            $flag = if ($isFault) { "  <-- ⚠ ÇİFT TIK (<80 ms)!" } else { "  (Normal)" }
            $mouseClickLogBox.AppendText("[$Side] Aralık: $delta ms$flag`r`n")
        } else {
            $mouseClickLogBox.AppendText("[$Side] İlk tıklama kaydedildi.`r`n")
        }
        $mouseClickLogBox.ScrollToEnd()
    }

    $mouseClickPad.Add_PreviewMouseLeftButtonDown({ param($s, $e) & $recordClick "Sol" })
    $mouseClickPad.Add_PreviewMouseRightButtonDown({ param($s, $e) $e.Handled = $true; & $recordClick "Sağ" })
    $btnResetClickTest.Add_Click({
        $clkState.LeftLast = -1.0; $clkState.LeftCnt = 0; $clkState.LeftMin = 999999.0; $clkState.LeftFaults = 0
        $clkState.RightLast = -1.0; $clkState.RightCnt = 0; $clkState.RightMin = 999999.0; $clkState.RightFaults = 0
        $clkState.Sw.Restart()
        $txtLeftStats.Text  = "Sol Tık: 0  ·  Son: — ms  ·  Min: — ms  ·  Arıza: 0"
        $txtRightStats.Text = "Sağ Tık: 0  ·  Son: — ms  ·  Min: — ms  ·  Arıza: 0"
        $txtClickFaultAlrt.Text       = "Normal — Arıza tespit edilmedi"
        $txtClickFaultAlrt.Foreground = $br["OkFg"]
        $mouseClickLogBox.Text        = "Tıklama aralıkları burada canlı listelenir..."
    })

    # ==========================================================================
    # TAB 7: ÖLÜ PİKSEL & EKRAN IŞIK SIZMASI (IPS GLOW) TESTİ (FAZ 3 #9)
    # ==========================================================================
    $launchDeadPixelTest = {
        param([int]$StartIndex = 0)
        $colors = @(
            @{ Name = "Siyah (#000000) — IPS Glow & Sıkışmış Piksel"; Hex = "#000000"; HudBg = "#CC1A1A1A"; HudFg = "#FFFFFF" },
            @{ Name = "Beyaz (#FFFFFF) — Ölü Piksel & Renk Homojenliği"; Hex = "#FFFFFF"; HudBg = "#CC1A1A1A"; HudFg = "#FFFFFF" },
            @{ Name = "Kırmızı (#FF0000) — Kırmızı Alt Piksel"; Hex = "#FF0000"; HudBg = "#CC1A1A1A"; HudFg = "#FFFFFF" },
            @{ Name = "Yeşil (#00FF00) — Yeşil Alt Piksel"; Hex = "#00FF00"; HudBg = "#CC1A1A1A"; HudFg = "#FFFFFF" },
            @{ Name = "Mavi (#0000FF) — Mavi Alt Piksel"; Hex = "#0000FF"; HudBg = "#CC1A1A1A"; HudFg = "#FFFFFF" },
            @{ Name = "%25 Gri (#404040) — Koyu Gri Banding / Uniformity"; Hex = "#404040"; HudBg = "#CC1A1A1A"; HudFg = "#FFFFFF" },
            @{ Name = "%50 Gri (#808080) — Orta Gri Homojenlik"; Hex = "#808080"; HudBg = "#CC1A1A1A"; HudFg = "#FFFFFF" }
        )

        $pWin = New-Object System.Windows.Window
        $pWin.Title               = "Ölü Piksel & IPS Glow Testi"
        $pWin.WindowStyle         = [System.Windows.WindowStyle]::None
        $pWin.WindowState         = [System.Windows.WindowState]::Maximized
        $pWin.ResizeMode          = [System.Windows.ResizeMode]::NoResize
        $pWin.Topmost             = $true
        $pWin.ShowInTaskbar       = $false
        $pWin.Owner               = $dlg

        $grid = New-Object System.Windows.Controls.Grid
        $hud = New-Object System.Windows.Controls.Border
        $hud.CornerRadius        = New-Object System.Windows.CornerRadius(8)
        $hud.Padding             = New-Object System.Windows.Thickness(14, 9, 14, 9)
        $hud.Margin              = New-Object System.Windows.Thickness(20)
        $hud.HorizontalAlignment = "Left"
        $hud.VerticalAlignment   = "Top"
        $hud.Background          = $bConv.ConvertFromString("#CC141414")
        $hud.IsHitTestVisible    = $false

        $hudTxt = New-Object System.Windows.Controls.TextBlock
        $hudTxt.FontSize   = 13
        $hudTxt.FontWeight = "SemiBold"
        $hudTxt.Foreground = $bConv.ConvertFromString("#FFFFFF")
        $hud.Child = $hudTxt
        [void]$grid.Children.Add($hud)
        $pWin.Content = $grid

        $pxState = @{
            Idx       = $StartIndex
            HudHidden = $false
            HideTimer = (New-Object System.Windows.Threading.DispatcherTimer)
        }
        $pxState.HideTimer.Interval = [TimeSpan]::FromSeconds(3)
        $pxState.HideTimer.Add_Tick({
            $pxState.HideTimer.Stop()
            $hud.Visibility = [System.Windows.Visibility]::Collapsed
            $pWin.Cursor    = [System.Windows.Input.Cursors]::None
        })

        $applyColor = {
            $c = $colors[$pxState.Idx]
            $pWin.Background = $bConv.ConvertFromString($c.Hex)
            $hudTxt.Text     = "[$($pxState.Idx + 1)/$($colors.Count)] $($c.Name)   |   Tık / Boşluk / →: İleri   ·   ←: Geri   ·   H: İpucu   ·   ESC: Çıkış"
            if (-not $pxState.HudHidden) {
                $hud.Visibility = [System.Windows.Visibility]::Visible
                $pWin.Cursor    = [System.Windows.Input.Cursors]::Arrow
                $pxState.HideTimer.Stop()
                $pxState.HideTimer.Start()
            }
        }

        $nextColor = { $pxState.Idx = ($pxState.Idx + 1) % $colors.Count; & $applyColor }
        $prevColor = { $pxState.Idx = ($pxState.Idx - 1 + $colors.Count) % $colors.Count; & $applyColor }

        $pWin.Add_MouseLeftButtonDown({ & $nextColor })
        $pWin.Add_MouseRightButtonDown({ param($s, $e) $e.Handled = $true; & $prevColor })
        $pWin.Add_KeyDown({
            param($s, $e)
            if ($e.Key -eq [System.Windows.Input.Key]::Escape) {
                $e.Handled = $true; $pWin.Close()
            } elseif ($e.Key -eq [System.Windows.Input.Key]::Space -or $e.Key -eq [System.Windows.Input.Key]::Right) {
                $e.Handled = $true; & $nextColor
            } elseif ($e.Key -eq [System.Windows.Input.Key]::Left) {
                $e.Handled = $true; & $prevColor
            } elseif ($e.Key -eq [System.Windows.Input.Key]::H) {
                $e.Handled = $true
                $pxState.HudHidden = (-not $pxState.HudHidden)
                if ($pxState.HudHidden) {
                    $pxState.HideTimer.Stop()
                    $hud.Visibility = [System.Windows.Visibility]::Collapsed
                    $pWin.Cursor    = [System.Windows.Input.Cursors]::None
                } else {
                    & $applyColor
                }
            }
        })
        $pWin.Add_Closed({
            try { $pxState.HideTimer.Stop() } catch { }
            $pWin.Cursor = [System.Windows.Input.Cursors]::Arrow
        })

        & $applyColor
        [void]$pWin.ShowDialog()
    }

    $dlg.FindName("BtnStartPixelTest").Add_Click({ & $launchDeadPixelTest 0 })
    $dlg.FindName("BtnStartIpsGlow").Add_Click({ & $launchDeadPixelTest 0 })
    $dlg.FindName("BtnStartWhitePixel").Add_Click({ & $launchDeadPixelTest 1 })

    $dlg.FindName("GameCloseBtn").Add_Click({ $dlg.Close() })
    $dlg.Add_ContentRendered({
        & $refreshInputBadges
        & $refreshNicBadges
        & $readCpuPowerAsync
    })
    [void]$dlg.ShowDialog()
}
