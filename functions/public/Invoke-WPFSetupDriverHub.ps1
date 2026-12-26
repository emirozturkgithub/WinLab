function Invoke-WPFSetupDriverHub {
    $pal = $sync.ThemePal
    if (-not $pal) {
        $pal = @{ WinBg = "#1C1C1C"; SideBg = "#141414"; Border = "#2A2A2A"; RowBg = "#242424"; RowHover = "#2B2B2B"; RowBd = "#323232"; Text = "#F3F3F3"; Sub = "#9A9A9A"; LogFg = "#CFCFCF" }
    }
    $isLight = ($sync.CurrentTheme -eq "Light")
    $isAmoled = ($sync.CurrentTheme -eq "AMOLED")
    $accent = if ($sync.AccentHex) { $sync.AccentHex } else { "#38BDF8" }

    # Tema uyumlu dinamik renk paleti (Dark / AMOLED / Light / Accent)
    $t = @{
        WinBg       = $pal.WinBg
        SurfaceBg   = $pal.SideBg
        CardBg      = $pal.RowBg
        CardBd      = $pal.RowBd
        Border      = $pal.Border
        Text        = $pal.Text
        Sub         = $pal.Sub
        LogFg       = $pal.LogFg
        InputBg     = if ($isLight) { "#FFFFFF" } elseif ($isAmoled) { "#050505" } else { "#101010" }
        InputBd     = if ($isLight) { "#CBD5E1" } else { "#353535" }
        TabBg       = if ($isLight) { "#E2E8F0" } elseif ($isAmoled) { "#0C0C0C" } else { "#1D1D1D" }
        TabActiveBg = if ($isLight) { "#FFFFFF" } else { $pal.SideBg }
        BtnBg       = if ($isLight) { "#E5E7EB" } elseif ($isAmoled) { "#141414" } else { "#272727" }
        BtnHover    = if ($isLight) { "#D1D5DB" } else { "#343434" }
        BtnBd       = if ($isLight) { "#CBD5E1" } else { "#3A3A3A" }
        ComboPopBg  = if ($isLight) { "#FFFFFF" } elseif ($isAmoled) { "#0A0A0A" } else { "#1C1C1C" }
        ComboHover  = if ($isLight) { "#DBEAFE" } else { "#2C3540" }
        Accent      = if ($isLight) { "#0284C7" } else { $accent }
        AccentHover = if ($isLight) { "#0369A1" } else { "#7DD3FC" }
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

    $xamlStr = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Kurulum &amp; Sürücü Merkezi"
        Height="760" Width="1060" MinHeight="640" MinWidth="900"
        WindowStartupLocation="CenterOwner" Background="$($t.WinBg)" Foreground="$($t.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Window.Resources>
        <Style x:Key="SdPrimaryBtn" TargetType="Button">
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

        <Style x:Key="SdSecBtn" TargetType="Button">
            <Setter Property="Background" Value="$($t.BtnBg)"/>
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="BorderBrush" Value="$($t.BtnBd)"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Padding" Value="11,6"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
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

        <Style x:Key="SdDangerBtn" TargetType="Button" BasedOn="{StaticResource SdSecBtn}">
            <Setter Property="Background" Value="$($t.ErrBg)"/>
            <Setter Property="Foreground" Value="$($t.ErrFg)"/>
            <Setter Property="BorderBrush" Value="$($t.ErrBd)"/>
        </Style>

        <Style TargetType="TextBox">
            <Setter Property="Background" Value="$($t.InputBg)"/>
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="BorderBrush" Value="$($t.InputBd)"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="CaretBrush" Value="$($t.Accent)"/>
            <Setter Property="Padding" Value="8,6"/>
            <Setter Property="FontSize" Value="12"/>
        </Style>

        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="$($t.Text)"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>

        <Style TargetType="RadioButton">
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
        </Style>

        <Style TargetType="TabItem">
            <Setter Property="Foreground" Value="$($t.Sub)"/>
            <Setter Property="Background" Value="$($t.TabBg)"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="Medium"/>
            <Setter Property="Padding" Value="13,8"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="$($t.Border)" BorderThickness="1,1,1,0"
                                CornerRadius="6,6,0,0" Padding="{TemplateBinding Padding}" Margin="0,0,4,0">
                            <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="$($t.TabActiveBg)"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="$($t.Accent)"/>
                                <Setter Property="Foreground" Value="$($t.Text)"/>
                                <Setter Property="FontWeight" Value="SemiBold"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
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
            <RowDefinition Height="148"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- HEADER -->
        <DockPanel Grid.Row="0" Margin="0,0,0,12" LastChildFill="False">
            <StackPanel DockPanel.Dock="Left">
                <TextBlock Text="Kurulum &amp; Sürücü Merkezi" FontSize="19" FontWeight="SemiBold" Foreground="$($t.Accent)"/>
                <TextBlock Text="Winget uygulama kurulum/güncelleme, sürücü yedekleme/geri yükleme, VC++/DLL denetleyici, WU sürücü kilidi ve bağımsız autounattend.xml"
                           FontSize="11.5" Foreground="$($t.Sub)" Margin="0,2,0,0"/>
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                <Border Name="SdWingetBadge" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="5" Padding="9,4">
                    <TextBlock Name="SdWingetBadgeTxt" Text="Winget: Kontrol ediliyor..." FontSize="11" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                </Border>
            </StackPanel>
        </DockPanel>

        <!-- 5 TABS -->
        <TabControl Name="SdTabControl" Grid.Row="1" Padding="14">

            <!-- TAB 1: WINGET UYGULAMA MERKEZİ -->
            <TabItem Header="1. Winget Uygulama">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                    <!-- Winget Yok Uyarı Bandı -->
                    <Border Name="WingetMissingBanner" Grid.Row="0" Visibility="Collapsed" Background="$($t.WarnBg)" BorderBrush="$($t.WarnBd)"
                            BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                        <DockPanel LastChildFill="False">
                            <TextBlock DockPanel.Dock="Left" Text="⚠ Winget (App Installer) sistemde bulunamadı. Uygulama kurulumu ve güncelleme için Microsoft Store üzerinden App Installer kurun."
                                       Foreground="$($t.WarnFg)" FontSize="12" TextWrapping="Wrap" VerticalAlignment="Center" MaxWidth="620"/>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <Button Name="BtnOpenWingetStore" Content="Microsoft Store'da Aç" Style="{StaticResource SdSecBtn}" Margin="0,0,6,0"/>
                                <Button Name="BtnRecheckWinget" Content="Tekrar Kontrol Et" Style="{StaticResource SdSecBtn}"/>
                            </StackPanel>
                        </DockPanel>
                    </Border>

                    <!-- Alt Görünüm Seçici (Katalog | Güncellenebilirler) -->
                    <DockPanel Grid.Row="1" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <Button Name="BtnViewCatalog" Content="Uygulama Kataloğu (31)" Style="{StaticResource SdSecBtn}" Margin="0,0,6,0"/>
                            <Button Name="BtnViewUpgrades" Content="Güncellenebilirler (winget upgrade)" Style="{StaticResource SdSecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="TxtWingetSelCount" DockPanel.Dock="Right" Text="0 uygulama seçili" FontSize="12" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                    </DockPanel>

                    <!-- GÖRÜNÜM A: KATALOG -->
                    <Grid Name="PanelWingetCatalog" Grid.Row="2">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>
                        <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                            <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                                <TextBox Name="TxtAppSearch" Width="230" Margin="0,0,8,0" ToolTip="Uygulama adı, ID veya açıklamaya göre filtrele"/>
                                <ComboBox Name="CmbAppCategory" Width="175" Margin="0,0,8,0"/>
                                <Button Name="BtnAppSelectVis" Content="Görünenleri Seç" Style="{StaticResource SdSecBtn}" Margin="0,0,6,0"/>
                                <Button Name="BtnAppClearSel" Content="Temizle" Style="{StaticResource SdSecBtn}"/>
                            </StackPanel>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                                <CheckBox Name="ChkWingetSilent" Content="Sessiz (--silent)" IsChecked="False" VerticalAlignment="Center" Margin="0,0,10,0"/>
                                <Button Name="BtnInstallApps" Content="Seçilenleri Kur" Style="{StaticResource SdPrimaryBtn}"/>
                            </StackPanel>
                        </DockPanel>

                        <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                            <StackPanel Name="PanelAppList"/>
                        </ScrollViewer>

                        <TextBlock Grid.Row="2" Text="Komut: winget install --id &lt;ID&gt; --exact --accept-source-agreements --accept-package-agreements"
                                   FontSize="10.5" Foreground="$($t.Sub)" Margin="2,6,0,0"/>
                    </Grid>

                    <!-- GÖRÜNÜM B: GÜNCELLENEBİLİRLER -->
                    <Grid Name="PanelWingetUpgrades" Grid.Row="2" Visibility="Collapsed">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                        </Grid.RowDefinitions>
                        <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                            <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                                <Button Name="BtnScanUpgrades" Content="Güncellenebilirleri Tara" Style="{StaticResource SdPrimaryBtn}" Margin="0,0,8,0"/>
                                <Button Name="BtnUpgSelectAll" Content="Tümünü Seç" Style="{StaticResource SdSecBtn}" Margin="0,0,6,0"/>
                                <Button Name="BtnUpgClearSel" Content="Temizle" Style="{StaticResource SdSecBtn}"/>
                            </StackPanel>
                            <Button Name="BtnRunUpgrades" DockPanel.Dock="Right" Content="Seçilenleri Güncelle" Style="{StaticResource SdPrimaryBtn}" IsEnabled="False"/>
                        </DockPanel>
                        <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                            <StackPanel>
                                <TextBlock Name="TxtUpgradeHint" Text="Güncel olmayan programları listelemek için 'Güncellenebilirleri Tara' butonuna tıklayın."
                                           Foreground="$($t.Sub)" FontSize="12" Margin="4,12,4,0" TextWrapping="Wrap"/>
                                <StackPanel Name="PanelUpgradeList"/>
                            </StackPanel>
                        </ScrollViewer>
                    </Grid>
                </Grid>
            </TabItem>

            <!-- TAB 2: SÜRÜCÜ YEDEKLEME & GERİ YÜKLEME -->
            <TabItem Header="2. Sürücü Yedek &amp; Geri Yükle">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <!-- KART 1: YEDEKLEME -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,12">
                            <StackPanel>
                                <TextBlock Text="3. Parti Sürücüleri Yedekle (Export-WindowsDriver)" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Text)"/>
                                <TextBlock Text="Mevcut sistemdeki tüm 3. parti sürücü paketlerini (.inf/.sys/.cat) seçtiğiniz klasöre dışa aktarır. Format sonrası sürücü aramadan tek tıkla geri yükleyebilirsiniz."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,3,0,10"/>

                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBox Name="TxtDrvBackupDir" Grid.Column="0"/>
                                    <Button Name="BtnBrowseDrvBackup" Grid.Column="2" Content="Klasör Seç..." Style="{StaticResource SdSecBtn}"/>
                                </Grid>

                                <DockPanel LastChildFill="False" Margin="0,2,0,8">
                                    <CheckBox Name="ChkDrvZip" DockPanel.Dock="Left" Content="Yedekleme bitince isteğe bağlı .ZIP arşivi de oluştur" IsChecked="False" VerticalAlignment="Center"/>
                                    <Button Name="BtnBackupDrivers" DockPanel.Dock="Right" Content="Sürücüleri Yedekle" Style="{StaticResource SdPrimaryBtn}"/>
                                </DockPanel>

                                <Border Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="5" Padding="10,7">
                                    <TextBlock Name="TxtDriverBackupSummary" Text="Henüz yedek alınmadı. Hedef klasörü seçip 'Sürücüleri Yedekle'ye tıklayın." FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap"/>
                                </Border>
                            </StackPanel>
                        </Border>

                        <!-- KART 2: GERİ YÜKLEME -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14">
                            <StackPanel>
                                <TextBlock Text="Yedekten Sürücü Geri Yükle (pnputil /add-driver)" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Text)"/>
                                <TextBlock Text="Daha önce yedeklediğiniz sürücü klasörünü seçin; tüm alt klasörlerdeki .inf paketleri pnputil ile sürücü deposuna eklenip kurulur."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,3,0,10"/>

                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBox Name="TxtDrvRestoreDir" Grid.Column="0"/>
                                    <Button Name="BtnBrowseDrvRestore" Grid.Column="2" Content="Klasör Seç..." Style="{StaticResource SdSecBtn}"/>
                                </Grid>

                                <DockPanel LastChildFill="False">
                                    <TextBlock Name="TxtDriverRestoreInfo" DockPanel.Dock="Left" Text="Geri yüklenecek sürücü klasörünü seçin (.inf taraması otomatik yapılır)."
                                               FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center" TextWrapping="Wrap" MaxWidth="640"/>
                                    <Button Name="BtnRestoreDrivers" DockPanel.Dock="Right" Content="Sürücüleri Geri Yükle" Style="{StaticResource SdPrimaryBtn}"/>
                                </DockPanel>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 3: EKSİK DLL / VC++ / .NET / DIRECTX DENETLEYİCİSİ -->
            <TabItem Header="3. Runtime &amp; DLL Denetleyici">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal" VerticalAlignment="Center">
                            <Button Name="BtnScanRuntime" Content="Sistemi Tara" Style="{StaticResource SdSecBtn}" Margin="0,0,6,0"/>
                            <Button Name="BtnSelectMissingRt" Content="Yalnızca Eksikleri Seç" Style="{StaticResource SdSecBtn}" Margin="0,0,6,0"/>
                            <Button Name="BtnClearRtSel" Content="Temizle" Style="{StaticResource SdSecBtn}" Margin="0,0,10,0"/>
                            <TextBlock Name="TxtRuntimeSummary" Text="Bileşenler taranıyor..." FontSize="12" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                        </StackPanel>
                        <Button Name="BtnInstallRuntime" DockPanel.Dock="Right" Content="Seçilenleri Kur" Style="{StaticResource SdPrimaryBtn}" IsEnabled="False"/>
                    </DockPanel>

                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <StackPanel Name="PanelRuntimeList"/>
                    </ScrollViewer>
                </Grid>
            </TabItem>

            <!-- TAB 4: WINDOWS UPDATE SÜRÜCÜ KİLİDİ & ERTELEME -->
            <TabItem Header="4. WU Sürücü &amp; Erteleme">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,12">
                            <TextBlock Text="ℹ Bu sekmedeki ayarlar yalnızca işaretlediğiniz kutucukların Registry politikalarına dokunur; mevcut 'Win Update' yöneticisindeki servis ve duraklatma ayarlarınızla çakışmaz."
                                       Foreground="$($t.InfoFg)" FontSize="11.5" TextWrapping="Wrap"/>
                        </Border>

                        <!-- 1. WU Sürücü Kilidi -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="7" Padding="12" Margin="0,0,0,8">
                            <DockPanel LastChildFill="False">
                                <StackPanel DockPanel.Dock="Left" MaxWidth="720">
                                    <CheckBox Name="ChkWuExcludeDrv" Content="Windows Update'in sürücüleri ezmesini engelle (ExcludeWUDriversInQualityUpdate = 1)" IsChecked="False" FontWeight="SemiBold"/>
                                    <TextBlock Text="Windows Update kalite güncellemelerinde GPU/Ses/Ağ sürücülerinizi eski veya uyumsuz sürümlerle değiştirmez. Geri Al yapıldığında politika değeri silinir."
                                               FontSize="11.5" Foreground="$($t.Sub)" Margin="22,3,0,0" TextWrapping="Wrap"/>
                                </StackPanel>
                                <Border Name="BadgeWuDrvLock" DockPanel.Dock="Right" CornerRadius="4" Padding="8,3" BorderThickness="1" VerticalAlignment="Center">
                                    <TextBlock Name="TxtWuDrvLock" Text="Okunuyor..." FontSize="11" FontWeight="SemiBold"/>
                                </Border>
                            </DockPanel>
                        </Border>

                        <!-- 2. Donanım Takınca WU Sürücü Araması -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="7" Padding="12" Margin="0,0,0,8">
                            <DockPanel LastChildFill="False">
                                <StackPanel DockPanel.Dock="Left" MaxWidth="720">
                                    <CheckBox Name="ChkWuDrvSearchOff" Content="Yeni donanım takıldığında Windows Update'ten otomatik sürücü aramasını kapat (SearchOrderConfig = 0)" IsChecked="False" FontWeight="SemiBold"/>
                                    <TextBlock Text="DDU ile ekran kartı sürücüsü silip yeniden kurarken Windows'un arkadan eski sürücü indirmesini engeller. Geri Al ile varsayılan (1) değerine döner."
                                               FontSize="11.5" Foreground="$($t.Sub)" Margin="22,3,0,0" TextWrapping="Wrap"/>
                                </StackPanel>
                                <Border Name="BadgeWuDrvSearch" DockPanel.Dock="Right" CornerRadius="4" Padding="8,3" BorderThickness="1" VerticalAlignment="Center">
                                    <TextBlock Name="TxtWuDrvSearch" Text="Okunuyor..." FontSize="11" FontWeight="SemiBold"/>
                                </Border>
                            </DockPanel>
                        </Border>

                        <!-- 3. Özellik Güncellemesi Erteleme -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="7" Padding="12" Margin="0,0,0,8">
                            <DockPanel LastChildFill="False">
                                <StackPanel DockPanel.Dock="Left">
                                    <StackPanel Orientation="Horizontal">
                                        <CheckBox Name="ChkWuFeatDefer" Content="Özellik Güncellemesi (24H2/25H2 vb.) Erteleme Süresi:" IsChecked="False" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                        <ComboBox Name="CmbWuFeatDays" Width="130" Margin="10,0,0,0"/>
                                    </StackPanel>
                                    <TextBlock Text="Büyük yıllık Windows sürüm yükseltmelerini belirlediğiniz gün kadar erteler (0 gün = erteleme kapalı / politika temizlenir)."
                                               FontSize="11.5" Foreground="$($t.Sub)" Margin="22,4,0,0" TextWrapping="Wrap"/>
                                </StackPanel>
                                <Border Name="BadgeWuFeatDefer" DockPanel.Dock="Right" CornerRadius="4" Padding="8,3" BorderThickness="1" VerticalAlignment="Center">
                                    <TextBlock Name="TxtWuFeatDefer" Text="Okunuyor..." FontSize="11" FontWeight="SemiBold"/>
                                </Border>
                            </DockPanel>
                        </Border>

                        <!-- 4. Kalite Güncellemesi Erteleme -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="7" Padding="12" Margin="0,0,0,12">
                            <DockPanel LastChildFill="False">
                                <StackPanel DockPanel.Dock="Left">
                                    <StackPanel Orientation="Horizontal">
                                        <CheckBox Name="ChkWuQualDefer" Content="Kalite / Güvenlik Güncellemesi Erteleme Süresi:" IsChecked="False" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                        <ComboBox Name="CmbWuQualDays" Width="130" Margin="10,0,0,0"/>
                                    </StackPanel>
                                    <TextBlock Text="Aylık Patch Tuesday kalite yamalarını belirlediğiniz gün kadar erteler; hatalı yamalardan korunmak için 15 veya 30 gün seçilebilir."
                                               FontSize="11.5" Foreground="$($t.Sub)" Margin="22,4,0,0" TextWrapping="Wrap"/>
                                </StackPanel>
                                <Border Name="BadgeWuQualDefer" DockPanel.Dock="Right" CornerRadius="4" Padding="8,3" BorderThickness="1" VerticalAlignment="Center">
                                    <TextBlock Name="TxtWuQualDefer" Text="Okunuyor..." FontSize="11" FontWeight="SemiBold"/>
                                </Border>
                            </DockPanel>
                        </Border>

                        <DockPanel LastChildFill="False">
                            <Button Name="BtnWuRefresh" DockPanel.Dock="Left" Content="Durumu Yenile" Style="{StaticResource SdSecBtn}"/>
                            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                <Button Name="BtnWuUndo" Content="Seçilenleri Varsayılana Geri Al" Style="{StaticResource SdSecBtn}" Margin="0,0,8,0"/>
                                <Button Name="BtnWuApply" Content="Seçilenleri Uygula" Style="{StaticResource SdPrimaryBtn}"/>
                            </StackPanel>
                        </DockPanel>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 5: BAĞIMSIZ AUTOUNATTEND.XML DIŞA AKTARICI -->
            <TabItem Header="5. autounattend.xml">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <!-- Canlı BitLocker Uyarı Bandı (Mevcut PC'de şifreli disk varsa görünür) -->
                        <Border Name="AutoBitLockerAlert" Visibility="Collapsed" Background="$($t.ErrBg)" BorderBrush="$($t.ErrBd)"
                                BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                            <TextBlock Name="TxtAutoBitLockerAlert" Text="" Foreground="$($t.ErrFg)" FontSize="11.5" FontWeight="SemiBold" TextWrapping="Wrap"/>
                        </Border>

                        <!-- OOBE & KURULUM SEÇENEKLERİ -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Bağımsız autounattend.xml Yapılandırması (ISO Stüdyosu Motoru)" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,8"/>

                                <!-- Dil / Klavye / Saat Dilimi -->
                                <CheckBox Name="ChkAutoAskLocale" Content="Klavye ve bölgeyi kurulum sırasında bana sor" IsChecked="False" Margin="0,0,0,6"/>
                                <Grid Name="PanelAutoLocale" Margin="22,0,0,10">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="150"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="190"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="120"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="110"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0">
                                        <TextBlock Text="Klavye Düzeni" FontSize="11" Foreground="$($t.Sub)" Margin="0,0,0,3"/>
                                        <ComboBox Name="CmbAutoKeyboard"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="2">
                                        <TextBlock Text="Saat Dilimi" FontSize="11" Foreground="$($t.Sub)" Margin="0,0,0,3"/>
                                        <ComboBox Name="CmbAutoTimeZone"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="4">
                                        <TextBlock Text="Kurulum Dili" FontSize="11" Foreground="$($t.Sub)" Margin="0,0,0,3"/>
                                        <ComboBox Name="CmbAutoLang"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="6">
                                        <TextBlock Text="Mimari" FontSize="11" Foreground="$($t.Sub)" Margin="0,0,0,3"/>
                                        <ComboBox Name="CmbAutoArch"/>
                                    </StackPanel>
                                </Grid>

                                <!-- Kullanıcı Adı / Bilgisayar Adı -->
                                <CheckBox Name="ChkAutoAskUser" Content="Kullanıcı adını kurulum sırasında kendim gireyim (Yerel Hesap / BypassNRO)" IsChecked="False" Margin="0,0,0,6"/>
                                <Grid Name="PanelAutoUser" Margin="22,0,0,10">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="220"/>
                                        <ColumnDefinition Width="10"/>
                                        <ColumnDefinition Width="220"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0">
                                        <TextBlock Text="Yerel Kullanıcı Adı" FontSize="11" Foreground="$($t.Sub)" Margin="0,0,0,3"/>
                                        <TextBox Name="TxtAutoLocalUser" Text="Kullanici"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="2">
                                        <TextBlock Text="Bilgisayar Adı" FontSize="11" Foreground="$($t.Sub)" Margin="0,0,0,3"/>
                                        <TextBox Name="TxtAutoComputerName" Text="WINLAB-PC"/>
                                    </StackPanel>
                                </Grid>

                                <!-- Ek OOBE & Donanım Kutucukları -->
                                <CheckBox Name="ChkAutoSkipMsa" Content="Microsoft hesabı zorunluluğu ve gizlilik/reklam ekranlarını atla (BypassNRO + ProtectYourPC=3)" IsChecked="False" Margin="0,0,0,6"/>
                                <CheckBox Name="ChkAutoBypassHw" Content="TPM 2.0 / Secure Boot / 4 GB RAM / CPU engelini kaldır (LabConfig Bypass)" IsChecked="False" Margin="0,0,0,6"/>
                                <CheckBox Name="ChkAutoDisableBitLocker" Content="Otomatik BitLocker / Cihaz Şifrelemeyi Kapat (PreventDeviceEncryption = 1)" IsChecked="False" Margin="0,0,0,6"/>

                                <!-- BitLocker Önemli Uyarı -->
                                <Border Background="$($t.WarnBg)" BorderBrush="$($t.WarnBd)" BorderThickness="1" CornerRadius="5" Padding="9,6" Margin="22,0,0,0">
                                    <TextBlock Text="⚠ Önemli BitLocker Uyarısı: Bu ayar yalnızca yeni kurulumda otomatik şifrelemeyi engeller; D: gibi diğer disk/bölümlerdeki mevcut BitLocker kilidini çözmez. Format öncesi diğer bölümlerin 48 haneli kurtarma anahtarını yedekleyin veya şifresini kapatın."
                                               Foreground="$($t.WarnFg)" FontSize="11" TextWrapping="Wrap"/>
                                </Border>
                            </StackPanel>
                        </Border>

                        <!-- HEDEF USB / KLASÖR & DIŞA AKTARIM -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="13">
                            <StackPanel>
                                <TextBlock Text="Hedef Konum (Doğrudan USB Kök Dizini veya Özel Klasör)" FontSize="13.5" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,8"/>

                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="175"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <RadioButton Name="RadAutoUsb" Grid.Column="0" Content="Takılı USB Kök Dizini:" IsChecked="True" VerticalAlignment="Center"/>
                                    <ComboBox Name="CmbAutoUsbDrives" Grid.Column="1"/>
                                    <Button Name="BtnRefreshUsb" Grid.Column="3" Content="USB Yenile" Style="{StaticResource SdSecBtn}"/>
                                </Grid>

                                <Grid Margin="0,0,0,12">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="175"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <RadioButton Name="RadAutoFolder" Grid.Column="0" Content="Özel Klasör:" IsChecked="False" VerticalAlignment="Center"/>
                                    <TextBox Name="TxtAutoOutDir" Grid.Column="1"/>
                                    <Button Name="BtnBrowseAutoOut" Grid.Column="3" Content="Klasör Seç..." Style="{StaticResource SdSecBtn}"/>
                                </Grid>

                                <DockPanel LastChildFill="False">
                                    <TextBlock DockPanel.Dock="Left" Text="Oluşturulan autounattend.xml dosyasını Windows kurulum USB'sinin kök dizinine (ör. E:\autounattend.xml) koymanız yeterlidir."
                                               FontSize="11" Foreground="$($t.Sub)" VerticalAlignment="Center" TextWrapping="Wrap" MaxWidth="590"/>
                                    <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                        <Button Name="BtnAutoPreview" Content="Önizle" Style="{StaticResource SdSecBtn}" Margin="0,0,8,0"/>
                                        <Button Name="BtnAutoExport" Content="autounattend.xml Oluştur" Style="{StaticResource SdPrimaryBtn}"/>
                                    </StackPanel>
                                </DockPanel>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>
        </TabControl>

        <!-- SHARED LIVE PROGRESS & LOG PANEL -->
        <Border Grid.Row="2" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="8" Padding="10" Margin="0,10,0,0">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>
                <DockPanel Grid.Row="0" Margin="0,0,0,5" LastChildFill="False">
                    <TextBlock Name="SdStepTxt" DockPanel.Dock="Left" Text="Hazır" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Text)"/>
                    <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                        <TextBlock Name="SdPctTxt" Text="" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Accent)" Margin="0,0,10,0" VerticalAlignment="Center"/>
                        <Button Name="BtnSdClearLog" Content="Günlüğü Temizle" Style="{StaticResource SdSecBtn}" Padding="8,2" FontSize="11"/>
                    </StackPanel>
                </DockPanel>
                <ProgressBar Name="SdProgressBar" Grid.Row="1" Height="4" Minimum="0" Maximum="100" Value="0"
                             Background="$($t.CardBg)" Foreground="$($t.Accent)" BorderThickness="0" Margin="0,0,0,6"/>
                <TextBox Name="SdLogBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                         Background="$($t.InputBg)" Foreground="$($t.LogFg)" BorderBrush="$($t.Border)" BorderThickness="1"
                         Padding="8,5" FontFamily="Cascadia Mono, Consolas" FontSize="11"/>
            </Grid>
        </Border>

        <!-- FOOTER -->
        <DockPanel Grid.Row="3" Margin="0,10,0,0" LastChildFill="False">
            <TextBlock Name="SdStatusTxt" DockPanel.Dock="Left" Text="Kurulum &amp; Sürücü Merkezi hazır." FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button Name="BtnSdCancel" Content="İptal Et" Style="{StaticResource SdDangerBtn}" Margin="0,0,8,0" Visibility="Collapsed"/>
                <Button Name="BtnSdClose" Content="Kapat" Style="{StaticResource SdSecBtn}"/>
            </StackPanel>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$doc = $xamlStr
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $doc))
    $dlg.Owner = $sync.Window

    $bConv = New-Object System.Windows.Media.BrushConverter
    $br = @{}
    foreach ($k in $t.Keys) {
        $b = $bConv.ConvertFromString($t[$k])
        if ($b.CanFreeze) { $b.Freeze() }
        $br[$k] = $b
    }

    # --- UI Kontrolleri ---
    $wingetBadge      = $dlg.FindName("SdWingetBadge")
    $wingetBadgeTxt   = $dlg.FindName("SdWingetBadgeTxt")
    $wingetMissingBnr = $dlg.FindName("WingetMissingBanner")
    $btnOpenStore     = $dlg.FindName("BtnOpenWingetStore")
    $btnRecheckWg     = $dlg.FindName("BtnRecheckWinget")
    $btnViewCat       = $dlg.FindName("BtnViewCatalog")
    $btnViewUpg       = $dlg.FindName("BtnViewUpgrades")
    $txtWgSelCnt      = $dlg.FindName("TxtWingetSelCount")
    $panelCat         = $dlg.FindName("PanelWingetCatalog")
    $panelUpg         = $dlg.FindName("PanelWingetUpgrades")
    $txtAppSearch     = $dlg.FindName("TxtAppSearch")
    $cmbAppCat        = $dlg.FindName("CmbAppCategory")
    $btnAppSelVis     = $dlg.FindName("BtnAppSelectVis")
    $btnAppClear      = $dlg.FindName("BtnAppClearSel")
    $chkWgSilent      = $dlg.FindName("ChkWingetSilent")
    $btnInstallApps   = $dlg.FindName("BtnInstallApps")
    $panelAppList     = $dlg.FindName("PanelAppList")
    $btnScanUpgrades  = $dlg.FindName("BtnScanUpgrades")
    $btnUpgSelAll     = $dlg.FindName("BtnUpgSelectAll")
    $btnUpgClear      = $dlg.FindName("BtnUpgClearSel")
    $btnRunUpgrades   = $dlg.FindName("BtnRunUpgrades")
    $txtUpgradeHint   = $dlg.FindName("TxtUpgradeHint")
    $panelUpgList     = $dlg.FindName("PanelUpgradeList")

    $txtDrvBackupDir  = $dlg.FindName("TxtDrvBackupDir")
    $btnBrowseDrvBak  = $dlg.FindName("BtnBrowseDrvBackup")
    $chkDrvZip        = $dlg.FindName("ChkDrvZip")
    $btnBackupDrv     = $dlg.FindName("BtnBackupDrivers")
    $txtDrvBakSummary = $dlg.FindName("TxtDriverBackupSummary")
    $txtDrvRestoreDir = $dlg.FindName("TxtDrvRestoreDir")
    $btnBrowseDrvRes  = $dlg.FindName("BtnBrowseDrvRestore")
    $txtDrvResInfo    = $dlg.FindName("TxtDriverRestoreInfo")
    $btnRestoreDrv    = $dlg.FindName("BtnRestoreDrivers")

    $btnScanRuntime   = $dlg.FindName("BtnScanRuntime")
    $btnSelMissRt     = $dlg.FindName("BtnSelectMissingRt")
    $btnClearRtSel    = $dlg.FindName("BtnClearRtSel")
    $txtRtSummary     = $dlg.FindName("TxtRuntimeSummary")
    $btnInstallRt     = $dlg.FindName("BtnInstallRuntime")
    $panelRtList      = $dlg.FindName("PanelRuntimeList")

    $chkWuExcludeDrv  = $dlg.FindName("ChkWuExcludeDrv")
    $chkWuDrvSearch   = $dlg.FindName("ChkWuDrvSearchOff")
    $chkWuFeatDefer   = $dlg.FindName("ChkWuFeatDefer")
    $cmbWuFeatDays    = $dlg.FindName("CmbWuFeatDays")
    $chkWuQualDefer   = $dlg.FindName("ChkWuQualDefer")
    $cmbWuQualDays    = $dlg.FindName("CmbWuQualDays")
    $bdWuDrvLock      = $dlg.FindName("BadgeWuDrvLock")
    $txtWuDrvLock     = $dlg.FindName("TxtWuDrvLock")
    $bdWuDrvSearch    = $dlg.FindName("BadgeWuDrvSearch")
    $txtWuDrvSearch   = $dlg.FindName("TxtWuDrvSearch")
    $bdWuFeatDefer    = $dlg.FindName("BadgeWuFeatDefer")
    $txtWuFeatDefer   = $dlg.FindName("TxtWuFeatDefer")
    $bdWuQualDefer    = $dlg.FindName("BadgeWuQualDefer")
    $txtWuQualDefer   = $dlg.FindName("TxtWuQualDefer")
    $btnWuRefresh     = $dlg.FindName("BtnWuRefresh")
    $btnWuUndo        = $dlg.FindName("BtnWuUndo")
    $btnWuApply       = $dlg.FindName("BtnWuApply")

    $autoBlAlert      = $dlg.FindName("AutoBitLockerAlert")
    $txtAutoBlAlert   = $dlg.FindName("TxtAutoBitLockerAlert")
    $chkAutoAskLoc    = $dlg.FindName("ChkAutoAskLocale")
    $panelAutoLoc     = $dlg.FindName("PanelAutoLocale")
    $cmbAutoKb        = $dlg.FindName("CmbAutoKeyboard")
    $cmbAutoTz        = $dlg.FindName("CmbAutoTimeZone")
    $cmbAutoLang      = $dlg.FindName("CmbAutoLang")
    $cmbAutoArch      = $dlg.FindName("CmbAutoArch")
    $chkAutoAskUser   = $dlg.FindName("ChkAutoAskUser")
    $panelAutoUser    = $dlg.FindName("PanelAutoUser")
    $txtAutoUser      = $dlg.FindName("TxtAutoLocalUser")
    $txtAutoPcName    = $dlg.FindName("TxtAutoComputerName")
    $chkAutoSkipMsa   = $dlg.FindName("ChkAutoSkipMsa")
    $chkAutoBypassHw  = $dlg.FindName("ChkAutoBypassHw")
    $chkAutoDisableBl = $dlg.FindName("ChkAutoDisableBitLocker")
    $radAutoUsb       = $dlg.FindName("RadAutoUsb")
    $cmbAutoUsb       = $dlg.FindName("CmbAutoUsbDrives")
    $btnRefreshUsb    = $dlg.FindName("BtnRefreshUsb")
    $radAutoFolder    = $dlg.FindName("RadAutoFolder")
    $txtAutoOutDir    = $dlg.FindName("TxtAutoOutDir")
    $btnBrowseAutoOut = $dlg.FindName("BtnBrowseAutoOut")
    $btnAutoPreview   = $dlg.FindName("BtnAutoPreview")
    $btnAutoExport    = $dlg.FindName("BtnAutoExport")

    $stepTxt          = $dlg.FindName("SdStepTxt")
    $pctTxt           = $dlg.FindName("SdPctTxt")
    $progBar          = $dlg.FindName("SdProgressBar")
    $logBox           = $dlg.FindName("SdLogBox")
    $btnClearLog      = $dlg.FindName("BtnSdClearLog")
    $statusTxt        = $dlg.FindName("SdStatusTxt")
    $btnCancel        = $dlg.FindName("BtnSdCancel")
    $btnClose         = $dlg.FindName("BtnSdClose")

    # --- Paylaşılan Durum (ConcurrentQueue + DispatcherTimer: Sıfır Cross-Thread Riski) ---
    $hubState = [hashtable]::Synchronized(@{
        IsRunning       = $false
        CancelRequested = $false
        ActiveProc      = $null
        WingetPath      = $null
        UiQueue         = (New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]')
        WorkerPS        = $null
        WorkerRS        = $null
        WorkerTimer     = $null
    })

    $uiData = @{
        CatalogRows  = @()
        UpgradeRows  = @()
        RuntimeRows  = @()
        UsbDrives    = @()
        ViewMode     = "Catalog"
    }

    $appendUiLog = {
        param([string]$Level, [string]$Msg)
        $ts = Get-Date -Format "HH:mm:ss"
        $logBox.AppendText("[$ts] [$Level] $Msg`r`n")
        $logBox.ScrollToEnd()
        $statusTxt.Text = $Msg
    }

    $setBusyState = {
        param([bool]$Busy)
        $hubState.IsRunning = $Busy
        $hasWg = (-not [string]::IsNullOrWhiteSpace($hubState.WingetPath))
        $btnInstallApps.IsEnabled  = (-not $Busy) -and $hasWg
        $btnScanUpgrades.IsEnabled = (-not $Busy) -and $hasWg
        $btnRunUpgrades.IsEnabled  = (-not $Busy) -and $hasWg -and (@($uiData.UpgradeRows | Where-Object { $_.CheckBox.IsChecked }).Count -gt 0)
        $btnBackupDrv.IsEnabled    = (-not $Busy)
        $btnRestoreDrv.IsEnabled   = (-not $Busy)
        $btnScanRuntime.IsEnabled  = (-not $Busy)
        $btnInstallRt.IsEnabled    = (-not $Busy) -and (@($uiData.RuntimeRows | Where-Object { $_.CheckBox.IsChecked }).Count -gt 0)
        $btnWuApply.IsEnabled      = (-not $Busy)
        $btnWuUndo.IsEnabled       = (-not $Busy)
        $btnAutoExport.IsEnabled   = (-not $Busy)
        $btnCancel.Visibility      = if ($Busy) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        $btnCancel.IsEnabled       = $Busy
        if (-not $Busy) {
            $progBar.IsIndeterminate = $false
        }
    }

    # Merkezi Streaming Runspace Çalıştırıcısı (ASLA BeginInvoke kullanmaz; ConcurrentQueue + DispatcherTimer)
    $startStreamingWorker = {
        param(
            [string]$Title,
            [hashtable]$Variables,
            [string[]]$InjectFunctions,
            [scriptblock]$WorkScript,
            [scriptblock]$OnFinished
        )

        if ($hubState.IsRunning) {
            [System.Windows.MessageBox]::Show("Şu anda başka bir işlem devam ediyor; tamamlanmasını bekleyin.", "Kurulum & Sürücü Merkezi", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }

        $hubState.CancelRequested = $false
        $dummy = $null
        while ($hubState.UiQueue.TryDequeue([ref]$dummy)) { }
        & $setBusyState $true
        $stepTxt.Text    = $Title
        $pctTxt.Text     = "0%"
        $progBar.Value   = 0
        $progBar.IsIndeterminate = $false
        & $appendUiLog "INFO" "$Title başlatıldı..."

        $rs = [runspacefactory]::CreateRunspace($Host)
        $rs.ApartmentState = "STA"
        $rs.ThreadOptions  = "ReuseThread"
        $rs.Open()
        $rs.SessionStateProxy.SetVariable("sync", $sync)
        $rs.SessionStateProxy.SetVariable("hubState", $hubState)
        if ($Variables) {
            foreach ($vk in $Variables.Keys) {
                $rs.SessionStateProxy.SetVariable($vk, $Variables[$vk])
            }
        }

        $allFns = @("Write-DebloatLog", "Invoke-SetupStreamingProcess")
        if ($InjectFunctions) { $allFns += $InjectFunctions }
        foreach ($fn in $allFns) {
            $ci = Get-Item "function:$fn" -ErrorAction SilentlyContinue
            if ($ci) {
                $rs.SessionStateProxy.InvokeProvider.Item.Set("function:$fn", $ci.Definition)
            }
        }

        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        $hubState.WorkerPS = $ps
        $hubState.WorkerRS = $rs
        [void]$ps.AddScript($WorkScript)

        $handle = $ps.BeginInvoke()
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(100)
        $hubState.WorkerTimer = $timer

        $wCtx = @{
            PS         = $ps
            RS         = $rs
            Handle     = $handle
            Timer      = $timer
            OnFinished = $OnFinished
        }

        $timer.Add_Tick({
            # 1) Kuyruktaki tüm log/ilerleme mesajlarını UI thread'de toplu boşalt
            $ev = $null
            $sbChunk = $null
            $lastStatus = $null
            while ($hubState.UiQueue.TryDequeue([ref]$ev)) {
                if ($null -eq $ev) { continue }
                switch ($ev.Kind) {
                    "Log" {
                        if ($null -eq $sbChunk) { $sbChunk = New-Object System.Text.StringBuilder }
                        $ts = Get-Date -Format "HH:mm:ss"
                        [void]$sbChunk.AppendLine("[$ts] [$($ev.Level)] $($ev.Text)")
                        $lastStatus = $ev.Text
                    }
                    "Step" {
                        $stepTxt.Text = [string]$ev.Text
                    }
                    "Progress" {
                        $progBar.IsIndeterminate = $false
                        $pVal = [int]([math]::Max(0, [math]::Min(100, [int]$ev.Value)))
                        $progBar.Value = $pVal
                        $pctTxt.Text   = "$pVal%"
                    }
                    "Indeterminate" {
                        $progBar.IsIndeterminate = [bool]$ev.Value
                        if ($ev.Value) { $pctTxt.Text = "..." }
                    }
                }
            }
            if ($null -ne $sbChunk) {
                $logBox.AppendText($sbChunk.ToString())
                $logBox.ScrollToEnd()
                if ($lastStatus) { $statusTxt.Text = $lastStatus }
            }

            # 2) İşlem bittiyse Runspace'i temizle ve UI bitiş callback'ini çağır
            if ($wCtx.Handle.IsCompleted -or $dlg.Dispatcher.HasShutdownStarted) {
                $wCtx.Timer.Stop()
                $resObj = $null
                $errStr = $null
                try {
                    $out = $wCtx.PS.EndInvoke($wCtx.Handle)
                    if ($out -and $out.Count -gt 0) {
                        $resObj = if ($out.Count -eq 1) { $out[0] } else { @($out) }
                    }
                } catch {
                    $errStr = $_.Exception.Message
                } finally {
                    try { $wCtx.PS.Dispose() } catch { }
                    try { $wCtx.RS.Close(); $wCtx.RS.Dispose() } catch { }
                    if ($hubState.WorkerPS -eq $wCtx.PS) { $hubState.WorkerPS = $null; $hubState.WorkerRS = $null }
                    $hubState.WorkerTimer = $null
                }

                if (-not $dlg.Dispatcher.HasShutdownStarted) {
                    & $setBusyState $false
                    if ($wCtx.OnFinished) {
                        try { & $wCtx.OnFinished $resObj $errStr } catch {
                            & $appendUiLog "ERROR" "Tamamlama hatası: $($_.Exception.Message)"
                        }
                    }
                }
            }
        }.GetNewClosure())
        $timer.Start()
    }

    # ==========================================================================
    # SEKME 1: WINGET UYGULAMA MERKEZİ
    # ==========================================================================
    $updateWingetCounts = {
        if ($uiData.ViewMode -eq "Catalog") {
            $cnt = @($uiData.CatalogRows | Where-Object { $_.CheckBox.IsChecked }).Count
            $txtWgSelCnt.Text = "$cnt uygulama seçili"
        } else {
            $cnt = @($uiData.UpgradeRows | Where-Object { $_.CheckBox.IsChecked }).Count
            $txtWgSelCnt.Text = "$cnt güncelleme seçili"
            $btnRunUpgrades.IsEnabled = ($cnt -gt 0) -and (-not $hubState.IsRunning) -and (-not [string]::IsNullOrWhiteSpace($hubState.WingetPath))
        }
    }

    $setWingetView = {
        param([string]$Mode)
        $uiData.ViewMode = $Mode
        if ($Mode -eq "Catalog") {
            $panelCat.Visibility = [System.Windows.Visibility]::Visible
            $panelUpg.Visibility = [System.Windows.Visibility]::Collapsed
            $btnViewCat.BorderBrush = $br["Accent"]
            $btnViewUpg.BorderBrush = $br["BtnBd"]
        } else {
            $panelCat.Visibility = [System.Windows.Visibility]::Collapsed
            $panelUpg.Visibility = [System.Windows.Visibility]::Visible
            $btnViewUpg.BorderBrush = $br["Accent"]
            $btnViewCat.BorderBrush = $br["BtnBd"]
        }
        & $updateWingetCounts
    }

    $btnViewCat.Add_Click({ & $setWingetView "Catalog" })
    $btnViewUpg.Add_Click({ & $setWingetView "Upgrades" })

    # Katalog satırlarını oluştur
    $catalog = @(Get-WingetAppCatalog)
    $catNames = @("Tüm Kategoriler") + @($catalog | Select-Object -ExpandProperty Category -Unique)
    foreach ($cn in $catNames) { [void]$cmbAppCat.Items.Add($cn) }
    $cmbAppCat.SelectedIndex = 0

    $catRowsList = New-Object System.Collections.ArrayList
    $groupedCats = @($catalog | Select-Object -ExpandProperty Category -Unique)
    foreach ($gName in $groupedCats) {
        $hdr = New-Object System.Windows.Controls.TextBlock
        $hdr.Text       = $gName
        $hdr.FontSize   = 12.5
        $hdr.FontWeight = "SemiBold"
        $hdr.Foreground = $br["Accent"]
        $hdr.Margin     = New-Object System.Windows.Thickness(2, 8, 0, 5)
        [void]$panelAppList.Children.Add($hdr)

        $gItems = @($catalog | Where-Object { $_.Category -eq $gName })
        foreach ($app in $gItems) {
            $card = New-Object System.Windows.Controls.Border
            $card.Background      = $br["CardBg"]
            $card.BorderBrush     = $br["CardBd"]
            $card.BorderThickness = New-Object System.Windows.Thickness(1)
            $card.CornerRadius    = New-Object System.Windows.CornerRadius(6)
            $card.Padding         = New-Object System.Windows.Thickness(10, 7, 10, 7)
            $card.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 5)

            $g = New-Object System.Windows.Controls.Grid
            $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
            $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = [System.Windows.GridLength]::Auto
            [void]$g.ColumnDefinitions.Add($c0)
            [void]$g.ColumnDefinitions.Add($c1)

            $sp = New-Object System.Windows.Controls.StackPanel
            $t1 = New-Object System.Windows.Controls.TextBlock
            $t1.Text = $app.Name; $t1.FontSize = 12.5; $t1.FontWeight = "Medium"; $t1.Foreground = $br["Text"]
            $t2 = New-Object System.Windows.Controls.TextBlock
            $t2.Text = $app.Desc; $t2.FontSize = 11; $t2.Foreground = $br["Sub"]; $t2.TextWrapping = "Wrap"
            [void]$sp.Children.Add($t1)
            [void]$sp.Children.Add($t2)

            $cb = New-Object System.Windows.Controls.CheckBox
            $cb.IsChecked = $false
            $cb.Content   = $sp
            $cb.VerticalContentAlignment = "Center"
            $cb.Add_Checked({ & $updateWingetCounts })
            $cb.Add_Unchecked({ & $updateWingetCounts })
            [System.Windows.Controls.Grid]::SetColumn($cb, 0)
            [void]$g.Children.Add($cb)

            $idBd = New-Object System.Windows.Controls.Border
            $idBd.Background      = $br["SurfaceBg"]
            $idBd.BorderBrush     = $br["Border"]
            $idBd.BorderThickness = New-Object System.Windows.Thickness(1)
            $idBd.CornerRadius    = New-Object System.Windows.CornerRadius(4)
            $idBd.Padding         = New-Object System.Windows.Thickness(7, 2, 7, 2)
            $idBd.VerticalAlignment = "Center"
            $idBd.Margin          = New-Object System.Windows.Thickness(8, 0, 0, 0)
            $idTxt = New-Object System.Windows.Controls.TextBlock
            $idTxt.Text       = $app.Id
            $idTxt.FontFamily = New-Object System.Windows.Media.FontFamily("Cascadia Mono, Consolas")
            $idTxt.FontSize   = 10.5
            $idTxt.Foreground = $br["Sub"]
            $idBd.Child = $idTxt
            [System.Windows.Controls.Grid]::SetColumn($idBd, 1)
            [void]$g.Children.Add($idBd)

            $card.Child = $g
            [void]$panelAppList.Children.Add($card)
            [void]$catRowsList.Add(@{
                App      = $app
                Card     = $card
                CheckBox = $cb
                Header   = $hdr
                Search   = "$($app.Name) $($app.Id) $($app.Category) $($app.Desc)".ToLower()
            })
        }
    }
    $uiData.CatalogRows = @($catRowsList)

    $filterCatalog = {
        $q = $txtAppSearch.Text.Trim().ToLower()
        $selCat = if ($cmbAppCat.SelectedItem) { [string]$cmbAppCat.SelectedItem } else { "Tüm Kategoriler" }
        $headerVisible = @{}
        foreach ($r in $uiData.CatalogRows) {
            $okCat = ($selCat -eq "Tüm Kategoriler" -or $r.App.Category -eq $selCat)
            $okQ   = ([string]::IsNullOrEmpty($q) -or $r.Search.Contains($q))
            if ($okCat -and $okQ) {
                $r.Card.Visibility = [System.Windows.Visibility]::Visible
                $headerVisible[$r.App.Category] = $true
            } else {
                $r.Card.Visibility = [System.Windows.Visibility]::Collapsed
            }
        }
        foreach ($r in $uiData.CatalogRows) {
            $r.Header.Visibility = if ($headerVisible.ContainsKey($r.App.Category)) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        }
    }

    $txtAppSearch.Add_TextChanged({ & $filterCatalog })
    $cmbAppCat.Add_SelectionChanged({ & $filterCatalog })
    $btnAppSelVis.Add_Click({
        foreach ($r in $uiData.CatalogRows) {
            if ($r.Card.Visibility -eq [System.Windows.Visibility]::Visible) { $r.CheckBox.IsChecked = $true }
        }
        & $updateWingetCounts
    })
    $btnAppClear.Add_Click({
        foreach ($r in $uiData.CatalogRows) { $r.CheckBox.IsChecked = $false }
        & $updateWingetCounts
    })

    $checkWingetAsync = {
        $wingetBadgeTxt.Text = "Winget: Kontrol ediliyor..."
        $resolveDef = (Get-Item "function:Resolve-WingetPath" -ErrorAction SilentlyContinue).Definition
        Invoke-UiAsyncTask -OwnerWindow $dlg -RawOutput -Variables @{ ResolveDef = $resolveDef } -WorkScript {
            if ($ResolveDef) { Set-Item -Path "function:Resolve-WingetPath" -Value $ResolveDef }
            $p = Resolve-WingetPath
            $ver = ""
            if ($p) {
                try { $ver = (& $p --version 2>&1 | Select-Object -First 1) } catch { }
            }
            return [PSCustomObject]@{ Path = $p; Version = "$ver".Trim() }
        } -OnCompleted {
            param($res, $err)
            if ($res -and $res.Path) {
                $hubState.WingetPath       = $res.Path
                $wingetMissingBnr.Visibility = [System.Windows.Visibility]::Collapsed
                $wingetBadge.Background    = $br["OkBg"]
                $wingetBadge.BorderBrush   = $br["OkBd"]
                $wingetBadgeTxt.Foreground = $br["OkFg"]
                $wingetBadgeTxt.Text       = if ($res.Version) { "Winget: Hazır ($($res.Version))" } else { "Winget: Hazır" }
            } else {
                $hubState.WingetPath       = $null
                $wingetMissingBnr.Visibility = [System.Windows.Visibility]::Visible
                $wingetBadge.Background    = $br["WarnBg"]
                $wingetBadge.BorderBrush   = $br["WarnBd"]
                $wingetBadgeTxt.Foreground = $br["WarnFg"]
                $wingetBadgeTxt.Text       = "Winget: Bulunamadı"
            }
            & $setBusyState $hubState.IsRunning
        }
    }

    $btnOpenStore.Add_Click({
        try { Start-Process "ms-windows-store://pdp/?productid=9NBLGGH4NNS1" } catch {
            try { Start-Process "https://apps.microsoft.com/detail/9NBLGGH4NNS1" } catch { }
        }
    })
    $btnRecheckWg.Add_Click({ & $checkWingetAsync })

    # Seçilen Katalog Uygulamalarını Kur
    $btnInstallApps.Add_Click({
        if ([string]::IsNullOrWhiteSpace($hubState.WingetPath)) {
            [System.Windows.MessageBox]::Show("Winget sistemde bulunamadı. Önce Microsoft Store üzerinden App Installer kurun.", "Winget Bulunamadı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        $picked = @($uiData.CatalogRows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.App })
        if ($picked.Count -eq 0) {
            [System.Windows.MessageBox]::Show("Kurulum için önce en az 1 uygulama seçin.", "Winget Uygulama Merkezi", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            return
        }

        $wgPath = $hubState.WingetPath
        $silentFlag = [bool]$chkWgSilent.IsChecked

        & $startStreamingWorker -Title "Winget Kurulum ($($picked.Count) uygulama)" -Variables @{
            PickedApps = $picked
            WgPath     = $wgPath
            SilentFlag = $silentFlag
        } -InjectFunctions @() -WorkScript {
            $ok = 0; $fail = 0; $total = $PickedApps.Count
            for ($i = 0; $i -lt $total; $i++) {
                if ($hubState.CancelRequested) {
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "WARN"; Text = "Winget kurulumu iptal edildi ($i/$total)." })
                    break
                }
                $app = $PickedApps[$i]
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Step"; Text = "Kuruluyor ($($i + 1)/$total): $($app.Name)" })
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "[$($i + 1)/$total] Kuruluyor: $($app.Name) ($($app.Id))" })
                Write-DebloatLog -Level "INFO" -Message "[Winget] Kuruluyor: $($app.Name) ($($app.Id))"

                $argStr = "install --id `"$($app.Id)`" --exact --accept-source-agreements --accept-package-agreements"
                if ($SilentFlag) { $argStr += " --silent" }

                $code = Invoke-SetupStreamingProcess -FilePath $WgPath -Arguments $argStr -State $hubState -OnLine {
                    param($stream, $line)
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "  $line" })
                }

                if ($code -eq -999) {
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "WARN"; Text = "İşlem kullanıcı tarafından iptal edildi." })
                    break
                } elseif ($code -eq 0 -or $code -eq -1978335189) {
                    $ok++
                    $note = if ($code -eq -1978335189) { "(zaten güncel/kurulu)" } else { "tamamlandı" }
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "OK"; Text = "$($app.Name) kurulumu $note." })
                    Write-DebloatLog -Level "OK" -Message "[Winget] $($app.Name) kurulumu $note."
                } else {
                    $fail++
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "WARN"; Text = "$($app.Name) kurulumu çıkış kodu $code ile sonlandı." })
                    Write-DebloatLog -Level "WARN" -Message "[Winget] $($app.Name) çıkış kodu: $code"
                }

                $pct = [int]([math]::Round((($i + 1) / $total) * 100))
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Progress"; Value = $pct })
            }
            return [PSCustomObject]@{ Ok = $ok; Fail = $fail; Total = $total }
        } -OnFinished {
            param($res, $err)
            if ($res) {
                $stepTxt.Text = "Winget kurulumu bitti — Başarılı: $($res.Ok) | Hatalı: $($res.Fail)"
                & $appendUiLog "OK" "Winget kurulum özeti: $($res.Ok)/$($res.Total) başarılı, $($res.Fail) hatalı."
            }
        }
    })

    # Güncellenebilirleri Tara (winget upgrade)
    $btnScanUpgrades.Add_Click({
        if ([string]::IsNullOrWhiteSpace($hubState.WingetPath)) { return }
        $panelUpgList.Children.Clear()
        $uiData.UpgradeRows = @()
        & $updateWingetCounts
        $txtUpgradeHint.Visibility = [System.Windows.Visibility]::Visible
        $txtUpgradeHint.Text       = "winget upgrade çalıştırılıyor, lütfen bekleyin..."
        $stepTxt.Text              = "Güncellenebilir uygulamalar taranıyor..."
        $progBar.IsIndeterminate   = $true

        $wgPath   = $hubState.WingetPath
        $parseDef = (Get-Item "function:Parse-WingetUpgradeOutput" -ErrorAction SilentlyContinue).Definition

        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $btnScanUpgrades -RawOutput -Variables @{
            WgPath   = $wgPath
            ParseDef = $parseDef
        } -WorkScript {
            if ($ParseDef) { Set-Item -Path "function:Parse-WingetUpgradeOutput" -Value $ParseDef }
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName               = $WgPath
            $psi.Arguments              = "upgrade --accept-source-agreements"
            $psi.UseShellExecute        = $false
            $psi.CreateNoWindow         = $true
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError  = $true
            $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
            $psi.StandardErrorEncoding  = [System.Text.Encoding]::UTF8
            $p = [System.Diagnostics.Process]::Start($psi)
            $outText = $p.StandardOutput.ReadToEnd()
            $null    = $p.StandardError.ReadToEnd()
            $p.WaitForExit()
            $parsed = @(Parse-WingetUpgradeOutput -RawText $outText)
            return [PSCustomObject]@{ Items = $parsed; ExitCode = $p.ExitCode }
        } -OnCompleted {
            param($res, $err)
            $progBar.IsIndeterminate = $false
            if ($err -or (-not $res)) {
                $txtUpgradeHint.Text = "Tarama hatası: $err"
                & $appendUiLog "ERROR" "Winget güncelleme tarama hatası: $err"
                return
            }
            $items = @($res.Items)
            if ($items.Count -eq 0) {
                $txtUpgradeHint.Visibility = [System.Windows.Visibility]::Visible
                $txtUpgradeHint.Text = "Harika! Winget üzerinden güncellenebilir paket bulunamadı (tüm uygulamalar güncel)."
                $stepTxt.Text = "Güncelleme taraması tamamlandı (0 paket)"
                & $appendUiLog "OK" "Winget taraması: Tüm uygulamalar güncel."
                return
            }

            $txtUpgradeHint.Visibility = [System.Windows.Visibility]::Collapsed
            $rows = New-Object System.Collections.ArrayList
            foreach ($u in $items) {
                $card = New-Object System.Windows.Controls.Border
                $card.Background      = $br["CardBg"]
                $card.BorderBrush     = $br["CardBd"]
                $card.BorderThickness = New-Object System.Windows.Thickness(1)
                $card.CornerRadius    = New-Object System.Windows.CornerRadius(6)
                $card.Padding         = New-Object System.Windows.Thickness(10, 7, 10, 7)
                $card.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 5)

                $g = New-Object System.Windows.Controls.Grid
                $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = [System.Windows.GridLength]::Auto
                [void]$g.ColumnDefinitions.Add($c0)
                [void]$g.ColumnDefinitions.Add($c1)

                $sp = New-Object System.Windows.Controls.StackPanel
                $t1 = New-Object System.Windows.Controls.TextBlock
                $t1.Text = $u.Name; $t1.FontSize = 12.5; $t1.FontWeight = "Medium"; $t1.Foreground = $br["Text"]
                $t2 = New-Object System.Windows.Controls.TextBlock
                $t2.Text = $u.Id; $t2.FontSize = 10.5; $t2.Foreground = $br["Sub"]; $t2.FontFamily = New-Object System.Windows.Media.FontFamily("Cascadia Mono, Consolas")
                [void]$sp.Children.Add($t1)
                [void]$sp.Children.Add($t2)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.IsChecked = $false
                $cb.Content   = $sp
                $cb.VerticalContentAlignment = "Center"
                $cb.Add_Checked({ & $updateWingetCounts })
                $cb.Add_Unchecked({ & $updateWingetCounts })
                [System.Windows.Controls.Grid]::SetColumn($cb, 0)
                [void]$g.Children.Add($cb)

                $vb = New-Object System.Windows.Controls.Border
                $vb.Background      = $br["InfoBg"]
                $vb.BorderBrush     = $br["InfoBd"]
                $vb.BorderThickness = New-Object System.Windows.Thickness(1)
                $vb.CornerRadius    = New-Object System.Windows.CornerRadius(4)
                $vb.Padding         = New-Object System.Windows.Thickness(8, 3, 8, 3)
                $vb.VerticalAlignment = "Center"
                $vt = New-Object System.Windows.Controls.TextBlock
                $vt.Text       = "$($u.Version)  ->  $($u.Available)"
                $vt.FontSize   = 11
                $vt.FontWeight = "SemiBold"
                $vt.Foreground = $br["InfoFg"]
                $vb.Child = $vt
                [System.Windows.Controls.Grid]::SetColumn($vb, 1)
                [void]$g.Children.Add($vb)

                $card.Child = $g
                [void]$panelUpgList.Children.Add($card)
                [void]$rows.Add(@{ Item = $u; CheckBox = $cb })
            }
            $uiData.UpgradeRows = @($rows)
            & $updateWingetCounts
            $stepTxt.Text = "$($items.Count) güncellenebilir uygulama bulundu"
            & $appendUiLog "OK" "Winget taraması: $($items.Count) güncellenebilir uygulama bulundu."
        }
    })

    $btnUpgSelAll.Add_Click({
        foreach ($r in $uiData.UpgradeRows) { $r.CheckBox.IsChecked = $true }
        & $updateWingetCounts
    })
    $btnUpgClear.Add_Click({
        foreach ($r in $uiData.UpgradeRows) { $r.CheckBox.IsChecked = $false }
        & $updateWingetCounts
    })

    $btnRunUpgrades.Add_Click({
        $picked = @($uiData.UpgradeRows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Item })
        if ($picked.Count -eq 0 -or [string]::IsNullOrWhiteSpace($hubState.WingetPath)) { return }
        $wgPath = $hubState.WingetPath

        & $startStreamingWorker -Title "Winget Güncelleme ($($picked.Count) paket)" -Variables @{
            PickedUpg = $picked
            WgPath    = $wgPath
        } -InjectFunctions @() -WorkScript {
            $ok = 0; $fail = 0; $total = $PickedUpg.Count
            for ($i = 0; $i -lt $total; $i++) {
                if ($hubState.CancelRequested) { break }
                $u = $PickedUpg[$i]
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Step"; Text = "Güncelleniyor ($($i + 1)/$total): $($u.Name)" })
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "[$($i + 1)/$total] Güncelleniyor: $($u.Name) ($($u.Version) -> $($u.Available))" })
                Write-DebloatLog -Level "INFO" -Message "[Winget] Güncelleniyor: $($u.Id)"

                $argStr = "upgrade --id `"$($u.Id)`" --exact --accept-source-agreements --accept-package-agreements"
                $code = Invoke-SetupStreamingProcess -FilePath $WgPath -Arguments $argStr -State $hubState -OnLine {
                    param($stream, $line)
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "  $line" })
                }
                if ($code -eq -999) { break }
                elseif ($code -eq 0 -or $code -eq -1978335189) {
                    $ok++
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "OK"; Text = "$($u.Name) güncellendi." })
                    Write-DebloatLog -Level "OK" -Message "[Winget] $($u.Name) güncellendi."
                } else {
                    $fail++
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "WARN"; Text = "$($u.Name) güncellenemedi (çıkış kodu: $code)." })
                }
                $pct = [int]([math]::Round((($i + 1) / $total) * 100))
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Progress"; Value = $pct })
            }
            return [PSCustomObject]@{ Ok = $ok; Fail = $fail; Total = $total }
        } -OnFinished {
            param($res, $err)
            if ($res) {
                $stepTxt.Text = "Güncelleme bitti — Başarılı: $($res.Ok) | Hatalı: $($res.Fail)"
                & $appendUiLog "OK" "Winget güncelleme tamamlandı ($($res.Ok)/$($res.Total) başarılı)."
            }
        }
    })

    # ==========================================================================
    # SEKME 2: SÜRÜCÜ YEDEKLEME & GERİ YÜKLEME
    # ==========================================================================
    $defaultDrvDir = Join-Path ([Environment]::GetFolderPath("Desktop")) ("WinLab_Drivers_" + (Get-Date -Format "yyyyMMdd"))
    $txtDrvBackupDir.Text = $defaultDrvDir

    $btnBrowseDrvBak.Add_Click({
        $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
        $fbd.Description = "Sürücü yedeğinin kaydedileceği klasörü seçin"
        if (Test-Path -LiteralPath $txtDrvBackupDir.Text) { $fbd.SelectedPath = $txtDrvBackupDir.Text }
        if ($fbd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $txtDrvBackupDir.Text = $fbd.SelectedPath
        }
    })

    $btnBackupDrv.Add_Click({
        $dest = $txtDrvBackupDir.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($dest)) {
            [System.Windows.MessageBox]::Show("Lütfen bir hedef klasör seçin.", "Sürücü Yedekleme", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        $makeZip = [bool]$chkDrvZip.IsChecked

        & $startStreamingWorker -Title "3. Parti Sürücü Yedekleme" -Variables @{
            DestDir = $dest
            MakeZip = $makeZip
        } -InjectFunctions @() -WorkScript {
            $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Indeterminate"; Value = $true })
            $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Step"; Text = "Export-WindowsDriver ile 3. parti sürücüler dışa aktarılıyor..." })
            Write-DebloatLog -Level "INFO" -Message "[Sürücü] Yedekleme başlıyor -> $DestDir"

            [void][System.IO.Directory]::CreateDirectory($DestDir)
            $exported = @(Export-WindowsDriver -Online -Destination $DestDir -ErrorAction Stop)
            foreach ($drv in $exported) {
                if ($hubState.CancelRequested) { break }
                $fn = [System.IO.Path]::GetFileName($drv.OriginalFileName)
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "  Dışa aktarıldı: $($drv.ClassName) · $($drv.ProviderName) ($fn)" })
            }

            $files = @(Get-ChildItem -LiteralPath $DestDir -Recurse -File -ErrorAction SilentlyContinue)
            $infCount = @($files | Where-Object { $_.Extension -ieq ".inf" }).Count
            $dirCount = @(Get-ChildItem -LiteralPath $DestDir -Directory -ErrorAction SilentlyContinue).Count
            $totalBytes = 0L
            foreach ($fl in $files) { $totalBytes += $fl.Length }
            $sizeMB = [math]::Round($totalBytes / 1MB, 1)

            $zipPath = ""
            $zipMB = 0
            if ($MakeZip -and (-not $hubState.CancelRequested)) {
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Step"; Text = "ZIP arşivi oluşturuluyor..." })
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "Sürücü klasörü ZIP olarak sıkıştırılıyor..." })
                $zipPath = "$($DestDir.TrimEnd('\')).zip"
                if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue }
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                [System.IO.Compression.ZipFile]::CreateFromDirectory($DestDir, $zipPath, [System.IO.Compression.CompressionLevel]::Optimal, $false)
                if (Test-Path -LiteralPath $zipPath) {
                    $zipMB = [math]::Round(((Get-Item -LiteralPath $zipPath).Length / 1MB), 1)
                }
            }

            $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Progress"; Value = 100 })
            Write-DebloatLog -Level "OK" -Message "[Sürücü] Yedek tamamlandı: $dirCount paket, $infCount .inf, $sizeMB MB -> $DestDir"
            return [PSCustomObject]@{
                DestDir  = $DestDir
                DirCount = $dirCount
                InfCount = $infCount
                SizeMB   = $sizeMB
                ZipPath  = $zipPath
                ZipMB    = $zipMB
            }
        } -OnFinished {
            param($res, $err)
            if ($err) {
                $txtDrvBakSummary.Text = "Yedekleme hatası: $err"
                & $appendUiLog "ERROR" "Sürücü yedekleme hatası: $err"
                return
            }
            if ($res) {
                $sizeStr = if ($res.SizeMB -ge 1024) { "$([math]::Round($res.SizeMB / 1024, 2)) GB" } else { "$($res.SizeMB) MB" }
                $zipNote = if ($res.ZipPath) { "  |  ZIP: $($res.ZipMB) MB ($($res.ZipPath))" } else { "" }
                $txtDrvBakSummary.Text = "✓ Yedek tamamlandı: $($res.DirCount) sürücü klasörü · $($res.InfCount) .inf dosyası · Toplam Boyut: $sizeStr$zipNote"
                $stepTxt.Text = "Sürücü yedeği tamamlandı ($($res.InfCount) .inf, $sizeStr)"
                & $appendUiLog "OK" $txtDrvBakSummary.Text
            }
        }
    })

    $btnBrowseDrvRes.Add_Click({
        $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
        $fbd.Description = "Önceden yedeklenen sürücü klasörünü seçin"
        if (Test-Path -LiteralPath $txtDrvRestoreDir.Text) { $fbd.SelectedPath = $txtDrvRestoreDir.Text }
        if ($fbd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $txtDrvRestoreDir.Text = $fbd.SelectedPath
            $infCnt = @(Get-ChildItem -LiteralPath $fbd.SelectedPath -Recurse -Filter "*.inf" -File -ErrorAction SilentlyContinue).Count
            if ($infCnt -gt 0) {
                $txtDrvResInfo.Text = "Seçilen klasörde $infCnt adet .inf sürücü paketi bulundu. Geri yüklemeye hazır."
                $txtDrvResInfo.Foreground = $br["OkFg"]
            } else {
                $txtDrvResInfo.Text = "Uyarı: Seçilen klasörde hiç .inf sürücü dosyası bulunamadı!"
                $txtDrvResInfo.Foreground = $br["ErrFg"]
            }
        }
    })

    $btnRestoreDrv.Add_Click({
        $src = $txtDrvRestoreDir.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($src) -or (-not (Test-Path -LiteralPath $src))) {
            [System.Windows.MessageBox]::Show("Lütfen geçerli bir sürücü yedek klasörü seçin.", "Sürücü Geri Yükleme", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        $infCnt = @(Get-ChildItem -LiteralPath $src -Recurse -Filter "*.inf" -File -ErrorAction SilentlyContinue).Count
        if ($infCnt -eq 0) {
            [System.Windows.MessageBox]::Show("Seçilen klasörde hiç .inf dosyası bulunamadı.", "Sürücü Geri Yükleme", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }

        $ans = [System.Windows.MessageBox]::Show(
            "Seçilen klasörden $infCnt adet .inf sürücü paketi 'pnputil /add-driver /subdirs /install' ile yüklenecek.`n`nNot: İşlem sırasında ekran veya ağ bağlantısı 1-2 saniye yenilenebilir. Devam etmek istiyor musunuz?",
            "Sürücü Geri Yükleme Onayı",
            [System.Windows.MessageBoxButton]::YesNo,
            [System.Windows.MessageBoxImage]::Question
        )
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        & $startStreamingWorker -Title "Sürücü Geri Yükleme ($infCnt .inf)" -Variables @{ SrcDir = $src } -InjectFunctions @() -WorkScript {
            $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Indeterminate"; Value = $true })
            $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Step"; Text = "pnputil ile sürücüler kuruluyor..." })
            Write-DebloatLog -Level "INFO" -Message "[Sürücü] Geri yükleme başlıyor -> $SrcDir"

            $pattern = Join-Path $SrcDir "*.inf"
            $pnpPath = Join-Path $env:SystemRoot "System32\pnputil.exe"
            $code = Invoke-SetupStreamingProcess -FilePath $pnpPath -Arguments "/add-driver `"$pattern`" /subdirs /install" -State $hubState -OnLine {
                param($stream, $line)
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "  $line" })
            }
            $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Progress"; Value = 100 })
            return [PSCustomObject]@{ ExitCode = $code }
        } -OnFinished {
            param($res, $err)
            if ($err) {
                & $appendUiLog "ERROR" "Sürücü geri yükleme hatası: $err"
                return
            }
            $c = if ($res) { [int]$res.ExitCode } else { -1 }
            if ($c -eq 0) {
                $stepTxt.Text = "Sürücü geri yükleme tamamlandı"
                & $appendUiLog "OK" "Sürücüler başarıyla geri yüklendi (pnputil kodu: 0)."
            } elseif ($c -eq 3010) {
                $stepTxt.Text = "Sürücüler yüklendi (Yeniden başlatma gerekli)"
                & $appendUiLog "OK" "Sürücüler yüklendi; tam etki için bilgisayarı yeniden başlatın (kod: 3010)."
            } elseif ($c -eq 259) {
                $stepTxt.Text = "Tüm sürücüler zaten güncel"
                & $appendUiLog "INFO" "Yeni eklenecek/güncellenecek sürücü bulunmadı (tümü zaten yüklü, kod: 259)."
            } elseif ($c -eq -999) {
                $stepTxt.Text = "İptal edildi"
                & $appendUiLog "WARN" "Sürücü geri yükleme kullanıcı tarafından iptal edildi."
            } else {
                $stepTxt.Text = "Tamamlandı (Uyarı: kod $c)"
                & $appendUiLog "WARN" "pnputil çıkış kodu: $c (bazı sürücüler zaten güncel veya donanımla eşleşmemiş olabilir)."
            }
        }
    })

    # ==========================================================================
    # SEKME 3: EKSİK DLL / VC++ / .NET / DIRECTX DENETLEYİCİSİ
    # ==========================================================================
    $updateRtSelection = {
        $cnt = @($uiData.RuntimeRows | Where-Object { $_.CheckBox.IsChecked }).Count
        $btnInstallRt.IsEnabled = ($cnt -gt 0) -and (-not $hubState.IsRunning)
    }

    $scanRuntimeAsync = {
        $panelRtList.Children.Clear()
        $uiData.RuntimeRows = @()
        & $updateRtSelection
        $txtRtSummary.Text = "VC++, .NET ve DirectX bileşenleri taranıyor..."

        $rtFnDef = (Get-Item "function:Get-RuntimeHealthReport" -ErrorAction SilentlyContinue).Definition
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $btnScanRuntime -RawOutput -Variables @{ RtFnDef = $rtFnDef } -WorkScript {
            if ($RtFnDef) { Set-Item -Path "function:Get-RuntimeHealthReport" -Value $RtFnDef }
            $rep = @(Get-RuntimeHealthReport)
            return [PSCustomObject]@{ Items = $rep }
        } -OnCompleted {
            param($res, $err)
            if ($err -or (-not $res)) {
                $txtRtSummary.Text = "Tarama hatası: $err"
                return
            }
            $items = @($res.Items)
            $instCnt = @($items | Where-Object { $_.Installed }).Count
            $missCnt = $items.Count - $instCnt
            $txtRtSummary.Text = "Toplam $($items.Count) bileşen · ✓ $instCnt Kurulu · ✗ $missCnt Eksik"

            $rows = New-Object System.Collections.ArrayList
            $groups = @($items | Select-Object -ExpandProperty Group -Unique)
            foreach ($grp in $groups) {
                $gh = New-Object System.Windows.Controls.TextBlock
                $gh.Text       = $grp
                $gh.FontSize   = 12.5
                $gh.FontWeight = "SemiBold"
                $gh.Foreground = $br["Accent"]
                $gh.Margin     = New-Object System.Windows.Thickness(2, 6, 0, 4)
                [void]$panelRtList.Children.Add($gh)

                foreach ($it in @($items | Where-Object { $_.Group -eq $grp })) {
                    $card = New-Object System.Windows.Controls.Border
                    $card.Background      = $br["CardBg"]
                    $card.BorderBrush     = $br["CardBd"]
                    $card.BorderThickness = New-Object System.Windows.Thickness(1)
                    $card.CornerRadius    = New-Object System.Windows.CornerRadius(6)
                    $card.Padding         = New-Object System.Windows.Thickness(10, 7, 10, 7)
                    $card.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 5)

                    $g = New-Object System.Windows.Controls.Grid
                    $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
                    $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = [System.Windows.GridLength]::Auto
                    [void]$g.ColumnDefinitions.Add($c0)
                    [void]$g.ColumnDefinitions.Add($c1)

                    $sp = New-Object System.Windows.Controls.StackPanel
                    $t1 = New-Object System.Windows.Controls.TextBlock
                    $t1.Text = $it.Name; $t1.FontSize = 12.5; $t1.FontWeight = "Medium"; $t1.Foreground = $br["Text"]
                    $t2 = New-Object System.Windows.Controls.TextBlock
                    $t2.Text = "$($it.Detail)  ·  Kaynak: $($it.Method) ($($it.PackageId))"; $t2.FontSize = 11; $t2.Foreground = $br["Sub"]
                    [void]$sp.Children.Add($t1)
                    [void]$sp.Children.Add($t2)

                    $cb = New-Object System.Windows.Controls.CheckBox
                    $cb.IsChecked = $false
                    $cb.Content   = $sp
                    $cb.VerticalContentAlignment = "Center"
                    $cb.Add_Checked({ & $updateRtSelection })
                    $cb.Add_Unchecked({ & $updateRtSelection })
                    [System.Windows.Controls.Grid]::SetColumn($cb, 0)
                    [void]$g.Children.Add($cb)

                    $bd = New-Object System.Windows.Controls.Border
                    $bd.CornerRadius    = New-Object System.Windows.CornerRadius(4)
                    $bd.BorderThickness = New-Object System.Windows.Thickness(1)
                    $bd.Padding         = New-Object System.Windows.Thickness(8, 3, 8, 3)
                    $bd.VerticalAlignment = "Center"
                    $bt = New-Object System.Windows.Controls.TextBlock
                    $bt.FontSize   = 11
                    $bt.FontWeight = "SemiBold"
                    if ($it.Installed) {
                        $bd.Background  = $br["OkBg"]
                        $bd.BorderBrush = $br["OkBd"]
                        $bt.Foreground  = $br["OkFg"]
                        $bt.Text        = "✓ Kurulu"
                    } else {
                        $bd.Background  = $br["ErrBg"]
                        $bd.BorderBrush = $br["ErrBd"]
                        $bt.Foreground  = $br["ErrFg"]
                        $bt.Text        = "✗ Eksik"
                    }
                    $bd.Child = $bt
                    [System.Windows.Controls.Grid]::SetColumn($bd, 1)
                    [void]$g.Children.Add($bd)

                    $card.Child = $g
                    [void]$panelRtList.Children.Add($card)
                    [void]$rows.Add(@{ Item = $it; CheckBox = $cb })
                }
            }
            $uiData.RuntimeRows = @($rows)
            & $updateRtSelection
        }
    }

    $btnScanRuntime.Add_Click({ & $scanRuntimeAsync })
    $btnSelMissRt.Add_Click({
        foreach ($r in $uiData.RuntimeRows) { $r.CheckBox.IsChecked = (-not $r.Item.Installed) }
        & $updateRtSelection
    })
    $btnClearRtSel.Add_Click({
        foreach ($r in $uiData.RuntimeRows) { $r.CheckBox.IsChecked = $false }
        & $updateRtSelection
    })

    $btnInstallRt.Add_Click({
        $picked = @($uiData.RuntimeRows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Item })
        if ($picked.Count -eq 0) { return }
        $needsWg = (@($picked | Where-Object { $_.Method -eq "Winget" }).Count -gt 0)
        if ($needsWg -and [string]::IsNullOrWhiteSpace($hubState.WingetPath)) {
            [System.Windows.MessageBox]::Show("Seçilen bileşenler Winget gerektiriyor ancak sistemde Winget bulunamadı. Sekme 1'den Microsoft Store App Installer kurun.", "Winget Bulunamadı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }

        $wgPath = $hubState.WingetPath
        & $startStreamingWorker -Title "Runtime & DLL Kurulum ($($picked.Count) bileşen)" -Variables @{
            PickedRt = $picked
            WgPath   = $wgPath
        } -InjectFunctions @() -WorkScript {
            $ok = 0; $fail = 0; $total = $PickedRt.Count
            for ($i = 0; $i -lt $total; $i++) {
                if ($hubState.CancelRequested) { break }
                $rt = $PickedRt[$i]
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Step"; Text = "Kuruluyor ($($i + 1)/$total): $($rt.Name)" })
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "[$($i + 1)/$total] Kuruluyor: $($rt.Name)" })
                Write-DebloatLog -Level "INFO" -Message "[Runtime] Kuruluyor: $($rt.Name)"

                $code = 1
                if ($rt.Method -eq "DISM") {
                    $dismPath = Join-Path $env:SystemRoot "System32\dism.exe"
                    $code = Invoke-SetupStreamingProcess -FilePath $dismPath -Arguments "/Online /Enable-Feature /FeatureName:$($rt.PackageId) /All /NoRestart" -State $hubState -OnLine {
                        param($stream, $line)
                        $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "  $line" })
                    }
                } else {
                    $argStr = "install --id `"$($rt.PackageId)`" --exact --accept-source-agreements --accept-package-agreements"
                    $code = Invoke-SetupStreamingProcess -FilePath $WgPath -Arguments $argStr -State $hubState -OnLine {
                        param($stream, $line)
                        $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "INFO"; Text = "  $line" })
                    }
                }

                if ($code -eq -999) { break }
                elseif ($code -eq 0 -or $code -eq 3010 -or $code -eq -1978335189) {
                    $ok++
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "OK"; Text = "$($rt.Name) kuruldu." })
                    Write-DebloatLog -Level "OK" -Message "[Runtime] $($rt.Name) kuruldu."
                } else {
                    $fail++
                    $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Log"; Level = "WARN"; Text = "$($rt.Name) çıkış kodu: $code" })
                }
                $pct = [int]([math]::Round((($i + 1) / $total) * 100))
                $hubState.UiQueue.Enqueue([PSCustomObject]@{ Kind = "Progress"; Value = $pct })
            }
            return [PSCustomObject]@{ Ok = $ok; Fail = $fail; Total = $total }
        } -OnFinished {
            param($res, $err)
            if ($res) {
                $stepTxt.Text = "Runtime kurulumu tamamlandı ($($res.Ok)/$($res.Total))"
                & $appendUiLog "OK" "Runtime kurulum özeti: $($res.Ok) başarılı, $($res.Fail) hatalı."
            }
            & $scanRuntimeAsync
        }
    })

    # ==========================================================================
    # SEKME 4: WINDOWS UPDATE SÜRÜCÜ KİLİDİ & ERTELEME
    # ==========================================================================
    foreach ($fd in @("0 gün (Kapalı)", "90 gün", "180 gün", "365 gün")) { [void]$cmbWuFeatDays.Items.Add($fd) }
    $cmbWuFeatDays.SelectedIndex = 3
    foreach ($qd in @("0 gün (Kapalı)", "15 gün", "30 gün")) { [void]$cmbWuQualDays.Items.Add($qd) }
    $cmbWuQualDays.SelectedIndex = 2

    $setBadgeStyle = {
        param($Border, $TextBlk, [string]$Kind, [string]$Text)
        $TextBlk.Text = $Text
        switch ($Kind) {
            "Ok" {
                $Border.Background  = $br["OkBg"]
                $Border.BorderBrush = $br["OkBd"]
                $TextBlk.Foreground = $br["OkFg"]
            }
            "Info" {
                $Border.Background  = $br["InfoBg"]
                $Border.BorderBrush = $br["InfoBd"]
                $TextBlk.Foreground = $br["InfoFg"]
            }
            default {
                $Border.Background  = $br["SurfaceBg"]
                $Border.BorderBrush = $br["Border"]
                $TextBlk.Foreground = $br["Sub"]
            }
        }
    }

    $refreshWuStateAsync = {
        $wuFnDef = (Get-Item "function:Get-WuDriverPolicyState" -ErrorAction SilentlyContinue).Definition
        Invoke-UiAsyncTask -OwnerWindow $dlg -RawOutput -Variables @{ WuFnDef = $wuFnDef } -WorkScript {
            if ($WuFnDef) { Set-Item -Path "function:Get-WuDriverPolicyState" -Value $WuFnDef }
            return (Get-WuDriverPolicyState)
        } -OnCompleted {
            param($st, $err)
            if (-not $st) { return }
            if ($st.ExcludeWuDrivers) { & $setBadgeStyle $bdWuDrvLock $txtWuDrvLock "Ok" "Kilitli (Aktif)" }
            else { & $setBadgeStyle $bdWuDrvLock $txtWuDrvLock "Default" "Varsayılan (Açık)" }

            if ($st.DriverSearchOff) { & $setBadgeStyle $bdWuDrvSearch $txtWuDrvSearch "Ok" "Kapalı (0)" }
            else { & $setBadgeStyle $bdWuDrvSearch $txtWuDrvSearch "Default" "Varsayılan (1)" }

            if ($st.FeatureDeferDays -gt 0) { & $setBadgeStyle $bdWuFeatDefer $txtWuFeatDefer "Info" "$($st.FeatureDeferDays) gün erteli" }
            else { & $setBadgeStyle $bdWuFeatDefer $txtWuFeatDefer "Default" "Varsayılan (0 gün)" }

            if ($st.QualityDeferDays -gt 0) { & $setBadgeStyle $bdWuQualDefer $txtWuQualDefer "Info" "$($st.QualityDeferDays) gün erteli" }
            else { & $setBadgeStyle $bdWuQualDefer $txtWuQualDefer "Default" "Varsayılan (0 gün)" }
        }
    }

    $applyOrUndoWu = {
        param([string]$Mode)
        $tExcl = [bool]$chkWuExcludeDrv.IsChecked
        $tSrch = [bool]$chkWuDrvSearch.IsChecked
        $tFeat = [bool]$chkWuFeatDefer.IsChecked
        $tQual = [bool]$chkWuQualDefer.IsChecked

        if (-not ($tExcl -or $tSrch -or $tFeat -or $tQual)) {
            [System.Windows.MessageBox]::Show("Lütfen önce en az bir Windows Update seçeneğini işaretleyin.", "WU Sürücü & Erteleme", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            return
        }

        $featDays = 0
        if ("$($cmbWuFeatDays.SelectedItem)" -match '^(\d+)') { $featDays = [int]$Matches[1] }
        $qualDays = 0
        if ("$($cmbWuQualDays.SelectedItem)" -match '^(\d+)') { $qualDays = [int]$Matches[1] }

        try {
            $msgs = @(Set-WuDriverPolicyState -Mode $Mode `
                -TouchExcludeDrivers:$tExcl `
                -TouchDriverSearch:$tSrch `
                -TouchFeatureDefer:$tFeat -FeatureDeferDays $featDays `
                -TouchQualityDefer:$tQual -QualityDeferDays $qualDays)
            foreach ($m in $msgs) {
                & $appendUiLog "OK" $m
                Write-DebloatLog -Level "OK" -Message "[WU-Sürücü] $m"
            }
            $stepTxt.Text = if ($Mode -eq "Apply") { "WU sürücü/erteleme politikaları uygulandı" } else { "Seçili WU politikaları varsayılana döndürüldü" }
            & $refreshWuStateAsync
        }
        catch {
            & $appendUiLog "ERROR" "WU politika hatası: $($_.Exception.Message)"
        }
    }

    $btnWuRefresh.Add_Click({ & $refreshWuStateAsync })
    $btnWuApply.Add_Click({ & $applyOrUndoWu "Apply" })
    $btnWuUndo.Add_Click({ & $applyOrUndoWu "Undo" })

    # ==========================================================================
    # SEKME 5: BAĞIMSIZ AUTOUNATTEND.XML DIŞA AKTARICI (IsoStudioEngine Re-Use)
    # ==========================================================================
    foreach ($kb in @("TR-Q (Türkçe Q)", "TR-F (Türkçe F)", "EN-US (İngilizce US)")) { [void]$cmbAutoKb.Items.Add($kb) }
    $cmbAutoKb.SelectedIndex = 0
    foreach ($tz in @("Turkey Standard Time (Türkiye)", "UTC (Evrensel Saat)")) { [void]$cmbAutoTz.Items.Add($tz) }
    $cmbAutoTz.SelectedIndex = 0
    foreach ($lg in @("tr-TR", "en-US")) { [void]$cmbAutoLang.Items.Add($lg) }
    $cmbAutoLang.SelectedIndex = 0
    foreach ($ar in @("amd64", "arm64")) { [void]$cmbAutoArch.Items.Add($ar) }
    $cmbAutoArch.SelectedIndex = 0

    $txtAutoOutDir.Text = [Environment]::GetFolderPath("Desktop")

    $syncAutoFieldStates = {
        $panelAutoLoc.IsEnabled  = (-not [bool]$chkAutoAskLoc.IsChecked)
        $panelAutoLoc.Opacity    = if ($chkAutoAskLoc.IsChecked) { 0.45 } else { 1.0 }
        $panelAutoUser.IsEnabled = (-not [bool]$chkAutoAskUser.IsChecked)
        $panelAutoUser.Opacity   = if ($chkAutoAskUser.IsChecked) { 0.45 } else { 1.0 }
    }
    $chkAutoAskLoc.Add_Checked({ & $syncAutoFieldStates })
    $chkAutoAskLoc.Add_Unchecked({ & $syncAutoFieldStates })
    $chkAutoAskUser.Add_Checked({ & $syncAutoFieldStates })
    $chkAutoAskUser.Add_Unchecked({ & $syncAutoFieldStates })

    $collectAutoConfig = {
        $kbCode = switch ($cmbAutoKb.SelectedIndex) {
            1 { "TR-F" }
            2 { "EN-US" }
            default { "TR-Q" }
        }
        $tzId = if ($cmbAutoTz.SelectedIndex -eq 1) { "UTC" } else { "Turkey Standard Time" }
        return @{
            Architecture           = "$($cmbAutoArch.SelectedItem)"
            ImageLanguage          = "$($cmbAutoLang.SelectedItem)"
            KeyboardLayout         = $kbCode
            TimeZone               = $tzId
            AskLocaleInOobe        = [bool]$chkAutoAskLoc.IsChecked
            AskUserInOobe          = [bool]$chkAutoAskUser.IsChecked
            LocalUserName          = $txtAutoUser.Text.Trim()
            ComputerName           = $txtAutoPcName.Text.Trim()
            SkipMsaAndPrivacy      = [bool]$chkAutoSkipMsa.IsChecked
            BypassHwChecks         = [bool]$chkAutoBypassHw.IsChecked
            DisableBitLocker       = [bool]$chkAutoDisableBl.IsChecked
            # Bağımsız XML üretiminde ISO içi WinLabFirstLogon.ps1 bağlantısı eklenmez
            PostCompactOS          = $false
            PostReservedStorageOff = $false
            PostHibernationOff     = $false
            WingetApps             = @()
        }
    }

    $refreshUsbAsync = {
        $usbFnDef = (Get-Item "function:Get-RemovableUsbDrives" -ErrorAction SilentlyContinue).Definition
        Invoke-UiAsyncTask -OwnerWindow $dlg -RawOutput -Variables @{ UsbFnDef = $usbFnDef } -WorkScript {
            if ($UsbFnDef) { Set-Item -Path "function:Get-RemovableUsbDrives" -Value $UsbFnDef }
            $list = @(Get-RemovableUsbDrives)
            return [PSCustomObject]@{ Drives = $list }
        } -OnCompleted {
            param($res, $err)
            $cmbAutoUsb.Items.Clear()
            $drives = if ($res -and $res.Drives) { @($res.Drives) } else { @() }
            $uiData.UsbDrives = $drives
            if ($drives.Count -eq 0) {
                [void]$cmbAutoUsb.Items.Add("(Takılı USB sürücü bulunamadı — Özel Klasör seçebilirsiniz)")
                $cmbAutoUsb.SelectedIndex = 0
                $radAutoFolder.IsChecked  = $true
            } else {
                foreach ($d in $drives) { [void]$cmbAutoUsb.Items.Add($d.Label) }
                $cmbAutoUsb.SelectedIndex = 0
            }
        }
    }

    $btnRefreshUsb.Add_Click({ & $refreshUsbAsync })
    $btnBrowseAutoOut.Add_Click({
        $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
        $fbd.Description = "autounattend.xml dosyasının kaydedileceği klasörü seçin"
        if (Test-Path -LiteralPath $txtAutoOutDir.Text) { $fbd.SelectedPath = $txtAutoOutDir.Text }
        if ($fbd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $txtAutoOutDir.Text = $fbd.SelectedPath
            $radAutoFolder.IsChecked = $true
        }
    })

    $btnAutoPreview.Add_Click({
        if (-not (Get-Command Build-IsoAutounattendXml -ErrorAction SilentlyContinue)) {
            [System.Windows.MessageBox]::Show("IsoStudioEngine.ps1 içindeki Build-IsoAutounattendXml fonksiyonu bulunamadı.", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
            return
        }
        $cfg = & $collectAutoConfig
        $xmlText = Build-IsoAutounattendXml -Config $cfg

        $px = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="autounattend.xml Önizleme" Height="560" Width="780"
        WindowStartupLocation="CenterOwner" Background="$($t.WinBg)" Foreground="$($t.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI">
    <Grid Margin="14">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <TextBlock Grid.Row="0" Text="Üretilecek Bağımsız autounattend.xml İçeriği" FontSize="15" FontWeight="SemiBold" Foreground="$($t.Accent)" Margin="0,0,0,8"/>
        <TextBox Name="AutoPrevBox" Grid.Row="1" IsReadOnly="True" TextWrapping="NoWrap"
                 VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                 Background="$($t.InputBg)" Foreground="$($t.LogFg)" BorderBrush="$($t.Border)" BorderThickness="1"
                 Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
        <DockPanel Grid.Row="2" Margin="0,10,0,0" LastChildFill="False">
            <Button Name="BtnAutoPrevCopy" DockPanel.Dock="Left" Content="Panoya Kopyala" Padding="12,6" Background="$($t.BtnBg)" Foreground="$($t.Text)" BorderBrush="$($t.BtnBd)" Cursor="Hand"/>
            <Button Name="BtnAutoPrevClose" DockPanel.Dock="Right" Content="Kapat" Padding="14,6" Background="$($t.BtnBg)" Foreground="$($t.Text)" BorderBrush="$($t.BtnBd)" Cursor="Hand"/>
        </DockPanel>
    </Grid>
</Window>
"@
        [xml]$pDoc = $px
        $pWin = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $pDoc))
        $pWin.Owner = $dlg
        $pBox = $pWin.FindName("AutoPrevBox")
        $pBox.Text = $xmlText
        $pWin.FindName("BtnAutoPrevCopy").Add_Click({
            try { [System.Windows.Clipboard]::SetText($pBox.Text) } catch { }
        })
        $pWin.FindName("BtnAutoPrevClose").Add_Click({ $pWin.Close() })
        [void]$pWin.ShowDialog()
    })

    $btnAutoExport.Add_Click({
        $targetDir = ""
        if ($radAutoUsb.IsChecked) {
            $idx = $cmbAutoUsb.SelectedIndex
            if ($uiData.UsbDrives.Count -eq 0 -or $idx -lt 0 -or $idx -ge $uiData.UsbDrives.Count) {
                [System.Windows.MessageBox]::Show("Takılı USB sürücü bulunamadı. Lütfen bir USB takıp 'USB Yenile'ye basın veya 'Özel Klasör' seçeneğini kullanın.", "autounattend.xml", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
                return
            }
            $targetDir = $uiData.UsbDrives[$idx].Root
        } else {
            $targetDir = $txtAutoOutDir.Text.Trim()
        }

        if ([string]::IsNullOrWhiteSpace($targetDir)) {
            [System.Windows.MessageBox]::Show("Lütfen geçerli bir hedef klasör veya USB sürücü seçin.", "autounattend.xml", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }

        $outFile = Join-Path $targetDir "autounattend.xml"
        if (Test-Path -LiteralPath $outFile) {
            $ov = [System.Windows.MessageBox]::Show(
                "Hedefte zaten bir autounattend.xml dosyası var:`n$outFile`n`nÜzerine yazmak istiyor musunuz?",
                "Dosya Üzerine Yazma Onayı",
                [System.Windows.MessageBoxButton]::YesNo,
                [System.Windows.MessageBoxImage]::Question
            )
            if ($ov -ne [System.Windows.MessageBoxResult]::Yes) { return }
        }

        try {
            [void][System.IO.Directory]::CreateDirectory($targetDir)
            $cfg = & $collectAutoConfig
            $xmlText = Build-IsoAutounattendXml -Config $cfg
            $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
            [System.IO.File]::WriteAllText($outFile, $xmlText, $utf8NoBom)
            $stepTxt.Text = "autounattend.xml oluşturuldu"
            & $appendUiLog "OK" "Bağımsız autounattend.xml kaydedildi: $outFile"
            Write-DebloatLog -Level "OK" -Message "[autounattend] Dosya oluşturuldu: $outFile"
            [System.Windows.MessageBox]::Show("autounattend.xml başarıyla oluşturuldu:`n$outFile", "Başarılı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        }
        catch {
            & $appendUiLog "ERROR" "autounattend.xml yazılamadı: $($_.Exception.Message)"
            [System.Windows.MessageBox]::Show("Dosya kaydedilemedi: $($_.Exception.Message)", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
        }
    })

    # ==========================================================================
    # ORTAK KONTROLLER, BAŞLANGIÇ TARAMALARI VE KAPANIŞ KORUMASI
    # ==========================================================================
    $btnClearLog.Add_Click({ $logBox.Clear() })
    $btnCancel.Add_Click({
        $hubState.CancelRequested = $true
        if ($hubState.ActiveProc) {
            try { if (-not $hubState.ActiveProc.HasExited) { $hubState.ActiveProc.Kill() } } catch { }
        }
        & $appendUiLog "WARN" "İptal isteği gönderildi..."
    })
    $btnClose.Add_Click({ $dlg.Close() })

    $dlg.Add_Closing({
        param($s, $e)
        if ($hubState.IsRunning) {
            $ans = [System.Windows.MessageBox]::Show(
                "Arka planda aktif bir kurulum veya sürücü işlemi devam ediyor. İptal edip kapatmak istiyor musunuz?",
                "Kurulum & Sürücü Merkezi",
                [System.Windows.MessageBoxButton]::YesNo,
                [System.Windows.MessageBoxImage]::Warning
            )
            if ($ans -ne [System.Windows.MessageBoxResult]::Yes) {
                $e.Cancel = $true
                return
            }
        }
        $hubState.CancelRequested = $true
        if ($hubState.ActiveProc) { try { if (-not $hubState.ActiveProc.HasExited) { $hubState.ActiveProc.Kill() } } catch { } }
        if ($hubState.WorkerTimer) { try { $hubState.WorkerTimer.Stop() } catch { } }
        if ($hubState.WorkerPS) { try { $hubState.WorkerPS.BeginStop($null, $null) | Out-Null; $hubState.WorkerPS.Dispose() } catch { } }
        if ($hubState.WorkerRS) { try { $hubState.WorkerRS.Close(); $hubState.WorkerRS.Dispose() } catch { } }
        $hubState.IsRunning = $false
    })

    $dlg.Add_ContentRendered({
        & $setWingetView "Catalog"
        & $syncAutoFieldStates
        & $checkWingetAsync
        & $scanRuntimeAsync
        & $refreshWuStateAsync
        & $refreshUsbAsync

        # Mevcut PC'de BitLocker açık sürücü varsa canlı uyarı bandını aç (IsoStudioEngine.ps1 yeniden kullanımı)
        $blFnDef = (Get-Item "function:Get-LiveBitLockerDrives" -ErrorAction SilentlyContinue).Definition
        if ($blFnDef) {
            Invoke-UiAsyncTask -OwnerWindow $dlg -RawOutput -Variables @{ BlFnDef = $blFnDef } -WorkScript {
                Set-Item -Path "function:Get-LiveBitLockerDrives" -Value $BlFnDef
                $d = @(Get-LiveBitLockerDrives)
                return [PSCustomObject]@{ Drives = $d }
            } -OnCompleted {
                param($res, $err)
                if ($res -and $res.Drives -and $res.Drives.Count -gt 0) {
                    $drvList = ($res.Drives -join ", ")
                    $txtAutoBlAlert.Text = "⚠ CANLI TESPİT: Bu bilgisayarda şu sürücülerde BitLocker şifrelemesi AÇIK: $drvList — Format öncesi 48 haneli kurtarma anahtarınızı yedekleyin veya bu sürücülerin şifresini çözün!"
                    $autoBlAlert.Visibility = [System.Windows.Visibility]::Visible
                }
            }
        }
    })

    [void]$dlg.ShowDialog()
}
