function Invoke-WPFDiskCleaner {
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

    $accentMain  = if ($isLight) { "#0284C7" } elseif ($isAccent) { $sync.AccentHex } else { "#60CDFF" }
    $accentHover = if ($isLight) { "#0369A1" } elseif ($isAccent) { $sync.AccentHex } else { "#7AD6FF" }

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
        ComboHover  = if ($isLight) { "#E0F2FE" } else { "#173242" }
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
        Title="WinLab — Süper Depolama &amp; Temizlik Merkezi"
        Width="1080" Height="740" MinWidth="900" MinHeight="600"
        WindowStartupLocation="CenterOwner" Background="$($t.WinBg)" Foreground="$($t.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
        <Style x:Key="ClnBtn" TargetType="Button">
            <Setter Property="Background" Value="$($t.BtnBg)"/>
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="BorderBrush" Value="$($t.BtnBd)"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="11.5"/>
            <Setter Property="Padding" Value="12,6"/>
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

        <Style x:Key="ClnPrimary" TargetType="Button">
            <Setter Property="Background" Value="$($t.Accent)"/>
            <Setter Property="Foreground" Value="$($t.AccentFg)"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Padding" Value="14,7"/>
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

        <Style x:Key="ClnDanger" TargetType="Button" BasedOn="{StaticResource ClnBtn}">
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
            <TextBlock Text="Süper Depolama &amp; Temizlik Merkezi" FontSize="19" FontWeight="SemiBold" Foreground="$($t.Text)"/>
            <TextBlock Text="Önbellek, SHA-256 kopya, hayalet artık, Pagefile, kaldırılmış program artıkları, Symlink (C: -> D:), Dosya Kilidi, WSL2 .vhdx ve Pano/Simge önbellekleri."
                       FontSize="12" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,3,0,0"/>
        </StackPanel>

        <TabControl Name="DiskTabControl" Grid.Row="1">
            <!-- TAB 0: ÖNBELLEK & SİSTEM -->
            <TabItem Name="TabDiskCache" Header="Önbellek, GPU &amp; WinSxS">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <ScrollViewer Grid.Row="0" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <StackPanel Name="CleanListPanel"/>
                    </ScrollViewer>
                    <DockPanel Grid.Row="1" Margin="0,10,0,0">
                        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                            <Button Name="CleanRescanBtn" Content="Yeniden Ölç" Style="{StaticResource ClnBtn}" Margin="0,0,8,0"/>
                            <Button Name="CleanRunBtn" Content="Seçilenleri Temizle" Style="{StaticResource ClnPrimary}"/>
                        </StackPanel>
                        <TextBlock Name="CleanSummaryTxt" Text="Alan hesaplanıyor..." Foreground="$($t.Accent)" FontSize="12.5" FontWeight="Medium" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
                    </DockPanel>
                </Grid>
            </TabItem>

            <!-- TAB 1: KOPYA DOSYA (SHA-256) -->
            <TabItem Name="TabDiskDuplicates" Header="Kopya Dosya (SHA-256)">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal" VerticalAlignment="Center">
                            <CheckBox Name="DupDownloadsChk" Content="İndirilenler" IsChecked="True" Margin="0,0,14,0"/>
                            <CheckBox Name="DupDocumentsChk" Content="Belgeler" IsChecked="True" Margin="0,0,14,0"/>
                            <CheckBox Name="DupDesktopChk" Content="Masaüstü" IsChecked="False"/>
                        </StackPanel>
                        <Button Name="DupScanBtn" DockPanel.Dock="Right" Content="Kopyaları Tara (SHA-256)" Style="{StaticResource ClnPrimary}"/>
                    </DockPanel>
                    <Border Grid.Row="1" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="6">
                        <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="10">
                            <StackPanel Name="DupListPanel">
                                <TextBlock Text="Birebir aynı (SHA-256 eşleşen) fazla kopya dosyaları bulmak için 'Kopyaları Tara' butonuna basın. Orijinal ilk dosya her zaman korunur."
                                           Foreground="$($t.Sub)" FontSize="12" TextWrapping="Wrap" Margin="6"/>
                            </StackPanel>
                        </ScrollViewer>
                    </Border>
                    <DockPanel Grid.Row="2" Margin="0,10,0,0">
                        <Button Name="DupDeleteBtn" DockPanel.Dock="Right" Content="Seçili Fazla Kopyaları Sil" Style="{StaticResource ClnDanger}" Margin="10,0,0,0"/>
                        <TextBlock Name="DupStatusTxt" Text="Hazır (100 KB üzeri dosyalar taranır)" Foreground="$($t.Sub)" FontSize="12" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
                    </DockPanel>
                </Grid>
            </TabItem>

            <!-- TAB 2: HAYALET & ARTIK TEMİZLEYİCİ -->
            <TabItem Name="TabDiskGhosts" Header="Ölü Kısayol, PATH &amp; VSS">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <WrapPanel Grid.Row="0" Margin="0,0,0,10">
                        <Button Name="GhostScanLnkBtn" Content="Ölü Kısayolları Tara" Style="{StaticResource ClnBtn}" Margin="0,0,8,4"/>
                        <Button Name="GhostScanPathBtn" Content="Bozuk PATH Tara" Style="{StaticResource ClnBtn}" Margin="0,0,8,4"/>
                        <Button Name="GhostScanFwBtn" Content="Ölü Firewall Kurallarını Tara" Style="{StaticResource ClnBtn}" Margin="0,0,8,4"/>
                        <Button Name="GhostCleanVssBtn" Content="Eski Gölge Kopyaları (VSS) Temizle" Style="{StaticResource ClnDanger}" Margin="0,0,0,4"/>
                    </WrapPanel>
                    <Border Grid.Row="1" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="6">
                        <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="10">
                            <StackPanel Name="GhostListPanel">
                                <TextBlock Text="Masaüstü/Başlat ölü kısayolları, var olmayan PATH girdileri ve silinmiş programlardan kalan ölü Güvenlik Duvarı kurallarını taramak için yukarıdan bir araç seçin."
                                           Foreground="$($t.Sub)" FontSize="12" TextWrapping="Wrap" Margin="6"/>
                            </StackPanel>
                        </ScrollViewer>
                    </Border>
                    <DockPanel Grid.Row="2" Margin="0,10,0,0">
                        <Button Name="GhostCleanSelectedBtn" DockPanel.Dock="Right" Content="Seçili Artıkları Temizle" Style="{StaticResource ClnDanger}" Margin="10,0,0,0"/>
                        <TextBlock Name="GhostStatusTxt" Text="Hazır" Foreground="$($t.Sub)" FontSize="12" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
                    </DockPanel>
                </Grid>
            </TabItem>

            <!-- TAB 3: SANAL BELLEK & DUMP -->
            <TabItem Name="TabDiskPagefile" Header="Sanal Bellek &amp; Dump">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="7" Padding="14" Margin="0,0,0,12">
                            <StackPanel>
                                <TextBlock Text="Mevcut Bellek &amp; Döküm Durumu" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Accent)" Margin="0,0,0,8"/>
                                <TextBlock Name="PfInfoTxt" Text="Okunuyor..." FontSize="12.5" Foreground="$($t.Text)" TextWrapping="Wrap" LineHeight="20"/>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="7" Padding="14" Margin="0,0,0,12">
                            <StackPanel>
                                <TextBlock Text="Çökme Dökümü (MEMORY.DMP) Optimizasyonu" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,4"/>
                                <TextBlock Text="Tam/Otomatik çökme dökümleri her mavi ekranda SSD'de gigabaytlarca yer kaplayabilir. Küçük Bellek Dökümü (256 KB) hem sorun gidermeye yeter hem yer harcamaz."
                                           FontSize="12" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,10"/>
                                <WrapPanel>
                                    <Button Name="DumpSmallBtn" Content="Küçük Minidump Yap (256 KB — Önerilen)" Style="{StaticResource ClnPrimary}" Margin="0,0,8,6"/>
                                    <Button Name="DumpOffBtn" Content="Çökme Dökümünü Kapat" Style="{StaticResource ClnBtn}" Margin="0,0,8,6"/>
                                    <Button Name="DumpDeleteBtn" Content="Mevcut MEMORY.DMP Dosyasını Sil" Style="{StaticResource ClnDanger}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="7" Padding="14">
                            <StackPanel>
                                <TextBlock Text="Sanal Bellek (pagefile.sys) Yönetimi" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,4"/>
                                <TextBlock Text="32 GB ve üzeri RAM'e sahip sistemlerde pagefile.sys boyutunu 2048–4096 MB sabit aralıkta tutmak SSD'de 10–25 GB yer kazandırır."
                                           FontSize="12" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,10"/>
                                <WrapPanel>
                                    <Button Name="PfAutoBtn" Content="Sistem Yönetimli (Varsayılan)" Style="{StaticResource ClnBtn}" Margin="0,0,8,6"/>
                                    <Button Name="PfFixed4GBBtn" Content="C: Sabit 4 GB Yap (32 GB+ RAM İçin)" Style="{StaticResource ClnPrimary}" Margin="0,0,8,6"/>
                                    <Button Name="PfOpenSysBtn" Content="Windows Sanal Bellek Penceresini Aç" Style="{StaticResource ClnBtn}" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 4: ARTIK PROGRAM / OYUN AVCISI (FAZ 5 #1) -->
            <TabItem Name="TabDiskLeftovers" Header="Artık Program / Oyun">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <Border Grid.Row="0" Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                        <TextBlock Foreground="$($t.InfoFg)" FontSize="11.5" TextWrapping="Wrap"
                                   Text="AppData\Local, AppData\Roaming, ProgramData (ve isteğe bağlı Belgeler) altında kurulu program listesiyle eşleşmeyen büyük klasörleri tarar. Windows/Microsoft ve kritik klasörler korunur; tüm sonuçlar varsayılan olarak işaretsiz gelir."/>
                    </Border>

                    <WrapPanel Grid.Row="1" Margin="0,0,0,10" VerticalAlignment="Center">
                        <TextBlock Text="Kapsam:" VerticalAlignment="Center" Foreground="$($t.Sub)" Margin="0,0,6,6"/>
                        <ComboBox Name="LftScopeCombo" Width="255" Margin="0,0,10,6" SelectedIndex="0">
                            <ComboBoxItem Content="AppData Local + Roaming + ProgramData"/>
                            <ComboBoxItem Content="Yalnızca AppData\Local"/>
                            <ComboBoxItem Content="Yalnızca AppData\Roaming"/>
                            <ComboBoxItem Content="Yalnızca ProgramData"/>
                            <ComboBoxItem Content="Yalnızca Belgeler (Dikkat)"/>
                        </ComboBox>
                        <CheckBox Name="LftIncludeDocsChk" Content="Belgeler'i dahil et (Oyun kayıtlarına dikkat)" IsChecked="False" VerticalAlignment="Center" Margin="0,0,12,6"/>
                        <CheckBox Name="LftHideRecentChk" Content="Son 30 günde kullanılanları gizle" IsChecked="True" VerticalAlignment="Center" Margin="0,0,12,6"/>
                        <TextBlock Text="Min. MB:" VerticalAlignment="Center" Foreground="$($t.Sub)" Margin="0,0,5,6"/>
                        <TextBox Name="LftMinSizeBox" Text="20" Width="54" Margin="0,0,10,6"/>
                        <Button Name="LftScanBtn" Content="Sahipsiz Artıkları Tara" Style="{StaticResource ClnPrimary}" Margin="0,0,0,6"/>
                    </WrapPanel>

                    <Border Grid.Row="2" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="6">
                        <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="10">
                            <StackPanel Name="LftListPanel">
                                <TextBlock Text="Taramayı başlatmak için 'Sahipsiz Artıkları Tara' butonuna tıklayın. Bulunan klasörleri silmeden önce mutlaka kontrol edin."
                                           Foreground="$($t.Sub)" FontSize="12" TextWrapping="Wrap" Margin="6"/>
                            </StackPanel>
                        </ScrollViewer>
                    </Border>

                    <DockPanel Grid.Row="3" Margin="0,10,0,0">
                        <Button Name="LftRemoveBtn" DockPanel.Dock="Right" Content="Seçili Artık Klasörleri Sil" Style="{StaticResource ClnDanger}" Margin="10,0,0,0"/>
                        <TextBlock Name="LftStatusTxt" Text="Hazır (Varsayılan eşik: 20 MB)" Foreground="$($t.Sub)" FontSize="12" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
                    </DockPanel>
                </Grid>
            </TabItem>

            <!-- TAB 5: SYMLINK KLASÖR TAŞIYICI (FAZ 5 #2) -->
            <TabItem Name="TabDiskSymlink" Header="Symlink Taşıyıcı (C:→D:)">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Klasörü Başka Sürücüye Taşı &amp; Şeffaf Junction (mklink /J) Bırak" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Accent)" Margin="0,0,0,6"/>
                                <TextBlock Text="Büyük oyun veya program klasörlerini C: sürücüsünden D: (NTFS) sürücüsüne robocopy ile güvenle kopyalar, doğrular ve kaynak konumda şeffaf bağlantı (Junction) bırakır."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,10"/>
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="95"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="Kaynak Klasör:" VerticalAlignment="Center" Foreground="$($t.Text)" FontSize="12"/>
                                    <TextBox Name="SymSrcBox" Grid.Column="1" Margin="0,0,8,0"/>
                                    <Button Name="SymSrcBrowseBtn" Grid.Column="2" Content="Seç..." Style="{StaticResource ClnBtn}"/>
                                </Grid>
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="95"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="Hedef Klasör:" VerticalAlignment="Center" Foreground="$($t.Text)" FontSize="12"/>
                                    <TextBox Name="SymDstBox" Grid.Column="1" Margin="0,0,8,0"/>
                                    <Button Name="SymDstBrowseBtn" Grid.Column="2" Content="Seç..." Style="{StaticResource ClnBtn}"/>
                                </Grid>
                                <WrapPanel Margin="0,4,0,6" VerticalAlignment="Center">
                                    <CheckBox Name="SymKeepBakChk" Content="Taşıma sonrası geçici kaynak yedeğini (.winlab_bak) sakla" IsChecked="False" VerticalAlignment="Center" Margin="0,0,14,4"/>
                                    <Button Name="SymValidateBtn" Content="Alan &amp; Planı Doğrula" Style="{StaticResource ClnBtn}" Margin="0,0,8,4"/>
                                    <Button Name="SymMoveBtn" Content="Taşı &amp; Junction Oluştur" Style="{StaticResource ClnPrimary}" Margin="0,0,0,4"/>
                                </WrapPanel>
                                <TextBlock Name="SymPlanInfoTxt" Text="Kaynak ve hedef seçip 'Alan &amp; Planı Doğrula' butonuna tıklayın." Foreground="$($t.InfoFg)" FontSize="11.5" TextWrapping="Wrap"/>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8">
                                    <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                        <Button Name="SymRefreshJuncBtn" Content="Yenile" Style="{StaticResource ClnBtn}" Margin="0,0,8,0"/>
                                        <Button Name="SymReverseBtn" Content="Seçili Junction'ı Geri Taşı / Çöz" Style="{StaticResource ClnDanger}"/>
                                    </StackPanel>
                                    <TextBlock Text="Kayıtlı Junction Taşımaları" FontSize="13" FontWeight="SemiBold" Foreground="$($t.Text)" VerticalAlignment="Center"/>
                                </DockPanel>
                                <ListBox Name="SymJunctionList" Height="130" Background="$($t.InputBg)" BorderBrush="$($t.InputBd)" BorderThickness="1" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                            </StackPanel>
                        </Border>

                        <TextBox Name="SymLogBox" Height="135" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Text="Symlink işlem günlüğü hazır."/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 6: DOSYA KİLİDİ BULUCU & KIRICI (FAZ 5 #3) -->
            <TabItem Name="TabDiskFileLock" Header="Dosya Kilidi Bulucu">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <Border Grid.Row="0" Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                        <TextBlock Foreground="$($t.InfoFg)" FontSize="11.5" TextWrapping="Wrap"
                                   Text="'Bu dosya başka bir program tarafından kullanılıyor' hatalarını Windows Restart Manager API (rstrtmgr.dll) ile çözer. Kritik sistem süreçleri otomatik korunur."/>
                    </Border>

                    <Grid Grid.Row="1" Margin="0,0,0,10">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="Auto"/>
                        </Grid.ColumnDefinitions>
                        <TextBox Name="LckTargetBox" Grid.Column="0" Margin="0,0,8,0"/>
                        <Button Name="LckBrowseFileBtn" Grid.Column="1" Content="Dosya Seç..." Style="{StaticResource ClnBtn}" Margin="0,0,6,0"/>
                        <Button Name="LckBrowseDirBtn" Grid.Column="2" Content="Klasör Seç..." Style="{StaticResource ClnBtn}" Margin="0,0,8,0"/>
                        <Button Name="LckScanBtn" Grid.Column="3" Content="Kilidi Tara" Style="{StaticResource ClnPrimary}"/>
                    </Grid>

                    <ListBox Name="LckProcList" Grid.Row="2" Background="$($t.InputBg)" BorderBrush="$($t.InputBd)" BorderThickness="1" FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Padding="6"/>

                    <DockPanel Grid.Row="3" Margin="0,10,0,0">
                        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                            <Button Name="LckRestartExpBtn" Content="Explorer Yenile" Style="{StaticResource ClnBtn}" Margin="0,0,8,0"/>
                            <Button Name="LckKillBtn" Content="Seçili Süreci Sonlandır (Onaylı)" Style="{StaticResource ClnDanger}"/>
                        </StackPanel>
                        <TextBlock Name="LckStatusTxt" Text="Kilitli dosya veya klasör seçip 'Kilidi Tara' butonuna tıklayın." Foreground="$($t.Sub)" FontSize="12" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
                    </DockPanel>
                </Grid>
            </TabItem>

            <!-- TAB 7: WSL2 / DOCKER .VHDX SIKIŞTIRICI & .WSLCONFIG (FAZ 5 #4) -->
            <TabItem Name="TabDiskWslVhdx" Header="WSL2 / Docker .vhdx">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8">
                                    <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                        <Button Name="WslScanBtn" Content=".vhdx Diskleri Tara" Style="{StaticResource ClnPrimary}" Margin="0,0,8,0"/>
                                        <Button Name="WslBrowseVhdxBtn" Content="Özel .vhdx Ekle..." Style="{StaticResource ClnBtn}"/>
                                    </StackPanel>
                                    <TextBlock Text="WSL2 &amp; Docker Sanal Disk (.vhdx) Sıkıştırıcı" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center"/>
                                </DockPanel>
                                <ListBox Name="WslVhdxList" Height="130" Background="$($t.InputBg)" BorderBrush="$($t.InputBd)" BorderThickness="1" FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Margin="0,0,0,8"/>
                                <WrapPanel VerticalAlignment="Center">
                                    <CheckBox Name="WslStopDockerChk" Content="Sıkıştırmadan önce Docker Desktop süreçlerini de durdur" IsChecked="False" VerticalAlignment="Center" Margin="0,0,14,4"/>
                                    <Button Name="WslCompactBtn" Content="wsl --shutdown + Disk Sıkıştır (compact vdisk)" Style="{StaticResource ClnDanger}" Margin="0,0,0,4"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text=".wslconfig RAM &amp; CPU Sınırlandırıcı (%USERPROFILE%\.wslconfig)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,8"/>
                                <WrapPanel Margin="0,0,0,8" VerticalAlignment="Center">
                                    <TextBlock Text="Bellek (ör. 8GB):" VerticalAlignment="Center" Foreground="$($t.Sub)" Margin="0,0,6,6"/>
                                    <TextBox Name="WslMemBox" Width="80" Margin="0,0,14,6"/>
                                    <TextBlock Text="CPU Çekirdek:" VerticalAlignment="Center" Foreground="$($t.Sub)" Margin="0,0,6,6"/>
                                    <TextBox Name="WslCpuBox" Width="60" Margin="0,0,14,6"/>
                                    <TextBlock Text="Swap (ör. 2GB):" VerticalAlignment="Center" Foreground="$($t.Sub)" Margin="0,0,6,6"/>
                                    <TextBox Name="WslSwapBox" Width="76" Margin="0,0,14,6"/>
                                    <TextBlock Text="Auto Reclaim:" VerticalAlignment="Center" Foreground="$($t.Sub)" Margin="0,0,6,6"/>
                                    <ComboBox Name="WslReclaimCombo" Width="125" SelectedIndex="0" Margin="0,0,0,6">
                                        <ComboBoxItem Content="(Değiştirme)"/>
                                        <ComboBoxItem Content="gradual"/>
                                        <ComboBoxItem Content="dropcache"/>
                                        <ComboBoxItem Content="disabled"/>
                                    </ComboBox>
                                </WrapPanel>
                                <StackPanel Orientation="Horizontal">
                                    <Button Name="WslSaveCfgBtn" Content=".wslconfig Kaydet (UTF-8 BOM'suz)" Style="{StaticResource ClnPrimary}" Margin="0,0,8,0"/>
                                    <Button Name="WslOpenCfgBtn" Content="Not Defteri'nde Aç" Style="{StaticResource ClnBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <TextBox Name="WslLogBox" Height="135" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                                 FontFamily="Cascadia Mono, Consolas" FontSize="11.5" Text="WSL2 / Docker sıkıştırma günlüğü hazır."/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 8: PANO, THUMBCACHE & ICONCACHE MERKEZİ (FAZ 5 #5) -->
            <TabItem Name="TabDiskShellCache" Header="Pano, İkon &amp; Önizleme">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,10">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,10">
                                    <Button Name="ShcRefreshBtn" DockPanel.Dock="Right" Content="Boyutları Yenile" Style="{StaticResource ClnBtn}"/>
                                    <TextBlock Text="Canlı Pano, Küçük Resim (thumbcache) &amp; Simge Önbelleği Durumu" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Accent)" VerticalAlignment="Center"/>
                                </DockPanel>
                                <Border Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10" Margin="0,0,0,8">
                                    <DockPanel>
                                        <TextBlock Name="ShcClipStatTxt" DockPanel.Dock="Right" Text="Okunuyor..." Foreground="$($t.InfoFg)" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                        <CheckBox Name="ShcClipChk" Content="Pano Geçmişini ve Aktif Pano İçeriğini Temizle" IsChecked="False" VerticalAlignment="Center"/>
                                    </DockPanel>
                                </Border>
                                <Border Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10" Margin="0,0,0,8">
                                    <DockPanel>
                                        <TextBlock Name="ShcThumbStatTxt" DockPanel.Dock="Right" Text="Okunuyor..." Foreground="$($t.Accent)" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                        <CheckBox Name="ShcThumbChk" Content="Küçük Resim Önbelleğini (thumbcache*.db) Sıfırla" IsChecked="False" VerticalAlignment="Center"/>
                                    </DockPanel>
                                </Border>
                                <Border Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10" Margin="0,0,0,10">
                                    <DockPanel>
                                        <TextBlock Name="ShcIconStatTxt" DockPanel.Dock="Right" Text="Okunuyor..." Foreground="$($t.Accent)" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                        <CheckBox Name="ShcIconChk" Content="Simge Önbelleğini (iconcache*.db) Sıfırla (Bozuk ikonları onarır)" IsChecked="False" VerticalAlignment="Center"/>
                                    </DockPanel>
                                </Border>
                                <CheckBox Name="ShcRestartExpChk" Content="Silme sırasında kilitli .db dosyaları için explorer.exe'yi güvenli şekilde durdurup yeniden başlat" IsChecked="False" Margin="0,0,0,12"/>
                                <StackPanel Orientation="Horizontal">
                                    <Button Name="ShcClearBtn" Content="Seçili Önbellekleri Sıfırla" Style="{StaticResource ClnPrimary}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>
                        <TextBlock Name="ShcStatusTxt" Text="Sıfırlamak istediğiniz önbellekleri seçin." Foreground="$($t.Sub)" FontSize="12" TextWrapping="Wrap"/>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>
        </TabControl>

        <DockPanel Grid.Row="2" Margin="0,10,0,0">
            <Button Name="CleanCloseBtn" DockPanel.Dock="Right" Content="Kapat" Style="{StaticResource ClnBtn}" Padding="18,7" Margin="10,0,0,0"/>
            <TextBlock Name="GlobalCleanTip" Text="Şifreler, yer imleri ve kişisel belgeleriniz hiçbir otomatik temizlikte silinmez." Foreground="$($t.Sub)" FontSize="11.5" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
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

    $diskTabCtrl = $dlg.FindName("DiskTabControl")
    if ($InitialTab -ge 0 -and $InitialTab -lt $diskTabCtrl.Items.Count) {
        $diskTabCtrl.SelectedIndex = $InitialTab
    }

    # --- Mevcut Tab 0..3 kontrolleri ---
    $listPanel   = $dlg.FindName("CleanListPanel")
    $summaryTxt  = $dlg.FindName("CleanSummaryTxt")
    $rescanBtn   = $dlg.FindName("CleanRescanBtn")
    $runBtn      = $dlg.FindName("CleanRunBtn")
    $closeBtn    = $dlg.FindName("CleanCloseBtn")

    $dupDlChk    = $dlg.FindName("DupDownloadsChk")
    $dupDocChk   = $dlg.FindName("DupDocumentsChk")
    $dupDeskChk  = $dlg.FindName("DupDesktopChk")
    $dupScanBtn  = $dlg.FindName("DupScanBtn")
    $dupListPnl  = $dlg.FindName("DupListPanel")
    $dupStatTxt  = $dlg.FindName("DupStatusTxt")
    $dupDelBtn   = $dlg.FindName("DupDeleteBtn")

    $gLnkBtn     = $dlg.FindName("GhostScanLnkBtn")
    $gPathBtn    = $dlg.FindName("GhostScanPathBtn")
    $gFwBtn      = $dlg.FindName("GhostScanFwBtn")
    $gVssBtn     = $dlg.FindName("GhostCleanVssBtn")
    $gListPnl    = $dlg.FindName("GhostListPanel")
    $gStatTxt    = $dlg.FindName("GhostStatusTxt")
    $gCleanBtn   = $dlg.FindName("GhostCleanSelectedBtn")

    $pfInfoTxt   = $dlg.FindName("PfInfoTxt")
    $dumpSmall   = $dlg.FindName("DumpSmallBtn")
    $dumpOff     = $dlg.FindName("DumpOffBtn")
    $dumpDel     = $dlg.FindName("DumpDeleteBtn")
    $pfAutoBtn   = $dlg.FindName("PfAutoBtn")
    $pfFixed4Btn = $dlg.FindName("PfFixed4GBBtn")
    $pfOpenBtn   = $dlg.FindName("PfOpenSysBtn")

    # --- Yeni Faz 5 (Tab 4..8) kontrolleri ---
    $lftScopeCombo  = $dlg.FindName("LftScopeCombo")
    $lftIncDocsChk    = $dlg.FindName("LftIncludeDocsChk")
    $lftHideRecentChk = $dlg.FindName("LftHideRecentChk")
    $lftMinSizeBox    = $dlg.FindName("LftMinSizeBox")
    $lftScanBtn     = $dlg.FindName("LftScanBtn")
    $lftListPanel   = $dlg.FindName("LftListPanel")
    $lftRemoveBtn   = $dlg.FindName("LftRemoveBtn")
    $lftStatusTxt   = $dlg.FindName("LftStatusTxt")

    $symSrcBox      = $dlg.FindName("SymSrcBox")
    $symSrcBrowse   = $dlg.FindName("SymSrcBrowseBtn")
    $symDstBox      = $dlg.FindName("SymDstBox")
    $symDstBrowse   = $dlg.FindName("SymDstBrowseBtn")
    $symKeepBakChk  = $dlg.FindName("SymKeepBakChk")
    $symValidateBtn = $dlg.FindName("SymValidateBtn")
    $symMoveBtn     = $dlg.FindName("SymMoveBtn")
    $symPlanInfoTxt = $dlg.FindName("SymPlanInfoTxt")
    $symJuncList    = $dlg.FindName("SymJunctionList")
    $symRefreshBtn  = $dlg.FindName("SymRefreshJuncBtn")
    $symReverseBtn  = $dlg.FindName("SymReverseBtn")
    $symLogBox      = $dlg.FindName("SymLogBox")

    $lckTargetBox   = $dlg.FindName("LckTargetBox")
    $lckBrowseFile  = $dlg.FindName("LckBrowseFileBtn")
    $lckBrowseDir   = $dlg.FindName("LckBrowseDirBtn")
    $lckScanBtn     = $dlg.FindName("LckScanBtn")
    $lckProcList    = $dlg.FindName("LckProcList")
    $lckKillBtn     = $dlg.FindName("LckKillBtn")
    $lckRestExpBtn  = $dlg.FindName("LckRestartExpBtn")
    $lckStatusTxt   = $dlg.FindName("LckStatusTxt")

    $wslScanBtn     = $dlg.FindName("WslScanBtn")
    $wslBrowseBtn   = $dlg.FindName("WslBrowseVhdxBtn")
    $wslStopDockChk = $dlg.FindName("WslStopDockerChk")
    $wslCompactBtn  = $dlg.FindName("WslCompactBtn")
    $wslVhdxList    = $dlg.FindName("WslVhdxList")
    $wslMemBox      = $dlg.FindName("WslMemBox")
    $wslCpuBox      = $dlg.FindName("WslCpuBox")
    $wslSwapBox     = $dlg.FindName("WslSwapBox")
    $wslReclaimCmb  = $dlg.FindName("WslReclaimCombo")
    $wslSaveCfgBtn  = $dlg.FindName("WslSaveCfgBtn")
    $wslOpenCfgBtn  = $dlg.FindName("WslOpenCfgBtn")
    $wslLogBox      = $dlg.FindName("WslLogBox")

    $shcRefreshBtn  = $dlg.FindName("ShcRefreshBtn")
    $shcClipChk     = $dlg.FindName("ShcClipChk")
    $shcThumbChk    = $dlg.FindName("ShcThumbChk")
    $shcIconChk     = $dlg.FindName("ShcIconChk")
    $shcRestExpChk  = $dlg.FindName("ShcRestartExpChk")
    $shcClearBtn    = $dlg.FindName("ShcClearBtn")
    $shcClipStat    = $dlg.FindName("ShcClipStatTxt")
    $shcThumbStat   = $dlg.FindName("ShcThumbStatTxt")
    $shcIconStat    = $dlg.FindName("ShcIconStatTxt")
    $shcStatusTxt   = $dlg.FindName("ShcStatusTxt")

    function Format-Size([int64]$Bytes) {
        if ($Bytes -ge 1GB) { return "$([math]::Round($Bytes / 1GB, 2)) GB" }
        return "$([math]::Round($Bytes / 1MB, 1)) MB"
    }

    $streamWorkers = New-Object System.Collections.ArrayList
    $startStreamWorker = {
        param([scriptblock]$WorkScript, [hashtable]$Vars, [System.Windows.Controls.TextBox]$LogBox, [scriptblock]$OnDone)
        $q = [System.Collections.Concurrent.ConcurrentQueue[string]]::new()
        $rs = [runspacefactory]::CreateRunspace()
        $rs.ApartmentState = "MTA"
        $rs.Open()
        foreach ($vk in $Vars.Keys) { $rs.SessionStateProxy.SetVariable($vk, $Vars[$vk]) }
        $rs.SessionStateProxy.SetVariable("LogQueue", $q)

        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        [void]$ps.AddScript($WorkScript)
        $asyncHandle = $ps.BeginInvoke()

        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(120)
        $ctx = @{ Timer = $timer; PS = $ps; RS = $rs; Handle = $asyncHandle; Queue = $q; LogBox = $LogBox; OnDone = $OnDone; Finished = $false }
        [void]$streamWorkers.Add($ctx)

        $timer.Add_Tick({
            $line = $null
            $sb = New-Object System.Text.StringBuilder
            while ($ctx.Queue.TryDequeue([ref]$line)) {
                [void]$sb.AppendLine($line)
            }
            if ($sb.Length -gt 0 -and $ctx.LogBox) {
                $ctx.LogBox.AppendText($sb.ToString())
                $ctx.LogBox.ScrollToEnd()
            }
            if ($ctx.Handle.IsCompleted -and (-not $ctx.Finished)) {
                $ctx.Finished = $true
                $ctx.Timer.Stop()
                $res = $null; $errMsg = $null
                try {
                    $out = $ctx.PS.EndInvoke($ctx.Handle)
                    if ($out -and $out.Count -gt 0) { $res = $out[$out.Count - 1] }
                } catch {
                    $errMsg = $_.Exception.Message
                } finally {
                    try { $ctx.PS.Dispose() } catch {}
                    try { $ctx.RS.Close(); $ctx.RS.Dispose() } catch {}
                }
                while ($ctx.Queue.TryDequeue([ref]$line)) {
                    if ($ctx.LogBox) { $ctx.LogBox.AppendText("$line`r`n"); $ctx.LogBox.ScrollToEnd() }
                }
                if ($ctx.OnDone) { & $ctx.OnDone $res $errMsg }
            }
        }.GetNewClosure())
        $timer.Start()
    }

    # --- TAB 0: GENİŞLETİLMİŞ ÖNBELLEK + UYGULAMA + GPU + WINSXS ---
    $targets = @(
        @{ Id = "user-temp";   Name = "Kullanıcı Geçici Dosyaları (%TEMP%)"; Default = $true; Paths = @($env:TEMP) },
        @{ Id = "win-temp";    Name = "Windows Sistem Geçici Dosyaları (Windows\Temp)"; Default = $true; Paths = @("$env:SystemRoot\Temp") },
        @{ Id = "wu-dl";       Name = "Windows Update İndirme Önbelleği"; Default = $true; Paths = @("$env:SystemRoot\SoftwareDistribution\Download") },
        @{ Id = "thumb-pref";  Name = "Küçük Resim (Thumbnail) & Prefetch Önbelleği"; Default = $false; Paths = @("$env:SystemRoot\Prefetch", "$env:LOCALAPPDATA\Microsoft\Windows\Explorer") },
        @{ Id = "brw-cache";   Name = "Tarayıcı Önbellekleri + Crashpad (Chrome / Edge / Brave / Opera — Şifreler Korunur)"; Default = $true; Paths = @(
            "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache\Cache_Data",
            "$env:LOCALAPPDATA\Google\Chrome\User Data\Crashpad\reports",
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache\Cache_Data",
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Crashpad\reports",
            "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data\Default\Cache\Cache_Data",
            "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data\Crashpad\reports",
            "$env:APPDATA\Opera Software\Opera Stable\Cache\Cache_Data"
        ) },
        @{ Id = "app-discord"; Name = "Discord Önbelleği (Cache / Code Cache / GPUCache)"; Default = $true; Paths = @("$env:APPDATA\discord\Cache\Cache_Data", "$env:APPDATA\discord\Code Cache", "$env:APPDATA\discord\GPUCache") },
        @{ Id = "app-spotify"; Name = "Spotify Önbelleği (Storage / Data)"; Default = $false; Paths = @("$env:LOCALAPPDATA\Spotify\Storage", "$env:LOCALAPPDATA\Spotify\Data") },
        @{ Id = "app-steam";   Name = "Steam Web Önbelleği (htmlcache / httpcache)"; Default = $true; Paths = @("$env:LOCALAPPDATA\Steam\htmlcache\Cache\Cache_Data", "${env:ProgramFiles(x86)}\Steam\appcache\httpcache") },
        @{ Id = "app-vscode";  Name = "VS Code & Adobe Medya Önbellekleri"; Default = $false; Paths = @("$env:APPDATA\Code\Cache\Cache_Data", "$env:APPDATA\Code\CachedData", "$env:APPDATA\Adobe\Common\Media Cache Files") },
        @{ Id = "gpu-shader";  Name = "GPU Shader Önbellekleri (DirectX / NVIDIA / AMD — Takılma Sıfırlama)"; Default = $false; Paths = @("$env:LOCALAPPDATA\D3DSCache", "$env:LOCALAPPDATA\NVIDIA\DXCache", "$env:LOCALAPPDATA\NVIDIA\GLCache", "$env:LOCALAPPDATA\AMD\DxCache", "$env:LOCALAPPDATA\AMD\GLCache") },
        @{ Id = "gpu-setup";   Name = "Eski GPU Sürücü Kurulum Klasörleri ($env:SystemDrive\NVIDIA, $env:SystemDrive\AMD)"; Default = $false; Paths = @("$env:SystemDrive\NVIDIA", "$env:SystemDrive\AMD") },
        @{ Id = "wer-dumps";   Name = "Hata Raporları (WER) ve Minidump Dosyaları"; Default = $true; Paths = @("$env:ProgramData\Microsoft\Windows\WER\ReportArchive", "$env:SystemRoot\Minidump") },
        @{ Id = "recycle-bin"; Name = "Geri Dönüşüm Kutusu"; Default = $false; Paths = @() },
        @{ Id = "dism-winsxs"; Name = "WinSxS Eski Güncelleme Bileşen Temizliği (DISM /StartComponentCleanup /ResetBase — 2-5 dk)"; Default = $false; Paths = @() }
    )

    $state = @{
        Rows         = @()
        DupRows      = @()
        GhostMode    = ""
        GhostRows    = @()
        LeftoverRows = @()
        Junctions    = @()
        LockProcs    = @()
        VhdxItems    = @()
        ExtraVhdx    = @()
    }

    $scanTargets = {
        $listPanel.Children.Clear()
        $state.Rows = @()
        $runBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $rescanBtn -StatusLabel $summaryTxt -BusyText "Önbellek boyutları arka planda ölçülüyor..." -RawOutput -Variables @{ Targets = $targets } -WorkScript {
            $results = @()
            foreach ($tItem in $Targets) {
                $sz = [int64]0
                if ($tItem.Paths -and $tItem.Paths.Count -gt 0) {
                    foreach ($p in $tItem.Paths) {
                        if ($p -and (Test-Path -LiteralPath $p)) {
                            try {
                                $sum = (Get-ChildItem -LiteralPath $p -File -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
                                if ($sum) { $sz += [int64]$sum }
                            } catch {}
                        }
                    }
                }
                $results += [PSCustomObject]@{ Target = $tItem; SizeBytes = $sz }
            }
            return ,$results
        } -OnCompleted {
            param($res, $err)
            $runBtn.IsEnabled = $true
            if ($err -and (-not $res)) {
                $summaryTxt.Text = "Tarama hatası: $err"
                return
            }
            $listPanel.Children.Clear()
            $state.Rows = @()
            $grandTotal = [int64]0
            foreach ($entry in @($res)) {
                $tItem = $entry.Target
                $sz = [int64]$entry.SizeBytes
                $grandTotal += $sz

                $b = New-Object System.Windows.Controls.Border
                $b.Background = $br["CardBg"]
                $b.CornerRadius = New-Object System.Windows.CornerRadius(6)
                $b.Padding = New-Object System.Windows.Thickness(12, 8, 12, 8)
                $b.Margin = New-Object System.Windows.Thickness(0, 0, 0, 5)
                $b.BorderBrush = $br["CardBd"]
                $b.BorderThickness = New-Object System.Windows.Thickness(1)

                $g = New-Object System.Windows.Controls.Grid
                $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = [System.Windows.GridLength]::Auto
                [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)

                $lbl = New-Object System.Windows.Controls.TextBlock
                $lbl.Text = $tItem.Name; $lbl.Foreground = $br["Text"]
                $lbl.FontSize = 12; $lbl.TextWrapping = "Wrap"; $lbl.Margin = New-Object System.Windows.Thickness(0, 0, 12, 0)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.HorizontalAlignment = "Stretch"; $cb.HorizontalContentAlignment = "Stretch"
                $cb.Content = $lbl; $cb.IsChecked = $tItem.Default
                [System.Windows.Controls.Grid]::SetColumn($cb, 0); [void]$g.Children.Add($cb)

                $szTxt = New-Object System.Windows.Controls.TextBlock
                $szTxt.Text = if ($tItem.Id -eq "recycle-bin") { "Sistem" } elseif ($tItem.Id -eq "dism-winsxs") { "DISM" } else { Format-Size $sz }
                $szTxt.Foreground = if ($tItem.Id -eq "dism-winsxs") { $br["WarnFg"] } else { $br["Accent"] }
                $szTxt.FontSize = 11.5; $szTxt.FontWeight = "SemiBold"; $szTxt.VerticalAlignment = "Center"
                [System.Windows.Controls.Grid]::SetColumn($szTxt, 1); [void]$g.Children.Add($szTxt)

                $b.Child = $g
                [void]$listPanel.Children.Add($b)
                $state.Rows += @{ Target = $tItem; CheckBox = $cb; SizeBytes = $sz }
            }
            $summaryTxt.Text = "Tespit edilen ölçülebilir önbellek: $(Format-Size $grandTotal)"
        }
    }

    $runBtn.Add_Click({
        $chosenTargets = @($state.Rows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Target })
        if ($chosenTargets.Count -eq 0) { $summaryTxt.Text = "Önce en az bir temizlik hedefi seçin."; return }
        $allowDism = $false
        if ($chosenTargets | Where-Object { $_.Id -eq "dism-winsxs" }) {
            $ans = [System.Windows.MessageBox]::Show("DISM /StartComponentCleanup /ResetBase eski Windows güncelleme bileşenlerini kalıcı olarak temizler (eski güncellemeler kaldırılamaz olur). Devam edilsin mi?", "WinSxS Temizliği", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
            $allowDism = ($ans -eq [System.Windows.MessageBoxResult]::Yes)
        }
        $rescanBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $runBtn -StatusLabel $summaryTxt -BusyText "Seçili hedefler arka planda temizleniyor..." -RawOutput -Variables @{ Chosen = $chosenTargets; AllowDism = $allowDism } -WorkScript {
            function _CalcBytes([string[]]$paths) {
                $sum = [int64]0
                foreach ($p in $paths) {
                    if ($p -and (Test-Path -LiteralPath $p)) {
                        try {
                            $s = (Get-ChildItem -LiteralPath $p -File -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
                            if ($s) { $sum += [int64]$s }
                        } catch {}
                    }
                }
                return $sum
            }
            $freed = [int64]0
            $logs = @()
            foreach ($tItem in $Chosen) {
                if ($tItem.Id -eq "recycle-bin") {
                    try { Clear-RecycleBin -Force -ErrorAction SilentlyContinue } catch {}
                    $logs += "Geri Dönüşüm Kutusu boşaltıldı."
                    continue
                }
                if ($tItem.Id -eq "dism-winsxs") {
                    if ($AllowDism) {
                        try {
                            $proc = Start-Process -FilePath "dism.exe" -ArgumentList "/Online /Cleanup-Image /StartComponentCleanup /ResetBase" -Wait -PassThru -WindowStyle Hidden -ErrorAction Stop
                            $logs += "DISM WinSxS bileşen temizliği tamamlandı (Çıkış: $($proc.ExitCode))."
                        } catch {
                            $logs += "DISM WinSxS hatası: $($_.Exception.Message)"
                        }
                    }
                    continue
                }
                $before = _CalcBytes $tItem.Paths
                foreach ($p in $tItem.Paths) {
                    if ($p -and (Test-Path -LiteralPath $p)) {
                        if ($p -like "*\Microsoft\Windows\Explorer") {
                            Get-ChildItem -LiteralPath $p -Filter "thumbcache_*.db" -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
                        } else {
                            Get-ChildItem -LiteralPath $p -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
                        }
                    }
                }
                $after = _CalcBytes $tItem.Paths
                $delta = [math]::Max([int64]0, $before - $after)
                $freed += $delta
                $logs += "Temizlendi: $($tItem.Name) (Delta: $delta)"
            }
            return [PSCustomObject]@{ Freed = $freed; Logs = $logs }
        } -OnCompleted {
            param($res, $err)
            $rescanBtn.IsEnabled = $true
            if ($res) {
                foreach ($lg in @($res.Logs)) { Write-DebloatLog -Level "OK" -Message $lg }
                $freedStr = Format-Size ([int64]$res.Freed)
                & $scanTargets
                $summaryTxt.Text = "Temizlik tamamlandı — Kazanılan alan: $freedStr"
            } elseif ($err) {
                $summaryTxt.Text = "Temizlik hatası: $err"
                Write-DebloatLog -Level "ERROR" -Message "Disk temizleme hatası: $err"
            }
        }
    })

    # --- TAB 1: KOPYA DOSYA (SHA-256) AVCISI ---
    $dupScanBtn.Add_Click({
        $dupListPnl.Children.Clear()
        $state.DupRows = @()
        $roots = @()
        if ($dupDlChk.IsChecked)   { $roots += (Join-Path $env:USERPROFILE "Downloads") }
        if ($dupDocChk.IsChecked)  { $roots += (Join-Path $env:USERPROFILE "Documents") }
        if ($dupDeskChk.IsChecked) { $roots += (Join-Path $env:USERPROFILE "Desktop") }
        if ($roots.Count -eq 0) { $dupStatTxt.Text = "En az bir klasör seçin."; return }

        $dupDelBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $dupScanBtn -StatusLabel $dupStatTxt -BusyText "Dosyalar arka planda taranıyor ve SHA-256 karşılaştırılıyor..." -RawOutput -Variables @{ Roots = $roots } -WorkScript {
            $allFiles = @()
            foreach ($rt in $Roots) {
                if (Test-Path -LiteralPath $rt) {
                    $allFiles += @(Get-ChildItem -LiteralPath $rt -File -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge 102400 })
                }
            }
            $bySize = $allFiles | Group-Object Length | Where-Object { $_.Count -gt 1 }
            $wasted = [int64]0
            $dups = @()
            foreach ($grp in $bySize) {
                $hashMap = @{}
                foreach ($f in ($grp.Group | Sort-Object CreationTime)) {
                    try {
                        $h = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256 -ErrorAction Stop).Hash
                        if ($hashMap.ContainsKey($h)) {
                            $wasted += $f.Length
                            $dups += [PSCustomObject]@{ FullName = $f.FullName; Length = [int64]$f.Length; Orig = $hashMap[$h] }
                        } else {
                            $hashMap[$h] = $f.FullName
                        }
                    } catch {}
                }
            }
            return [PSCustomObject]@{ Dups = $dups; Wasted = $wasted }
        } -OnCompleted {
            param($res, $err)
            $dupDelBtn.IsEnabled = $true
            $dupListPnl.Children.Clear()
            $state.DupRows = @()
            if ($err -and (-not $res)) {
                $dupStatTxt.Text = "Tarama hatası: $err"
                return
            }
            $dups = @($res.Dups)
            $wasted = [int64]$res.Wasted
            foreach ($d in $dups) {
                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.HorizontalAlignment = "Stretch"; $cb.HorizontalContentAlignment = "Stretch"
                $cb.IsChecked = $false; $cb.Margin = New-Object System.Windows.Thickness(0, 0, 0, 5)
                $tb = New-Object System.Windows.Controls.TextBlock
                $tb.Text = "$($d.FullName)  [$(Format-Size $d.Length)]`nOrijinal: $($d.Orig)"
                $tb.Foreground = $br["Text"]; $tb.FontSize = 11.5; $tb.TextWrapping = "Wrap"
                $cb.Content = $tb
                [void]$dupListPnl.Children.Add($cb)
                $state.DupRows += @{ CheckBox = $cb; File = $d }
            }
            if ($dups.Count -eq 0) {
                $tbEmpty = New-Object System.Windows.Controls.TextBlock
                $tbEmpty.Text = "Seçili klasörlerde 100 KB üzeri kopya dosya bulunamadı."
                $tbEmpty.Foreground = $br["OkFg"]; $tbEmpty.Margin = New-Object System.Windows.Thickness(6)
                [void]$dupListPnl.Children.Add($tbEmpty)
            }
            $dupStatTxt.Text = "$($dups.Count) kopya dosya bulundu — Kazanılabilir alan: $(Format-Size $wasted)"
        }
    })

    $dupDelBtn.Add_Click({
        $chosen = @($state.DupRows | Where-Object { $_.CheckBox.IsChecked })
        if ($chosen.Count -eq 0) { return }
        $ans = [System.Windows.MessageBox]::Show("Seçilen $($chosen.Count) fazla kopya dosya silinecek (orijinaller korunur). Devam edilsin mi?", "Kopyaları Sil", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        $freed = [int64]0; $del = 0
        foreach ($r in $chosen) {
            try { Remove-Item -LiteralPath $r.File.FullName -Force -ErrorAction Stop; $freed += $r.File.Length; $del++ } catch {}
        }
        Write-DebloatLog -Level "OK" -Message "Kopya Dosya Avcısı: $del kopya silindi ($(Format-Size $freed))."
        $state.DupRows = @($state.DupRows | Where-Object { -not $_.CheckBox.IsChecked })
        $dupListPnl.Children.Clear()
        foreach ($r in $state.DupRows) { [void]$dupListPnl.Children.Add($r.CheckBox) }
        $dupStatTxt.Text = "$del kopya dosya silindi ($(Format-Size $freed) kazanıldı)."
    })

    # --- TAB 2: ÖLÜ KISAYOL / BOZUK PATH / ÖLÜ FIREWALL / VSS ---
    function Add-GhostRow([string]$Label, $Payload) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.HorizontalAlignment = "Stretch"; $cb.HorizontalContentAlignment = "Stretch"
        $cb.IsChecked = $false; $cb.Margin = New-Object System.Windows.Thickness(0, 0, 0, 5)
        $tb = New-Object System.Windows.Controls.TextBlock
        $tb.Text = $Label; $tb.Foreground = $br["Text"]; $tb.FontSize = 11.5; $tb.TextWrapping = "Wrap"
        $cb.Content = $tb
        [void]$gListPnl.Children.Add($cb)
        $state.GhostRows += @{ CheckBox = $cb; Payload = $Payload }
    }

    $gLnkBtn.Add_Click({
        $gListPnl.Children.Clear(); $state.GhostRows = @(); $state.GhostMode = "LNK"
        $wsh = $null
        try {
            $wsh = New-Object -ComObject WScript.Shell
            $dirs = @([Environment]::GetFolderPath("Desktop"), [Environment]::GetFolderPath("CommonDesktopDirectory"), [Environment]::GetFolderPath("StartMenu"))
            foreach ($d in $dirs) {
                if ($d -and (Test-Path -LiteralPath $d)) {
                    foreach ($lnk in (Get-ChildItem -LiteralPath $d -Filter "*.lnk" -Recurse -ErrorAction SilentlyContinue)) {
                        try {
                            $sc = $wsh.CreateShortcut($lnk.FullName)
                            if ($sc.TargetPath -and (-not (Test-Path -LiteralPath $sc.TargetPath))) {
                                Add-GhostRow "$($lnk.Name)  ->  Eksik hedef: $($sc.TargetPath)" $lnk.FullName
                            }
                        } catch {}
                    }
                }
            }
            $gStatTxt.Text = "$($state.GhostRows.Count) ölü kısayol (.lnk) bulundu."
        } catch {
            $gStatTxt.Text = "Kısayol tarama hatası: $($_.Exception.Message)"
        } finally {
            if ($wsh) { try { [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($wsh) } catch {} }
        }
    })

    function Get-RawPathEnv([string]$Scope) {
        $regKey = $null
        try {
            if ($Scope -eq "Machine") {
                $regKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("SYSTEM\CurrentControlSet\Control\Session Manager\Environment", $false)
            } else {
                $regKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey("Environment", $false)
            }
            if ($regKey) {
                return [string]$regKey.GetValue("Path", "", [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
            }
        } catch {} finally { if ($regKey) { $regKey.Close() } }
        return ""
    }

    function Set-RawPathEnv([string]$Scope, [string]$NewValue) {
        $regKey = $null
        try {
            if ($Scope -eq "Machine") {
                $regKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("SYSTEM\CurrentControlSet\Control\Session Manager\Environment", $true)
            } else {
                $regKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey("Environment", $true)
            }
            if ($regKey) {
                $regKey.SetValue("Path", $NewValue, [Microsoft.Win32.RegistryValueKind]::ExpandString)
            }
        } finally { if ($regKey) { $regKey.Close() } }
    }

    $gPathBtn.Add_Click({
        $gListPnl.Children.Clear(); $state.GhostRows = @(); $state.GhostMode = "PATH"
        foreach ($scope in @("User", "Machine")) {
            $raw = Get-RawPathEnv $scope
            if ($raw) {
                foreach ($entry in ($raw -split ';')) {
                    $clean = $entry.Trim()
                    if (-not $clean) { continue }
                    $expanded = [Environment]::ExpandEnvironmentVariables($clean)
                    if ($expanded -notmatch '%' -and (-not (Test-Path -LiteralPath $expanded))) {
                        Add-GhostRow "[$scope PATH] Bulunmayan klasör: $clean" @{ Scope = $scope; Entry = $clean }
                    }
                }
            }
        }
        $gStatTxt.Text = "$($state.GhostRows.Count) bozuk PATH girdisi bulundu."
    })

    $gFwBtn.Add_Click({
        $gListPnl.Children.Clear(); $state.GhostRows = @(); $state.GhostMode = "FW"
        $gCleanBtn.IsEnabled = $false
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $gFwBtn -StatusLabel $gStatTxt -BusyText "Güvenlik duvarı kuralları arka planda taranıyor..." -RawOutput -WorkScript {
            $dead = @()
            $sysRoot = $env:SystemRoot
            $filters = @(Get-NetFirewallApplicationFilter -ErrorAction SilentlyContinue | Where-Object { $_.Program -and $_.Program -ne "Any" -and $_.Program -ne "System" })
            foreach ($f in $filters) {
                $exp = [Environment]::ExpandEnvironmentVariables($f.Program)
                if ($exp -notmatch '^[A-Za-z]:\\') { continue }
                if ($exp -like "*\WindowsApps\*" -or $exp -like "$sysRoot\*" -or $exp -like "*\Windows Defender\*") { continue }
                if (-not (Test-Path -LiteralPath $exp)) {
                    $rule = Get-NetFirewallRule -Name $f.InstanceID -ErrorAction SilentlyContinue | Select-Object -First 1
                    if ($rule -and (-not [string]::IsNullOrWhiteSpace($rule.Group))) { continue }
                    $dead += [PSCustomObject]@{ Id = $f.InstanceID; Path = $exp; Display = if ($rule) { $rule.DisplayName } else { $f.InstanceID } }
                }
            }
            return ,$dead
        } -OnCompleted {
            param($res, $err)
            $gCleanBtn.IsEnabled = $true
            $gListPnl.Children.Clear(); $state.GhostRows = @()
            if ($err -and (-not $res)) {
                $gStatTxt.Text = "Firewall tarama hatası: $err"
                return
            }
            foreach ($d in @($res)) {
                Add-GhostRow "Ölü Kural: $($d.Display)  ->  $($d.Path)" $d.Id
            }
            $gStatTxt.Text = "$($state.GhostRows.Count) ölü Güvenlik Duvarı kuralı bulundu (Windows/WindowsApps kuralları korundu)."
        }
    })

    $gCleanBtn.Add_Click({
        $chosen = @($state.GhostRows | Where-Object { $_.CheckBox.IsChecked })
        if ($chosen.Count -eq 0) { return }
        $modeLbl = switch ($state.GhostMode) { "PATH" { "PATH ortam değişkeni (REG_EXPAND_SZ korunur, yedek alınır)" } "FW" { "Güvenlik Duvarı kuralları (öncesinde .wfw yedeği alınır)" } default { "ölü kısayollar" } }
        $ans = [System.Windows.MessageBox]::Show("Seçilen $($chosen.Count) öğe temizlenecek ($modeLbl). Devam edilsin mi?", "Artık Temizliği Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $done = 0
        try {
            switch ($state.GhostMode) {
                "LNK" {
                    foreach ($r in $chosen) { try { Remove-Item -LiteralPath $r.Payload -Force -ErrorAction Stop; $done++ } catch {} }
                    $gStatTxt.Text = "$done ölü kısayol silindi."
                }
                "PATH" {
                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    foreach ($scope in @("User", "Machine")) {
                        $toDrop = @($chosen | Where-Object { $_.Payload.Scope -eq $scope } | ForEach-Object { $_.Payload.Entry })
                        if ($toDrop.Count -gt 0) {
                            $rawBefore = Get-RawPathEnv $scope
                            try {
                                $bkPath = Join-Path $sync.LogDir "backup-path-$scope-$stamp.txt"
                                Set-Content -LiteralPath $bkPath -Value $rawBefore -Encoding UTF8
                            } catch {}
                            $cur = ($rawBefore -split ';') | Where-Object { $_.Trim() -and ($toDrop -notcontains $_.Trim()) }
                            Set-RawPathEnv $scope ($cur -join ';')
                            $done += $toDrop.Count
                        }
                    }
                    $gStatTxt.Text = "$done bozuk PATH girdisi REG_EXPAND_SZ korunarak temizlendi."
                }
                "FW" {
                    try {
                        $fwBk = Join-Path $sync.LogDir ("backup-firewall-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".wfw")
                        netsh advfirewall export "$fwBk" 2>&1 | Out-Null
                    } catch {}
                    foreach ($r in $chosen) { try { Remove-NetFirewallRule -Name $r.Payload -ErrorAction Stop; $done++ } catch {} }
                    $gStatTxt.Text = "$done ölü Güvenlik Duvarı kuralı silindi (yedek alındı)."
                }
            }
            Write-DebloatLog -Level "OK" -Message "Artık Temizleyici ($($state.GhostMode)): $done öğe temizlendi."
        } catch {
            $gStatTxt.Text = "Temizlik hatası: $($_.Exception.Message)"
            Write-DebloatLog -Level "ERROR" -Message "Artık Temizleyici hatası: $($_.Exception.Message)"
        }
        $gListPnl.Children.Clear(); $state.GhostRows = @()
    })

    $gVssBtn.Add_Click({
        $ans = [System.Windows.MessageBox]::Show("En eski Sistem Gölge Kopyaları (VSS) temizlenerek diskte yer açılacak. Devam edilsin mi?", "VSS Temizliği", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $gVssBtn -StatusLabel $gStatTxt -BusyText "En eski VSS gölge kopyası temizleniyor..." -WorkScript {
            $p = Start-Process -FilePath "vssadmin.exe" -ArgumentList "delete shadows /for=$env:SystemDrive /oldest /quiet" -Wait -PassThru -WindowStyle Hidden -ErrorAction Stop
            return "ExitCode=$($p.ExitCode)"
        } -OnCompleted {
            param($res, $err)
            if ($err) {
                $gStatTxt.Text = "VSS temizlik hatası: $err"
                Write-DebloatLog -Level "ERROR" -Message "VSS temizlik hatası: $err"
            } else {
                $gStatTxt.Text = "En eski gölge kopya (VSS) temizlendi."
                Write-DebloatLog -Level "OK" -Message "Eski VSS gölge kopyası temizlendi ($res)."
            }
        }
    })

    # --- TAB 3: SANAL BELLEK & DUMP ---
    $refreshPf = {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
        $ramGb = if ($os) { [math]::Round($os.TotalVisibleMemorySize / 1MB, 1) } else { "?" }
        $pfDrive = if ($env:SystemDrive) { $env:SystemDrive } else { "C:" }
        $pfFile = Get-Item -LiteralPath "$pfDrive\pagefile.sys" -Force -ErrorAction SilentlyContinue
        $pfSize = if ($pfFile) { Format-Size $pfFile.Length } else { "Yok / Otomatik" }
        $dmpFile = Get-Item -LiteralPath "$env:SystemRoot\MEMORY.DMP" -Force -ErrorAction SilentlyContinue
        $dmpSize = if ($dmpFile) { Format-Size $dmpFile.Length } else { "0 MB (Yok)" }
        $dmpMode = (Get-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl" -Name "CrashDumpEnabled" -ErrorAction SilentlyContinue).CrashDumpEnabled
        $dmpLbl = switch ($dmpMode) { 0 { "Kapalı" } 1 { "Tam Bellek Dökümü" } 2 { "Çekirdek Dökümü" } 3 { "Küçük Minidump (256 KB)" } 7 { "Otomatik" } default { "Bilinmiyor ($dmpMode)" } }
        $pfInfoTxt.Text = "Toplam Fiziksel RAM: $ramGb GB`n$pfDrive\pagefile.sys Boyutu: $pfSize`nMEMORY.DMP Boyutu: $dmpSize`nAktif Döküm Modu: $dmpLbl"
    }

    $dumpSmall.Add_Click({
        Set-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl" -Name "CrashDumpEnabled" -Type DWord -Value 3 -ErrorAction SilentlyContinue
        Write-DebloatLog -Level "OK" -Message "Çökme dökümü Küçük Minidump (256 KB) yapıldı."
        & $refreshPf
    })
    $dumpOff.Add_Click({
        Set-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl" -Name "CrashDumpEnabled" -Type DWord -Value 0 -ErrorAction SilentlyContinue
        Write-DebloatLog -Level "OK" -Message "Çökme dökümü kapatıldı."
        & $refreshPf
    })
    $dumpDel.Add_Click({
        $dmp = "$env:SystemRoot\MEMORY.DMP"
        if (Test-Path -LiteralPath $dmp) { Remove-Item -LiteralPath $dmp -Force -ErrorAction SilentlyContinue; Write-DebloatLog -Level "OK" -Message "MEMORY.DMP silindi." }
        & $refreshPf
    })
    $pfAutoBtn.Add_Click({
        try {
            $cs = Get-WmiObject Win32_ComputerSystem -EnableAllPrivileges
            $cs.AutomaticManagedPagefile = $true; [void]$cs.Put()
            Write-DebloatLog -Level "OK" -Message "Sanal bellek Sistem Yönetimli (Varsayılan) yapıldı (yeniden başlatma gerekir)."
            [System.Windows.MessageBox]::Show("Sanal bellek otomatik (Sistem Yönetimli) moda alındı. Değişiklik yeniden başlatma sonrası aktif olur.", "Sanal Bellek", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        } catch {}
        & $refreshPf
    })
    $pfFixed4Btn.Add_Click({
        try {
            $osMem = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
            $ramGb = if ($osMem) { [math]::Round($osMem.TotalVisibleMemorySize / 1MB, 1) } else { 0 }
            if ($ramGb -gt 0 -and $ramGb -lt 30) {
                $ans = [System.Windows.MessageBox]::Show("Sisteminizde $ramGb GB RAM tespit edildi (32 GB altı). Sabit 4 GB sanal bellek bazı ağır oyun veya programlarda bellek yetersizliğine yol açabilir. Yine de devam edilsin mi?", "Düşük RAM Uyarısı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
                if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
            }
            $pfDrive = if ($env:SystemDrive) { $env:SystemDrive } else { "C:" }
            $pfTarget = "$pfDrive\pagefile.sys"
            $pfEsc = $pfTarget.Replace("\", "\\")

            $cs = Get-WmiObject Win32_ComputerSystem -EnableAllPrivileges -ErrorAction Stop
            $cs.AutomaticManagedPagefile = $false
            [void]$cs.Put()

            $pf = Get-WmiObject -Query "SELECT * FROM Win32_PageFileSetting WHERE Name='$pfEsc'" -ErrorAction SilentlyContinue
            if (-not $pf) {
                $pfClass = [wmiclass]"Win32_PageFileSetting"
                $pf = $pfClass.CreateInstance()
                $pf.Name = $pfTarget
            }
            $pf.InitialSize = 4096
            $pf.MaximumSize = 4096
            [void]$pf.Put()

            Write-DebloatLog -Level "OK" -Message "$pfTarget 4096 MB sabit olarak ayarlandı (yeniden başlatma gerekir)."
            [System.Windows.MessageBox]::Show("$pfTarget 4096 MB sabit olarak ayarlandı. Değişiklik yeniden başlatma sonrası aktif olur.", "Sanal Bellek", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        } catch {
            Write-DebloatLog -Level "ERROR" -Message "Sabit 4 GB pagefile ayarlanamadı: $($_.Exception.Message)"
            [System.Windows.MessageBox]::Show("Sanal bellek ayarlanamadı:`n$($_.Exception.Message)", "Sanal Bellek Hatası", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
        }
        & $refreshPf
    })
    $pfOpenBtn.Add_Click({ Start-Process "SystemPropertiesPerformance.exe" })

    # ==========================================================================
    # TAB 4: ARTIK PROGRAM / OYUN AVCISI (FAZ 5 #1)
    # ==========================================================================
    $lftScanBtn.Add_Click({
        $minMb = 20
        if (-not [int]::TryParse($lftMinSizeBox.Text.Trim(), [ref]$minMb) -or $minMb -lt 1) { $minMb = 20 }
        $scopes = switch ($lftScopeCombo.SelectedIndex) {
            1 { @("Local") }
            2 { @("Roaming") }
            3 { @("ProgramData") }
            4 { @("Documents") }
            default { @("Local", "Roaming", "ProgramData") }
        }
        if ($lftIncDocsChk.IsChecked -and ($scopes -notcontains "Documents")) {
            $scopes += "Documents"
        }

        $lftListPanel.Children.Clear()
        $state.LeftoverRows = @()
        $lftRemoveBtn.IsEnabled = $false

        $hideRecentDays = if ($lftHideRecentChk.IsChecked) { 30 } else { 0 }
        $fnMap = & $packFuncs @("Get-ToolsDirStatsSafe", "Format-ToolsSizeText", "Get-ProtectedLeftoverWhitelist", "ConvertTo-NormalizedAppToken", "Get-InstalledAppMatchData", "Get-InstalledAppTokens", "Get-LeftoverAppFolders")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $lftScanBtn -StatusLabel $lftStatusTxt -BusyText "Sahipsiz klasörler, aktif süreçler ve InstallLocation yollarıyla karşılaştırılıyor..." -RawOutput -Variables @{ FnMap = $fnMap; Scopes = $scopes; MinMB = $minMb; HideRecentDays = $hideRecentDays } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $found = Get-LeftoverAppFolders -Scopes $Scopes -MinSizeMB $MinMB -HideRecentDays $HideRecentDays
            return ,$found
        } -OnCompleted {
            param($res, $err)
            $lftRemoveBtn.IsEnabled = $true
            $lftListPanel.Children.Clear()
            $state.LeftoverRows = @()
            if ($err -and (-not $res)) {
                $lftStatusTxt.Text = "Tarama hatası: $err"
                return
            }
            $items = @($res)
            $totalBytes = [int64]0
            foreach ($it in $items) {
                $totalBytes += [int64]$it.SizeBytes
                $rowBd = New-Object System.Windows.Controls.Border
                $rowBd.Background = $br["SurfaceBg"]
                $rowBd.BorderBrush = $br["Border"]
                $rowBd.BorderThickness = New-Object System.Windows.Thickness(1)
                $rowBd.CornerRadius = New-Object System.Windows.CornerRadius(6)
                $rowBd.Padding = New-Object System.Windows.Thickness(10, 7, 10, 7)
                $rowBd.Margin = New-Object System.Windows.Thickness(0, 0, 0, 5)

                $g = New-Object System.Windows.Controls.Grid
                $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = [System.Windows.GridLength]::Auto
                [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)

                $sp = New-Object System.Windows.Controls.StackPanel
                $t1 = New-Object System.Windows.Controls.TextBlock
                $t1.Text = "[$($it.Scope)] $($it.Name)  ($($it.FileCount) dosya)"
                $t1.Foreground = $br["Text"]; $t1.FontSize = 12; $t1.FontWeight = "SemiBold"
                $t2 = New-Object System.Windows.Controls.TextBlock
                $t2.Text = "$($it.FullPath)  ·  $($it.RiskNote)"
                $t2.Foreground = if ($it.Scope -eq "Documents" -or $it.IsRecent) { $br["WarnFg"] } else { $br["Sub"] }
                $t2.FontSize = 11; $t2.TextWrapping = "Wrap"
                [void]$sp.Children.Add($t1); [void]$sp.Children.Add($t2)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.IsChecked = $false
                $cb.HorizontalAlignment = "Stretch"; $cb.HorizontalContentAlignment = "Stretch"
                $cb.Content = $sp
                [System.Windows.Controls.Grid]::SetColumn($cb, 0); [void]$g.Children.Add($cb)

                $sz = New-Object System.Windows.Controls.TextBlock
                $sz.Text = $it.SizeText; $sz.Foreground = $br["Accent"]
                $sz.FontWeight = "SemiBold"; $sz.FontSize = 12; $sz.VerticalAlignment = "Center"
                $sz.Margin = New-Object System.Windows.Thickness(10, 0, 0, 0)
                [System.Windows.Controls.Grid]::SetColumn($sz, 1); [void]$g.Children.Add($sz)

                $rowBd.Child = $g
                [void]$lftListPanel.Children.Add($rowBd)
                $state.LeftoverRows += @{ CheckBox = $cb; Item = $it; Border = $rowBd }
            }
            if ($items.Count -eq 0) {
                $empty = New-Object System.Windows.Controls.TextBlock
                $empty.Text = "$minMb MB üzeri sahipsiz program/oyun artığı bulunamadı."
                $empty.Foreground = $br["OkFg"]; $empty.Margin = New-Object System.Windows.Thickness(6)
                [void]$lftListPanel.Children.Add($empty)
            }
            $filterLabel = if ($hideRecentDays -gt 0) { "Son $hideRecentDays gün gizli" } else { "Tüm tarihler dahil" }
            $lftStatusTxt.Text = "$($items.Count) aday artık klasör bulundu ($filterLabel) — Toplam: $(Format-Size $totalBytes)"
        }
    })

    $lftRemoveBtn.Add_Click({
        $chosen = @($state.LeftoverRows | Where-Object { $_.CheckBox.IsChecked })
        if ($chosen.Count -eq 0) { $lftStatusTxt.Text = "Önce silmek istediğiniz klasörleri işaretleyin."; return }
        $paths = @($chosen | ForEach-Object { $_.Item.FullPath })
        $sumBytes = [int64]0
        foreach ($c in $chosen) { $sumBytes += [int64]$c.Item.SizeBytes }

        $preview = ($paths | Select-Object -First 8) -join "`n"
        if ($paths.Count -gt 8) { $preview += "`n... (+$($paths.Count - 8) klasör daha)" }
        $ans = [System.Windows.MessageBox]::Show("Seçilen $($paths.Count) klasör (Toplam ~$(Format-Size $sumBytes)) kalıcı olarak silinecek:`n`n$preview`n`nBu işlem geri alınamaz. Devam edilsin mi?", "Artık Klasör Temizliği Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $fnMap = & $packFuncs @("Get-ToolsDirStatsSafe", "Get-ProtectedLeftoverWhitelist", "ConvertTo-NormalizedAppToken", "Remove-LeftoverAppFolders")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $lftRemoveBtn -StatusLabel $lftStatusTxt -BusyText "Seçili artık klasörler siliniyor..." -RawOutput -Variables @{ FnMap = $fnMap; Paths = $paths } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Remove-LeftoverAppFolders -Paths $Paths)
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) {
                $lftStatusTxt.Text = "Silme hatası: $err"
                return
            }
            $freedTxt = Format-Size ([int64]$res.FreedBytes)
            $failCnt = @($res.FailedItems).Count
            $lftStatusTxt.Text = "$($res.DeletedCount) klasör silindi ($freedTxt kazanıldı)." + $(if ($failCnt -gt 0) { " $failCnt klasör atlandı/hatalı." } else { "" })
            Write-DebloatLog -Level "OK" -Message "Artık Avcısı: $($res.DeletedCount) klasör silindi ($freedTxt)."
            $state.LeftoverRows = @($state.LeftoverRows | Where-Object { -not $_.CheckBox.IsChecked })
            $lftListPanel.Children.Clear()
            foreach ($r in $state.LeftoverRows) { [void]$lftListPanel.Children.Add($r.Border) }
        }
    })

    # ==========================================================================
    # TAB 5: SYMLINK KLASÖR TAŞIYICI (FAZ 5 #2)
    # ==========================================================================
    $symHistFile = Join-Path $sync.LogDir "symlink-history.json"
    $refreshJunctions = {
        $symJuncList.Items.Clear()
        $state.Junctions = @(Get-DirectoryJunctions -HistoryFilePath $symHistFile)
        foreach ($j in $state.Junctions) {
            [void]$symJuncList.Items.Add("[$($j.Status)]  $($j.SourcePath)  ->  $($j.TargetPath)  ($($j.SizeText))")
        }
        if ($state.Junctions.Count -eq 0) {
            [void]$symJuncList.Items.Add("(Henüz kayıtlı Symlink/Junction taşıması yok)")
        }
    }

    $pickFolder = {
        param([string]$Desc)
        $fb = New-Object System.Windows.Forms.FolderBrowserDialog
        $fb.Description = $Desc
        $fb.ShowNewFolderButton = $true
        $res = $fb.ShowDialog()
        $p = if ($res -eq [System.Windows.Forms.DialogResult]::OK) { $fb.SelectedPath } else { "" }
        $fb.Dispose()
        return $p
    }

    $symSrcBrowse.Add_Click({ $p = & $pickFolder "Taşınacak kaynak klasörü seçin"; if ($p) { $symSrcBox.Text = $p } })
    $symDstBrowse.Add_Click({ $p = & $pickFolder "Hedef sürücü veya boş klasörü seçin (NTFS)"; if ($p) { $symDstBox.Text = $p } })
    $symRefreshBtn.Add_Click($refreshJunctions)

    $symValidateBtn.Add_Click({
        $src = $symSrcBox.Text.Trim(); $dst = $symDstBox.Text.Trim()
        $fnMap = & $packFuncs @("Get-ToolsDirStatsSafe", "Format-ToolsSizeText", "Test-SymlinkMovePlan")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $symValidateBtn -StatusLabel $symPlanInfoTxt -BusyText "Kaynak boyutu ve hedef NTFS boş alanı hesaplanıyor..." -RawOutput -Variables @{ FnMap = $fnMap; Src = $src; Dst = $dst } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Test-SymlinkMovePlan -SourcePath $Src -TargetPath $Dst)
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) { $symPlanInfoTxt.Text = "Doğrulama hatası: $err"; $symPlanInfoTxt.Foreground = $br["ErrFg"]; return }
            $symPlanInfoTxt.Text = $res.Reason
            $symPlanInfoTxt.Foreground = if ($res.Valid) { $br["OkFg"] } else { $br["ErrFg"] }
            if ($res.Valid) { $symDstBox.Text = $res.TargetPath }
        }
    })

    $symMoveBtn.Add_Click({
        $src = $symSrcBox.Text.Trim(); $dst = $symDstBox.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($src) -or [string]::IsNullOrWhiteSpace($dst)) {
            $symPlanInfoTxt.Text = "Önce kaynak ve hedef klasörü seçin."; $symPlanInfoTxt.Foreground = $br["WarnFg"]; return
        }
        $ans = [System.Windows.MessageBox]::Show("'$src' klasörü '$dst' konumuna kopyalanıp doğrulandıktan sonra kaynakta şeffaf Junction (mklink /J) bırakılacak.`n`nTaşınacak klasörü kullanan tüm programları kapattığınızdan emin olun. Devam edilsin mi?", "Symlink Klasör Taşıma Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $symMoveBtn.IsEnabled = $false; $symValidateBtn.IsEnabled = $false; $symReverseBtn.IsEnabled = $false
        $symLogBox.Text = "=== Symlink Taşıma Başlatıldı ===`r`n"
        $keepBak = [bool]$symKeepBakChk.IsChecked
        $fnMap = & $packFuncs @("Get-ToolsDirStatsSafe", "Format-ToolsSizeText", "Test-SymlinkMovePlan", "Invoke-SymlinkFolderMove")

        & $startStreamWorker -LogBox $symLogBox -Vars @{ FnMap = $fnMap; Src = $src; Dst = $dst; Hist = $symHistFile; KeepBak = $keepBak } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Invoke-SymlinkFolderMove -SourcePath $Src -TargetPath $Dst -HistoryFilePath $Hist -KeepBackup:$KeepBak -LogQueue $LogQueue)
        } -OnDone {
            param($res, $err)
            $symMoveBtn.IsEnabled = $true; $symValidateBtn.IsEnabled = $true; $symReverseBtn.IsEnabled = $true
            if ($err) {
                $symPlanInfoTxt.Text = "Taşıma hatası: $err"; $symPlanInfoTxt.Foreground = $br["ErrFg"]
            } elseif ($res) {
                $symPlanInfoTxt.Text = $res.Message
                $symPlanInfoTxt.Foreground = if ($res.Success) { $br["OkFg"] } else { $br["ErrFg"] }
                Write-DebloatLog -Level $(if ($res.Success) { "OK" } else { "ERROR" }) -Message "Symlink Taşıyıcı: $($res.Message)"
            }
            & $refreshJunctions
        }
    })

    $symReverseBtn.Add_Click({
        $idx = $symJuncList.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $state.Junctions.Count) { $symPlanInfoTxt.Text = "Önce listeden bir Junction kaydı seçin."; return }
        $j = $state.Junctions[$idx]
        $ans = [System.Windows.MessageBox]::Show("'$($j.SourcePath)' Junction bağlantısı çözülüp dosyalar '$($j.TargetPath)' konumundan geri taşınacak. Devam edilsin mi?", "Junction Geri Taşıma Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $symMoveBtn.IsEnabled = $false; $symReverseBtn.IsEnabled = $false
        $symLogBox.Text = "=== Junction Geri Taşıma Başlatıldı ===`r`n"
        $fnMap = & $packFuncs @("Get-ToolsDirStatsSafe", "Format-ToolsSizeText", "Restore-SymlinkFolderMove")

        & $startStreamWorker -LogBox $symLogBox -Vars @{ FnMap = $fnMap; JPath = $j.SourcePath; Hist = $symHistFile } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Restore-SymlinkFolderMove -JunctionPath $JPath -HistoryFilePath $Hist -LogQueue $LogQueue)
        } -OnDone {
            param($res, $err)
            $symMoveBtn.IsEnabled = $true; $symReverseBtn.IsEnabled = $true
            if ($err) {
                $symPlanInfoTxt.Text = "Geri taşıma hatası: $err"; $symPlanInfoTxt.Foreground = $br["ErrFg"]
            } elseif ($res) {
                $symPlanInfoTxt.Text = $res.Message
                $symPlanInfoTxt.Foreground = if ($res.Success) { $br["OkFg"] } else { $br["ErrFg"] }
                Write-DebloatLog -Level $(if ($res.Success) { "OK" } else { "ERROR" }) -Message "Symlink Geri Alma: $($res.Message)"
            }
            & $refreshJunctions
        }
    })

    # ==========================================================================
    # TAB 6: DOSYA KİLİDİ BULUCU & KIRICI (FAZ 5 #3)
    # ==========================================================================
    $lckBrowseFile.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog
        $ofd.Title = "Kilitli dosyayı seçin"
        if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $lckTargetBox.Text = $ofd.FileName }
        $ofd.Dispose()
    })
    $lckBrowseDir.Add_Click({ $p = & $pickFolder "Kilitli klasörü seçin"; if ($p) { $lckTargetBox.Text = $p } })

    $scanLocks = {
        $tp = $lckTargetBox.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($tp)) { $lckStatusTxt.Text = "Önce bir dosya veya klasör seçin."; return }
        $lckProcList.Items.Clear(); $state.LockProcs = @()
        $fnMap = & $packFuncs @("Initialize-FileLockNative", "Test-ProtectedSystemProcess", "Get-FileLockingProcesses")

        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $lckScanBtn -StatusLabel $lckStatusTxt -BusyText "Restart Manager (rstrtmgr.dll) ile kilitleyen süreçler taranıyor..." -RawOutput -Variables @{ FnMap = $fnMap; TargetPath = $tp } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $res = Get-FileLockingProcesses -TargetPath $TargetPath
            return ,$res
        } -OnCompleted {
            param($res, $err)
            $lckProcList.Items.Clear(); $state.LockProcs = @()
            if ($err -and (-not $res)) { $lckStatusTxt.Text = "Kilit tarama hatası: $err"; return }
            $state.LockProcs = @($res)
            foreach ($p in $state.LockProcs) {
                $tag = switch ($p.Protection) {
                    "Protected"   { "[KORUMALI SİSTEM]" }
                    "RestartOnly" { "[YALNIZCA YENİLE]" }
                    default       { "[SONLANDIRILABİLİR]" }
                }
                $exe = if ($p.ExecutablePath) { " — $($p.ExecutablePath)" } else { "" }
                [void]$lckProcList.Items.Add("$tag  $($p.ProcessName) (PID: $($p.Pid))  |  $($p.AppName)$exe")
            }
            if ($state.LockProcs.Count -eq 0) {
                [void]$lckProcList.Items.Add("Bu dosya/klasörü kilitleyen aktif bir süreç tespit edilmedi.")
                $lckStatusTxt.Text = "Kilit tespit edilmedi."
            } else {
                $lckStatusTxt.Text = "$($state.LockProcs.Count) kilitleyen süreç bulundu."
            }
        }
    }
    $lckScanBtn.Add_Click($scanLocks)

    $lckKillBtn.Add_Click({
        $idx = $lckProcList.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $state.LockProcs.Count) { $lckStatusTxt.Text = "Önce listeden bir süreç seçin."; return }
        $p = $state.LockProcs[$idx]
        if ($p.Protection -eq "Protected") {
            [System.Windows.MessageBox]::Show("'$($p.ProcessName)' (PID $($p.Pid)) kritik bir Windows sistem sürecidir ve güvenlik nedeniyle sonlandırılamaz.", "Korumalı Süreç", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Stop) | Out-Null
            return
        }
        $actMsg = if ($p.Protection -eq "RestartOnly") { "explorer.exe güvenli şekilde yeniden başlatılsın mı?" } else { "'$($p.ProcessName)' (PID $($p.Pid)) süreci zorla sonlandırılsın mı? Kaydedilmemiş veriler kaybolabilir." }
        $ans = [System.Windows.MessageBox]::Show($actMsg, "Dosya Kilidi Çözme Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $r = Stop-FileLockingProcess -ProcessId $p.Pid -ProcessName $p.ProcessName
        $lckStatusTxt.Text = $r.Message
        Write-DebloatLog -Level $(if ($r.Success) { "OK" } else { "WARN" }) -Message "Dosya Kilidi Çözücü: $($r.Message)"
        & $scanLocks
    })

    $lckRestExpBtn.Add_Click({
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $lckRestExpBtn -StatusLabel $lckStatusTxt -BusyText "explorer.exe yenileniyor..." -WorkScript {
            Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 600
            if (-not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) { Start-Process "explorer.exe" }
            return "explorer.exe yenilendi."
        } -OnCompleted {
            param($res, $err)
            $lckStatusTxt.Text = if ($err) { "Hata: $err" } else { "$res" }
        }
    })

    # ==========================================================================
    # TAB 7: WSL2 / DOCKER .VHDX SIKIŞTIRICI & .WSLCONFIG (FAZ 5 #4)
    # ==========================================================================
    $loadWslConfigUi = {
        $cfg = Get-WslConfigSettings
        $wslMemBox.Text  = $cfg.Memory
        $wslCpuBox.Text  = $cfg.Processors
        $wslSwapBox.Text = $cfg.Swap
        $wslReclaimCmb.SelectedIndex = 0
        if ($cfg.AutoMemoryReclaim) {
            for ($i = 0; $i -lt $wslReclaimCmb.Items.Count; $i++) {
                if ([string]$wslReclaimCmb.Items[$i].Content -ieq $cfg.AutoMemoryReclaim) { $wslReclaimCmb.SelectedIndex = $i; break }
            }
        }
    }

    $scanVhdx = {
        $wslVhdxList.Items.Clear(); $state.VhdxItems = @()
        $fnMap = & $packFuncs @("Format-ToolsSizeText", "Get-WslDockerVhdxFiles")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $wslScanBtn -BusyText "WSL2 & Docker .vhdx dosyaları taranıyor..." -RawOutput -Variables @{ FnMap = $fnMap; Extra = $state.ExtraVhdx } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $res = Get-WslDockerVhdxFiles -ExtraPaths $Extra
            return ,$res
        } -OnCompleted {
            param($res, $err)
            $wslVhdxList.Items.Clear(); $state.VhdxItems = @()
            if ($err -and (-not $res)) { $wslLogBox.AppendText("Tarama hatası: $err`r`n"); return }
            $state.VhdxItems = @($res)
            foreach ($v in $state.VhdxItems) {
                [void]$wslVhdxList.Items.Add("[$($v.SizeText)]  $($v.Label)  —  $($v.FullPath)")
            }
            if ($state.VhdxItems.Count -eq 0) {
                [void]$wslVhdxList.Items.Add("(WSL2 veya Docker .vhdx diski bulunamadı — 'Özel .vhdx Ekle' ile seçebilirsiniz)")
            }
        }
    }
    $wslScanBtn.Add_Click($scanVhdx)

    $wslBrowseBtn.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog
        $ofd.Filter = "Sanal Disk (*.vhdx)|*.vhdx"
        $ofd.Title = "WSL2 veya Docker .vhdx dosyası seçin"
        if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            if ($state.ExtraVhdx -notcontains $ofd.FileName) { $state.ExtraVhdx += $ofd.FileName }
            & $scanVhdx
        }
        $ofd.Dispose()
    })

    $wslCompactBtn.Add_Click({
        $idx = $wslVhdxList.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $state.VhdxItems.Count) {
            $wslLogBox.AppendText("Önce listeden sıkıştırılacak bir .vhdx seçin.`r`n"); return
        }
        $v = $state.VhdxItems[$idx]
        $ans = [System.Windows.MessageBox]::Show("'$($v.FullPath)' ($($v.SizeText)) diski sıkıştırılacak.`n`nÖnce 'wsl --shutdown' çalıştırılıp tüm WSL oturumları kapatılacak, ardından 'diskpart compact vdisk' uygulanacaktır. Devam edilsin mi?", "VHDX Sıkıştırma Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $wslCompactBtn.IsEnabled = $false; $wslScanBtn.IsEnabled = $false
        $wslLogBox.Text = "=== VHDX Sıkıştırma Başlatıldı ===`r`n"
        $stopDock = [bool]$wslStopDockChk.IsChecked
        $fnMap = & $packFuncs @("Format-ToolsSizeText", "Invoke-VhdxCompact")

        & $startStreamWorker -LogBox $wslLogBox -Vars @{ FnMap = $fnMap; VPath = $v.FullPath; StopDock = $stopDock } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Invoke-VhdxCompact -VhdxPath $VPath -StopDocker:$StopDock -LogQueue $LogQueue)
        } -OnDone {
            param($res, $err)
            $wslCompactBtn.IsEnabled = $true; $wslScanBtn.IsEnabled = $true
            if ($err) {
                $wslLogBox.AppendText("HATA: $err`r`n")
            } elseif ($res) {
                Write-DebloatLog -Level $(if ($res.Success) { "OK" } else { "WARN" }) -Message "WSL2 VHDX Sıkıştırıcı: $($res.Message)"
            }
            & $scanVhdx
        }
    })

    $wslSaveCfgBtn.Add_Click({
        try {
            $reclaim = if ($wslReclaimCmb.SelectedItem) { [string]$wslReclaimCmb.SelectedItem.Content } else { "" }
            $r = Set-WslConfigSettings -Memory $wslMemBox.Text -Processors $wslCpuBox.Text -Swap $wslSwapBox.Text -AutoMemoryReclaim $reclaim
            $wslLogBox.AppendText("✓ $($r.Message)`r`n")
            $wslLogBox.ScrollToEnd()
            Write-DebloatLog -Level "OK" -Message $r.Message
        } catch {
            $wslLogBox.AppendText("HATA (.wslconfig): $($_.Exception.Message)`r`n")
        }
    })

    $wslOpenCfgBtn.Add_Click({
        $cfgPath = Join-Path $env:USERPROFILE ".wslconfig"
        if (-not (Test-Path -LiteralPath $cfgPath)) {
            $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
            [System.IO.File]::WriteAllText($cfgPath, "[wsl2]`r`n", $utf8NoBom)
        }
        Start-Process "notepad.exe" -ArgumentList "`"$cfgPath`""
    })

    # ==========================================================================
    # TAB 8: PANO, THUMBCACHE & ICONCACHE MERKEZİ (FAZ 5 #5)
    # ==========================================================================
    $refreshShellCache = {
        $st = Get-ExplorerCacheStatus
        $hasClip = $false
        try { $hasClip = ([System.Windows.Clipboard]::ContainsText() -or [System.Windows.Clipboard]::ContainsImage() -or [System.Windows.Clipboard]::ContainsFileDropList()) } catch {}
        $clipTxt = if ($hasClip) { "Dolu" } else { "Boş" }
        $histTxt = if ($st.ClipboardHistoryOn) { "Geçmiş Açık" } else { "Geçmiş Kapalı" }
        $shcClipStat.Text  = "Pano: $clipTxt | $histTxt"
        $shcThumbStat.Text = "$($st.ThumbCount) dosya — $($st.ThumbSizeText)"
        $shcIconStat.Text  = "$($st.IconCount) dosya — $($st.IconSizeText)"
    }
    $shcRefreshBtn.Add_Click($refreshShellCache)

    $shcClearBtn.Add_Click({
        $doClip  = [bool]$shcClipChk.IsChecked
        $doThumb = [bool]$shcThumbChk.IsChecked
        $doIcon  = [bool]$shcIconChk.IsChecked
        $doRest  = [bool]$shcRestExpChk.IsChecked
        if (-not ($doClip -or $doThumb -or $doIcon)) {
            $shcStatusTxt.Text = "Sıfırlamak için en az bir kutucuğu işaretleyin."; return
        }
        $ans = [System.Windows.MessageBox]::Show("Seçili önbellekler sıfırlanacak." + $(if ($doRest) { "`nİşlem sırasında Dosya Gezgini (explorer.exe) kısa süreliğine yeniden başlatılacaktır." } else { "" }) + "`nDevam edilsin mi?", "Önbellek Sıfırlama Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        if ($doClip) {
            try { [System.Windows.Clipboard]::Clear() } catch {}
        }

        $fnMap = & $packFuncs @("Format-ToolsSizeText", "Clear-ExplorerCaches")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $shcClearBtn -StatusLabel $shcStatusTxt -BusyText "Seçili pano/simge/önizleme önbellekleri sıfırlanıyor..." -RawOutput -Variables @{ FnMap = $fnMap; DoClip = $doClip; DoThumb = $doThumb; DoIcon = $doIcon; DoRest = $doRest } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Clear-ExplorerCaches -ClearIconCache $DoIcon -ClearThumbCache $DoThumb -ClearClipboard $DoClip -RestartExplorer $DoRest)
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) {
                $shcStatusTxt.Text = "Sıfırlama hatası: $err"
                return
            }
            $lkCnt = @($res.LockedFiles).Count
            $msg = "Tamamlandı — Thumbcache: $($res.ThumbDeleted), Iconcache: $($res.IconDeleted) dosya silindi ($($res.FreedText))."
            if ($res.ClipboardCleared) { $msg += " Pano temizlendi." }
            if ($lkCnt -gt 0) { $msg += " ($lkCnt dosya kilitliydi — Explorer yeniden başlatma kutucuğunu işaretleyip tekrar deneyin.)" }
            $shcStatusTxt.Text = $msg
            Write-DebloatLog -Level "OK" -Message "Önbellek Merkezi: $msg"
            & $refreshShellCache
        }
    })

    $dlg.Add_Closing({
        foreach ($w in @($streamWorkers)) {
            try { if ($w.Timer) { $w.Timer.Stop() } } catch {}
            if (-not $w.Finished) {
                $w.Finished = $true
                try { if ($w.PS) { $w.PS.BeginStop($null, $null) | Out-Null; $w.PS.Dispose() } } catch {}
                try { if ($w.RS) { $w.RS.Close(); $w.RS.Dispose() } } catch {}
            }
        }
    })

    $dlg.Add_ContentRendered({
        & $scanTargets
        & $refreshPf
        & $refreshJunctions
        & $loadWslConfigUi
        & $refreshShellCache
    })
    $rescanBtn.Add_Click({ & $scanTargets })
    $closeBtn.Add_Click({ $dlg.Close() })

    [void]$dlg.ShowDialog()
}
