function Invoke-WPFRepairStudio {
    param(
        [int]$InitialTab = 0
    )

    $pal = $sync.ThemePal
    if (-not $pal) {
        $pal = @{ WinBg = "#1C1C1C"; SideBg = "#141414"; Border = "#2A2A2A"; RowBg = "#242424"; RowHover = "#2B2B2B"; RowBd = "#323232"; Text = "#F3F3F3"; Sub = "#9A9A9A"; LogFg = "#CFCFCF" }
    }
    $isLight  = ($sync.CurrentTheme -eq "Light")
    $isAmoled = ($sync.CurrentTheme -eq "AMOLED")
    $isAccent = ($sync.CurrentTheme -eq "Accent" -and (-not [string]::IsNullOrWhiteSpace($sync.AccentHex)))

    $accentMain  = if ($isLight) { "#B45309" } elseif ($isAccent) { $sync.AccentHex } else { "#FBBF24" }
    $accentHover = if ($isLight) { "#92400E" } elseif ($isAccent) { $sync.AccentHex } else { "#FCD34D" }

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
        ComboHover  = if ($isLight) { "#FEF3C7" } else { "#302612" }
        Accent      = $accentMain
        AccentHover = $accentHover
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
        Title="WinLab — Kurtarma, Ses, Masaüstü &amp; Araçlar Merkezi"
        Width="1090" Height="745" MinWidth="900" MinHeight="610"
        WindowStartupLocation="CenterOwner" Background="$($t.WinBg)" Foreground="$($t.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
        <Style x:Key="RepPrimaryBtn" TargetType="Button">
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

        <Style x:Key="RepSecBtn" TargetType="Button">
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

        <Style x:Key="RepDangerBtn" TargetType="Button" BasedOn="{StaticResource RepSecBtn}">
            <Setter Property="Background" Value="$($t.ErrBg)"/>
            <Setter Property="Foreground" Value="$($t.ErrFg)"/>
            <Setter Property="BorderBrush" Value="$($t.ErrBd)"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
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
                                <ColumnDefinition Width="206"/>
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
            <TextBlock Text="Kurtarma, Masaüstü, Ses &amp; Araçlar Merkezi" FontSize="19" FontWeight="SemiBold" Foreground="$($t.Text)"/>
            <TextBlock Text="Hızlı Düzelt, UEFI/Güvenli Mod, Görünüm, Sağ Tık, Ses/Mikrofon, Bluetooth, Monitör Hz/HDR, Masaüstü Düzeni, Pencere Sabitleyici, Lisans/BitLocker ve God Mode."
                       FontSize="12" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,3,0,0"/>
        </StackPanel>

        <TabControl Name="RepairTabControl" Grid.Row="1">
            <!-- TAB 0: HIZLI DÜZELT & BIOS / GÜVENLİ MOD -->
            <TabItem Name="TabRepQuickFix" Header="Hızlı Düzelt &amp; UEFI">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Tek Tık 'Hızlı Düzelt' Reçeteleri" FontSize="14" FontWeight="SemiBold" Foreground="$($t.OkFg)"/>
                                <WrapPanel Margin="0,10,0,0">
                                    <Button Name="FixExplorerBtn" Content="Dosya Gezgini Yenile" Style="{StaticResource RepSecBtn}" Margin="0,0,8,8"/>
                                    <Button Name="FixStartBtn" Content="Başlat Menüsünü Onar" Style="{StaticResource RepSecBtn}" Margin="0,0,8,8"/>
                                    <Button Name="FixStoreBtn" Content="Microsoft Store Sıfırla (wsreset)" Style="{StaticResource RepSecBtn}" Margin="0,0,8,8"/>
                                    <Button Name="FixAudioBtn" Content="Ses Servisini Yeniden Başlat" Style="{StaticResource RepSecBtn}" Margin="0,0,8,8"/>
                                    <Button Name="FixNetworkBtn" Content="Ağ &amp; DNS Yığınını Sıfırla" Style="{StaticResource RepSecBtn}" Margin="0,0,8,8"/>
                                    <Button Name="FixSfcDismBtn" Content="DISM + SFC Sistem Onarımı" Style="{StaticResource RepSecBtn}" Foreground="$($t.InfoFg)" Margin="0,0,0,8"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.WarnBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Tek Tık UEFI / BIOS &amp; Güvenli Mod Kısayolları" FontSize="14" FontWeight="SemiBold" Foreground="$($t.WarnFg)"/>
                                <TextBlock Text="Tuş spamlamadan doğrudan anakart UEFI BIOS menüsüne veya Windows Güvenli Mod'a yeniden başlatır."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                <WrapPanel>
                                    <Button Name="RebootBiosBtn" Content="Doğrudan UEFI / BIOS'a Yeniden Başlat" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,6"/>
                                    <Button Name="RebootSafeBtn" Content="Güvenli Modda Aç (Minimal)" Style="{StaticResource RepDangerBtn}" Margin="0,0,8,6"/>
                                    <Button Name="ResetNormalBootBtn" Content="Normal Başlatmaya Döndür" Style="{StaticResource RepSecBtn}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <TextBox Name="RepairLogBox" Height="185" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 1: WINDOWS GÖRÜNÜM STÜDYOSU -->
            <TabItem Name="TabRepUiStudio" Header="Görünüm Stüdyosu">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="16" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Windows 10/11 Görünüm &amp; Kişiselleştirme Anahtarları" FontSize="14.5" FontWeight="SemiBold" Foreground="$($t.InfoFg)" Margin="0,0,0,12"/>
                                <CheckBox Name="UiDarkThemeChk" Content="Sistem ve Uygulamalar için Koyu Tema (Dark Mode)" FontSize="12.5" Margin="0,0,0,10"/>
                                <CheckBox Name="UiTaskbarLeftChk" Content="Windows 11 Görev Çubuğunu Sola Yasla (İşaretsiz = Ortala)" FontSize="12.5" Margin="0,0,0,10"/>
                                <CheckBox Name="UiClockSecChk" Content="Görev Çubuğu Saatinde Saniyeyi Göster" FontSize="12.5" Margin="0,0,0,10"/>
                                <CheckBox Name="UiFileExtChk" Content="Dosya Uzantılarını Göster (.exe, .txt, .json)" FontSize="12.5" Margin="0,0,0,10"/>
                                <CheckBox Name="UiHiddenFilesChk" Content="Gizli Dosya ve Klasörleri Göster" FontSize="12.5" Margin="0,0,0,10"/>
                                <CheckBox Name="UiClassicCtxChk" Content="Windows 11 Klasik Tam Sağ Tık Menüsü ('Daha fazla seçenek' kaldır)" FontSize="12.5" Margin="0,0,0,10"/>
                                <CheckBox Name="UiTranspChk" Content="Saydamlık (Transparency / Mica) Efektlerini Açık Tut" FontSize="12.5" Margin="0,0,0,14"/>
                                <StackPanel Orientation="Horizontal">
                                    <Button Name="ApplyUiStudioBtn" Content="Görünüm Ayarlarını Uygula &amp; Explorer Yenile" Style="{StaticResource RepPrimaryBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>
                        <TextBlock Name="UiStudioStatusTxt" Text="Mevcut Windows görünüm ayarlarınız canlı okundu." FontSize="12" Foreground="$($t.OkFg)"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 2: CANLI SAĞ TIK YÖNETİCİSİ -->
            <TabItem Name="TabRepContextMenu" Header="Sağ Tık Yöneticisi">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,8">
                        <Button Name="CtxRefreshBtn" Content="Sağ Tık Eklentilerini Tara" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,0"/>
                        <Button Name="CtxDisableBtn" Content="Seçili Eklentiyi Devre Dışı Bırak" Style="{StaticResource RepDangerBtn}" Margin="0,0,8,0"/>
                        <Button Name="CtxEnableBtn" Content="Geri Etkinleştir" Style="{StaticResource RepSecBtn}" Foreground="$($t.OkFg)"/>
                    </StackPanel>
                    <ListBox Name="CtxListBox" Grid.Row="1" Background="$($t.InputBg)" BorderBrush="$($t.InputBd)" BorderThickness="1"
                             FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Padding="6"/>
                    <TextBlock Name="CtxInfoTxt" Grid.Row="2" Text="3. parti programların sağ tık menüsüne eklediği girdileri buradan yönetebilirsin."
                               FontSize="11.5" Foreground="$($t.Sub)" Margin="0,8,0,0"/>
                </Grid>
            </TabItem>

            <!-- TAB 3: SES & MİKROFON STÜDYOSU (FAZ 5 #6) -->
            <TabItem Name="TabRepAudioStudio" Header="Ses &amp; Mikrofon Stüdyosu">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8">
                                    <Border Name="AudDuckBadge" DockPanel.Dock="Right" Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="4" Padding="8,3" VerticalAlignment="Center">
                                        <TextBlock Name="AudDuckBadgeTxt" Text="Okunuyor..." Foreground="$($t.InfoFg)" FontSize="11" FontWeight="SemiBold"/>
                                    </Border>
                                    <TextBlock Text="İletişimde Diğer Sesleri Kısma (Windows Audio Ducking)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center"/>
                                </DockPanel>
                                <TextBlock Text="Discord, Teams veya oyun içi sesli sohbet sırasında Windows'un diğer uygulama seslerini otomatik %80 kısmasını engeller (UserDuckingPreference — tamamen geri alınabilir)."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,10"/>
                                <WrapPanel VerticalAlignment="Center">
                                    <ComboBox Name="AudDuckingCombo" Width="300" Margin="0,0,10,6">
                                        <ComboBoxItem Content="0 — Tüm diğer sesleri kapat (%100 Kıs)"/>
                                        <ComboBoxItem Content="1 — Diğer sesleri %80 azalt (Windows Varsayılanı)"/>
                                        <ComboBoxItem Content="2 — Diğer sesleri %50 azalt"/>
                                        <ComboBoxItem Content="3 — Hiçbir şey yapma (Önerilen — Discord/Oyun)"/>
                                    </ComboBox>
                                    <Button Name="AudApplyDuckBtn" Content="Ayarı Uygula" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,6"/>
                                    <Button Name="AudRefreshBtn" Content="Durumu Yenile" Style="{StaticResource RepSecBtn}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8">
                                    <Border Name="AudSvcBadge" DockPanel.Dock="Right" Background="$($t.OkBg)" BorderBrush="$($t.OkBd)" BorderThickness="1" CornerRadius="4" Padding="8,3" VerticalAlignment="Center">
                                        <TextBlock Name="AudSvcStatusTxt" Text="Servisler okunuyor..." Foreground="$($t.OkFg)" FontSize="11" FontWeight="SemiBold"/>
                                    </Border>
                                    <TextBlock Text="Ses Servisleri &amp; Windows Denetim Paneli Kısayolları" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Text)" VerticalAlignment="Center"/>
                                </DockPanel>
                                <WrapPanel>
                                    <Button Name="AudRestartSvcBtn" Content="Audiosrv + AudioEndpointBuilder Yeniden Başlat" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,6"/>
                                    <Button Name="AudOpenMmsysBtn" Content="Klasik Ses Paneli (mmsys.cpl)" Style="{StaticResource RepSecBtn}" Margin="0,0,8,6"/>
                                    <Button Name="AudOpenMicBtn" Content="Kayıt / Mikrofon Ayarları" Style="{StaticResource RepSecBtn}" Margin="0,0,8,6"/>
                                    <Button Name="AudOpenSettingsBtn" Content="Windows Ses Ayarları" Style="{StaticResource RepSecBtn}" Margin="0,0,8,6"/>
                                    <Button Name="AudOpenMixerBtn" Content="Uygulama Ses Karıştırıcısı" Style="{StaticResource RepSecBtn}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13">
                            <StackPanel>
                                <TextBlock Text="Aktif Çıkış (Hoparlör/Kulaklık) &amp; Kayıt (Mikrofon) Aygıtları" FontSize="13" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,8"/>
                                <ListBox Name="AudDevicesList" Height="185" Background="$($t.InputBg)" BorderBrush="$($t.InputBd)" BorderThickness="1" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 4: BLUETOOTH & KABLOSUZ CİHAZ MERKEZİ (FAZ 5 #7) -->
            <TabItem Name="TabRepBluetooth" Header="Bluetooth &amp; Kablosuz">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <Border Grid.Row="0" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                        <StackPanel>
                            <DockPanel Margin="0,0,0,8">
                                <Border Name="BthPowerBadge" DockPanel.Dock="Right" Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="4" Padding="8,3" VerticalAlignment="Center">
                                    <TextBlock Name="BthUsbSuspTxt" Text="Güç durumu okunuyor..." Foreground="$($t.InfoFg)" FontSize="11" FontWeight="SemiBold"/>
                                </Border>
                                <TextBlock Text="Bluetooth / USB Seçici Askıya Alma (Güç Tasarrufu)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center"/>
                            </DockPanel>
                            <TextBlock Text="Kablosuz fare, kulaklık veya kontrolcülerin uykuda/boşta anlık kopmasını önlemek için USB Seçici Askıya Alma özelliğini tek tıkla kapatıp açabilirsiniz."
                                       FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,8"/>
                            <WrapPanel>
                                <Button Name="BthScanBtn" Content="Cihazları &amp; Pil Yüzdelerini Tara" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,4"/>
                                <Button Name="BthUsbSuspDisableBtn" Content="Güç Tasarrufunu Kapat (Kopmaları Önle)" Style="{StaticResource RepSecBtn}" Margin="0,0,8,4"/>
                                <Button Name="BthUsbSuspEnableBtn" Content="Güç Tasarrufunu Aç (Varsayılan)" Style="{StaticResource RepSecBtn}" Margin="0,0,8,4"/>
                                <Button Name="BthOpenSettingsBtn" Content="Windows Bluetooth Ayarları" Style="{StaticResource RepSecBtn}" Margin="0,0,0,4"/>
                            </WrapPanel>
                        </StackPanel>
                    </Border>

                    <ListBox Name="BthDeviceList" Grid.Row="1" Background="$($t.InputBg)" BorderBrush="$($t.InputBd)" BorderThickness="1" FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Padding="6"/>

                    <TextBlock Name="BthStatusTxt" Grid.Row="2" Text="Eşleşmiş Bluetooth aygıtları ve DEVPKEY pil bilgileri taranmaya hazır." FontSize="12" Foreground="$($t.Sub)" Margin="0,8,0,0"/>
                </Grid>
            </TabItem>

            <!-- TAB 5: MONİTÖR YENİLEME HIZI (Hz), HDR & ÇOKLU EKRAN (FAZ 5 #8) -->
            <TabItem Name="TabRepDisplayHz" Header="Monitör Hz &amp; Çoklu Ekran">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8">
                                    <Button Name="DspRefreshBtn" DockPanel.Dock="Right" Content="Ekranları Yenile" Style="{StaticResource RepSecBtn}"/>
                                    <TextBlock Text="Aktif Monitörler &amp; Güvenli Yenileme Hızı (Hz) Geçişi" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center"/>
                                </DockPanel>
                                <TextBlock Text="Hz değişikliği önce CDS_TEST ile doğrulanır, ardından geçici uygulanır ve 15 saniye içinde onaylanmazsa otomatik olarak eski yenileme hızına geri döner."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,10"/>
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="95"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="Monitör:" VerticalAlignment="Center" Foreground="$($t.Text)"/>
                                    <ComboBox Name="DspMonitorCombo" Grid.Column="1"/>
                                </Grid>
                                <WrapPanel VerticalAlignment="Center" Margin="0,0,0,8">
                                    <TextBlock Text="Desteklenen Hz:" VerticalAlignment="Center" Foreground="$($t.Text)" Margin="0,0,8,4"/>
                                    <ComboBox Name="DspModeCombo" Width="160" Margin="0,0,10,4"/>
                                    <Button Name="DspApplyHzBtn" Content="Seçili Hz'i Güvenle Uygula (15 sn Onay)" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,0,4"/>
                                </WrapPanel>
                                <TextBlock Name="DspCurInfoTxt" Text="Monitör bilgisi okunuyor..." FontSize="12" Foreground="$($t.InfoFg)" TextWrapping="Wrap"/>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Çoklu Ekran Projeksiyon Anahtarı (DisplaySwitch.exe)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,8"/>
                                <WrapPanel>
                                    <Button Name="DspSwInternalBtn" Content="Yalnızca Ekran 1 (/internal)" Style="{StaticResource RepSecBtn}" Margin="0,0,8,6"/>
                                    <Button Name="DspSwExtendBtn" Content="Uzat (/extend)" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,6"/>
                                    <Button Name="DspSwCloneBtn" Content="Yinele (/clone)" Style="{StaticResource RepSecBtn}" Margin="0,0,8,6"/>
                                    <Button Name="DspSwExternalBtn" Content="Yalnızca Ekran 2 (/external)" Style="{StaticResource RepSecBtn}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13">
                            <StackPanel>
                                <DockPanel>
                                    <Button Name="DspOpenHdrBtn" DockPanel.Dock="Right" Content="Windows HDR &amp; Gelişmiş Ekran Ayarları" Style="{StaticResource RepSecBtn}"/>
                                    <StackPanel VerticalAlignment="Center" Margin="0,0,10,0">
                                        <TextBlock Text="HDR Durumu" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Text)"/>
                                        <TextBlock Name="DspHdrInfoTxt" Text="Okunuyor..." FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,3,0,0"/>
                                    </StackPanel>
                                </DockPanel>
                            </StackPanel>
                        </Border>
                        <TextBlock Name="DspStatusTxt" Text="Hazır." FontSize="12" Foreground="$($t.Sub)" Margin="0,8,0,0"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 6: MASAÜSTÜ SİMGE & GÖREV ÇUBUĞU DÜZEN YEDEKLEYİCİ (FAZ 5 #9) -->
            <TabItem Name="TabRepDesktopLayout" Header="Masaüstü &amp; Görev Çubuğu">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Masaüstü Simge Konumları &amp; Görev Çubuğu Düzen Yedeği" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Accent)" Margin="0,0,0,6"/>
                                <TextBlock Text="Windows Shell Bags\1\Desktop (ItemPos* ve Windows 11 IconLayouts) ile temel görev çubuğu düzenini %LOCALAPPDATA%\WinLab\desktop-layout-backup.json olarak yedekler ve geri yükler."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,10"/>
                                <Border Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,10">
                                    <TextBlock Name="DlyBackupInfoTxt" Text="Yedek durumu kontrol ediliyor..." Foreground="$($t.InfoFg)" FontSize="12" TextWrapping="Wrap"/>
                                </Border>
                                <CheckBox Name="DlyRestartExpChk" Content="Geri yükleme sırasında Explorer'ı önce durdurup sonra otomatik başlat (Simge konumlarının uygulanması için önerilir)" IsChecked="False" Margin="0,0,0,10"/>
                                <WrapPanel>
                                    <Button Name="DlyBackupBtn" Content="Mevcut Düzeni Yedekle (JSON)" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,6"/>
                                    <Button Name="DlyRestoreBtn" Content="Yedekten Geri Yükle" Style="{StaticResource RepSecBtn}" Margin="0,0,8,6"/>
                                    <Button Name="DlyOpenBakDirBtn" Content="Yedek Klasörünü Aç" Style="{StaticResource RepSecBtn}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>
                        <TextBox Name="DlyDetailBox" Height="210" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Text="Masaüstü &amp; Görev Çubuğu düzen yedekleyici hazır."/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 7: PENCERE SABİTLEYİCİ & ŞEFFAFLIK KONTROLÜ (FAZ 5 #10) -->
            <TabItem Name="TabRepWindowCtrl" Header="Pencere Üstte &amp; Saydamlık">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <DockPanel Grid.Row="0" Margin="0,0,0,8">
                        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                            <Button Name="WinRefreshBtn" Content="Açık Pencereleri Yenile" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,0"/>
                            <Button Name="WinResetAllBtn" Content="Tümünü Normale Döndür" Style="{StaticResource RepDangerBtn}"/>
                        </StackPanel>
                        <TextBlock Text="Açık Üst Seviye Pencereler (Always-on-Top &amp; %25–%100 Saydamlık)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center"/>
                    </DockPanel>

                    <ListBox Name="WinList" Grid.Row="1" Background="$($t.InputBg)" BorderBrush="$($t.InputBd)" BorderThickness="1" FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Padding="6"/>

                    <Border Grid.Row="2" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,10,0,0">
                        <WrapPanel VerticalAlignment="Center">
                            <Button Name="WinToggleTopBtn" Content="Her Zaman Üstte Aç / Kapat" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,14,4"/>
                            <TextBlock Text="Saydamlık:" VerticalAlignment="Center" Foreground="$($t.Text)" Margin="0,0,8,4"/>
                            <Slider Name="WinOpacitySlider" Minimum="25" Maximum="100" Value="100" Width="170" IsSnapToTickEnabled="True" TickFrequency="5" VerticalAlignment="Center" Margin="0,0,8,4"/>
                            <TextBlock Name="WinOpacityValTxt" Text="%100" Width="44" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center" Margin="0,0,8,4"/>
                            <Button Name="WinApplyOpacityBtn" Content="Saydamlığı Uygula" Style="{StaticResource RepSecBtn}" Margin="0,0,0,4"/>
                        </WrapPanel>
                    </Border>

                    <TextBlock Name="WinStatusTxt" Grid.Row="3" Text="Bir pencere seçip sabitleme veya saydamlık uygulayabilirsiniz." FontSize="12" Foreground="$($t.Sub)" Margin="0,8,0,0"/>
                </Grid>
            </TabItem>

            <!-- TAB 8: LİSANS & BİTLOCKER KURTARMA ANAHTARI YEDEKLEYİCİ (FAZ 5 #11) -->
            <TabItem Name="TabRepLicenseKeys" Header="Lisans &amp; BitLocker Yedek">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <Border Grid.Row="0" Background="$($t.WarnBg)" BorderBrush="$($t.WarnBd)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                        <TextBlock Foreground="$($t.WarnFg)" FontSize="11.5" TextWrapping="Wrap"
                                   Text="GÜVENLİK UYARISI: Windows OEM ürün anahtarı ve BitLocker 48 haneli kurtarma anahtarları hassas verilerdir. Varsayılan olarak maskeli gösterilir; dışa aktarılan .txt dosyasını güvenli bir USB bellek veya şifreli kasada saklayın."/>
                    </Border>

                    <WrapPanel Grid.Row="1" Margin="0,0,0,10">
                        <Button Name="KeyScanBtn" Content="Lisans &amp; BitLocker Anahtarlarını Oku" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,4"/>
                        <Button Name="KeyToggleMaskBtn" Content="Anahtarları Göster" Style="{StaticResource RepSecBtn}" Margin="0,0,8,4"/>
                        <Button Name="KeyCopyBtn" Content="Özeti Panoya Kopyala" Style="{StaticResource RepSecBtn}" Margin="0,0,8,4"/>
                        <Button Name="KeyExportBtn" Content=".txt Olarak Yedekle..." Style="{StaticResource RepSecBtn}" Margin="0,0,0,4"/>
                    </WrapPanel>

                    <TextBox Name="KeyInfoBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                             FontFamily="Cascadia Mono, Consolas" FontSize="12" Text="Salt-okunur lisans ve BitLocker sorgusu için 'Lisans &amp; BitLocker Anahtarlarını Oku' butonuna tıklayın."/>

                    <TextBlock Name="KeyStatusTxt" Grid.Row="3" Text="Anahtarlar ekran paylaşımına karşı varsayılan olarak gizlidir." FontSize="12" Foreground="$($t.Sub)" Margin="0,8,0,0"/>
                </Grid>
            </TabItem>

            <!-- TAB 9: GİZLİ WINDOWS ÇEKMECESİ / GOD MODE PANELİ (FAZ 5 #12) -->
            <TabItem Name="TabRepGodMode" Header="Gizli Araçlar (God Mode)">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <DockPanel Grid.Row="0" Margin="0,0,0,10">
                        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                            <Button Name="GodOpenDirectBtn" Content="God Mode Klasörünü Aç" Style="{StaticResource RepPrimaryBtn}" Margin="0,0,8,0"/>
                            <Button Name="GodCreateDesktopBtn" Content="Masaüstüne God Mode Ekle" Style="{StaticResource RepSecBtn}"/>
                        </StackPanel>
                        <DockPanel>
                            <TextBlock DockPanel.Dock="Left" Text="Ara:" VerticalAlignment="Center" Foreground="$($t.Sub)" Margin="0,0,8,0"/>
                            <TextBox Name="GodSearchBox"/>
                        </DockPanel>
                    </DockPanel>

                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <WrapPanel Name="GodToolsPanel"/>
                    </ScrollViewer>

                    <TextBlock Name="GodStatusTxt" Grid.Row="2" Text="Windows'un gizli yönetim araçlarını tek tıkla başlatın." FontSize="12" Foreground="$($t.Sub)" Margin="0,8,0,0"/>
                </Grid>
            </TabItem>
        </TabControl>

        <DockPanel Grid.Row="2" Margin="0,10,0,0">
            <Button Name="RepCloseBtn" DockPanel.Dock="Right" Content="Kapat" Style="{StaticResource RepSecBtn}" Padding="16,7" Margin="10,0,0,0"/>
            <TextBlock Name="RepStatusTxt" Text="Hazır — Kurtarma, Ses, Masaüstü &amp; Araçlar Merkezi" FontSize="12" Foreground="$($t.Sub)" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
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

    $packFuncs = {
        param([string[]]$Names)
        $map = @{}
        foreach ($n in $Names) {
            $ci = Get-Item "function:$n" -ErrorAction SilentlyContinue
            if ($ci) { $map[$n] = $ci.Definition }
        }
        return $map
    }

    $repTabCtrl = $dlg.FindName("RepairTabControl")
    if ($InitialTab -ge 0 -and $InitialTab -lt $repTabCtrl.Items.Count) {
        $repTabCtrl.SelectedIndex = $InitialTab
    }

    # --- Mevcut Tab 0..2 kontrolleri ---
    $repairLog   = $dlg.FindName("RepairLogBox")
    $statusTxt   = $dlg.FindName("RepStatusTxt")
    $uiStatus    = $dlg.FindName("UiStudioStatusTxt")
    $ctxList     = $dlg.FindName("CtxListBox")
    $ctxInfo     = $dlg.FindName("CtxInfoTxt")

    # --- Yeni Faz 5 Tab 3..9 kontrolleri ---
    $audDuckBadge    = $dlg.FindName("AudDuckBadge")
    $audDuckBadgeTxt = $dlg.FindName("AudDuckBadgeTxt")
    $audDuckCombo    = $dlg.FindName("AudDuckingCombo")
    $audApplyDuckBtn = $dlg.FindName("AudApplyDuckBtn")
    $audRefreshBtn   = $dlg.FindName("AudRefreshBtn")
    $audSvcBadge     = $dlg.FindName("AudSvcBadge")
    $audSvcStatusTxt = $dlg.FindName("AudSvcStatusTxt")
    $audRestartBtn   = $dlg.FindName("AudRestartSvcBtn")
    $audOpenMmsys    = $dlg.FindName("AudOpenMmsysBtn")
    $audOpenMic      = $dlg.FindName("AudOpenMicBtn")
    $audOpenSettings = $dlg.FindName("AudOpenSettingsBtn")
    $audOpenMixer    = $dlg.FindName("AudOpenMixerBtn")
    $audDevicesList  = $dlg.FindName("AudDevicesList")

    $bthPowerBadge   = $dlg.FindName("BthPowerBadge")
    $bthUsbSuspTxt   = $dlg.FindName("BthUsbSuspTxt")
    $bthScanBtn      = $dlg.FindName("BthScanBtn")
    $bthSuspDisBtn   = $dlg.FindName("BthUsbSuspDisableBtn")
    $bthSuspEnBtn    = $dlg.FindName("BthUsbSuspEnableBtn")
    $bthOpenSetBtn   = $dlg.FindName("BthOpenSettingsBtn")
    $bthDeviceList   = $dlg.FindName("BthDeviceList")
    $bthStatusTxt    = $dlg.FindName("BthStatusTxt")

    $dspRefreshBtn   = $dlg.FindName("DspRefreshBtn")
    $dspMonCombo     = $dlg.FindName("DspMonitorCombo")
    $dspModeCombo    = $dlg.FindName("DspModeCombo")
    $dspApplyHzBtn   = $dlg.FindName("DspApplyHzBtn")
    $dspCurInfoTxt   = $dlg.FindName("DspCurInfoTxt")
    $dspHdrInfoTxt   = $dlg.FindName("DspHdrInfoTxt")
    $dspOpenHdrBtn   = $dlg.FindName("DspOpenHdrBtn")
    $dspSwIntBtn     = $dlg.FindName("DspSwInternalBtn")
    $dspSwExtBtn     = $dlg.FindName("DspSwExtendBtn")
    $dspSwClnBtn     = $dlg.FindName("DspSwCloneBtn")
    $dspSwSecBtn     = $dlg.FindName("DspSwExternalBtn")
    $dspStatusTxt    = $dlg.FindName("DspStatusTxt")

    $dlyBackupInfo   = $dlg.FindName("DlyBackupInfoTxt")
    $dlyRestExpChk   = $dlg.FindName("DlyRestartExpChk")
    $dlyBackupBtn    = $dlg.FindName("DlyBackupBtn")
    $dlyRestoreBtn   = $dlg.FindName("DlyRestoreBtn")
    $dlyOpenDirBtn   = $dlg.FindName("DlyOpenBakDirBtn")
    $dlyDetailBox    = $dlg.FindName("DlyDetailBox")

    $winRefreshBtn   = $dlg.FindName("WinRefreshBtn")
    $winResetAllBtn  = $dlg.FindName("WinResetAllBtn")
    $winList         = $dlg.FindName("WinList")
    $winToggleTopBtn = $dlg.FindName("WinToggleTopBtn")
    $winOpSlider     = $dlg.FindName("WinOpacitySlider")
    $winOpValTxt     = $dlg.FindName("WinOpacityValTxt")
    $winApplyOpBtn   = $dlg.FindName("WinApplyOpacityBtn")
    $winStatusTxt    = $dlg.FindName("WinStatusTxt")

    $keyScanBtn      = $dlg.FindName("KeyScanBtn")
    $keyToggleBtn    = $dlg.FindName("KeyToggleMaskBtn")
    $keyCopyBtn      = $dlg.FindName("KeyCopyBtn")
    $keyExportBtn    = $dlg.FindName("KeyExportBtn")
    $keyInfoBox      = $dlg.FindName("KeyInfoBox")
    $keyStatusTxt    = $dlg.FindName("KeyStatusTxt")

    $godSearchBox    = $dlg.FindName("GodSearchBox")
    $godOpenDirBtn   = $dlg.FindName("GodOpenDirectBtn")
    $godCreateDesk   = $dlg.FindName("GodCreateDesktopBtn")
    $godToolsPanel   = $dlg.FindName("GodToolsPanel")
    $godStatusTxt    = $dlg.FindName("GodStatusTxt")

    $repState = @{
        CtxItems         = @()
        Monitors         = @()
        VisibleWindows   = @()
        ModifiedHandles  = New-Object 'System.Collections.Generic.HashSet[int64]'
        LicenseInfo      = $null
        BitLockerReport  = $null
        ShowSecrets      = $false
        GodCatalog       = @(Get-HiddenWindowsToolsCatalog)
    }

    # --- TAB 0: HIZLI DÜZELT & BIOS ---
    $restartExplorerAsync = {
        param($targetBox, $doneMsg, $btn)
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $btn -StatusLabel $statusTxt -BusyText "Dosya Gezgini yenileniyor..." -WorkScript {
            Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 600
            if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
                Start-Process explorer.exe
            }
            return "OK"
        } -OnCompleted {
            param($res, $err)
            if ($targetBox) { $targetBox.Text = if ($err) { "Explorer yenileme hatası: $err" } else { $doneMsg } }
            $statusTxt.Text = if ($err) { "Explorer hatası" } else { "Dosya Gezgini yenilendi." }
        }
    }

    $fixExpBtn = $dlg.FindName("FixExplorerBtn")
    $fixExpBtn.Add_Click({ & $restartExplorerAsync $repairLog "✓ Dosya Gezgini (explorer.exe) yeniden başlatıldı." $fixExpBtn })
    $dlg.FindName("FixStartBtn").Add_Click({
        try {
            Stop-Process -Name "StartMenuExperienceHost" -Force -ErrorAction SilentlyContinue
            Stop-Process -Name "ShellExperienceHost" -Force -ErrorAction SilentlyContinue
            $repairLog.Text = "✓ Başlat Menüsü ve Shell bileşenleri sıfırlanıp yeniden başlatıldı."
        } catch { $repairLog.Text = "Başlat sıfırlama hatası: $($_.Exception.Message)" }
    })
    $dlg.FindName("FixStoreBtn").Add_Click({
        try {
            Start-Process wsreset.exe -ErrorAction Stop
            $repairLog.Text = "✓ Microsoft Store önbellek sıfırlama (wsreset.exe) başlatıldı."
        } catch { $repairLog.Text = "Store sıfırlanamadı: $($_.Exception.Message)" }
    })
    $fixAudioBtn = $dlg.FindName("FixAudioBtn")
    $fixAudioBtn.Add_Click({
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $fixAudioBtn -StatusLabel $statusTxt -BusyText "Windows Ses servisleri yeniden başlatılıyor..." -WorkScript {
            Restart-Service -Name "Audiosrv" -Force -ErrorAction Stop
            Restart-Service -Name "AudioEndpointBuilder" -Force -ErrorAction SilentlyContinue
            return "✓ Windows Ses (Audiosrv) ve Ses Uç Noktası servisleri yeniden başlatıldı."
        } -OnCompleted {
            param($res, $err)
            $repairLog.Text = if ($err -and (-not $res)) { "Ses servisi hatası: $err" } else { "$res" }
            $statusTxt.Text = "Ses servisi işlemi tamamlandı."
        }
    })
    $fixNetBtn = $dlg.FindName("FixNetworkBtn")
    $fixNetBtn.Add_Click({
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $fixNetBtn -StatusLabel $statusTxt -BusyText "DNS, Winsock ve TCP/IP yığını sıfırlanıyor..." -WorkScript {
            ipconfig /flushdns 2>&1 | Out-Null
            netsh winsock reset 2>&1 | Out-Null
            netsh int ip reset 2>&1 | Out-Null
            return "✓ DNS önbelleği temizlendi, Winsock ve TCP/IP yığını sıfırlandı (Tam etki için yeniden başlatma önerilir)."
        } -OnCompleted {
            param($res, $err)
            $repairLog.Text = if ($err -and (-not $res)) { "Ağ sıfırlama hatası: $err" } else { "$res" }
            $statusTxt.Text = "Ağ yığını sıfırlandı."
        }
    })
    $dlg.FindName("FixSfcDismBtn").Add_Click({
        try {
            Start-Process cmd.exe -ArgumentList "/k DISM /Online /Cleanup-Image /RestoreHealth && sfc /scannow" -ErrorAction Stop
            $repairLog.Text = "✓ DISM RestoreHealth + SFC /scannow onarım penceresi açıldı."
        } catch { $repairLog.Text = "Onarım penceresi açılamadı: $($_.Exception.Message)" }
    })
    $dlg.FindName("RebootBiosBtn").Add_Click({
        $ans = [System.Windows.MessageBox]::Show("Bilgisayar şimdi doğrudan UEFI / BIOS ekranına yeniden başlatılacak. Devam edilsin mi?", "UEFI / BIOS", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -eq [System.Windows.MessageBoxResult]::Yes) {
            try { Start-Process shutdown.exe -ArgumentList "/r /fw /t 0" -ErrorAction Stop } catch { $repairLog.Text = "UEFI yeniden başlatma hatası: $($_.Exception.Message)" }
        }
    })
    $dlg.FindName("RebootSafeBtn").Add_Click({
        $warnSafe = "Bir sonraki açılış Güvenli Mod (Minimal — Ağsız) olarak ayarlanıp bilgisayar yeniden başlatılacak.`n`n⚠ ÖNEMLİ UYARI:`n• BitLocker şifrelemesi açıksa 48 haneli kurtarma anahtarı istenebilir.`n• Windows Hello PIN yerine yerel/Microsoft hesap parolanız gerekebilir.`n`nDevam etmek istediğinize emin misiniz?"
        $ans = [System.Windows.MessageBox]::Show($warnSafe, "Güvenli Mod — BitLocker & Şifre Uyarısı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -eq [System.Windows.MessageBoxResult]::Yes) {
            try {
                bcdedit /set "{current}" safeboot minimal 2>&1 | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    Start-Process shutdown.exe -ArgumentList "/r /t 0" -ErrorAction Stop
                } else {
                    $repairLog.Text = "⚠ bcdedit başarısız oldu (kod $LASTEXITCODE); sistem yeniden başlatılmadı."
                }
            } catch { $repairLog.Text = "Güvenli Mod ayarlanamadı: $($_.Exception.Message)" }
        }
    })
    $dlg.FindName("ResetNormalBootBtn").Add_Click({
        try {
            bcdedit /deletevalue "{current}" safeboot 2>$null
            $repairLog.Text = "✓ Normal Windows başlatma modu geri yüklendi."
        } catch { $repairLog.Text = "Normal mod ayarlanamadı: $($_.Exception.Message)" }
    })

    # --- TAB 1: WINDOWS GÖRÜNÜM STÜDYOSU ---
    $chkDark   = $dlg.FindName("UiDarkThemeChk")
    $chkLeft   = $dlg.FindName("UiTaskbarLeftChk")
    $chkSec    = $dlg.FindName("UiClockSecChk")
    $chkExt    = $dlg.FindName("UiFileExtChk")
    $chkHid    = $dlg.FindName("UiHiddenFilesChk")
    $chkCtx    = $dlg.FindName("UiClassicCtxChk")
    $chkTransp = $dlg.FindName("UiTranspChk")

    $pers = Get-ItemProperty -LiteralPath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -ErrorAction SilentlyContinue
    $adv  = Get-ItemProperty -LiteralPath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -ErrorAction SilentlyContinue
    $chkDark.IsChecked   = ($pers -and $pers.AppsUseLightTheme -eq 0)
    $chkTransp.IsChecked = ($pers -and $pers.EnableTransparency -eq 1)
    $chkLeft.IsChecked   = ($adv  -and $adv.TaskbarAl -eq 0)
    $chkSec.IsChecked    = ($adv  -and $adv.ShowSecondsInSystemClock -eq 1)
    $chkExt.IsChecked    = ($adv  -and $adv.HideFileExt -eq 0)
    $chkHid.IsChecked    = ($adv  -and $adv.Hidden -eq 1)
    $chkCtx.IsChecked    = (Test-Path -LiteralPath "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32")

    $applyUiBtn = $dlg.FindName("ApplyUiStudioBtn")
    $applyUiBtn.Add_Click({
        try {
            $persPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
            $advPath  = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
            if (-not (Test-Path -LiteralPath $persPath)) { New-Item -Path $persPath -Force | Out-Null }
            if (-not (Test-Path -LiteralPath $advPath))  { New-Item -Path $advPath  -Force | Out-Null }

            $themeVal = if ($chkDark.IsChecked) { 0 } else { 1 }
            Set-ItemProperty -LiteralPath $persPath -Name "AppsUseLightTheme" -Value $themeVal -Type DWord -ErrorAction Stop
            Set-ItemProperty -LiteralPath $persPath -Name "SystemUsesLightTheme" -Value $themeVal -Type DWord -ErrorAction Stop
            Set-ItemProperty -LiteralPath $persPath -Name "EnableTransparency" -Value $(if ($chkTransp.IsChecked) { 1 } else { 0 }) -Type DWord -ErrorAction Stop
            Set-ItemProperty -LiteralPath $advPath -Name "TaskbarAl" -Value $(if ($chkLeft.IsChecked) { 0 } else { 1 }) -Type DWord -ErrorAction Stop
            Set-ItemProperty -LiteralPath $advPath -Name "ShowSecondsInSystemClock" -Value $(if ($chkSec.IsChecked) { 1 } else { 0 }) -Type DWord -ErrorAction Stop
            Set-ItemProperty -LiteralPath $advPath -Name "HideFileExt" -Value $(if ($chkExt.IsChecked) { 0 } else { 1 }) -Type DWord -ErrorAction Stop
            Set-ItemProperty -LiteralPath $advPath -Name "Hidden" -Value $(if ($chkHid.IsChecked) { 1 } else { 2 }) -Type DWord -ErrorAction Stop

            $clsidKey = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
            if ($chkCtx.IsChecked) {
                if (-not (Test-Path -LiteralPath $clsidKey)) { New-Item -Path $clsidKey -Force | Out-Null }
                Set-ItemProperty -LiteralPath $clsidKey -Name "(Default)" -Value "" -ErrorAction Stop
            } else {
                Remove-Item -LiteralPath "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Recurse -Force -ErrorAction SilentlyContinue
            }

            & $restartExplorerAsync $uiStatus "✓ Tüm görünüm ayarları uygulandı ve Dosya Gezgini yenilendi!" $applyUiBtn
        } catch {
            $uiStatus.Text = "Görünüm ayarları uygulanamadı: $($_.Exception.Message)"
        }
    })

    # --- TAB 2: CANLI SAĞ TIK YÖNETİCİSİ ---
    $loadCtx = {
        $ctxList.Items.Clear()
        $repState.CtxItems = @()
        $paths = @(
            "Registry::HKEY_CLASSES_ROOT\*\shellex\ContextMenuHandlers",
            "Registry::HKEY_CLASSES_ROOT\Directory\Background\shellex\ContextMenuHandlers",
            "Registry::HKEY_CLASSES_ROOT\Directory\shellex\ContextMenuHandlers"
        )
        foreach ($rp in $paths) {
            if (-not (Test-Path -LiteralPath $rp)) { continue }
            $scope = if ($rp -like "*Background*") { "Masaüstü/Klasör Boşluk" } elseif ($rp -like "*Directory*") { "Klasör" } else { "Dosya (*)" }
            foreach ($k in @(Get-ChildItem -LiteralPath $rp -ErrorAction SilentlyContinue)) {
                $val = ""
                try { $val = (Get-ItemProperty -LiteralPath $k.PSPath -ErrorAction SilentlyContinue).'(default)' } catch {}
                $isDis = ($val -like "-*")
                $st = if ($isDis) { "[KAPALI]" } else { "[AKTİF] " }
                $repState.CtxItems += @{ Path = $k.PSPath; Name = $k.PSChildName; Val = $val }
                [void]$ctxList.Items.Add("$st [$scope]  $($k.PSChildName)   ($val)")
            }
        }
        $ctxInfo.Text = "Toplam $($repState.CtxItems.Count) sağ tık eklentisi bulundu."
    }
    $dlg.FindName("CtxRefreshBtn").Add_Click($loadCtx)
    $dlg.FindName("CtxDisableBtn").Add_Click({
        $idx = $ctxList.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $repState.CtxItems.Count) { return }
        $it = $repState.CtxItems[$idx]
        if ($it.Val -and (-not ($it.Val -like "-*"))) {
            try {
                Set-ItemProperty -LiteralPath $it.Path -Name "(Default)" -Value ("-" + $it.Val) -ErrorAction Stop
                & $loadCtx
                $ctxInfo.Text = "✓ Devre dışı bırakıldı: $($it.Name)"
            } catch { $ctxInfo.Text = "Değiştirilemedi (Sistem korumalı olabilir): $($_.Exception.Message)" }
        }
    })
    $dlg.FindName("CtxEnableBtn").Add_Click({
        $idx = $ctxList.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $repState.CtxItems.Count) { return }
        $it = $repState.CtxItems[$idx]
        if ($it.Val -like "-*") {
            try {
                Set-ItemProperty -LiteralPath $it.Path -Name "(Default)" -Value ($it.Val.Substring(1)) -ErrorAction Stop
                & $loadCtx
                $ctxInfo.Text = "✓ Geri etkinleştirildi: $($it.Name)"
            } catch { $ctxInfo.Text = "Etkinleştirilemedi: $($_.Exception.Message)" }
        }
    })

    # ==========================================================================
    # TAB 3: SES & MİKROFON STÜDYOSU (FAZ 5 #6)
    # ==========================================================================
    $refreshAudioStudio = {
        $fnMap = & $packFuncs @("Get-AudioStudioState")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $audRefreshBtn -StatusLabel $statusTxt -BusyText "Ses aygıtları ve servisleri okunuyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-AudioStudioState)
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) { $statusTxt.Text = "Ses durumu okunamadı: $err"; return }
            $audDuckBadgeTxt.Text = $res.DuckingLabel
            if ($res.DuckingValue -eq 3) {
                $audDuckBadge.Background = $br["OkBg"]; $audDuckBadge.BorderBrush = $br["OkBd"]; $audDuckBadgeTxt.Foreground = $br["OkFg"]
            } else {
                $audDuckBadge.Background = $br["WarnBg"]; $audDuckBadge.BorderBrush = $br["WarnBd"]; $audDuckBadgeTxt.Foreground = $br["WarnFg"]
            }
            if ($res.DuckingValue -ge 0 -and $res.DuckingValue -le 3) { $audDuckCombo.SelectedIndex = $res.DuckingValue }

            $svcOk = ($res.AudiosrvStatus -eq "Running" -and $res.EndpointSvcStatus -eq "Running")
            $audSvcStatusTxt.Text = "Audiosrv: $($res.AudiosrvStatus) | Endpoint: $($res.EndpointSvcStatus)"
            $audSvcBadge.Background = if ($svcOk) { $br["OkBg"] } else { $br["ErrBg"] }
            $audSvcBadge.BorderBrush = if ($svcOk) { $br["OkBd"] } else { $br["ErrBd"] }
            $audSvcStatusTxt.Foreground = if ($svcOk) { $br["OkFg"] } else { $br["ErrFg"] }

            $audDevicesList.Items.Clear()
            foreach ($d in @($res.Devices)) {
                [void]$audDevicesList.Items.Add("[$($d.Direction)]  $($d.Name)  ($($d.Status))")
            }
            if ($audDevicesList.Items.Count -eq 0) { [void]$audDevicesList.Items.Add("(Aktif ses uç noktası tespit edilmedi)") }
            $statusTxt.Text = "Ses & Mikrofon Stüdyosu güncellendi."
        }
    }
    $audRefreshBtn.Add_Click($refreshAudioStudio)

    $audApplyDuckBtn.Add_Click({
        $idx = $audDuckCombo.SelectedIndex
        if ($idx -lt 0 -or $idx -gt 3) { return }
        try {
            $r = Set-AudioDuckingPreference -Mode $idx
            $statusTxt.Text = $r.Message
            Write-DebloatLog -Level "OK" -Message "Ses Stüdyosu: $($r.Message)"
            & $refreshAudioStudio
        } catch {
            $statusTxt.Text = "Ducking ayarı hatası: $($_.Exception.Message)"
        }
    })

    $audRestartBtn.Add_Click({
        $fnMap = & $packFuncs @("Restart-AudioServices")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $audRestartBtn -StatusLabel $statusTxt -BusyText "Audiosrv ve AudioEndpointBuilder yeniden başlatılıyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Restart-AudioServices)
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $statusTxt.Text = $res.Message
                Write-DebloatLog -Level $(if ($res.Success) { "OK" } else { "ERROR" }) -Message "Ses Stüdyosu: $($res.Message)"
            } elseif ($err) {
                $statusTxt.Text = "Hata: $err"
            }
            & $refreshAudioStudio
        }
    })
    $audOpenMmsys.Add_Click({ Start-Process "control.exe" -ArgumentList "mmsys.cpl" })
    $audOpenMic.Add_Click({ Start-Process "control.exe" -ArgumentList "mmsys.cpl,,1" })
    $audOpenSettings.Add_Click({ Start-Process "ms-settings:sound" })
    $audOpenMixer.Add_Click({ Start-Process "ms-settings:apps-volume" })

    # ==========================================================================
    # TAB 4: BLUETOOTH & KABLOSUZ CİHAZ MERKEZİ (FAZ 5 #7)
    # ==========================================================================
    $refreshBluetooth = {
        $fnMap = & $packFuncs @("Invoke-DiagExternalCmd", "Get-BluetoothDevicesReport", "Get-WirelessPowerState")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $bthScanBtn -StatusLabel $bthStatusTxt -BusyText "Bluetooth cihazları, pil yüzdeleri (DEVPKEY) ve güç ayarları taranıyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return [PSCustomObject]@{
                Report = Get-BluetoothDevicesReport
                Power  = Get-WirelessPowerState
            }
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) { $bthStatusTxt.Text = "Bluetooth tarama hatası: $err"; return }
            $pwr = $res.Power
            $rep = $res.Report
            $bthUsbSuspTxt.Text = $pwr.StateText
            if ($pwr.IsDisabled) {
                $bthPowerBadge.Background = $br["OkBg"]; $bthPowerBadge.BorderBrush = $br["OkBd"]; $bthUsbSuspTxt.Foreground = $br["OkFg"]
            } else {
                $bthPowerBadge.Background = $br["WarnBg"]; $bthPowerBadge.BorderBrush = $br["WarnBd"]; $bthUsbSuspTxt.Foreground = $br["WarnFg"]
            }

            $bthDeviceList.Items.Clear()
            foreach ($ad in @($rep.Adapters)) {
                [void]$bthDeviceList.Items.Add("[ADAPTÖR | $($ad.Status)]  $($ad.Name)")
            }
            foreach ($dv in @($rep.Devices)) {
                $conn = if ($dv.Connected) { "BAĞLI / HAZIR" } else { $dv.Status }
                [void]$bthDeviceList.Items.Add("[$conn]  $($dv.Name)   |   Pil: $($dv.BatteryText)")
            }
            if ($bthDeviceList.Items.Count -eq 0) {
                [void]$bthDeviceList.Items.Add("(Eşleşmiş Bluetooth aygıtı bulunamadı veya Bluetooth adaptörü yok)")
            }
            $bthStatusTxt.Text = "bthserv: $($rep.ServiceStatus) | Adaptör: $(@($rep.Adapters).Count) | Eşleşmiş Cihaz: $(@($rep.Devices).Count)"
        }
    }
    $bthScanBtn.Add_Click($refreshBluetooth)
    $bthSuspDisBtn.Add_Click({
        $r = Set-WirelessPowerState -DisableUsbSelectiveSuspend $true
        $bthStatusTxt.Text = $r.Message
        Write-DebloatLog -Level $(if ($r.Success) { "OK" } else { "ERROR" }) -Message $r.Message
        & $refreshBluetooth
    })
    $bthSuspEnBtn.Add_Click({
        $r = Set-WirelessPowerState -DisableUsbSelectiveSuspend $false
        $bthStatusTxt.Text = $r.Message
        Write-DebloatLog -Level $(if ($r.Success) { "OK" } else { "ERROR" }) -Message $r.Message
        & $refreshBluetooth
    })
    $bthOpenSetBtn.Add_Click({ Start-Process "ms-settings:bluetooth" })

    # ==========================================================================
    # TAB 5: MONİTÖR YENİLEME HIZI (Hz), HDR & ÇOKLU EKRAN (FAZ 5 #8)
    # ==========================================================================
    $populateMonitorHz = {
        $dspModeCombo.Items.Clear()
        $idx = $dspMonCombo.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $repState.Monitors.Count) { return }
        $m = $repState.Monitors[$idx]
        $pri = if ($m.IsPrimary) { " (Birincil)" } else { "" }
        $dspCurInfoTxt.Text = "Seçili: $($m.MonitorName)$pri — $($m.Width)x$($m.Height) @ $($m.CurrentHz) Hz ($($m.BitsPerPel)-bit) [$($m.DeviceName)]"
        $selIdx = 0; $pos = 0
        foreach ($hz in @($m.SupportedHz)) {
            [void]$dspModeCombo.Items.Add("$hz Hz")
            if ($hz -eq $m.CurrentHz) { $selIdx = $pos }
            $pos++
        }
        if ($dspModeCombo.Items.Count -gt 0) { $dspModeCombo.SelectedIndex = $selIdx }
    }

    $refreshDisplays = {
        $dspMonCombo.Items.Clear()
        $dspModeCombo.Items.Clear()
        try {
            $repState.Monitors = @(Get-DisplayMonitorsInfo)
            foreach ($m in $repState.Monitors) {
                $pri = if ($m.IsPrimary) { " ★" } else { "" }
                [void]$dspMonCombo.Items.Add("$($m.MonitorName)$pri — $($m.Width)x$($m.Height) @ $($m.CurrentHz) Hz")
            }
            if ($dspMonCombo.Items.Count -gt 0) {
                $dspMonCombo.SelectedIndex = 0
                & $populateMonitorHz
            } else {
                $dspCurInfoTxt.Text = "Aktif monitör bilgisi okunamadı."
            }
            $dspHdrInfoTxt.Text = Get-HdrStatusSummary
        } catch {
            $dspStatusTxt.Text = "Ekran okuma hatası: $($_.Exception.Message)"
        }
    }

    $dspMonCombo.Add_SelectionChanged($populateMonitorHz)
    $dspRefreshBtn.Add_Click($refreshDisplays)

    $showHzRevertConfirm = {
        param([string]$DeviceName, [int]$NewHz, $PrevMode)
        $cXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Yenileme Hızı Onayı" Width="430" Height="195" WindowStartupLocation="CenterOwner"
        ResizeMode="NoResize" Background="$($t.WinBg)" Foreground="$($t.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI">
    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0">
            <TextBlock Text="Yeni Yenileme Hızı ($NewHz Hz) Korunsun mu?" FontSize="15" FontWeight="SemiBold" Foreground="$($t.Accent)"/>
            <TextBlock Name="HzCountdownTxt" Text="Görüntü düzgünse onaylayın. 15 saniye içinde otomatik geri dönülecek..."
                       FontSize="12" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,8,0,0"/>
        </StackPanel>
        <StackPanel Grid.Row="1" Orientation="Horizontal" HorizontalAlignment="Right">
            <Button Name="HzRevertBtn" Content="Geri Al ($($PrevMode.CurrentHz) Hz)" Padding="14,7" Margin="0,0,8,0"
                    Background="$($t.BtnBg)" Foreground="$($t.Text)" BorderBrush="$($t.BtnBd)" BorderThickness="1"/>
            <Button Name="HzKeepBtn" Content="Değişikliği Koru ($NewHz Hz)" Padding="14,7" FontWeight="SemiBold"
                    Background="$($t.Accent)" Foreground="$($t.AccentFg)" BorderThickness="0"/>
        </StackPanel>
    </Grid>
</Window>
"@
        [xml]$cx = $cXml
        $cdlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $cx))
        $cdlg.Owner = $dlg
        $cdTxt  = $cdlg.FindName("HzCountdownTxt")
        $keepB  = $cdlg.FindName("HzKeepBtn")
        $revB   = $cdlg.FindName("HzRevertBtn")

        $hzState = @{ Keep = $false; Seconds = 15 }
        $tTick = New-Object System.Windows.Threading.DispatcherTimer
        $tTick.Interval = [TimeSpan]::FromSeconds(1)
        $tTick.Add_Tick({
            $hzState.Seconds--
            $cdTxt.Text = "Görüntü düzgünse onaylayın. $($hzState.Seconds) saniye içinde $($PrevMode.CurrentHz) Hz ayarına otomatik dönülecek..."
            if ($hzState.Seconds -le 0) {
                $tTick.Stop()
                $hzState.Keep = $false
                $cdlg.Close()
            }
        })
        $keepB.Add_Click({ $hzState.Keep = $true; $tTick.Stop(); $cdlg.Close() })
        $revB.Add_Click({ $hzState.Keep = $false; $tTick.Stop(); $cdlg.Close() })
        $cdlg.Add_Closing({ $tTick.Stop() })
        $tTick.Start()
        [void]$cdlg.ShowDialog()
        return $hzState.Keep
    }

    $dspApplyHzBtn.Add_Click({
        $mIdx = $dspMonCombo.SelectedIndex
        if ($mIdx -lt 0 -or $mIdx -ge $repState.Monitors.Count -or (-not $dspModeCombo.SelectedItem)) { return }
        $m = $repState.Monitors[$mIdx]
        $targetHz = [int](([string]$dspModeCombo.SelectedItem) -replace '[^\d]', '')
        if ($targetHz -eq $m.CurrentHz) { $dspStatusTxt.Text = "Monitör zaten $targetHz Hz çalışıyor."; return }

        $res = Set-DisplayRefreshRate -DeviceName $m.DeviceName -Width $m.Width -Height $m.Height -BitsPerPel $m.BitsPerPel -Frequency $targetHz
        if (-not $res.Success) {
            $dspStatusTxt.Text = $res.Message
            return
        }

        $kept = & $showHzRevertConfirm $m.DeviceName $targetHz $res.PreviousMode
        if ($kept) {
            $pRes = Set-DisplayRefreshRate -DeviceName $m.DeviceName -Width $m.Width -Height $m.Height -BitsPerPel $m.BitsPerPel -Frequency $targetHz -Persist
            $dspStatusTxt.Text = $pRes.Message
            Write-DebloatLog -Level "OK" -Message "Monitör Hz: $($m.MonitorName) -> $targetHz Hz kalıcı uygulandı."
        } else {
            [void](Set-DisplayRefreshRate -DeviceName $m.DeviceName -Width $res.PreviousMode.Width -Height $res.PreviousMode.Height -BitsPerPel $res.PreviousMode.BitsPerPel -Frequency $res.PreviousMode.CurrentHz)
            $dspStatusTxt.Text = "Önceki yenileme hızına ($($res.PreviousMode.CurrentHz) Hz) otomatik geri dönüldü."
        }
        & $refreshDisplays
    })

    $dspSwIntBtn.Add_Click({ $r = Invoke-MultiDisplaySwitch -Mode "Internal"; $dspStatusTxt.Text = $r.Message })
    $dspSwExtBtn.Add_Click({ $r = Invoke-MultiDisplaySwitch -Mode "Extend";   $dspStatusTxt.Text = $r.Message })
    $dspSwClnBtn.Add_Click({ $r = Invoke-MultiDisplaySwitch -Mode "Clone";    $dspStatusTxt.Text = $r.Message })
    $dspSwSecBtn.Add_Click({ $r = Invoke-MultiDisplaySwitch -Mode "External"; $dspStatusTxt.Text = $r.Message })
    $dspOpenHdrBtn.Add_Click({ Start-Process "ms-settings:display-advancedgraphics" })

    # ==========================================================================
    # TAB 6: MASAÜSTÜ SİMGE & GÖREV ÇUBUĞU DÜZEN YEDEKLEYİCİ (FAZ 5 #9)
    # ==========================================================================
    $layoutBackupPath = Join-Path $sync.LogDir "desktop-layout-backup.json"
    $refreshLayoutInfo = {
        $info = Get-DesktopLayoutBackupInfo -FilePath $layoutBackupPath
        $dlyBackupInfo.Text = $info.Summary
        $dlyRestoreBtn.IsEnabled = [bool]$info.Exists
    }
    $dlyBackupBtn.Add_Click({
        try {
            $r = Backup-DesktopTaskbarLayout -FilePath $layoutBackupPath
            $dlyDetailBox.AppendText("[$(Get-Date -Format 'HH:mm:ss')] ✓ $($r.Message) ($($r.Resolution))`r`n")
            $dlyDetailBox.ScrollToEnd()
            Write-DebloatLog -Level "OK" -Message "Masaüstü Düzeni Yedek: $($r.Message)"
            & $refreshLayoutInfo
        } catch {
            $dlyDetailBox.AppendText("HATA: $($_.Exception.Message)`r`n")
        }
    })
    $dlyRestoreBtn.Add_Click({
        $doExp = [bool]$dlyRestExpChk.IsChecked
        $ans = [System.Windows.MessageBox]::Show("Masaüstü simge konumları ve görev çubuğu düzeni son yedekten geri yüklenecek." + $(if ($doExp) { "`nExplorer kısa süreliğine yeniden başlatılacaktır." } else { "" }) + "`nDevam edilsin mi?", "Masaüstü Düzeni Geri Yükleme", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $fnMap = & $packFuncs @("Restore-DesktopTaskbarLayout")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $dlyRestoreBtn -StatusLabel $statusTxt -BusyText "Masaüstü ve görev çubuğu düzeni geri yükleniyor..." -RawOutput -Variables @{ FnMap = $fnMap; Path = $layoutBackupPath; DoExp = $doExp } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Restore-DesktopTaskbarLayout -FilePath $Path -RestartExplorer $DoExp)
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) {
                $dlyDetailBox.AppendText("HATA: $err`r`n")
            } else {
                $dlyDetailBox.AppendText("[$(Get-Date -Format 'HH:mm:ss')] ✓ $($res.Message)`r`n")
                $dlyDetailBox.ScrollToEnd()
                Write-DebloatLog -Level "OK" -Message "Masaüstü Düzeni Geri Yükleme: $($res.Message)"
                $statusTxt.Text = $res.Message
            }
        }
    })
    $dlyOpenDirBtn.Add_Click({
        if (Test-Path -LiteralPath $sync.LogDir) { Start-Process "explorer.exe" -ArgumentList "`"$($sync.LogDir)`"" }
    })

    # ==========================================================================
    # TAB 7: PENCERE SABİTLEYİCİ & ŞEFFAFLIK KONTROLÜ (FAZ 5 #10)
    # ==========================================================================
    $refreshWindowsList = {
        $winList.Items.Clear()
        try {
            $repState.VisibleWindows = @(Get-VisibleTopLevelWindows -ExcludePid $PID)
            foreach ($w in $repState.VisibleWindows) {
                $pin = if ($w.IsTopMost) { "[ÜSTTE] " } else { "[NORMAL]" }
                [void]$winList.Items.Add("$pin [Opaklık: %$($w.OpacityPercent)]  $($w.ProcessName) (PID:$($w.Pid)) — $($w.Title)")
            }
            $winStatusTxt.Text = "$($repState.VisibleWindows.Count) açık üst seviye pencere listelendi."
        } catch {
            $winStatusTxt.Text = "Pencere listeleme hatası: $($_.Exception.Message)"
        }
    }
    $winRefreshBtn.Add_Click($refreshWindowsList)
    $winList.Add_SelectionChanged({
        $idx = $winList.SelectedIndex
        if ($idx -ge 0 -and $idx -lt $repState.VisibleWindows.Count) {
            $w = $repState.VisibleWindows[$idx]
            $winOpSlider.Value = [math]::Max(25, [math]::Min(100, $w.OpacityPercent))
            $winOpValTxt.Text = "%$([int]$winOpSlider.Value)"
        }
    })
    $winOpSlider.Add_ValueChanged({
        $pct = [int][math]::Round($winOpSlider.Value)
        $winOpValTxt.Text = "%$pct"
    })
    $winToggleTopBtn.Add_Click({
        $idx = $winList.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $repState.VisibleWindows.Count) { $winStatusTxt.Text = "Önce listeden bir pencere seçin."; return }
        $w = $repState.VisibleWindows[$idx]
        $newState = (-not $w.IsTopMost)
        $ok = Set-WindowTopMostState -Hwnd $w.Hwnd -Enable $newState
        if ($ok) {
            [void]$repState.ModifiedHandles.Add([int64]$w.Hwnd)
            $winStatusTxt.Text = if ($newState) { "'$($w.Title)' her zaman üstte sabitlendi." } else { "'$($w.Title)' sabitlemesi kaldırıldı." }
            & $refreshWindowsList
        } else {
            $winStatusTxt.Text = "Pencere durumu değiştirilemedi (kapatılmış veya yükseltilmiş olabilir)."
        }
    })
    $winApplyOpBtn.Add_Click({
        $idx = $winList.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $repState.VisibleWindows.Count) { $winStatusTxt.Text = "Önce listeden bir pencere seçin."; return }
        $w = $repState.VisibleWindows[$idx]
        $pct = [int][math]::Round($winOpSlider.Value)
        $ok = Set-WindowOpacityPercent -Hwnd $w.Hwnd -Percent $pct
        if ($ok) {
            [void]$repState.ModifiedHandles.Add([int64]$w.Hwnd)
            $winStatusTxt.Text = "'$($w.Title)' saydamlığı %$pct olarak ayarlandı."
            & $refreshWindowsList
        } else {
            $winStatusTxt.Text = "Saydamlık uygulanamadı."
        }
    })
    $winResetAllBtn.Add_Click({
        $targets = New-Object System.Collections.Generic.List[int64]
        foreach ($h in $repState.ModifiedHandles) { [void]$targets.Add($h) }
        foreach ($w in $repState.VisibleWindows) {
            if (($w.IsTopMost -or $w.OpacityPercent -lt 100) -and (-not $targets.Contains([int64]$w.Hwnd))) {
                [void]$targets.Add([int64]$w.Hwnd)
            }
        }
        $cnt = Reset-ModifiedWindows -TrackedHandles $targets.ToArray()
        $repState.ModifiedHandles.Clear()
        $winStatusTxt.Text = "$cnt pencere normale (Üstte: Kapalı, Saydamlık: %100) döndürüldü."
        & $refreshWindowsList
    })

    # ==========================================================================
    # TAB 8: LİSANS & BİTLOCKER KURTARMA ANAHTARI YEDEKLEYİCİ (FAZ 5 #11)
    # ==========================================================================
    $renderLicenseReport = {
        if (-not $repState.LicenseInfo) { return }
        $li = $repState.LicenseInfo
        $bl = $repState.BitLockerReport
        $show = [bool]$repState.ShowSecrets

        $oemDisp = if ([string]::IsNullOrWhiteSpace($li.OemKey)) { "(Anakartta gömülü OA3x anahtarı tespit edilmedi)" } elseif ($show) { $li.OemKey } else { Format-MaskedSecretKey $li.OemKey }
        $bakDisp = if ([string]::IsNullOrWhiteSpace($li.BackupKey)) { "(Yok)" } elseif ($show) { $li.BackupKey } else { Format-MaskedSecretKey $li.BackupKey }

        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("[WINDOWS LİSANS BİLGİSİ]")
        [void]$sb.AppendLine("  Ürün / Sürüm        : $($li.Edition)")
        [void]$sb.AppendLine("  Lisans Durumu       : $($li.LicenseStatus)")
        [void]$sb.AppendLine("  Lisans Kanalı       : $($li.Channel)")
        [void]$sb.AppendLine("  Kısmi Anahtar       : $($li.PartialKey)")
        [void]$sb.AppendLine("  Anakart OEM (OA3x)  : $oemDisp")
        if ($li.OemDescription) { [void]$sb.AppendLine("  OEM Açıklama        : $($li.OemDescription)") }
        [void]$sb.AppendLine("  Yedek Kayıt Anahtarı: $bakDisp")
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("[BITLOCKER KURTARMA ANAHTARLARI]")
        if ($bl.Note) { [void]$sb.AppendLine("  Not: $($bl.Note)") }
        if (@($bl.Volumes).Count -eq 0) {
            [void]$sb.AppendLine("  Aktif BitLocker kurtarma anahtarı bulunamadı.")
        } else {
            foreach ($v in @($bl.Volumes)) {
                [void]$sb.AppendLine("  Sürücü $($v.MountPoint)  |  Durum: $($v.VolumeStatus)  |  Koruma: $($v.ProtectionStatus)")
                if (@($v.RecoveryKeys).Count -eq 0) {
                    [void]$sb.AppendLine("    Kurtarma Anahtarı: Yok")
                } else {
                    foreach ($k in @($v.RecoveryKeys)) {
                        $rkDisp = if ($show) { $k.RecoveryPassword } else { Format-MaskedSecretKey $k.RecoveryPassword }
                        [void]$sb.AppendLine("    Kurtarma Anahtarı ($($k.ProtectorId)): $rkDisp")
                    }
                }
            }
        }
        $keyInfoBox.Text = $sb.ToString()
        $keyToggleBtn.Content = if ($show) { "Anahtarları Gizle (Maskele)" } else { "Anahtarları Göster" }
    }

    $keyScanBtn.Add_Click({
        $fnMap = & $packFuncs @("Invoke-DiagExternalCmd", "Get-WindowsLicenseInfo", "Get-BitLockerRecoveryReport")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $keyScanBtn -StatusLabel $keyStatusTxt -BusyText "Windows OEM lisansı ve BitLocker kurtarma anahtarları salt-okunur okunuyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return [PSCustomObject]@{
                License   = Get-WindowsLicenseInfo
                BitLocker = Get-BitLockerRecoveryReport
            }
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) { $keyStatusTxt.Text = "Okuma hatası: $err"; return }
            $repState.LicenseInfo = $res.License
            $repState.BitLockerReport = $res.BitLocker
            $repState.ShowSecrets = $false
            & $renderLicenseReport
            $keyStatusTxt.Text = "Lisans ve BitLocker bilgileri okundu (varsayılan maskeli)."
        }
    })
    $keyToggleBtn.Add_Click({
        if (-not $repState.LicenseInfo) { $keyStatusTxt.Text = "Önce 'Lisans & BitLocker Anahtarlarını Oku' butonuna tıklayın."; return }
        $repState.ShowSecrets = (-not $repState.ShowSecrets)
        & $renderLicenseReport
    })
    $keyCopyBtn.Add_Click({
        if ([string]::IsNullOrWhiteSpace($keyInfoBox.Text)) { return }
        try { [System.Windows.Clipboard]::SetText($keyInfoBox.Text); $keyStatusTxt.Text = "Ekrandaki özet panoya kopyalandı." } catch {}
    })
    $keyExportBtn.Add_Click({
        if (-not $repState.LicenseInfo) { $keyStatusTxt.Text = "Önce anahtarları okuyun."; return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog
        $sfd.Title = "Lisans & BitLocker Yedeğini Kaydet (.txt)"
        $sfd.Filter = "Metin Dosyası (*.txt)|*.txt"
        $sfd.FileName = "WinLab-Lisans-BitLocker-$($env:COMPUTERNAME)-$(Get-Date -Format 'yyyyMMdd').txt"
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try {
                $r = Export-LicenseBitLockerBackup -FilePath $sfd.FileName -LicenseInfo $repState.LicenseInfo -BitLockerReport $repState.BitLockerReport
                $keyStatusTxt.Text = $r.Message
                Write-DebloatLog -Level "OK" -Message $r.Message
            } catch {
                $keyStatusTxt.Text = "Dışa aktarma hatası: $($_.Exception.Message)"
            }
        }
        $sfd.Dispose()
    })

    # ==========================================================================
    # TAB 9: GİZLİ WINDOWS ÇEKMECESİ / GOD MODE PANELİ (FAZ 5 #12)
    # ==========================================================================
    $renderGodTools = {
        param([string]$FilterText)
        $godToolsPanel.Children.Clear()
        $q = if ($FilterText) { $FilterText.Trim().ToLowerInvariant() } else { "" }
        foreach ($tool in $repState.GodCatalog) {
            if ($q -and (-not ("$($tool.Title) $($tool.Category) $($tool.Desc) $($tool.File) $($tool.Args)".ToLowerInvariant().Contains($q)))) {
                continue
            }
            $card = New-Object System.Windows.Controls.Border
            $card.Width = 258
            $card.Background = $br["CardBg"]
            $card.BorderBrush = $br["CardBd"]
            $card.BorderThickness = New-Object System.Windows.Thickness(1)
            $card.CornerRadius = New-Object System.Windows.CornerRadius(7)
            $card.Padding = New-Object System.Windows.Thickness(11)
            $card.Margin = New-Object System.Windows.Thickness(0, 0, 10, 10)

            $sp = New-Object System.Windows.Controls.StackPanel
            $hdr = New-Object System.Windows.Controls.DockPanel
            $catB = New-Object System.Windows.Controls.Border
            $catB.Background = $br["InfoBg"]; $catB.BorderBrush = $br["InfoBd"]; $catB.BorderThickness = New-Object System.Windows.Thickness(1)
            $catB.CornerRadius = New-Object System.Windows.CornerRadius(4); $catB.Padding = New-Object System.Windows.Thickness(6, 1, 6, 1)
            [System.Windows.Controls.DockPanel]::SetDock($catB, [System.Windows.Controls.Dock]::Right)
            $catT = New-Object System.Windows.Controls.TextBlock
            $catT.Text = $tool.Category; $catT.FontSize = 10; $catT.FontWeight = "SemiBold"; $catT.Foreground = $br["InfoFg"]
            $catB.Child = $catT

            $ttl = New-Object System.Windows.Controls.TextBlock
            $ttl.Text = $tool.Title; $ttl.FontSize = 12.5; $ttl.FontWeight = "SemiBold"; $ttl.Foreground = $br["Text"]
            $ttl.TextTrimming = "CharacterEllipsis"; $ttl.Margin = New-Object System.Windows.Thickness(0, 0, 6, 0)
            [void]$hdr.Children.Add($catB); [void]$hdr.Children.Add($ttl)

            $dsc = New-Object System.Windows.Controls.TextBlock
            $dsc.Text = $tool.Desc; $dsc.FontSize = 11; $dsc.Foreground = $br["Sub"]
            $dsc.TextWrapping = "Wrap"; $dsc.Height = 36; $dsc.Margin = New-Object System.Windows.Thickness(0, 5, 0, 8)

            $btn = New-Object System.Windows.Controls.Button
            $btn.Content = if ($tool.Available) { "Başlat" } else { "Kurulu Değil (Home)" }
            $btn.IsEnabled = [bool]$tool.Available
            $btn.Style = $dlg.Resources["RepSecBtn"]
            $btn.Tag = $tool.Id
            $btn.Add_Click({
                param($s, $e)
                $r = Invoke-HiddenWindowsTool -ToolId ([string]$s.Tag)
                $godStatusTxt.Text = $r.Message
                if ($r.Success) { Write-DebloatLog -Level "INFO" -Message "Gizli Çekmece: $($r.Message)" }
            })

            [void]$sp.Children.Add($hdr); [void]$sp.Children.Add($dsc); [void]$sp.Children.Add($btn)
            $card.Child = $sp
            [void]$godToolsPanel.Children.Add($card)
        }
    }
    $godSearchBox.Add_TextChanged({ & $renderGodTools $godSearchBox.Text })
    $godOpenDirBtn.Add_Click({
        $r = Invoke-HiddenWindowsTool -ToolId "godmode"
        $godStatusTxt.Text = $r.Message
    })
    $godCreateDesk.Add_Click({
        $r = New-GodModeDesktopShortcut
        $godStatusTxt.Text = $r.Message
        Write-DebloatLog -Level $(if ($r.Success) { "OK" } else { "WARN" }) -Message $r.Message
    })

    $dlg.FindName("RepCloseBtn").Add_Click({ $dlg.Close() })
    $dlg.Add_ContentRendered({
        & $loadCtx
        & $refreshAudioStudio
        & $refreshDisplays
        & $refreshLayoutInfo
        & $refreshWindowsList
        & $renderGodTools ""
    })
    [void]$dlg.ShowDialog()
}
