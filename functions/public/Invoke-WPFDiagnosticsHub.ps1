function Invoke-WPFDiagnosticsHub {
    param(
        [int]$InitialTab = 0
    )

    $pal = $sync.ThemePal
    if (-not $pal) {
        $pal = @{ WinBg = "#1C1C1C"; SideBg = "#141414"; Border = "#2A2A2A"; RowBg = "#242424"; RowHover = "#2B2B2B"; RowBd = "#323232"; Text = "#F3F3F3"; Sub = "#9A9A9A"; LogFg = "#CFCFCF" }
    }
    $isLight  = ($sync.CurrentTheme -eq "Light")
    $isAmoled = ($sync.CurrentTheme -eq "AMOLED")
    $accent   = if ($sync.AccentHex) { $sync.AccentHex } else { "#38BDF8" }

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

    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — Sistem Teşhis, Ölçüm &amp; Sağlık Merkezi"
        Width="1080" Height="740" MinWidth="900" MinHeight="620"
        WindowStartupLocation="CenterOwner" Background="$($t.WinBg)" Foreground="$($t.Text)"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
        <Style x:Key="DiagPrimaryBtn" TargetType="Button">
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

        <Style x:Key="DiagSecBtn" TargetType="Button">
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

        <Style x:Key="DiagDangerBtn" TargetType="Button" BasedOn="{StaticResource DiagSecBtn}">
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
                                <ColumnDefinition Width="192"/>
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
            <Setter Property="HorizontalContentAlignment" Value="Left"/>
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
            <Setter Property="Padding" Value="9,6"/>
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
            <TextBlock Text="Sistem Teşhis, Ölçüm &amp; Sağlık Merkezi" FontSize="19" FontWeight="SemiBold" Foreground="$($t.Accent)"/>
            <TextBlock Text="Donanım &amp; S.M.A.R.T., Performans Karnesi, Event Viewer Türkçe Çevirmeni, Tek Tık HTML Sağlık Raporu, Uyku Sızıntısı, RAM Sızıntısı, VBS/BCD ve Hayalet Aygıt Temizleyici."
                       FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,2,0,0"/>
        </StackPanel>

        <TabControl Name="DiagTabControl" Grid.Row="1">
            <!-- TAB 0: DONANIM & OYUN HAZIRLIK -->
            <TabItem Header="Donanım &amp; Oyun">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <Button Name="HwScanBtn" Content="Canlı Teşhis Başlat" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,8,0"/>
                            <Button Name="HwExportTxtBtn" Content="Raporu TXT Kaydet" Style="{StaticResource DiagSecBtn}" Margin="0,0,8,0"/>
                            <Button Name="HwExportHtmlBtn" Content="Raporu HTML Kaydet" Style="{StaticResource DiagSecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="HwAlertSummary" DockPanel.Dock="Right" Text="Teşhis bekleniyor..." FontSize="12" FontWeight="SemiBold" Foreground="$($t.WarnFg)" VerticalAlignment="Center"/>
                    </DockPanel>
                    <TextBox Name="HwReportBox" Grid.Row="1" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 1: MONİTÖR HZ & BOOT SÜRESİ -->
            <TabItem Header="Monitör Hz &amp; Boot">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <Button Name="BootHzScanBtn" Content="Monitör Hz &amp; Boot Süresini Oku" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,8,0"/>
                            <Button Name="OpenDisplaySettingsBtn" Content="Windows Ekran Ayarlarını Aç" Style="{StaticResource DiagSecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="HzStatusBadge" DockPanel.Dock="Right" Text="" FontSize="12" FontWeight="SemiBold" Foreground="$($t.OkFg)" VerticalAlignment="Center"/>
                    </DockPanel>
                    <TextBox Name="BootHzBox" Grid.Row="1" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 2: SSD S.M.A.R.T. & EN BÜYÜK KLASÖRLER -->
            <TabItem Header="SSD S.M.A.R.T. &amp; Disk">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,10">
                        <Button Name="SmartScanBtn" Content="SSD Sağlık (S.M.A.R.T.) Oku" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,8,0"/>
                        <Button Name="BigFoldersBtn" Content="C: En Büyük 15 Klasörü Tara" Style="{StaticResource DiagSecBtn}" Margin="0,0,8,0"/>
                        <Button Name="OpenCDriveBtn" Content="C: Sürücüsünü Aç" Style="{StaticResource DiagSecBtn}"/>
                    </StackPanel>
                    <TextBox Name="StorageBox" Grid.Row="1" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 3: PİL SAĞLIĞI & DÖNGÜ -->
            <TabItem Header="Pil Sağlığı &amp; Döngü">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,10">
                        <Button Name="BatteryScanBtn" Content="Pil Sağlığını &amp; Döngüyü Ölç" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,8,0"/>
                        <Button Name="BatteryHtmlBtn" Content="Windows Pil Raporu (HTML) Oluştur" Style="{StaticResource DiagSecBtn}"/>
                    </StackPanel>
                    <TextBox Name="BatteryBox" Grid.Row="1" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 4: BSOD & ÇÖKME DEDEKTİFİ -->
            <TabItem Header="BSOD &amp; Çökme">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,10">
                        <Button Name="BsodScanBtn" Content="Son 30 Gün Çökme &amp; Minidump Tara" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,8,0"/>
                        <Button Name="OpenMinidumpBtn" Content="Minidump Klasörünü Aç" Style="{StaticResource DiagSecBtn}"/>
                    </StackPanel>
                    <TextBox Name="BsodBox" Grid.Row="1" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 5: YENİ BLOAT DEDEKTİFİ (SNAPSHOT) -->
            <TabItem Header="Bloat Snapshot">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <Button Name="SnapTakeBtn" Content="Anlık Fotoğraf (Snapshot) Kaydet" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,8,0"/>
                            <Button Name="SnapCompareBtn" Content="Son Snapshot ile Karşılaştır" Style="{StaticResource DiagSecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="SnapMetaTxt" DockPanel.Dock="Right" Text="" FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                    </DockPanel>
                    <TextBox Name="SnapBox" Grid.Row="1" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
                </Grid>
            </TabItem>

            <!-- TAB 6: ÖNCE / SONRA PERFORMANS KARNESİ (FAZ 3 #1) -->
            <TabItem Header="Performans Karnesi">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="130"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <Button Name="BenchSaveBeforeBtn" Content="1. Önce Kaydet (Baseline)" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,8,0"/>
                            <Button Name="BenchMeasureAfterBtn" Content="2. Sonra Ölç &amp; Karşılaştır" Style="{StaticResource DiagSecBtn}" Margin="0,0,8,0"/>
                            <Button Name="BenchRefreshBtn" Content="Geçmişi Yenile" Style="{StaticResource DiagSecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="BenchMetaTxt" DockPanel.Dock="Right" Text="Henüz kayıtlı ölçüm yok" FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                    </DockPanel>

                    <Border Grid.Row="1" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,8">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="150"/>
                                <ColumnDefinition Width="150"/>
                                <ColumnDefinition Width="155"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Grid.Column="0" Text="Metrik" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                            <TextBlock Grid.Column="1" Text="Önce (Baseline)" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                            <TextBlock Grid.Column="2" Text="Sonra (Güncel)" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                            <TextBlock Grid.Column="3" Text="Fark (Δ)" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                        </Grid>
                    </Border>

                    <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <StackPanel Name="BenchComparePanel"/>
                    </ScrollViewer>

                    <Border Grid.Row="3" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="6" Padding="8" Margin="0,10,0,0">
                        <DockPanel>
                            <TextBlock DockPanel.Dock="Top" Text="Kayıtlı Ölçüm Geçmişi (benchmarks.json)" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.Sub)" Margin="2,0,0,5"/>
                            <TextBox Name="BenchHistoryBox" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" FontFamily="Cascadia Mono, Consolas" FontSize="11"/>
                        </DockPanel>
                    </Border>
                </Grid>
            </TabItem>

            <!-- TAB 7: EVENT VIEWER TÜRKÇE ÇEVİRMENİ (FAZ 3 #2) -->
            <TabItem Header="Olay Çevirmeni (TR)">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <ComboBox Name="EvDaysCombo" Width="125" Margin="0,0,8,0"/>
                            <ComboBox Name="EvViewCombo" Width="160" Margin="0,0,8,0"/>
                            <Button Name="EvScanBtn" Content="Olayları Türkçe Çevir" Style="{StaticResource DiagPrimaryBtn}"/>
                        </StackPanel>
                        <TextBlock Name="EvSummaryTxt" DockPanel.Dock="Right" Text="Taramak için butona basın" FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                    </DockPanel>
                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <StackPanel Name="EvListPanel"/>
                    </ScrollViewer>
                </Grid>
            </TabItem>

            <!-- TAB 8: TEK TIK HTML PC SAĞLIK RAPORU (FAZ 3 #3) -->
            <TabItem Header="HTML Sağlık Raporu">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="16" Margin="0,0,0,12">
                            <StackPanel>
                                <TextBlock Text="Tek Tık Statik HTML 'PC Sağlık Raporu' Dışa Aktarıcı" FontSize="15" FontWeight="SemiBold" Foreground="$($t.Accent)"/>
                                <TextBlock Text="Bilgisayarınızın kapsamlı sağlık özetini tamamen tek dosyalık, JavaScript içermeyen (JS'siz), hem açık hem koyu temada okunaklı ve yazdırılabilir HTML dosyası olarak üretir."
                                           FontSize="12" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,5,0,12"/>

                                <Border Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="12" Margin="0,0,0,12">
                                    <StackPanel>
                                        <TextBlock Text="Rapora Dahil Edilen 6 Bölüm:" FontSize="12" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,0,0,6"/>
                                        <TextBlock Text="  • 1. Donanım Özeti (OS, CPU, GPU, RAM Kanal/Hız, Anakart)" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,1"/>
                                        <TextBlock Text="  • 2. Disk Sağlığı (S.M.A.R.T. Sıcaklık/Aşınma/Hata) &amp; Bölüm Doluluk Çubukları" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,1"/>
                                        <TextBlock Text="  • 3. Aktif Güç Planı, CPU Boost/Frekans, VBS / Bellek Bütünlüğü &amp; BCD Boot Durumu" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,1"/>
                                        <TextBlock Text="  • 4. Önce / Sonra Performans Karnesi (veya anlık ölçüm özeti)" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,1"/>
                                        <TextBlock Text="  • 5. Son 14 Gün Kritik / Hata Olay Özeti (Türkçe Çevirmen çıktısı)" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,1"/>
                                        <TextBlock Text="  • 6. Uygulanan WinLab Ayar Sayısı &amp; Kategori Dağılımı" FontSize="11.5" Foreground="$($t.Sub)" Margin="0,1"/>
                                    </StackPanel>
                                </Border>

                                <CheckBox Name="ChkHtmlOpenAfter" Content="Kaydettikten sonra varsayılan tarayıcıda otomatik aç" IsChecked="False" Margin="0,0,0,12"/>

                                <StackPanel Orientation="Horizontal">
                                    <Button Name="HtmlBuildBtn" Content="PC Sağlık Raporu Oluştur (.html)" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,8,0"/>
                                    <Button Name="HtmlOpenLastBtn" Content="Son Oluşturulan Raporu Aç" Style="{StaticResource DiagSecBtn}" IsEnabled="False"/>
                                </StackPanel>

                                <TextBlock Name="HtmlReportStatusTxt" Text="Hazır — Rapor oluşturmak için yukarıdaki butona tıklayın." FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,10,0,0"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 9: MODERN STANDBY & UYKU SIZINTISI (FAZ 3 #4) -->
            <TabItem Header="Uyku &amp; Sızıntı">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <DockPanel Grid.Row="0" Margin="0,0,0,10" LastChildFill="False">
                        <Button Name="SleepScanBtn" DockPanel.Dock="Left" Content="Uyku &amp; Uyandırma Sızıntısı Analiz Et" Style="{StaticResource DiagPrimaryBtn}"/>
                        <Border Name="SleepModeBadge" DockPanel.Dock="Right" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="5" Padding="9,4" VerticalAlignment="Center">
                            <TextBlock Name="SleepModeTxt" Text="Uyku Modu: Bekleniyor" FontSize="11" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                        </Border>
                    </DockPanel>
                    <TextBox Name="SleepReportBox" Grid.Row="1" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Padding="12" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"
                             Text="powercfg /lastwake, /devicequery wake_armed, /waketimers ve varsa /sleepstudy analizi için yukarıdaki butona tıklayın."/>
                </Grid>
            </TabItem>

            <!-- TAB 10: RAM SIZINTISI İZLEYİCİ (FAZ 3 #5) -->
            <TabItem Header="RAM Sızıntısı">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <ComboBox Name="RamIntervalCombo" Width="115" Margin="0,0,6,0"/>
                            <ComboBox Name="RamSortCombo" Width="185" Margin="0,0,8,0"/>
                            <Button Name="RamToggleBtn" Content="▶ İzlemeyi Başlat" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,6,0"/>
                            <Button Name="RamSampleNowBtn" Content="Şimdi Örnekle" Style="{StaticResource DiagSecBtn}"/>
                        </StackPanel>
                        <TextBlock Name="RamMetaTxt" DockPanel.Dock="Right" Text="İzleme kapalı" FontSize="11.5" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                    </DockPanel>

                    <Border Grid.Row="1" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="5" Padding="10,6" Margin="0,0,0,6">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="70"/>
                                <ColumnDefinition Width="95"/>
                                <ColumnDefinition Width="95"/>
                                <ColumnDefinition Width="95"/>
                                <ColumnDefinition Width="115"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Grid.Column="0" Text="Süreç Adı" FontSize="11" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                            <TextBlock Grid.Column="1" Text="PID" FontSize="11" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                            <TextBlock Grid.Column="2" Text="Başlangıç" FontSize="11" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                            <TextBlock Grid.Column="3" Text="Şu An" FontSize="11" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                            <TextBlock Grid.Column="4" Text="Değişim (Δ)" FontSize="11" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                            <TextBlock Grid.Column="5" Text="Güvenlik" FontSize="11" FontWeight="SemiBold" Foreground="$($t.Sub)"/>
                        </Grid>
                    </Border>

                    <ListBox Name="RamProcList" Grid.Row="2" Background="Transparent" BorderThickness="0" ScrollViewer.HorizontalScrollBarVisibility="Disabled"/>

                    <DockPanel Grid.Row="3" Margin="0,8,0,0" LastChildFill="False">
                        <TextBlock DockPanel.Dock="Left" Text="Kritik Windows sistem süreçleri koruma altındadır (kapatılamaz)." FontSize="11" Foreground="$($t.Sub)" VerticalAlignment="Center"/>
                        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                            <Button Name="RamRestartBtn" Content="Seçili Süreci Yeniden Başlat" Style="{StaticResource DiagSecBtn}" Margin="0,0,6,0" IsEnabled="False"/>
                            <Button Name="RamKillBtn" Content="Seçili Süreci Kapat" Style="{StaticResource DiagDangerBtn}" IsEnabled="False"/>
                        </StackPanel>
                    </DockPanel>
                </Grid>
            </TabItem>

            <!-- TAB 11: VBS / BELLEK BÜTÜNLÜĞÜ & BOOT (BCD) YÖNETİCİSİ (FAZ 3 #7) -->
            <TabItem Header="VBS / HVCI &amp; Boot">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="$($t.WarnBg)" BorderBrush="$($t.WarnBd)" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,12">
                            <TextBlock Text="⚠ Oyun FPS / Güvenlik Etkisi: Bellek Bütünlüğü (HVCI / VBS) çekirdek sürücülerini sanallaştırma ile korur ancak özellikle CPU ağırlıklı oyunlarda %5–10 FPS kaybına yol açabilir. Bazı kurumsal/anti-cheat sistemleri VBS/HVCI gerektirebilir; değişiklik yeniden başlatma sonrası etkinleşir."
                                       Foreground="$($t.WarnFg)" FontSize="11.5" TextWrapping="Wrap"/>
                        </Border>

                        <!-- CANLI DURUM KARTI -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,12">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,10" LastChildFill="False">
                                    <TextBlock DockPanel.Dock="Left" Text="Çekirdek Yalıtımı (HVCI) &amp; VBS Canlı Durumu" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Text)" VerticalAlignment="Center"/>
                                    <Button Name="VbsRefreshBtn" DockPanel.Dock="Right" Content="Durumu Yenile" Style="{StaticResource DiagSecBtn}"/>
                                </DockPanel>

                                <Grid Margin="0,0,0,12">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="10"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="10"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <Border Name="VbsStatusBadge" Grid.Column="0" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10,8">
                                        <StackPanel>
                                            <TextBlock Text="VBS Durumu" FontSize="11" Foreground="$($t.Sub)"/>
                                            <TextBlock Name="VbsStatusTxt" Text="Okunuyor..." FontSize="13" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,2,0,0"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Name="HvciStatusBadge" Grid.Column="2" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10,8">
                                        <StackPanel>
                                            <TextBlock Text="Bellek Bütünlüğü (HVCI)" FontSize="11" Foreground="$($t.Sub)"/>
                                            <TextBlock Name="HvciStatusTxt" Text="Okunuyor..." FontSize="13" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,2,0,0"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Name="HypLaunchBadge" Grid.Column="4" Background="$($t.SurfaceBg)" BorderBrush="$($t.Border)" BorderThickness="1" CornerRadius="6" Padding="10,8">
                                        <StackPanel>
                                            <TextBlock Text="BCD Hypervisor Launch" FontSize="11" Foreground="$($t.Sub)"/>
                                            <TextBlock Name="HypLaunchTxt" Text="Okunuyor..." FontSize="13" FontWeight="SemiBold" Foreground="$($t.Text)" Margin="0,2,0,0"/>
                                        </StackPanel>
                                    </Border>
                                </Grid>

                                <StackPanel Orientation="Horizontal">
                                    <Button Name="HvciDisableBtn" Content="Bellek Bütünlüğünü (HVCI) Kapat (Oyun FPS)" Style="{StaticResource DiagDangerBtn}" Margin="0,0,8,0"/>
                                    <Button Name="HvciEnableBtn" Content="Bellek Bütünlüğünü (HVCI) Aç (Güvenlik)" Style="{StaticResource DiagPrimaryBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <!-- BCD BOOT TIMEOUT KARTI -->
                        <Border Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="8" Padding="14">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8" LastChildFill="False">
                                    <TextBlock DockPanel.Dock="Left" Text="Önyükleme (BCD) Menü Zaman Aşımı" FontSize="14" FontWeight="SemiBold" Foreground="$($t.Text)" VerticalAlignment="Center"/>
                                    <Border Name="BcdTimeoutBadge" DockPanel.Dock="Right" Background="$($t.InfoBg)" BorderBrush="$($t.InfoBd)" BorderThickness="1" CornerRadius="4" Padding="8,3">
                                        <TextBlock Name="BcdTimeoutTxt" Text="Mevcut: —" FontSize="11.5" FontWeight="SemiBold" Foreground="$($t.InfoFg)"/>
                                    </Border>
                                </DockPanel>
                                <TextBlock Text="Çoklu işletim sistemi veya kurtarma menüsü bekleme süresini (3–30 sn) güvenli biçimde düzenler. 3 saniyenin altına düşürmeye güvenlik nedeniyle izin verilmez."
                                           FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,0,0,10"/>
                                <StackPanel Orientation="Horizontal">
                                    <TextBlock Text="Yeni Süre (sn):" FontSize="12" Foreground="$($t.Text)" VerticalAlignment="Center" Margin="0,0,8,0"/>
                                    <TextBox Name="TxtBcdTimeout" Width="75" Text="5" Margin="0,0,8,0"/>
                                    <Button Name="BcdSetTimeoutBtn" Content="Açılış Süresini Uygula (bcdedit)" Style="{StaticResource DiagPrimaryBtn}"/>
                                </StackPanel>
                                <TextBlock Name="VbsBcdMsgTxt" Text="" FontSize="11.5" Foreground="$($t.Sub)" TextWrapping="Wrap" Margin="0,10,0,0"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 12: HAYALET (GHOST) AYGIT TEMİZLEYİCİ (FAZ 3 #10) -->
            <TabItem Header="Hayalet Aygıtlar">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <DockPanel Grid.Row="0" Margin="0,0,0,8" LastChildFill="False">
                        <StackPanel DockPanel.Dock="Left" Orientation="Horizontal">
                            <ComboBox Name="GhostClassCombo" Width="170" Margin="0,0,6,0"/>
                            <Button Name="GhostScanBtn" Content="Hayalet Aygıtları Tara" Style="{StaticResource DiagPrimaryBtn}" Margin="0,0,6,0"/>
                            <Button Name="GhostSelAllBtn" Content="Tümünü Seç" Style="{StaticResource DiagSecBtn}" Margin="0,0,4,0"/>
                            <Button Name="GhostClearSelBtn" Content="Temizle" Style="{StaticResource DiagSecBtn}"/>
                        </StackPanel>
                        <Button Name="GhostRemoveBtn" DockPanel.Dock="Right" Content="Seçilenleri Kaldır (pnputil)" Style="{StaticResource DiagDangerBtn}" IsEnabled="False"/>
                    </DockPanel>

                    <Border Grid.Row="1" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="6" Padding="10">
                        <DockPanel>
                            <TextBlock Name="GhostSummaryTxt" DockPanel.Dock="Top" Text="Sistemde takılı olmayan gizli USB/Ekran/Ses/Ağ aygıtlarını görmek için 'Hayalet Aygıtları Tara' butonuna basın."
                                       FontSize="11.5" Foreground="$($t.Sub)" Margin="0,0,0,8" TextWrapping="Wrap"/>
                            <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                                <StackPanel Name="GhostListPanel"/>
                            </ScrollViewer>
                        </DockPanel>
                    </Border>

                    <Border Grid.Row="2" Background="$($t.CardBg)" BorderBrush="$($t.CardBd)" BorderThickness="1" CornerRadius="6" Padding="8" Margin="0,8,0,0">
                        <StackPanel>
                            <ProgressBar Name="GhostProgressBar" Height="4" Minimum="0" Maximum="100" Value="0" Background="$($t.SurfaceBg)" Foreground="$($t.Accent)" BorderThickness="0" Margin="0,0,0,5"/>
                            <TextBox Name="GhostLogBox" Height="64" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" FontFamily="Cascadia Mono, Consolas" FontSize="11"/>
                        </StackPanel>
                    </Border>
                </Grid>
            </TabItem>
        </TabControl>

        <DockPanel Grid.Row="2" Margin="0,10,0,0">
            <Button Name="DiagCloseBtn" DockPanel.Dock="Right" Content="Kapat" Style="{StaticResource DiagSecBtn}" Padding="18,7" Margin="10,0,0,0"/>
            <TextBlock Name="DiagStatusTxt" Text="Hazır — Soldaki sekmeden bir teşhis veya ölçüm aracı seçin." FontSize="12" Foreground="$($t.Sub)" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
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

    $tabCtrl        = $dlg.FindName("DiagTabControl")
    $hwReportBox    = $dlg.FindName("HwReportBox")
    $hwAlertSummary = $dlg.FindName("HwAlertSummary")
    $bootHzBox      = $dlg.FindName("BootHzBox")
    $hzStatusBadge  = $dlg.FindName("HzStatusBadge")
    $storageBox     = $dlg.FindName("StorageBox")
    $batteryBox     = $dlg.FindName("BatteryBox")
    $bsodBox        = $dlg.FindName("BsodBox")
    $snapBox        = $dlg.FindName("SnapBox")
    $snapMetaTxt    = $dlg.FindName("SnapMetaTxt")
    $statusTxt      = $dlg.FindName("DiagStatusTxt")
    $snapFile       = Join-Path $sync.LogDir "system-snapshot.json"
    $benchFile      = Join-Path $sync.LogDir "benchmarks.json"

    if ($InitialTab -ge 0 -and $InitialTab -lt $tabCtrl.Items.Count) {
        $tabCtrl.SelectedIndex = $InitialTab
    }

    if (Test-Path -LiteralPath $snapFile) {
        $fi = Get-Item -LiteralPath $snapFile
        $snapMetaTxt.Text = "Son Snapshot: $($fi.LastWriteTime.ToString('dd.MM.yyyy HH:mm'))"
    } else {
        $snapMetaTxt.Text = "Henüz kayıtlı snapshot yok"
    }

    # Yardımcı: Seçili engine fonksiyon tanımlarını hashtable olarak topla
    $packFuncs = {
        param([string[]]$Names)
        $map = @{}
        foreach ($n in $Names) {
            $ci = Get-Item "function:$n" -ErrorAction SilentlyContinue
            if ($ci) { $map[$n] = $ci.Definition }
        }
        return $map
    }

    # --- TAB 0: DONANIM & OYUN HAZIRLIK ---
    $hwScanBtn = $dlg.FindName("HwScanBtn")
    $runHwDiag = {
        $hwReportBox.Text = "Donanım ve oyun hazırlık teşhisi arka planda çalıştırılıyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $hwScanBtn -StatusLabel $statusTxt -BusyText "Donanım ve oyun hazırlık teşhisi arka planda taranıyor..." -RawOutput -WorkScript {
            $sb = New-Object System.Text.StringBuilder
            $issues = New-Object System.Collections.ArrayList

            [void]$sb.AppendLine("=== DETAYLI DONANIM ENVANTERİ & OYUN HAZIRLIK TEŞHİSİ ===")
            [void]$sb.AppendLine("Tarih: $(Get-Date -Format 'dd.MM.yyyy HH:mm:ss')")
            [void]$sb.AppendLine("")

            $os  = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
            $cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
            $mb  = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue | Select-Object -First 1
            $bio = Get-CimInstance Win32_BIOS -ErrorAction SilentlyContinue | Select-Object -First 1
            $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue)
            $rams = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)

            [void]$sb.AppendLine("[SİSTEM & ANAKART]")
            if ($os)  { [void]$sb.AppendLine("  İşletim Sistemi : $($os.Caption) (Build $($os.BuildNumber))") }
            if ($cpu) { [void]$sb.AppendLine("  İşlemci (CPU)   : $($cpu.Name) ($($cpu.NumberOfCores) Çekirdek / $($cpu.NumberOfLogicalProcessors) İzlek)") }
            if ($mb)  { [void]$sb.AppendLine("  Anakart         : $($mb.Manufacturer) $($mb.Product)") }
            if ($bio) {
                $bDate = if ($bio.ReleaseDate) { $bio.ReleaseDate.ToString("dd.MM.yyyy") } else { "?" }
                [void]$sb.AppendLine("  BIOS Sürümü     : $($bio.SMBIOSBIOSVersion)  (Tarih: $bDate)")
            }

            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[EKRAN KARTI (GPU)]")
            foreach ($g in $gpus) {
                $dDate = if ($g.DriverDate) { $g.DriverDate.ToString("dd.MM.yyyy") } else { "?" }
                $vramStr = if ($g.AdapterRAM -and $g.AdapterRAM -gt 0) {
                    $vGb = [math]::Round($g.AdapterRAM / 1GB, 1)
                    if ($vGb -ge 4.0) { " | VRAM: >=4 GB (WMI 32-bit üst sınırı)" } else { " | VRAM: ${vGb} GB" }
                } else { "" }
                [void]$sb.AppendLine("  • $($g.Name)$vramStr  |  Sürücü: $($g.DriverVersion) ($dDate)  |  $($g.CurrentHorizontalResolution)x$($g.CurrentVerticalResolution) @ $($g.CurrentRefreshRate) Hz")
            }

            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[RAM & DUAL-CHANNEL / XMP KONTROLÜ]")
            $totalRamGb = [math]::Round((($rams | Measure-Object -Property Capacity -Sum).Sum) / 1GB, 1)
            $slotCount = $rams.Count
            $chStatus = if ($slotCount -ge 2) { "Dual-Channel / Çoklu Modül ($slotCount slot dolu)" } elseif ($slotCount -eq 1) { "SINGLE-CHANNEL (Tek Modül!)" } else { "Okunamadı" }
            [void]$sb.AppendLine("  Toplam RAM : $totalRamGb GB  |  Kanal: $chStatus")
            if ($slotCount -eq 1) { [void]$issues.Add("RAM tek modül (Single-Channel) çalışıyor; 2. RAM modülü takmak oyunlarda %15-30 FPS artışı sağlayabilir.") }
            $minSpeed = 99999
            foreach ($m in $rams) {
                $cap = [math]::Round($m.Capacity / 1GB, 0)
                $spd = if ($m.ConfiguredClockSpeed) { $m.ConfiguredClockSpeed } else { $m.Speed }
                if ($spd -and $spd -lt $minSpeed) { $minSpeed = $spd }
                [void]$sb.AppendLine("  • Slot $($m.DeviceLocator) ($($m.BankLabel)) : ${cap} GB @ ${spd} MHz  [$($m.Manufacturer)]")
            }
            if ($minSpeed -eq 2133 -or $minSpeed -eq 2400 -or $minSpeed -eq 4800) {
                [void]$issues.Add("RAM hızı temel JEDEC hızında (${minSpeed} MHz) görünüyor — BIOS'ta XMP / EXPO kapalı olabilir!")
            }

            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[OYUN HAZIRLIK & SİSTEM AYARLARI]")
            $hagsVal = (Get-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -ErrorAction SilentlyContinue).HwSchMode
            $hagsStr = if ($hagsVal -eq 2) { "AÇIK (2)" } else { "KAPALI ($hagsVal)" }
            [void]$sb.AppendLine("  HAGS (Donanım Hızlandırmalı GPU) : $hagsStr")

            $mpoVal = (Get-ItemProperty -LiteralPath "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -ErrorAction SilentlyContinue).OverlayTestMode
            $mpoStr = if ($mpoVal -eq 5) { "KAPALI (Önerilen)" } else { "AÇIK (Varsayılan)" }
            [void]$sb.AppendLine("  MPO (Multi-Plane Overlay)        : $mpoStr")

            $vbsVal = (Get-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" -Name "Enabled" -ErrorAction SilentlyContinue).Enabled
            $vbsStr = if ($vbsVal -eq 1) { "AÇIK (Oyunlarda %5-10 FPS düşürebilir)" } else { "KAPALI" }
            [void]$sb.AppendLine("  VBS / HVCI (Çekirdek Yalıtımı)   : $vbsStr")
            if ($vbsVal -eq 1) { [void]$issues.Add("VBS / Core Isolation (HVCI) açık — rekabetçi oyunlarda %5-10 FPS kaybı oluşturabilir.") }

            $sbState = "Bilinmiyor"
            try { $sbState = if (Confirm-SecureBootUEFI) { "AÇIK (Vanguard/FaceIT uyumlu)" } else { "KAPALI" } } catch { $sbState = "Legacy / Okunamadı" }
            [void]$sb.AppendLine("  Secure Boot                      : $sbState")

            $tpmStr = "Bilinmiyor"
            try { $tObj = Get-Tpm -ErrorAction SilentlyContinue; if ($tObj) { $tpmStr = "Mevcut: $($tObj.TpmPresent) · Hazır: $($tObj.TpmReady)" } } catch {}
            [void]$sb.AppendLine("  TPM 2.0                          : $tpmStr")

            $dpStr = "Bilinmiyor"
            try { $dp = Get-WindowsOptionalFeature -Online -FeatureName "DirectPlay" -ErrorAction SilentlyContinue; if ($dp) { $dpStr = "$($dp.State)" } } catch {}
            [void]$sb.AppendLine("  DirectPlay (Eski Oyunlar)        : $dpStr")

            $gmVal = (Get-ItemProperty -LiteralPath "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -ErrorAction SilentlyContinue).AutoGameModeEnabled
            $gmStr = if ($gmVal -eq 0) { "KAPALI" } else { "AÇIK" }
            [void]$sb.AppendLine("  Windows Oyun Modu                : $gmStr")
            if ($gmVal -eq 0) { [void]$issues.Add("Windows Oyun Modu kapalı görünüyor.") }

            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[AKILLI TEŞHİS ÖZETİ]")
            if ($issues.Count -eq 0) {
                [void]$sb.AppendLine("  ✓ Harika! Donanım ve oyun hazırlık ayarlarında kritik bir darboğaz tespit edilmedi.")
            } else {
                [void]$sb.AppendLine("  ⚠ Performansı etkileyebilecek $($issues.Count) bulgu tespit edildi:")
                foreach ($iss in $issues) { [void]$sb.AppendLine("    • $iss") }
            }
            return [PSCustomObject]@{ Text = $sb.ToString(); IssueCount = $issues.Count }
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $hwReportBox.Text = $res.Text
                if ($res.IssueCount -eq 0) {
                    $hwAlertSummary.Text = "✓ Kritik darboğaz yok"
                    $hwAlertSummary.Foreground = $br["OkFg"]
                } else {
                    $hwAlertSummary.Text = "⚠ $($res.IssueCount) öneri tespit edildi"
                    $hwAlertSummary.Foreground = $br["WarnFg"]
                }
                $statusTxt.Text = "Donanım & Oyun Hazırlık teşhisi tamamlandı."
            } else {
                $hwReportBox.Text = "Teşhis hatası: $err"
                $statusTxt.Text = "Teşhis başarısız."
            }
        }
    }

    $hwScanBtn.Add_Click($runHwDiag)
    $dlg.FindName("HwExportTxtBtn").Add_Click({
        if (-not $hwReportBox.Text) { return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog
        $sfd.Filter = "Metin Raporu (*.txt)|*.txt"
        $sfd.FileName = "Sistem_Teshis_$(Get-Date -Format 'yyyyMMdd_HHmm').txt"
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try {
                $hwReportBox.Text | Set-Content -LiteralPath $sfd.FileName -Encoding UTF8 -ErrorAction Stop
                $statusTxt.Text = "TXT raporu kaydedildi: $($sfd.FileName)"
            } catch { $statusTxt.Text = "TXT kaydetme hatası: $($_.Exception.Message)" }
        }
    })
    $dlg.FindName("HwExportHtmlBtn").Add_Click({
        $tabCtrl.SelectedIndex = 8
    })

    # --- TAB 1: MONİTÖR HZ & BOOT SÜRESİ ---
    $bootHzBtn = $dlg.FindName("BootHzScanBtn")
    $bootHzBtn.Add_Click({
        $bootHzBox.Text = "Monitör Hz ve Boot olay günlüğü arka planda okunuyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $bootHzBtn -StatusLabel $statusTxt -BusyText "Monitör yenileme hızı ve Windows Boot günlüğü okunuyor..." -RawOutput -WorkScript {
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== MONİTÖR YENİLEME HIZI (Hz) KONTROLÜ ===")
            $lowHzWarn = $false
            $vcs = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue)
            foreach ($v in $vcs) {
                if ($v.CurrentHorizontalResolution -and $v.CurrentRefreshRate) {
                    $maxHz = if ($v.MaxRefreshRate) { "$($v.MaxRefreshRate) Hz" } else { "?" }
                    $flag = ""
                    if ($v.CurrentRefreshRate -le 60 -and $v.MaxRefreshRate -ge 100) {
                        $flag = "  <-- ⚠ UYARI: Monitörün yüksek Hz destekliyor ama şu an $($v.CurrentRefreshRate) Hz'de çalışıyor!"
                        $lowHzWarn = $true
                    }
                    [void]$sb.AppendLine("  • $($v.Name): $($v.CurrentHorizontalResolution)x$($v.CurrentVerticalResolution) @ $($v.CurrentRefreshRate) Hz (Maks: $maxHz)$flag")
                }
            }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("=== AÇILIŞ (BOOT) SÜRESİ & YAVAŞLATAN UYGULAMALAR (Event 100 / 101) ===")
            try {
                $ev100 = @(Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Diagnostics-Performance/Operational'; Id = 100 } -MaxEvents 5 -ErrorAction SilentlyContinue)
                if ($ev100.Count -gt 0) {
                    [void]$sb.AppendLine("  Son 5 Windows Açılış Süresi:")
                    foreach ($e in $ev100) {
                        [xml]$x = $e.ToXml()
                        $bootMs = ($x.Event.EventData.Data | Where-Object { $_.Name -eq 'BootTime' }).'#text'
                        $mainMs = ($x.Event.EventData.Data | Where-Object { $_.Name -eq 'MainPathBootTime' }).'#text'
                        if ($bootMs) {
                            $sec = [math]::Round(([double]$bootMs) / 1000, 2)
                            $mSec = if ($mainMs) { [math]::Round(([double]$mainMs) / 1000, 2) } else { "?" }
                            [void]$sb.AppendLine("    • $($e.TimeCreated.ToString('dd.MM.yyyy HH:mm')) : Toplam $sec sn  (Masaüstü: $mSec sn)")
                        }
                    }
                } else {
                    [void]$sb.AppendLine("  Event ID 100 kaydı bulunamadı (Diagnostics-Performance günlüğü boş olabilir).")
                }

                $ev101 = @(Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Diagnostics-Performance/Operational'; Id = 101 } -MaxEvents 12 -ErrorAction SilentlyContinue)
                if ($ev101.Count -gt 0) {
                    [void]$sb.AppendLine("")
                    [void]$sb.AppendLine("  Açılışı En Çok Yavaşlatan Uygulamalar / Servisler (Event 101):")
                    foreach ($e in $ev101) {
                        [xml]$x = $e.ToXml()
                        $appName = ($x.Event.EventData.Data | Where-Object { $_.Name -eq 'Name' }).'#text'
                        $degMs   = ($x.Event.EventData.Data | Where-Object { $_.Name -eq 'DegradationTime' }).'#text'
                        if ($appName) {
                            [void]$sb.AppendLine("    • $appName  (+${degMs} ms gecikme)  — $($e.TimeCreated.ToString('dd.MM HH:mm'))")
                        }
                    }
                }
            } catch {
                [void]$sb.AppendLine("  Boot olay günlüğü okunamadı: $($_.Exception.Message)")
            }
            return [PSCustomObject]@{ Text = $sb.ToString(); LowHzWarn = $lowHzWarn }
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $bootHzBox.Text = $res.Text
                if ($res.LowHzWarn) {
                    $hzStatusBadge.Text = "⚠ Monitör 60 Hz'de kalmış!"
                    $hzStatusBadge.Foreground = $br["ErrFg"]
                } else {
                    $hzStatusBadge.Text = "✓ Monitör Hz normal"
                    $hzStatusBadge.Foreground = $br["OkFg"]
                }
                $statusTxt.Text = "Monitör Hz ve Boot analizi tamamlandı."
            } else {
                $bootHzBox.Text = "Analiz hatası: $err"
            }
        }
    })
    $dlg.FindName("OpenDisplaySettingsBtn").Add_Click({ Start-Process "ms-settings:display" })

    # --- TAB 2: SSD S.M.A.R.T. & BÜYÜK KLASÖRLER ---
    $smartBtn = $dlg.FindName("SmartScanBtn")
    $smartBtn.Add_Click({
        $storageBox.Text = "Disk sağlık (S.M.A.R.T.) verileri arka planda okunuyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $smartBtn -StatusLabel $statusTxt -BusyText "Disk S.M.A.R.T. verileri okunuyor..." -WorkScript {
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== SSD / HDD SAĞLIK & S.M.A.R.T. RAPORU ===")
            try {
                $disks = @(Get-PhysicalDisk -ErrorAction SilentlyContinue)
                foreach ($d in $disks) {
                    $sizeGb = [math]::Round($d.Size / 1GB, 0)
                    [void]$sb.AppendLine("")
                    [void]$sb.AppendLine("■ $($d.FriendlyName)  ($($d.MediaType) · $($d.BusType) · ${sizeGb} GB)")
                    [void]$sb.AppendLine("  Sağlık Durumu : $($d.HealthStatus)  |  Çalışma: $($d.OperationalStatus)")
                    try {
                        $rel = $d | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
                        if ($rel) {
                            $temp = if ($null -ne $rel.Temperature -and $rel.Temperature -gt 0) { "$($rel.Temperature) °C" } else { "Raporlanmıyor" }
                            $wear = if ($null -ne $rel.Wear) { "%$($rel.Wear) aşınma (Kalan Ömür: %$(100 - $rel.Wear))" } else { "Raporlanmıyor" }
                            $hrs  = if ($null -ne $rel.PowerOnHours) { "$($rel.PowerOnHours) saat" } else { "-" }
                            [void]$sb.AppendLine("  Sıcaklık      : $temp  |  Aşınma: $wear")
                            [void]$sb.AppendLine("  Çalışma Saati : $hrs  |  Okuma Hatası: $($rel.ReadErrorsTotal)  |  Yazma Hatası: $($rel.WriteErrorsTotal)")
                        }
                    } catch {}
                }
            } catch {
                [void]$sb.AppendLine("S.M.A.R.T. okunamadı: $($_.Exception.Message)")
            }
            return $sb.ToString()
        } -OnCompleted {
            param($res, $err)
            $storageBox.Text = if ($err -and (-not $res)) { "S.M.A.R.T. hatası: $err" } else { "$res" }
            $statusTxt.Text = "Disk S.M.A.R.T. taraması tamamlandı."
        }
    })

    $bigBtn = $dlg.FindName("BigFoldersBtn")
    $bigBtn.Add_Click({
        $storageBox.Text = "C: sürücüsündeki en büyük klasörler arka planda hesaplanıyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $bigBtn -StatusLabel $statusTxt -BusyText "C: en büyük 15 klasör arka planda taranıyor..." -WorkScript {
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== C: SÜRÜCÜSÜNDE EN ÇOK YER KAPLAYAN İLK 15 KLASÖR ===")
            $roots = @("C:\Users", "C:\Program Files", "C:\Program Files (x86)", "C:\ProgramData", "C:\Windows", "C:\Games")
            $list = New-Object System.Collections.ArrayList
            foreach ($r in $roots) {
                if (-not (Test-Path -LiteralPath $r)) { continue }
                $subs = @(Get-ChildItem -LiteralPath $r -Directory -Force -ErrorAction SilentlyContinue)
                foreach ($s in $subs) {
                    $bytes = 0L
                    try {
                        $m = Get-ChildItem -LiteralPath $s.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
                        if ($m.Sum) { $bytes = [long]$m.Sum }
                    } catch {}
                    if ($bytes -gt 50MB) {
                        [void]$list.Add([PSCustomObject]@{ Path = $s.FullName; Bytes = $bytes })
                    }
                }
            }
            $top15 = $list | Sort-Object Bytes -Descending | Select-Object -First 15
            $rank = 1
            foreach ($it in $top15) {
                $gb = [math]::Round($it.Bytes / 1GB, 2)
                [void]$sb.AppendLine(("  {0,2}. {1,7:N2} GB  —  {2}" -f $rank, $gb, $it.Path))
                $rank++
            }
            return $sb.ToString()
        } -OnCompleted {
            param($res, $err)
            $storageBox.Text = if ($err) { "Tarama hatası: $err" } else { "$res" }
            $statusTxt.Text = "En büyük 15 klasör taraması tamamlandı."
        }
    })
    $dlg.FindName("OpenCDriveBtn").Add_Click({ Start-Process explorer.exe "C:\" })

    # --- TAB 3: PİL SAĞLIĞI & DÖNGÜ ---
    $batScanBtn = $dlg.FindName("BatteryScanBtn")
    $batScanBtn.Add_Click({
        $batteryBox.Text = "Pil sağlığı ve arka plan enerji tüketicileri arka planda okunuyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $batScanBtn -StatusLabel $statusTxt -BusyText "Pil sağlığı ve enerji analizi yapılıyor..." -WorkScript {
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== LAPTOP PİL SAĞLIĞI & DÖNGÜ SAYACI ===")
            $bat = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1
            if (-not $bat) {
                [void]$sb.AppendLine("  Bu bilgisayarda dahili pil algılanmadı (Masaüstü PC).")
            } else {
                $design = 0; $full = 0; $cycles = "Raporlanmıyor"
                try {
                    $sd = Get-CimInstance -Namespace "root\wmi" -ClassName BatteryStaticData -ErrorAction SilentlyContinue | Select-Object -First 1
                    $fc = Get-CimInstance -Namespace "root\wmi" -ClassName BatteryFullChargedCapacity -ErrorAction SilentlyContinue | Select-Object -First 1
                    $cc = Get-CimInstance -Namespace "root\wmi" -ClassName BatteryCycleCount -ErrorAction SilentlyContinue | Select-Object -First 1
                    if ($sd -and $sd.DesignedCapacity) { $design = [double]$sd.DesignedCapacity }
                    if ($fc -and $fc.FullChargedCapacity) { $full = [double]$fc.FullChargedCapacity }
                    if ($cc -and $cc.CycleCount -gt 0) { $cycles = "$($cc.CycleCount) Döngü" }
                } catch {}
                $health = if ($design -gt 0 -and $full -gt 0) { [math]::Round(($full / $design) * 100, 1) } else { "?" }
                [void]$sb.AppendLine("  Pil Adı           : $($bat.Name)")
                [void]$sb.AppendLine("  Mevcut Şarj       : %$($bat.EstimatedChargeRemaining)")
                [void]$sb.AppendLine("  Fabrika Kapasite  : $design mWh")
                [void]$sb.AppendLine("  Güncel Kapasite   : $full mWh")
                [void]$sb.AppendLine("  Pil Sağlığı       : %$health   |   Döngü Sayacı: $cycles")
            }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("=== EN ÇOK CPU / ENERJİ TÜKETEN İLK 10 İŞLEM ===")
            $topProcs = Get-Process -ErrorAction SilentlyContinue | Sort-Object CPU -Descending | Select-Object -First 10
            foreach ($p in $topProcs) {
                $mb = [math]::Round($p.WorkingSet64 / 1MB, 1)
                $cpuSec = if ($p.CPU) { [math]::Round($p.CPU, 1) } else { 0 }
                [void]$sb.AppendLine(("  • {0,-26}  CPU: {1,8:N1} sn   RAM: {2,7:N1} MB" -f $p.ProcessName, $cpuSec, $mb))
            }
            return $sb.ToString()
        } -OnCompleted {
            param($res, $err)
            $batteryBox.Text = if ($err -and (-not $res)) { "Pil analizi hatası: $err" } else { "$res" }
            $statusTxt.Text = "Pil & enerji analizi tamamlandı."
        }
    })

    $batHtmlBtn = $dlg.FindName("BatteryHtmlBtn")
    $batHtmlBtn.Add_Click({
        $outHtml = Join-Path $env:TEMP "winlab-battery-report.html"
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $batHtmlBtn -StatusLabel $statusTxt -BusyText "Windows pil raporu oluşturuluyor..." -Variables @{ OutHtml = $outHtml } -WorkScript {
            Start-Process powercfg.exe -ArgumentList "/batteryreport /output `"$OutHtml`"" -WindowStyle Hidden -Wait -ErrorAction Stop
            return (Test-Path -LiteralPath $OutHtml)
        } -OnCompleted {
            param($res, $err)
            if ($res -eq $true -and (Test-Path -LiteralPath $outHtml)) {
                try { Start-Process $outHtml } catch {}
                $statusTxt.Text = "Windows pil raporu açıldı."
            } else {
                $statusTxt.Text = "Pil raporu oluşturulamadı (Masaüstü PC olabilir)."
            }
        }
    })

    # --- TAB 4: BSOD & ÇÖKME DEDEKTİFİ ---
    $bsodBtn = $dlg.FindName("BsodScanBtn")
    $bsodBtn.Add_Click({
        $bsodBox.Text = "Son 30 günün kritik sistem ve uygulama çökmeleri arka planda taranıyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $bsodBtn -StatusLabel $statusTxt -BusyText "Son 30 günün BSOD & çökme kayıtları taranıyor..." -WorkScript {
            $sb = New-Object System.Text.StringBuilder
            $since = (Get-Date).AddDays(-30)
            [void]$sb.AppendLine("=== MAVİ EKRAN (BSOD) & ÇÖKME DEDEKTİFİ (SON 30 GÜN) ===")
            $dumpDir = "$env:SystemRoot\Minidump"
            $dumps = @()
            if (Test-Path -LiteralPath $dumpDir) {
                $dumps = @(Get-ChildItem -LiteralPath $dumpDir -Filter "*.dmp" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
            }
            [void]$sb.AppendLine("  Minidump Dosyası Sayısı : $($dumps.Count)")
            foreach ($d in ($dumps | Select-Object -First 8)) {
                [void]$sb.AppendLine("    • $($d.Name)  ($($d.LastWriteTime.ToString('dd.MM.yyyy HH:mm')) · $([math]::Round($d.Length/1KB,0)) KB)")
            }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[KRİTİK SİSTEM OLAYLARI (Kernel-Power 41, BugCheck 1001, WHEA, GPU Sürücüsü)]")
            try {
                $sysEv = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; StartTime = $since; Id = @(41, 1001, 6008, 18, 19, 4101) } -MaxEvents 25 -ErrorAction SilentlyContinue)
                if ($sysEv.Count -eq 0) {
                    [void]$sb.AppendLine("  ✓ Son 30 günde kritik BSOD / Kernel-Power / WHEA kaydı bulunmadı.")
                } else {
                    foreach ($e in $sysEv) {
                        $hint = switch ($e.Id) {
                            41   { "Ani Güç Kesintisi / Kilitlenme (PSU, RAM XMP veya Undervolt kaynaklı olabilir)" }
                            1001 { "Mavi Ekran (BugCheck) Çökmesi" }
                            6008 { "Beklenmeyen Kapanma" }
                            18   { "WHEA Donanım Hatası (CPU/RAM kararsızlığı)" }
                            19   { "WHEA Düzeltilmiş Donanım Uyarısı" }
                            4101 { "GPU Sürücüsü Yanıt Vermeyi Kesti (nvlddmkm / amdkmdag)" }
                            default { $e.ProviderName }
                        }
                        $snippet = if ($e.Message) { ($e.Message -replace "`r|`n", " ") } else { "" }
                        if ($snippet.Length -gt 140) { $snippet = $snippet.Substring(0, 140) + "..." }
                        [void]$sb.AppendLine("  • [$($e.TimeCreated.ToString('dd.MM HH:mm'))] ID $($e.Id) — $hint")
                        if ($snippet) { [void]$sb.AppendLine("      $snippet") }
                    }
                }
            } catch {
                [void]$sb.AppendLine("  Sistem günlüğü okunamadı: $($_.Exception.Message)")
            }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[SON UYGULAMA / OYUN ÇÖKMELERİ (Event 1000)]")
            try {
                $appEv = @(Get-WinEvent -FilterHashtable @{ LogName = 'Application'; StartTime = $since; Id = 1000 } -MaxEvents 12 -ErrorAction SilentlyContinue)
                if ($appEv.Count -eq 0) {
                    [void]$sb.AppendLine("  ✓ Son 30 günde uygulama çökmesi kaydı yok.")
                } else {
                    foreach ($e in $appEv) {
                        $firstLine = ($e.Message -split "`n")[0].Trim()
                        [void]$sb.AppendLine("  • [$($e.TimeCreated.ToString('dd.MM HH:mm'))] $firstLine")
                    }
                }
            } catch {}
            return $sb.ToString()
        } -OnCompleted {
            param($res, $err)
            $bsodBox.Text = if ($err -and (-not $res)) { "BSOD analizi hatası: $err" } else { "$res" }
            $statusTxt.Text = "BSOD & Çökme analizi tamamlandı."
        }
    })
    $dlg.FindName("OpenMinidumpBtn").Add_Click({
        $dumpDir = "$env:SystemRoot\Minidump"
        if (Test-Path -LiteralPath $dumpDir) { Start-Process explorer.exe "`"$dumpDir`"" }
        else { [System.Windows.MessageBox]::Show("$dumpDir klasörü henüz oluşmamış (hiç mavi ekran kaydı yok).", "Minidump", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null }
    })

    # --- TAB 5: YENİ BLOAT DEDEKTİFİ (SNAPSHOT) ---
    $snapTakeBtn = $dlg.FindName("SnapTakeBtn")
    $snapTakeBtn.Add_Click({
        $snapBox.Text = "Sistem snapshot'ı arka planda alınıyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $snapTakeBtn -StatusLabel $statusTxt -BusyText "Sistem snapshot'ı kaydediliyor..." -RawOutput -Variables @{ LogDir = $sync.LogDir; SnapFile = $snapFile } -WorkScript {
            [void][System.IO.Directory]::CreateDirectory($LogDir)
            $startups = New-Object System.Collections.ArrayList
            $runPaths = @("HKCU:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run")
            foreach ($rp in $runPaths) {
                if (Test-Path -LiteralPath $rp) {
                    $props = (Get-ItemProperty -LiteralPath $rp -ErrorAction SilentlyContinue).PSObject.Properties | Where-Object { $_.Name -notlike "PS*" }
                    foreach ($p in $props) { [void]$startups.Add("$rp :: $($p.Name) = $($p.Value)") }
                }
            }
            $services = @(Get-Service -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name) ($($_.DisplayName))" })
            $tasks    = @(Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskPath -notlike "\Microsoft\Windows\*" } | ForEach-Object { "$($_.TaskPath)$($_.TaskName)" })
            $snap = [PSCustomObject]@{
                Timestamp = (Get-Date).ToString("dd.MM.yyyy HH:mm:ss")
                Startups  = @($startups)
                Services  = $services
                Tasks     = $tasks
            }
            $snap | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $SnapFile -Encoding UTF8
            return $snap
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $snapMetaTxt.Text = "Son Snapshot: $($res.Timestamp)"
                $snapBox.Text = "✓ Anlık sistem fotoğrafı kaydedildi ($($res.Timestamp)).`n`n  Başlangıç Girdileri : $($res.Startups.Count)`n  Windows Servisleri  : $($res.Services.Count)`n  3. Parti Görevler   : $($res.Tasks.Count)"
                $statusTxt.Text = "Snapshot kaydedildi."
                Write-DebloatLog -Level "OK" -Message "Sistem snapshot kaydedildi ($($res.Services.Count) servis, $($res.Tasks.Count) görev)."
            } else {
                $snapBox.Text = "Snapshot hatası: $err"
            }
        }
    })

    $snapCompareBtn = $dlg.FindName("SnapCompareBtn")
    $snapCompareBtn.Add_Click({
        if (-not (Test-Path -LiteralPath $snapFile)) {
            [System.Windows.MessageBox]::Show("Önce 'Anlık Fotoğraf (Snapshot) Kaydet' butonuyla temel bir kayıt oluşturun.", "Snapshot Yok", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            return
        }
        $snapBox.Text = "Mevcut sistem son snapshot ile arka planda karşılaştırılıyor..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $snapCompareBtn -StatusLabel $statusTxt -BusyText "Snapshot karşılaştırılıyor..." -Variables @{ SnapFile = $snapFile } -WorkScript {
            $old = Get-Content -LiteralPath $SnapFile -Raw -Encoding UTF8 | ConvertFrom-Json -ErrorAction Stop
            $startups = New-Object System.Collections.ArrayList
            $runPaths = @("HKCU:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run")
            foreach ($rp in $runPaths) {
                if (Test-Path -LiteralPath $rp) {
                    $props = (Get-ItemProperty -LiteralPath $rp -ErrorAction SilentlyContinue).PSObject.Properties | Where-Object { $_.Name -notlike "PS*" }
                    foreach ($p in $props) { [void]$startups.Add("$rp :: $($p.Name) = $($p.Value)") }
                }
            }
            $curServices = @(Get-Service -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name) ($($_.DisplayName))" })
            $curTasks    = @(Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskPath -notlike "\Microsoft\Windows\*" } | ForEach-Object { "$($_.TaskPath)$($_.TaskName)" })
            $curTime     = (Get-Date).ToString("dd.MM.yyyy HH:mm:ss")

            $newStartups = @($startups | Where-Object { $old.Startups -notcontains $_ })
            $newServices = @($curServices | Where-Object { $old.Services -notcontains $_ })
            $newTasks    = @($curTasks    | Where-Object { $old.Tasks    -notcontains $_ })

            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== YENİ BLOAT DEDEKTİFİ (SNAPSHOT KARŞILAŞTIRMASI) ===")
            [void]$sb.AppendLine("Temel Snapshot Tarihi : $($old.Timestamp)")
            [void]$sb.AppendLine("Karşılaştırma Tarihi  : $curTime")
            [void]$sb.AppendLine("Özet: +$($newStartups.Count) Yeni Başlangıç  ·  +$($newServices.Count) Yeni Servis  ·  +$($newTasks.Count) Yeni Görev")
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[YENİ EKLENEN BAŞLANGIÇ PROGRAMLARI ($($newStartups.Count))]")
            if ($newStartups.Count -eq 0) { [void]$sb.AppendLine("  ✓ Yok") } else { foreach ($x in $newStartups) { [void]$sb.AppendLine("  + $x") } }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[YENİ EKLENEN SERVİSLER ($($newServices.Count))]")
            if ($newServices.Count -eq 0) { [void]$sb.AppendLine("  ✓ Yok") } else { foreach ($x in $newServices) { [void]$sb.AppendLine("  + $x") } }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[YENİ EKLENEN ZAMANLANMIŞ GÖREVLER ($($newTasks.Count))]")
            if ($newTasks.Count -eq 0) { [void]$sb.AppendLine("  ✓ Yok") } else { foreach ($x in $newTasks) { [void]$sb.AppendLine("  + $x") } }
            return $sb.ToString()
        } -OnCompleted {
            param($res, $err)
            $snapBox.Text = if ($err -and (-not $res)) { "Snapshot okunamadı: $err" } else { "$res" }
            $statusTxt.Text = "Snapshot karşılaştırması tamamlandı."
        }
    })

    # ==========================================================================
    # TAB 6: ÖNCE / SONRA PERFORMANS KARNESİ (FAZ 3 #1)
    # ==========================================================================
    $benchSaveBeforeBtn   = $dlg.FindName("BenchSaveBeforeBtn")
    $benchMeasureAfterBtn = $dlg.FindName("BenchMeasureAfterBtn")
    $benchRefreshBtn      = $dlg.FindName("BenchRefreshBtn")
    $benchMetaTxt         = $dlg.FindName("BenchMetaTxt")
    $benchComparePanel    = $dlg.FindName("BenchComparePanel")
    $benchHistoryBox      = $dlg.FindName("BenchHistoryBox")

    $renderBenchStore = {
        param($Store, $CurrentSnap)
        $benchComparePanel.Children.Clear()
        $histArr = if ($Store -and $Store.history) { @($Store.history) } else { @() }
        $bl = if ($Store) { $Store.baseline } else { $null }

        $sbH = New-Object System.Text.StringBuilder
        if ($histArr.Count -eq 0) {
            [void]$sbH.AppendLine("Henüz kaydedilmiş ölçüm yok. Önce '1. Önce Kaydet (Baseline)' ile temel ölçümü kaydedin.")
        } else {
            for ($idx = $histArr.Count - 1; $idx -ge 0; $idx--) {
                $h = $histArr[$idx]
                $bDisp = if ($null -ne $h.BootSec) { "$($h.BootSec)s" } else { "-" }
                $pDisp = if ($null -ne $h.AvgPingMs) { "$($h.AvgPingMs)ms" } else { "-" }
                [void]$sbH.AppendLine("[$($h.DisplayTime)] $($h.Label) — Boot: $bDisp · Boş RAM: $($h.FreeRamMB) MB · İşlem: $($h.ProcessCount) · Servis: $($h.RunningServiceCount) · Ping: $pDisp")
            }
        }
        $benchHistoryBox.Text = $sbH.ToString()

        if (-not $bl) {
            $benchMetaTxt.Text = "Baseline yok ($($histArr.Count) geçmiş kayıt)"
            $empty = New-Object System.Windows.Controls.TextBlock
            $empty.Text = "Karşılaştırma için önce '1. Önce Kaydet (Baseline)' butonuna basın; ayarlarınızı uyguladıktan sonra '2. Sonra Ölç & Karşılaştır' ile farkı görün."
            $empty.Foreground = $br["Sub"]; $empty.FontSize = 12; $empty.TextWrapping = "Wrap"; $empty.Margin = New-Object System.Windows.Thickness(6, 16, 6, 0)
            [void]$benchComparePanel.Children.Add($empty)
            return
        }

        $targetSnap = if ($CurrentSnap) { $CurrentSnap } elseif ($histArr.Count -gt 0) { $histArr[$histArr.Count - 1] } else { $bl }
        $benchMetaTxt.Text = "Baseline: $($bl.DisplayTime)  |  Son Ölçüm: $($targetSnap.DisplayTime)"

        $cmpRows = @(Compare-PerfBenchmarks -Baseline $bl -Current $targetSnap)
        foreach ($cr in $cmpRows) {
            $rowBd = New-Object System.Windows.Controls.Border
            $rowBd.Background      = $br["CardBg"]
            $rowBd.BorderBrush     = $br["CardBd"]
            $rowBd.BorderThickness = New-Object System.Windows.Thickness(1)
            $rowBd.CornerRadius    = New-Object System.Windows.CornerRadius(5)
            $rowBd.Padding         = New-Object System.Windows.Thickness(10, 8, 10, 8)
            $rowBd.Margin          = New-Object System.Windows.Thickness(0, 0, 0, 5)

            $g = New-Object System.Windows.Controls.Grid
            $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
            $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(150)
            $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = New-Object System.Windows.GridLength(150)
            $c3 = New-Object System.Windows.Controls.ColumnDefinition; $c3.Width = New-Object System.Windows.GridLength(155)
            [void]$g.ColumnDefinitions.Add($c0); [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2); [void]$g.ColumnDefinitions.Add($c3)

            $t0 = New-Object System.Windows.Controls.TextBlock; $t0.Text = $cr.Metric; $t0.FontWeight = "Medium"; $t0.Foreground = $br["Text"]; $t0.VerticalAlignment = "Center"
            $t1 = New-Object System.Windows.Controls.TextBlock; $t1.Text = $cr.BeforeText; $t1.Foreground = $br["Sub"]; $t1.VerticalAlignment = "Center"
            $t2 = New-Object System.Windows.Controls.TextBlock; $t2.Text = $cr.AfterText; $t2.FontWeight = "SemiBold"; $t2.Foreground = $br["Text"]; $t2.VerticalAlignment = "Center"

            $dBd = New-Object System.Windows.Controls.Border
            $dBd.CornerRadius = New-Object System.Windows.CornerRadius(4); $dBd.BorderThickness = New-Object System.Windows.Thickness(1)
            $dBd.Padding = New-Object System.Windows.Thickness(8, 2, 8, 2); $dBd.HorizontalAlignment = "Left"; $dBd.VerticalAlignment = "Center"
            $dTxt = New-Object System.Windows.Controls.TextBlock; $dTxt.Text = $cr.DeltaText; $dTxt.FontSize = 11.5; $dTxt.FontWeight = "SemiBold"
            switch ($cr.Direction) {
                "Improved" { $dBd.Background = $br["OkBg"]; $dBd.BorderBrush = $br["OkBd"]; $dTxt.Foreground = $br["OkFg"] }
                "Worsened" { $dBd.Background = $br["ErrBg"]; $dBd.BorderBrush = $br["ErrBd"]; $dTxt.Foreground = $br["ErrFg"] }
                default    { $dBd.Background = $br["SurfaceBg"]; $dBd.BorderBrush = $br["Border"]; $dTxt.Foreground = $br["Sub"] }
            }
            $dBd.Child = $dTxt

            [System.Windows.Controls.Grid]::SetColumn($t0, 0); [void]$g.Children.Add($t0)
            [System.Windows.Controls.Grid]::SetColumn($t1, 1); [void]$g.Children.Add($t1)
            [System.Windows.Controls.Grid]::SetColumn($t2, 2); [void]$g.Children.Add($t2)
            [System.Windows.Controls.Grid]::SetColumn($dBd, 3); [void]$g.Children.Add($dBd)
            $rowBd.Child = $g
            [void]$benchComparePanel.Children.Add($rowBd)
        }
    }

    $runBenchCapture = {
        param([bool]$AsBaseline, $TriggerBtn)
        $lbl = if ($AsBaseline) { "Önce (Baseline)" } else { "Sonra (Karşılaştırma)" }
        $fnMap = & $packFuncs @("Get-PerfBenchmarkSnapshot", "Get-PerfBenchmarkStore", "Save-PerfBenchmarkEntry")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $TriggerBtn -StatusLabel $statusTxt -BusyText "$lbl ölçümü alınıyor (Boot, RAM, Süreç, Servis, Ping)..." -RawOutput -Variables @{
            FnMap      = $fnMap
            BenchFile  = $benchFile
            AsBaseline = $AsBaseline
            Lbl        = $lbl
        } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $snap  = Get-PerfBenchmarkSnapshot -Label $Lbl
            $store = Save-PerfBenchmarkEntry -FilePath $BenchFile -Snapshot $snap -AsBaseline:$AsBaseline
            return [PSCustomObject]@{ Snapshot = $snap; Store = $store }
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                & $renderBenchStore $res.Store $res.Snapshot
                $statusTxt.Text = "$lbl ölçümü kaydedildi ($($res.Snapshot.DisplayTime))."
                Write-DebloatLog -Level "OK" -Message "Performans Karnesi [$lbl] kaydedildi -> RAM: $($res.Snapshot.FreeRamMB) MB boş, İşlem: $($res.Snapshot.ProcessCount), Servis: $($res.Snapshot.RunningServiceCount)."
            } else {
                $statusTxt.Text = "Ölçüm hatası: $err"
            }
        }
    }

    $benchSaveBeforeBtn.Add_Click({ & $runBenchCapture $true $benchSaveBeforeBtn })
    $benchMeasureAfterBtn.Add_Click({ & $runBenchCapture $false $benchMeasureAfterBtn })
    $benchRefreshBtn.Add_Click({
        $st = Get-PerfBenchmarkStore -FilePath $benchFile
        & $renderBenchStore $st $null
        $statusTxt.Text = "Performans karnesi geçmişi yenilendi."
    })

    # ==========================================================================
    # TAB 7: EVENT VIEWER TÜRKÇE ÇEVİRMENİ (FAZ 3 #2)
    # ==========================================================================
    $evDaysCombo  = $dlg.FindName("EvDaysCombo")
    $evViewCombo  = $dlg.FindName("EvViewCombo")
    $evScanBtn    = $dlg.FindName("EvScanBtn")
    $evSummaryTxt = $dlg.FindName("EvSummaryTxt")
    $evListPanel  = $dlg.FindName("EvListPanel")

    foreach ($dOpt in @("Son 7 Gün", "Son 14 Gün", "Son 30 Gün")) { [void]$evDaysCombo.Items.Add($dOpt) }
    $evDaysCombo.SelectedIndex = 1
    foreach ($vOpt in @("Gruplanmış Özet", "Kronolojik Liste")) { [void]$evViewCombo.Items.Add($vOpt) }
    $evViewCombo.SelectedIndex = 0

    $evLastResult = @{ Data = $null }

    $renderEvList = {
        $evListPanel.Children.Clear()
        $data = $evLastResult.Data
        if (-not $data) { return }

        $isGrouped = ($evViewCombo.SelectedIndex -eq 0)
        $items = if ($isGrouped) { @($data.SummaryGroups) } else { @($data.RecentEntries) }
        if ($items.Count -eq 0) {
            $ok = New-Object System.Windows.Controls.TextBlock
            $ok.Text = "✓ Seçili dönemde kritik veya hata düzeyinde sistem/uygulama olayı bulunmadı."
            $ok.Foreground = $br["OkFg"]; $ok.FontSize = 12.5; $ok.Margin = New-Object System.Windows.Thickness(4, 16, 4, 0)
            [void]$evListPanel.Children.Add($ok)
            return
        }

        foreach ($it in $items) {
            $card = New-Object System.Windows.Controls.Border
            $card.Background = $br["CardBg"]; $card.BorderBrush = $br["CardBd"]; $card.BorderThickness = New-Object System.Windows.Thickness(1)
            $card.CornerRadius = New-Object System.Windows.CornerRadius(6); $card.Padding = New-Object System.Windows.Thickness(12, 9, 12, 9)
            $card.Margin = New-Object System.Windows.Thickness(0, 0, 0, 6)

            $sp = New-Object System.Windows.Controls.StackPanel

            $topDock = New-Object System.Windows.Controls.DockPanel; $topDock.LastChildFill = $false
            $leftHdr = New-Object System.Windows.Controls.StackPanel; $leftHdr.Orientation = "Horizontal"
            $lvlBd = New-Object System.Windows.Controls.Border
            $lvlBd.CornerRadius = New-Object System.Windows.CornerRadius(4); $lvlBd.BorderThickness = New-Object System.Windows.Thickness(1)
            $lvlBd.Padding = New-Object System.Windows.Thickness(6, 1, 6, 1); $lvlBd.Margin = New-Object System.Windows.Thickness(0, 0, 8, 0)
            $lvlTxt = New-Object System.Windows.Controls.TextBlock; $lvlTxt.FontSize = 10.5; $lvlTxt.FontWeight = "Bold"
            if ($it.LevelText -eq "KRİTİK") {
                $lvlBd.Background = $br["ErrBg"]; $lvlBd.BorderBrush = $br["ErrBd"]; $lvlTxt.Foreground = $br["ErrFg"]
            } else {
                $lvlBd.Background = $br["WarnBg"]; $lvlBd.BorderBrush = $br["WarnBd"]; $lvlTxt.Foreground = $br["WarnFg"]
            }
            $cntSuffix = if ($isGrouped) { " ×$($it.Count)" } else { "" }
            $lvlTxt.Text = "$($it.LevelText)$cntSuffix"
            $lvlBd.Child = $lvlTxt
            [void]$leftHdr.Children.Add($lvlBd)

            $title = New-Object System.Windows.Controls.TextBlock
            $title.Text = "[$($it.Category)]  $($it.Provider) (ID: $($it.EventId))"
            $title.FontSize = 12.5; $title.FontWeight = "SemiBold"; $title.Foreground = $br["Text"]; $title.VerticalAlignment = "Center"
            [void]$leftHdr.Children.Add($title)
            [System.Windows.Controls.DockPanel]::SetDock($leftHdr, "Left")
            [void]$topDock.Children.Add($leftHdr)

            $dtTxt = New-Object System.Windows.Controls.TextBlock
            $dtTxt.Text = if ($isGrouped) { "Son: $($it.LatestDate)" } else { $it.Date }
            $dtTxt.FontSize = 11; $dtTxt.Foreground = $br["Sub"]; $dtTxt.VerticalAlignment = "Center"
            [System.Windows.Controls.DockPanel]::SetDock($dtTxt, "Right")
            [void]$topDock.Children.Add($dtTxt)
            [void]$sp.Children.Add($topDock)

            $tWhat = New-Object System.Windows.Controls.TextBlock
            $tWhat.Text = "Ne Oldu: $($it.WhatHappened)"; $tWhat.FontSize = 12; $tWhat.Foreground = $br["Text"]; $tWhat.TextWrapping = "Wrap"; $tWhat.Margin = New-Object System.Windows.Thickness(0, 5, 0, 2)
            $tCause = New-Object System.Windows.Controls.TextBlock
            $tCause.Text = "Olası Sebep: $($it.LikelyCause)"; $tCause.FontSize = 11.5; $tCause.Foreground = $br["Sub"]; $tCause.TextWrapping = "Wrap"
            [void]$sp.Children.Add($tWhat)
            [void]$sp.Children.Add($tCause)

            $card.Child = $sp
            [void]$evListPanel.Children.Add($card)
        }
    }

    $evViewCombo.Add_SelectionChanged({ & $renderEvList })
    $evScanBtn.Add_Click({
        $days = switch ($evDaysCombo.SelectedIndex) { 0 { 7 } 2 { 30 } default { 14 } }
        $evSummaryTxt.Text = "Event Viewer son $days gün taranıyor..."
        $fnMap = & $packFuncs @("Get-TranslatedEventLogs")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $evScanBtn -StatusLabel $statusTxt -BusyText "Event Viewer (System & Application) Türkçe çevriliyor..." -RawOutput -Variables @{
            FnMap = $fnMap
            Days  = $days
        } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-TranslatedEventLogs -Days $Days -MaxPerLog 120)
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $evLastResult.Data = $res
                $evSummaryTxt.Text = "$($res.TotalScanned) olay · $($res.CriticalCount) Kritik · $($res.ErrorCount) Hata ($($res.SummaryGroups.Count) benzersiz tür)"
                & $renderEvList
                $statusTxt.Text = "Event Viewer Türkçe çevirisi tamamlandı."
            } else {
                $evSummaryTxt.Text = "Tarama hatası: $err"
            }
        }
    })

    # ==========================================================================
    # TAB 8: TEK TIK HTML "PC SAĞLIK RAPORU" (FAZ 3 #3)
    # ==========================================================================
    $chkHtmlOpenAfter    = $dlg.FindName("ChkHtmlOpenAfter")
    $htmlBuildBtn        = $dlg.FindName("HtmlBuildBtn")
    $htmlOpenLastBtn     = $dlg.FindName("HtmlOpenLastBtn")
    $htmlReportStatusTxt = $dlg.FindName("HtmlReportStatusTxt")
    $lastHtmlState       = @{ Path = "" }

    $htmlBuildBtn.Add_Click({
        $sfd = New-Object System.Windows.Forms.SaveFileDialog
        $sfd.Filter = "HTML PC Sağlık Raporu (*.html)|*.html"
        $sfd.FileName = "PC_Saglik_Raporu_$(Get-Date -Format 'yyyyMMdd_HHmm').html"
        if ($sfd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

        $outPath  = $sfd.FileName
        $openNow  = [bool]$chkHtmlOpenAfter.IsChecked
        $histFile = Join-Path $sync.LogDir "applied-history.json"
        $fnMap    = & $packFuncs @(
            "Invoke-DiagExternalCmd", "ConvertTo-SafeHtml", "Get-PerfBenchmarkSnapshot",
            "Get-PerfBenchmarkStore", "Compare-PerfBenchmarks", "Get-TranslatedEventLogs",
            "Get-VbsAndBcdState", "Get-HiddenCpuPowerSettings", "Build-PcHealthHtmlReport"
        )

        $htmlReportStatusTxt.Text = "Kapsamlı PC Sağlık Raporu arka planda derleniyor (Donanım + S.M.A.R.T. + Event + Güç/VBS + Karne)..."
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $htmlBuildBtn -StatusLabel $statusTxt -BusyText "Statik HTML PC Sağlık Raporu oluşturuluyor..." -RawOutput -Variables @{
            FnMap     = $fnMap
            OutPath   = $outPath
            BenchFile = $benchFile
            HistFile  = $histFile
            AppVer    = $sync.BuildDate
        } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $html = Build-PcHealthHtmlReport -BenchmarkFilePath $BenchFile -AppliedHistoryFilePath $HistFile -AppVersion $AppVer
            $utf8Bom = New-Object System.Text.UTF8Encoding($true)
            [System.IO.File]::WriteAllText($OutPath, $html, $utf8Bom)
            $szKB = [math]::Round(((Get-Item -LiteralPath $OutPath).Length / 1KB), 1)
            return [PSCustomObject]@{ Path = $OutPath; SizeKB = $szKB }
        } -OnCompleted {
            param($res, $err)
            if ($res) {
                $lastHtmlState.Path = $res.Path
                $htmlOpenLastBtn.IsEnabled = $true
                $htmlReportStatusTxt.Text = "✓ PC Sağlık Raporu kaydedildi ($($res.SizeKB) KB, JS'siz statik HTML): $($res.Path)"
                $statusTxt.Text = "HTML PC Sağlık Raporu kaydedildi."
                Write-DebloatLog -Level "OK" -Message "HTML PC Sağlık Raporu oluşturuldu: $($res.Path)"
                if ($openNow) { try { Start-Process $res.Path } catch { } }
            } else {
                $htmlReportStatusTxt.Text = "HTML rapor oluşturma hatası: $err"
                $statusTxt.Text = "HTML rapor oluşturulamadı."
            }
        }
    })
    $htmlOpenLastBtn.Add_Click({
        if ($lastHtmlState.Path -and (Test-Path -LiteralPath $lastHtmlState.Path)) {
            try { Start-Process $lastHtmlState.Path } catch { }
        }
    })

    # ==========================================================================
    # TAB 9: MODERN STANDBY & UYKU SIZINTISI ANALİZCİSİ (FAZ 3 #4)
    # ==========================================================================
    $sleepScanBtn   = $dlg.FindName("SleepScanBtn")
    $sleepModeBadge = $dlg.FindName("SleepModeBadge")
    $sleepModeTxt   = $dlg.FindName("SleepModeTxt")
    $sleepReportBox = $dlg.FindName("SleepReportBox")

    $sleepScanBtn.Add_Click({
        $sleepReportBox.Text = "powercfg /a, /lastwake, /devicequery wake_armed, /waketimers ve SleepStudy arka planda analiz ediliyor..."
        $fnMap = & $packFuncs @("Invoke-DiagExternalCmd", "Get-SleepWakeAnalysis")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $sleepScanBtn -StatusLabel $statusTxt -BusyText "Modern Standby & uyku sızıntısı analiz ediliyor..." -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-SleepWakeAnalysis)
        } -OnCompleted {
            param($res, $err)
            if (-not $res) {
                $sleepReportBox.Text = "Uyku analizi hatası: $err"
                return
            }
            $sleepModeTxt.Text = $res.SleepMode
            if ($res.IsModernStandby) {
                $sleepModeBadge.Background = $br["WarnBg"]; $sleepModeBadge.BorderBrush = $br["WarnBd"]; $sleepModeTxt.Foreground = $br["WarnFg"]
            } else {
                $sleepModeBadge.Background = $br["OkBg"]; $sleepModeBadge.BorderBrush = $br["OkBd"]; $sleepModeTxt.Foreground = $br["OkFg"]
            }

            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("=== MODERN STANDBY & UYKU SIZINTISI ANALİZİ ===")
            [void]$sb.AppendLine("Sistem Uyku Modu : $($res.SleepMode)")
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[UYANDIRMAYA YETKİLİ AYGITLAR (wake_armed — $($res.ArmedDevices.Count) adet)]")
            if ($res.ArmedDevices.Count -eq 0) {
                [void]$sb.AppendLine("  ✓ Uykudan uyandırmaya yetkili harici aygıt yok.")
            } else {
                foreach ($d in $res.ArmedDevices) { [void]$sb.AppendLine("  • $d") }
            }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[SON UYANDIRAN KAYNAK (powercfg /lastwake)]")
            if ($res.LastWakeLines.Count -eq 0) { [void]$sb.AppendLine("  Kayıt yok.") }
            else { foreach ($l in $res.LastWakeLines) { [void]$sb.AppendLine("  $l") } }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[AKTİF UYANDIRMA ZAMANLAYICILARI (powercfg /waketimers)]")
            if ($res.WakeTimerLines.Count -eq 0) { [void]$sb.AppendLine("  Aktif uyandırma zamanlayıcısı yok.") }
            else { foreach ($l in $res.WakeTimerLines) { [void]$sb.AppendLine("  $l") } }
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[SLEEPSTUDY ÖZETİ]")
            [void]$sb.AppendLine("  $($res.SleepStudySummary)")
            [void]$sb.AppendLine("")
            [void]$sb.AppendLine("[SADE TÜRKÇE ÖNERİLER]")
            foreach ($tp in $res.Tips) { [void]$sb.AppendLine("  • $tp") }

            $sleepReportBox.Text = $sb.ToString()
            $statusTxt.Text = "Uyku & sızıntı analizi tamamlandı."
        }
    })

    # ==========================================================================
    # TAB 10: RAM SIZINTISI İZLEYİCİ (FAZ 3 #5)
    # ==========================================================================
    $ramIntervalCombo = $dlg.FindName("RamIntervalCombo")
    $ramSortCombo     = $dlg.FindName("RamSortCombo")
    $ramToggleBtn     = $dlg.FindName("RamToggleBtn")
    $ramSampleNowBtn  = $dlg.FindName("RamSampleNowBtn")
    $ramMetaTxt       = $dlg.FindName("RamMetaTxt")
    $ramProcList      = $dlg.FindName("RamProcList")
    $ramRestartBtn    = $dlg.FindName("RamRestartBtn")
    $ramKillBtn       = $dlg.FindName("RamKillBtn")

    foreach ($iv in @("10 saniye", "30 saniye")) { [void]$ramIntervalCombo.Items.Add($iv) }
    $ramIntervalCombo.SelectedIndex = 0
    foreach ($so in @("En Çok Büyüyen (Δ +MB)", "En Çok RAM Kullanan (MB)")) { [void]$ramSortCombo.Items.Add($so) }
    $ramSortCombo.SelectedIndex = 0

    $ramState = @{
        Running     = $false
        BusySample  = $false
        BaselineMap = @{}
        SampleCount = 0
        LastItems   = @()
        Timer       = (New-Object System.Windows.Threading.DispatcherTimer)
    }

    $renderRamList = {
        $prevKey = if ($ramProcList.SelectedItem -and $ramProcList.SelectedItem.Tag) { $ramProcList.SelectedItem.Tag.Key } else { "" }
        $ramProcList.Items.Clear()
        $sortByDelta = ($ramSortCombo.SelectedIndex -eq 0)
        $sorted = if ($sortByDelta) {
            @($ramState.LastItems | Sort-Object -Property @{ Expression = { $_.DeltaMB }; Descending = $true }, @{ Expression = { $_.CurMB }; Descending = $true } | Select-Object -First 40)
        } else {
            @($ramState.LastItems | Sort-Object -Property @{ Expression = { $_.CurMB }; Descending = $true } | Select-Object -First 40)
        }

        foreach ($r in $sorted) {
            $lbi = New-Object System.Windows.Controls.ListBoxItem
            $lbi.Tag = $r
            $g = New-Object System.Windows.Controls.Grid
            $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
            $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(70)
            $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = New-Object System.Windows.GridLength(95)
            $c3 = New-Object System.Windows.Controls.ColumnDefinition; $c3.Width = New-Object System.Windows.GridLength(95)
            $c4 = New-Object System.Windows.Controls.ColumnDefinition; $c4.Width = New-Object System.Windows.GridLength(95)
            $c5 = New-Object System.Windows.Controls.ColumnDefinition; $c5.Width = New-Object System.Windows.GridLength(115)
            [void]$g.ColumnDefinitions.Add($c0); [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)
            [void]$g.ColumnDefinitions.Add($c3); [void]$g.ColumnDefinitions.Add($c4); [void]$g.ColumnDefinitions.Add($c5)

            $tName = New-Object System.Windows.Controls.TextBlock; $tName.Text = $r.Name; $tName.FontWeight = "Medium"; $tName.Foreground = $br["Text"]; $tName.TextTrimming = "CharacterEllipsis"
            $tPid  = New-Object System.Windows.Controls.TextBlock; $tPid.Text  = "$($r.Id)"; $tPid.Foreground = $br["Sub"]
            $tBase = New-Object System.Windows.Controls.TextBlock; $tBase.Text = "$($r.BaseMB) MB"; $tBase.Foreground = $br["Sub"]
            $tCur  = New-Object System.Windows.Controls.TextBlock; $tCur.Text  = "$($r.CurMB) MB"; $tCur.FontWeight = "SemiBold"; $tCur.Foreground = $br["Text"]

            $dSign = if ($r.DeltaMB -gt 0) { "+" } else { "" }
            $tDel  = New-Object System.Windows.Controls.TextBlock; $tDel.Text = "${dSign}$($r.DeltaMB) MB"; $tDel.FontWeight = "SemiBold"
            $tDel.Foreground = if ($r.DeltaMB -ge 25) { $br["ErrFg"] } elseif ($r.DeltaMB -ge 5) { $br["WarnFg"] } elseif ($r.DeltaMB -lt 0) { $br["OkFg"] } else { $br["Sub"] }

            $tProt = New-Object System.Windows.Controls.TextBlock; $tProt.FontSize = 11
            switch ($r.Policy) {
                "Protected"   { $tProt.Text = "🔒 Sistem Korumalı"; $tProt.Foreground = $br["Sub"] }
                "RestartOnly" { $tProt.Text = "↻ Yeniden Başlat"; $tProt.Foreground = $br["WarnFg"] }
                default       { $tProt.Text = "Kullanıcı Süreci"; $tProt.Foreground = $br["OkFg"] }
            }

            [System.Windows.Controls.Grid]::SetColumn($tName, 0); [void]$g.Children.Add($tName)
            [System.Windows.Controls.Grid]::SetColumn($tPid,  1); [void]$g.Children.Add($tPid)
            [System.Windows.Controls.Grid]::SetColumn($tBase, 2); [void]$g.Children.Add($tBase)
            [System.Windows.Controls.Grid]::SetColumn($tCur,  3); [void]$g.Children.Add($tCur)
            [System.Windows.Controls.Grid]::SetColumn($tDel,  4); [void]$g.Children.Add($tDel)
            [System.Windows.Controls.Grid]::SetColumn($tProt, 5); [void]$g.Children.Add($tProt)

            $lbi.Content = $g
            $idxAdded = $ramProcList.Items.Add($lbi)
            if ($prevKey -and $r.Key -eq $prevKey) { $ramProcList.SelectedIndex = $idxAdded }
        }
    }

    $takeRamSampleAsync = {
        if ($ramState.BusySample) { return }
        $ramState.BusySample = $true
        $fnMap = & $packFuncs @("Get-RamProcessSample", "Test-ProtectedSystemProcess")
        $curPid = $PID
        Invoke-UiAsyncTask -OwnerWindow $dlg -RawOutput -Variables @{ FnMap = $fnMap; CurPid = $curPid } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $smp = Get-RamProcessSample
            $enriched = New-Object System.Collections.ArrayList
            foreach ($p in $smp.Processes) {
                $pol = Test-ProtectedSystemProcess -ProcessName $p.Name -ProcessId $p.Id -CurrentPid $CurPid
                [void]$enriched.Add([PSCustomObject]@{
                    Key     = $p.Key
                    Id      = $p.Id
                    Name    = $p.Name
                    CurMB   = $p.RamMB
                    ExePath = $p.ExePath
                    Policy  = $pol
                })
            }
            return [PSCustomObject]@{
                SampleTime = $smp.SampleTime
                UsedRamMB  = $smp.UsedRamMB
                TotalRamMB = $smp.TotalRamMB
                UsedRamPct = $smp.UsedRamPct
                Processes  = @($enriched)
            }
        } -OnCompleted {
            param($res, $err)
            $ramState.BusySample = $false
            if (-not $res) { return }
            $ramState.SampleCount++
            $list = New-Object System.Collections.ArrayList
            foreach ($p in $res.Processes) {
                if (-not $ramState.BaselineMap.ContainsKey($p.Key)) {
                    $ramState.BaselineMap[$p.Key] = $p.CurMB
                }
                $baseVal = [double]$ramState.BaselineMap[$p.Key]
                $delta   = [math]::Round(($p.CurMB - $baseVal), 1)
                [void]$list.Add([PSCustomObject]@{
                    Key     = $p.Key
                    Id      = $p.Id
                    Name    = $p.Name
                    BaseMB  = $baseVal
                    CurMB   = $p.CurMB
                    DeltaMB = $delta
                    ExePath = $p.ExePath
                    Policy  = $p.Policy
                })
            }
            $ramState.LastItems = @($list)
            $ramMetaTxt.Text = "Örnek #$($ramState.SampleCount) ($($res.SampleTime)) · Sistem RAM: $($res.UsedRamMB)/$($res.TotalRamMB) MB (%$($res.UsedRamPct))"
            & $renderRamList
        }
    }

    $ramState.Timer.Add_Tick({ & $takeRamSampleAsync })
    $ramSortCombo.Add_SelectionChanged({ & $renderRamList })
    $ramSampleNowBtn.Add_Click({ & $takeRamSampleAsync })

    $ramToggleBtn.Add_Click({
        if (-not $ramState.Running) {
            $sec = if ($ramIntervalCombo.SelectedIndex -eq 1) { 30 } else { 10 }
            $ramState.BaselineMap = @{}
            $ramState.SampleCount = 0
            $ramState.Running     = $true
            $ramState.Timer.Interval = [TimeSpan]::FromSeconds($sec)
            $ramState.Timer.Start()
            $ramToggleBtn.Content = "■ İzlemeyi Durdur"
            $statusTxt.Text = "RAM sızıntısı izleme başlatıldı (her $sec sn)."
            & $takeRamSampleAsync
        } else {
            $ramState.Timer.Stop()
            $ramState.Running = $false
            $ramToggleBtn.Content = "▶ İzlemeyi Başlat"
            $statusTxt.Text = "RAM sızıntısı izleme durduruldu."
        }
    })

    $ramProcList.Add_SelectionChanged({
        $sel = $ramProcList.SelectedItem
        if (-not $sel -or -not $sel.Tag) {
            $ramKillBtn.IsEnabled = $false
            $ramRestartBtn.IsEnabled = $false
            return
        }
        $pol = $sel.Tag.Policy
        $ramKillBtn.IsEnabled    = ($pol -eq "KillOrRestart")
        $ramRestartBtn.IsEnabled = ($pol -eq "KillOrRestart" -or $pol -eq "RestartOnly")
    })

    $ramKillBtn.Add_Click({
        $sel = $ramProcList.SelectedItem
        if (-not $sel -or -not $sel.Tag) { return }
        $it = $sel.Tag
        if ($it.Policy -ne "KillOrRestart") { return }
        $ans = [System.Windows.MessageBox]::Show("'$($it.Name)' (PID $($it.Id), $($it.CurMB) MB) sürecini kapatmak istiyor musunuz?`nKaydedilmemiş veriler kaybolabilir.", "Süreci Kapat Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        try {
            Stop-Process -Id $it.Id -Force -ErrorAction Stop
            $statusTxt.Text = "Süreç kapatıldı: $($it.Name) (PID $($it.Id))"
            Write-DebloatLog -Level "OK" -Message "[RAM İzleyici] Süreç kapatıldı: $($it.Name) (PID $($it.Id))"
            & $takeRamSampleAsync
        } catch {
            [System.Windows.MessageBox]::Show("Süreç kapatılamadı: $($_.Exception.Message)", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
        }
    })

    $ramRestartBtn.Add_Click({
        $sel = $ramProcList.SelectedItem
        if (-not $sel -or -not $sel.Tag) { return }
        $it = $sel.Tag
        if ($it.Policy -eq "Protected") { return }
        $ans = [System.Windows.MessageBox]::Show("'$($it.Name)' (PID $($it.Id)) sürecini yeniden başlatmak istiyor musunuz?", "Yeniden Başlat Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        try {
            $exe = if ($it.Name -ieq "explorer") { "explorer.exe" } else { $it.ExePath }
            Stop-Process -Id $it.Id -Force -ErrorAction Stop
            Start-Sleep -Milliseconds 400
            if ($exe) { Start-Process -FilePath $exe -ErrorAction SilentlyContinue }
            $statusTxt.Text = "Süreç yeniden başlatıldı: $($it.Name)"
            Write-DebloatLog -Level "OK" -Message "[RAM İzleyici] Süreç yeniden başlatıldı: $($it.Name)"
            & $takeRamSampleAsync
        } catch {
            [System.Windows.MessageBox]::Show("Süreç yeniden başlatılamadı: $($_.Exception.Message)", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
        }
    })

    # ==========================================================================
    # TAB 11: VBS / BELLEK BÜTÜNLÜĞÜ & BOOT (BCD) YÖNETİCİSİ (FAZ 3 #7)
    # ==========================================================================
    $vbsRefreshBtn    = $dlg.FindName("VbsRefreshBtn")
    $vbsStatusBadge   = $dlg.FindName("VbsStatusBadge")
    $vbsStatusTxt     = $dlg.FindName("VbsStatusTxt")
    $hvciStatusBadge  = $dlg.FindName("HvciStatusBadge")
    $hvciStatusTxt    = $dlg.FindName("HvciStatusTxt")
    $hypLaunchBadge   = $dlg.FindName("HypLaunchBadge")
    $hypLaunchTxt     = $dlg.FindName("HypLaunchTxt")
    $hvciDisableBtn   = $dlg.FindName("HvciDisableBtn")
    $hvciEnableBtn    = $dlg.FindName("HvciEnableBtn")
    $bcdTimeoutBadge  = $dlg.FindName("BcdTimeoutBadge")
    $bcdTimeoutTxt    = $dlg.FindName("BcdTimeoutTxt")
    $txtBcdTimeout    = $dlg.FindName("TxtBcdTimeout")
    $bcdSetTimeoutBtn = $dlg.FindName("BcdSetTimeoutBtn")
    $vbsBcdMsgTxt     = $dlg.FindName("VbsBcdMsgTxt")

    $refreshVbsBcdAsync = {
        $fnMap = & $packFuncs @("Invoke-DiagExternalCmd", "Get-VbsAndBcdState")
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $vbsRefreshBtn -RawOutput -Variables @{ FnMap = $fnMap } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            return (Get-VbsAndBcdState)
        } -OnCompleted {
            param($st, $err)
            if (-not $st) { $vbsBcdMsgTxt.Text = "Durum okunamadı: $err"; return }
            $vbsStatusTxt.Text = $st.VbsStatusText
            if ($st.VbsStatusCode -eq 2) {
                $vbsStatusBadge.Background = $br["WarnBg"]; $vbsStatusBadge.BorderBrush = $br["WarnBd"]; $vbsStatusTxt.Foreground = $br["WarnFg"]
            } else {
                $vbsStatusBadge.Background = $br["OkBg"]; $vbsStatusBadge.BorderBrush = $br["OkBd"]; $vbsStatusTxt.Foreground = $br["OkFg"]
            }

            if ($st.HvciRunning) {
                $hvciStatusTxt.Text = "Çalışıyor (Aktif)"
                $hvciStatusBadge.Background = $br["WarnBg"]; $hvciStatusBadge.BorderBrush = $br["WarnBd"]; $hvciStatusTxt.Foreground = $br["WarnFg"]
            } elseif ($st.HvciRegistryEnabled) {
                $hvciStatusTxt.Text = "Açık (Yeniden başlatma bekler)"
                $hvciStatusBadge.Background = $br["InfoBg"]; $hvciStatusBadge.BorderBrush = $br["InfoBd"]; $hvciStatusTxt.Foreground = $br["InfoFg"]
            } else {
                $hvciStatusTxt.Text = "Kapalı (Oyun Modu)"
                $hvciStatusBadge.Background = $br["OkBg"]; $hvciStatusBadge.BorderBrush = $br["OkBd"]; $hvciStatusTxt.Foreground = $br["OkFg"]
            }

            $hypLaunchTxt.Text = $st.HypervisorLaunchType
            $bcdTimeoutTxt.Text = if ($null -ne $st.BootTimeoutSec) { "Mevcut: $($st.BootTimeoutSec) sn" } else { "Mevcut: Okunamadı" }
            if ($null -ne $st.BootTimeoutSec) { $txtBcdTimeout.Text = "$($st.BootTimeoutSec)" }
        }
    }

    $vbsRefreshBtn.Add_Click({ & $refreshVbsBcdAsync })
    $hvciDisableBtn.Add_Click({
        $ans = [System.Windows.MessageBox]::Show("Bellek Bütünlüğü (HVCI) kapatılacak.`n`n• Oyun FPS performansı artabilir.`n• Çekirdek seviyesi sürücü koruma katmanı azalır.`n• Değişiklik yeniden başlatma sonrası etkinleşir.`n`nOnaylıyor musunuz?", "HVCI Kapatma Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        try {
            [void](Set-HvciState -Enable $false)
            $vbsBcdMsgTxt.Text = "✓ Bellek Bütünlüğü (HVCI) kapatıldı (Enabled = 0). Etkinleşmesi için bilgisayarı yeniden başlatın."
            $vbsBcdMsgTxt.Foreground = $br["OkFg"]
            Write-DebloatLog -Level "OK" -Message "[VBS/HVCI] Bellek Bütünlüğü kapatıldı (yeniden başlatma gerekli)."
            & $refreshVbsBcdAsync
        } catch {
            $vbsBcdMsgTxt.Text = "HVCI değiştirilemedi: $($_.Exception.Message)"
            $vbsBcdMsgTxt.Foreground = $br["ErrFg"]
        }
    })
    $hvciEnableBtn.Add_Click({
        $ans = [System.Windows.MessageBox]::Show("Bellek Bütünlüğü (HVCI) açılacak (Enabled = 1). Değişiklik yeniden başlatma sonrası etkinleşir. Onaylıyor musunuz?", "HVCI Açma Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        try {
            [void](Set-HvciState -Enable $true)
            $vbsBcdMsgTxt.Text = "✓ Bellek Bütünlüğü (HVCI) açıldı (Enabled = 1). Etkinleşmesi için bilgisayarı yeniden başlatın."
            $vbsBcdMsgTxt.Foreground = $br["OkFg"]
            Write-DebloatLog -Level "OK" -Message "[VBS/HVCI] Bellek Bütünlüğü açıldı (yeniden başlatma gerekli)."
            & $refreshVbsBcdAsync
        } catch {
            $vbsBcdMsgTxt.Text = "HVCI değiştirilemedi: $($_.Exception.Message)"
            $vbsBcdMsgTxt.Foreground = $br["ErrFg"]
        }
    })
    $bcdSetTimeoutBtn.Add_Click({
        $secVal = 0
        if (-not [int]::TryParse($txtBcdTimeout.Text.Trim(), [ref]$secVal) -or $secVal -lt 3 -or $secVal -gt 30) {
            [System.Windows.MessageBox]::Show("Lütfen 3 ile 30 arasında geçerli bir saniye değeri girin.", "BCD Zaman Aşımı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        $ans = [System.Windows.MessageBox]::Show("Windows Boot Manager açılış zaman aşımı $secVal saniye olarak ayarlanacak (bcdedit /timeout $secVal). Onaylıyor musunuz?", "BCD Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        try {
            [void](Set-BcdBootTimeout -Seconds $secVal)
            $vbsBcdMsgTxt.Text = "✓ BCD açılış zaman aşımı $secVal saniye olarak güncellendi."
            $vbsBcdMsgTxt.Foreground = $br["OkFg"]
            Write-DebloatLog -Level "OK" -Message "[BCD] Açılış zaman aşımı $secVal sn olarak ayarlandı."
            & $refreshVbsBcdAsync
        } catch {
            $vbsBcdMsgTxt.Text = "BCD güncellenemedi: $($_.Exception.Message)"
            $vbsBcdMsgTxt.Foreground = $br["ErrFg"]
        }
    })

    # ==========================================================================
    # TAB 12: HAYALET (GHOST) AYGIT TEMİZLEYİCİ (FAZ 3 #10 — ConcurrentQueue)
    # ==========================================================================
    $ghostClassCombo  = $dlg.FindName("GhostClassCombo")
    $ghostScanBtn     = $dlg.FindName("GhostScanBtn")
    $ghostSelAllBtn   = $dlg.FindName("GhostSelAllBtn")
    $ghostClearSelBtn = $dlg.FindName("GhostClearSelBtn")
    $ghostRemoveBtn   = $dlg.FindName("GhostRemoveBtn")
    $ghostSummaryTxt  = $dlg.FindName("GhostSummaryTxt")
    $ghostListPanel   = $dlg.FindName("GhostListPanel")
    $ghostProgBar     = $dlg.FindName("GhostProgressBar")
    $ghostLogBox      = $dlg.FindName("GhostLogBox")

    foreach ($gc in @("Tümü", "USB", "Monitör / Ekran", "Ses (Audio / MEDIA)", "Ağ (Net)", "Klavye / Mouse (HID)", "Bluetooth", "Disk / Depolama")) {
        [void]$ghostClassCombo.Items.Add($gc)
    }
    $ghostClassCombo.SelectedIndex = 0

    $ghostState = [hashtable]::Synchronized(@{
        Busy        = $false
        Queue       = (New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]')
        WorkerPS    = $null
        WorkerRS    = $null
        WorkerTimer = $null
    })
    $ghostRowsData = @{ Rows = @() }

    $updateGhostSelCount = {
        $cnt = @($ghostRowsData.Rows | Where-Object { $_.CheckBox.IsChecked }).Count
        $ghostRemoveBtn.IsEnabled = ($cnt -gt 0) -and (-not $ghostState.Busy)
    }

    $scanGhostsAsync = {
        $ghostListPanel.Children.Clear()
        $ghostRowsData.Rows = @()
        & $updateGhostSelCount
        $cls = if ($ghostClassCombo.SelectedItem) { [string]$ghostClassCombo.SelectedItem } else { "Tümü" }
        $ghostSummaryTxt.Text = "Takılı olmayan hayalet aygıtlar taranıyor ($cls)..."
        $fnMap = & $packFuncs @("Get-GhostPnpDevices")

        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $ghostScanBtn -StatusLabel $statusTxt -BusyText "Hayalet (Ghost) aygıtlar taranıyor..." -RawOutput -Variables @{
            FnMap = $fnMap
            Cls   = $cls
        } -WorkScript {
            foreach ($k in $FnMap.Keys) { Set-Item -Path "function:$k" -Value $FnMap[$k] }
            $devs = @(Get-GhostPnpDevices -ClassFilter $Cls)
            return [PSCustomObject]@{ Devices = $devs }
        } -OnCompleted {
            param($res, $err)
            if ($err -or (-not $res)) { $ghostSummaryTxt.Text = "Tarama hatası: $err"; return }
            $devs = @($res.Devices)
            if ($devs.Count -eq 0) {
                $ghostSummaryTxt.Text = "✓ Bu kategoride takılı olmayan hayalet aygıt bulunmadı."
                return
            }
            $ghostSummaryTxt.Text = "$($devs.Count) adet takılı olmayan (hayalet) aygıt bulundu. Kaldırmak istediklerinizi seçin (kritik sistem sınıfları otomatik hariç tutuldu)."
            $list = New-Object System.Collections.ArrayList
            foreach ($d in $devs) {
                $card = New-Object System.Windows.Controls.Border
                $card.Background = $br["SurfaceBg"]; $card.BorderBrush = $br["Border"]; $card.BorderThickness = New-Object System.Windows.Thickness(1)
                $card.CornerRadius = New-Object System.Windows.CornerRadius(5); $card.Padding = New-Object System.Windows.Thickness(9, 6, 9, 6); $card.Margin = New-Object System.Windows.Thickness(0, 0, 0, 4)

                $sp = New-Object System.Windows.Controls.StackPanel
                $t1 = New-Object System.Windows.Controls.TextBlock; $t1.Text = "[$($d.Class)] $($d.FriendlyName)"; $t1.FontSize = 12; $t1.FontWeight = "Medium"; $t1.Foreground = $br["Text"]
                $t2 = New-Object System.Windows.Controls.TextBlock; $t2.Text = "$($d.InstanceId)  (Durum: $($d.Status))"; $t2.FontSize = 10.5; $t2.Foreground = $br["Sub"]; $t2.FontFamily = New-Object System.Windows.Media.FontFamily("Cascadia Mono, Consolas")
                [void]$sp.Children.Add($t1); [void]$sp.Children.Add($t2)

                $cb = New-Object System.Windows.Controls.CheckBox
                $cb.IsChecked = $false
                $cb.Content   = $sp
                $cb.Add_Checked({ & $updateGhostSelCount })
                $cb.Add_Unchecked({ & $updateGhostSelCount })
                $card.Child = $cb
                [void]$ghostListPanel.Children.Add($card)
                [void]$list.Add(@{ Device = $d; CheckBox = $cb })
            }
            $ghostRowsData.Rows = @($list)
            & $updateGhostSelCount
            $statusTxt.Text = "$($devs.Count) hayalet aygıt listelendi."
        }
    }

    $ghostScanBtn.Add_Click({ & $scanGhostsAsync })
    $ghostSelAllBtn.Add_Click({ foreach ($r in $ghostRowsData.Rows) { $r.CheckBox.IsChecked = $true }; & $updateGhostSelCount })
    $ghostClearSelBtn.Add_Click({ foreach ($r in $ghostRowsData.Rows) { $r.CheckBox.IsChecked = $false }; & $updateGhostSelCount })

    $ghostRemoveBtn.Add_Click({
        $picked = @($ghostRowsData.Rows | Where-Object { $_.CheckBox.IsChecked } | ForEach-Object { $_.Device })
        if ($picked.Count -eq 0 -or $ghostState.Busy) { return }

        $ans = [System.Windows.MessageBox]::Show("Seçilen $($picked.Count) hayalet aygıt 'pnputil /remove-device' ile sistemden kaldırılacak.`nBu cihazlar tekrar takıldığında Windows sürücülerini otomatik yeniden algılar. Devam edilsin mi?", "Hayalet Aygıt Temizleme Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        $ghostState.Busy = $true
        $ghostRemoveBtn.IsEnabled = $false
        $ghostScanBtn.IsEnabled   = $false
        $ghostProgBar.Value       = 0
        $ghostLogBox.Clear()
        $dummy = $null
        while ($ghostState.Queue.TryDequeue([ref]$dummy)) { }

        $rs = [runspacefactory]::CreateRunspace($Host)
        $rs.ApartmentState = "STA"
        $rs.ThreadOptions  = "ReuseThread"
        $rs.Open()
        $rs.SessionStateProxy.SetVariable("sync", $sync)
        $rs.SessionStateProxy.SetVariable("ghostState", $ghostState)
        $rs.SessionStateProxy.SetVariable("pickedDevs", $picked)

        foreach ($fn in @("Write-DebloatLog", "Invoke-DiagExternalCmd")) {
            $ci = Get-Item "function:$fn" -ErrorAction SilentlyContinue
            if ($ci) { $rs.SessionStateProxy.InvokeProvider.Item.Set("function:$fn", $ci.Definition) }
        }

        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        $ghostState.WorkerPS = $ps
        $ghostState.WorkerRS = $rs

        [void]$ps.AddScript({
            $pnp = Join-Path $env:SystemRoot "System32\pnputil.exe"
            $ok = 0; $fail = 0; $tot = $pickedDevs.Count
            for ($i = 0; $i -lt $tot; $i++) {
                $d = $pickedDevs[$i]
                $r = Invoke-DiagExternalCmd -FilePath $pnp -Arguments "/remove-device `"$($d.InstanceId)`"" -TimeoutMs 10000
                if ($r.ExitCode -eq 0 -or $r.ExitCode -eq 3010) {
                    $ok++
                    $ghostState.Queue.Enqueue([PSCustomObject]@{ Kind = "Log"; Text = "[OK] Kaldırıldı: $($d.FriendlyName)" })
                    Write-DebloatLog -Level "OK" -Message "[Hayalet Aygıt] Kaldırıldı: $($d.FriendlyName) ($($d.InstanceId))"
                } else {
                    $fail++
                    $ghostState.Queue.Enqueue([PSCustomObject]@{ Kind = "Log"; Text = "[UYARI] Kaldırılamadı ($($r.ExitCode)): $($d.FriendlyName)" })
                }
                $pct = [int]([math]::Round((($i + 1) / $tot) * 100))
                $ghostState.Queue.Enqueue([PSCustomObject]@{ Kind = "Pct"; Value = $pct })
            }
            return [PSCustomObject]@{ Ok = $ok; Fail = $fail; Total = $tot }
        })

        $handle = $ps.BeginInvoke()
        $gTimer = New-Object System.Windows.Threading.DispatcherTimer
        $gTimer.Interval = [TimeSpan]::FromMilliseconds(100)
        $ghostState.WorkerTimer = $gTimer
        $gCtx = @{ PS = $ps; RS = $rs; Handle = $handle; Timer = $gTimer }

        $gTimer.Add_Tick({
            $ev = $null
            $sbG = $null
            while ($ghostState.Queue.TryDequeue([ref]$ev)) {
                if ($ev.Kind -eq "Log") {
                    if ($null -eq $sbG) { $sbG = New-Object System.Text.StringBuilder }
                    [void]$sbG.AppendLine($ev.Text)
                } elseif ($ev.Kind -eq "Pct") {
                    $ghostProgBar.Value = $ev.Value
                }
            }
            if ($null -ne $sbG) {
                $ghostLogBox.AppendText($sbG.ToString())
                $ghostLogBox.ScrollToEnd()
            }
            if ($gCtx.Handle.IsCompleted -or $dlg.Dispatcher.HasShutdownStarted) {
                $gCtx.Timer.Stop()
                $res = $null
                try {
                    $o = $gCtx.PS.EndInvoke($gCtx.Handle)
                    if ($o -and $o.Count -gt 0) { $res = $o[0] }
                } catch { }
                try { $gCtx.PS.Dispose() } catch { }
                try { $gCtx.RS.Close(); $gCtx.RS.Dispose() } catch { }
                $ghostState.WorkerPS = $null; $ghostState.WorkerRS = $null; $ghostState.WorkerTimer = $null
                $ghostState.Busy = $false
                if (-not $dlg.Dispatcher.HasShutdownStarted) {
                    $ghostScanBtn.IsEnabled = $true
                    if ($res) { $statusTxt.Text = "Hayalet aygıt temizliği bitti: $($res.Ok)/$($res.Total) kaldırıldı." }
                    & $scanGhostsAsync
                }
            }
        }.GetNewClosure())
        $gTimer.Start()
    })

    # --- KAPANIŞ & BAŞLANGIÇ OLAYLARI ---
    $dlg.FindName("DiagCloseBtn").Add_Click({ $dlg.Close() })
    $dlg.Add_Closing({
        if ($ramState.Timer) { try { $ramState.Timer.Stop() } catch { } }
        $ramState.Running = $false
        if ($ghostState.WorkerTimer) { try { $ghostState.WorkerTimer.Stop() } catch { } }
        if ($ghostState.WorkerPS) { try { $ghostState.WorkerPS.BeginStop($null, $null) | Out-Null; $ghostState.WorkerPS.Dispose() } catch { } }
        if ($ghostState.WorkerRS) { try { $ghostState.WorkerRS.Close(); $ghostState.WorkerRS.Dispose() } catch { } }
        $ghostState.Busy = $false
    })

    $dlg.Add_ContentRendered({
        $initBench = Get-PerfBenchmarkStore -FilePath $benchFile
        & $renderBenchStore $initBench $null
        if ($InitialTab -eq 0) {
            & $runHwDiag
        } elseif ($InitialTab -eq 11) {
            & $refreshVbsBcdAsync
        }
    })

    [void]$dlg.ShowDialog()
}
