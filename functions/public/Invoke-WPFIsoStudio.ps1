function Invoke-WPFIsoStudio {
    $dlgXml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinLab — ISO Stüdyosu (MicroWin Tarzı Özel Windows 10/11 ISO Hazırlayıcı)"
        Width="1040" Height="760" MinWidth="880" MinHeight="640"
        WindowStartupLocation="CenterOwner" Background="#1A1A1A" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
        <Style x:Key="IsoPrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#22D3EE"/>
            <Setter Property="Foreground" Value="#0A0A0A"/>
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
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#67E8F9"/></Trigger>
                            <Trigger Property="IsPressed" Value="True"><Setter TargetName="Bd" Property="Background" Value="#06B6D4"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="IsoSecBtn" TargetType="Button">
            <Setter Property="Background" Value="#262626"/>
            <Setter Property="Foreground" Value="#EAEAEA"/>
            <Setter Property="BorderBrush" Value="#3A3A3A"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Padding" Value="12,6"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#333333"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="IsoDangerBtn" TargetType="Button">
            <Setter Property="Background" Value="#3A1E1E"/>
            <Setter Property="Foreground" Value="#FCA5A5"/>
            <Setter Property="BorderBrush" Value="#5C2B2B"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Padding" Value="12,6"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#4B2525"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="TextBox">
            <Setter Property="Background" Value="#101010"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="BorderBrush" Value="#333333"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="CaretBrush" Value="#22D3EE"/>
            <Setter Property="Padding" Value="8,5"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
            <Style.Triggers>
                <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
            </Style.Triggers>
        </Style>

        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="#EAEAEA"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <Grid Background="Transparent">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="Auto"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>
                            <Border x:Name="Box" Grid.Column="0" Width="16" Height="16" CornerRadius="4"
                                    Background="#141414" BorderBrush="#525252" BorderThickness="1.5"
                                    VerticalAlignment="Center" Margin="0,1,9,0">
                                <Path x:Name="Mark" Data="M 3,7.5 L 6,10.5 L 11.5,4" Stroke="#0A0A0A" StrokeThickness="2"
                                      StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
                            </Border>
                            <ContentPresenter Grid.Column="1" VerticalAlignment="Center" RecognizesAccessKey="True"/>
                        </Grid>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Box" Property="BorderBrush" Value="#22D3EE"/></Trigger>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Box" Property="Background" Value="#22D3EE"/>
                                <Setter TargetName="Box" Property="BorderBrush" Value="#22D3EE"/>
                                <Setter TargetName="Mark" Property="Visibility" Value="Visible"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="ComboBoxItem">
            <Setter Property="Background" Value="#181818"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="Padding" Value="10,6"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBoxItem">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="Bd" Property="Background" Value="#282828"/></Trigger>
                            <Trigger Property="IsSelected" Value="True"><Setter TargetName="Bd" Property="Background" Value="#132A2E"/><Setter Property="Foreground" Value="#22D3EE"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="ComboBox">
            <Setter Property="Background" Value="#101010"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="BorderBrush" Value="#333333"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="8,5"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBox">
                        <Grid>
                            <ToggleButton x:Name="ToggleBtn" Focusable="False" ClickMode="Press"
                                          IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
                                <ToggleButton.Template>
                                    <ControlTemplate TargetType="ToggleButton">
                                        <Border x:Name="Bd" Background="#101010" BorderBrush="#333333" BorderThickness="1" CornerRadius="5">
                                            <Grid>
                                                <Grid.ColumnDefinitions>
                                                    <ColumnDefinition Width="*"/>
                                                    <ColumnDefinition Width="26"/>
                                                </Grid.ColumnDefinitions>
                                                <Path Grid.Column="1" Data="M 0,0 L 4,4 L 8,0" Stroke="#A0A0A0" StrokeThickness="1.5"
                                                      HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                            </Grid>
                                        </Border>
                                        <ControlTemplate.Triggers>
                                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="BorderBrush" Value="#22D3EE"/></Trigger>
                                        </ControlTemplate.Triggers>
                                    </ControlTemplate>
                                </ToggleButton.Template>
                            </ToggleButton>
                            <ContentPresenter x:Name="ContentSite" IsHitTestVisible="False"
                                              Content="{TemplateBinding SelectionBoxItem}"
                                              ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}"
                                              Margin="9,5,28,5" VerticalAlignment="Center" HorizontalAlignment="Left"/>
                            <Popup x:Name="Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}"
                                   AllowsTransparency="True" Focusable="False" PopupAnimation="Fade">
                                <Border Background="#181818" BorderBrush="#383838" BorderThickness="1" CornerRadius="5"
                                        MinWidth="{TemplateBinding ActualWidth}" MaxHeight="240" Margin="0,2,0,0">
                                    <ScrollViewer VerticalScrollBarVisibility="Auto">
                                        <StackPanel IsItemsHost="True"/>
                                    </ScrollViewer>
                                </Border>
                            </Popup>
                        </Grid>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="TabControl">
            <Setter Property="Background" Value="#141414"/>
            <Setter Property="BorderBrush" Value="#2A2A2A"/>
            <Setter Property="BorderThickness" Value="1"/>
        </Style>
        <Style TargetType="TabItem">
            <Setter Property="Foreground" Value="#A0A0A0"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="Medium"/>
            <Setter Property="Padding" Value="13,7"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border x:Name="Bd" Background="#1D1D1D" BorderBrush="#2A2A2A" BorderThickness="1,1,1,0" CornerRadius="6,6,0,0" Margin="0,0,4,0" Padding="{TemplateBinding Padding}">
                            <ContentPresenter ContentSource="Header"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#141414"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#22D3EE"/>
                                <Setter Property="Foreground" Value="#22D3EE"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True"><Setter Property="Foreground" Value="#FFFFFF"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="148"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- HEADER -->
        <DockPanel Grid.Row="0" Margin="0,0,0,8">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center" Margin="10,0,0,0">
                <Border Name="OscdimgBadge" Background="#1E293B" BorderBrush="#334155" BorderThickness="1" CornerRadius="5" Padding="9,4" Margin="0,0,6,0">
                    <TextBlock Name="OscdimgBadgeTxt" Text="oscdimg: Kontrol..." FontSize="11" FontWeight="SemiBold" Foreground="#94A3B8"/>
                </Border>
                <Border Background="#132A2E" BorderBrush="#1E5560" BorderThickness="1" CornerRadius="5" Padding="9,4">
                    <TextBlock Name="IsoEstSummaryBadge" Text="Tahmini Kazanç: 0 MB" FontSize="11" FontWeight="SemiBold" Foreground="#22D3EE"/>
                </Border>
            </StackPanel>
            <StackPanel>
                <TextBlock Text="Windows 10 / 11 ISO Stüdyosu (MicroWin Motoru)" FontSize="19" FontWeight="SemiBold" Foreground="#FFFFFF"/>
                <TextBlock Text="Resmi Microsoft ISO doğrulama, çevrimdışı DISM küçültme, esnek autounattend.xml, sürücü gömme ve önyüklenebilir ISO üretimi. Windows Update, Defender ve .NET çekirdeği korunur."
                           FontSize="11.5" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,3,0,0"/>
            </StackPanel>
        </DockPanel>

        <!-- LIVE BITLOCKER ALERT BANNER -->
        <Border Name="BitLockerAlertBanner" Grid.Row="1" Background="#362412" BorderBrush="#B45309" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,8" Visibility="Collapsed">
            <TextBlock Name="BitLockerAlertTxt" Text="" Foreground="#FDE68A" FontSize="11.5" FontWeight="SemiBold" TextWrapping="Wrap"/>
        </Border>

        <!-- 4 TABS -->
        <TabControl Name="IsoTabControl" Grid.Row="2" Padding="12">
            <!-- TAB 1: RESMİ ISO İNDİR, SHA-256 & SÜRÜM AYIKLAMA -->
            <TabItem Header="1. Resmi ISO &amp; Sürüm">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <!-- RESMİ MICROSOFT ISO İNDİRME KUTUSU -->
                        <Border Background="#132328" BorderBrush="#1E4A56" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Resmi Windows ISO İndir (Yalnızca Microsoft Resmi Sunucuları)" FontSize="13.5" FontWeight="SemiBold" Foreground="#22D3EE"/>
                                <TextBlock Text="3. parti veya gayriresmi sunucu kullanılmaz. Aşağıdaki butonlar doğrudan microsoft.com indirme sayfalarını açar; indirdiğiniz .iso dosyasını hemen altta SHA-256 ile doğrulayabilirsiniz."
                                           FontSize="11.5" Foreground="#A9C8D0" TextWrapping="Wrap" Margin="0,3,0,9"/>
                                <WrapPanel>
                                    <Button Name="IsoDownloadWin11Btn" Content="Windows 11 Resmi ISO (Microsoft)" Style="{StaticResource IsoPrimaryBtn}" Margin="0,0,8,4"/>
                                    <Button Name="IsoDownloadWin10Btn" Content="Windows 10 Resmi ISO (Microsoft)" Style="{StaticResource IsoSecBtn}" Margin="0,0,8,4"/>
                                    <Button Name="IsoDownloadAdkBtn" Content="Windows ADK İndir (oscdimg.exe için)" Style="{StaticResource IsoSecBtn}" Margin="0,0,0,4"
                                            ToolTip="ADK kurulumunda yalnızca 'Deployment Tools' seçilmesi yeterlidir (~100 MB)"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <!-- YEREL ISO SEÇİMİ & SÜRÜM AYIKLAMA -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Kaynak .ISO Dosyası &amp; Sürüm (Index) Seçimi" FontSize="13.5" FontWeight="SemiBold" Foreground="#FFFFFF" Margin="0,0,0,8"/>
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBox Name="IsoSourcePathBox" Grid.Column="0" IsReadOnly="True" Text="" ToolTip="Kaynak Windows 10/11 .iso dosyası"/>
                                    <Button Name="IsoBrowseBtn" Grid.Column="2" Content="ISO Seç..." Style="{StaticResource IsoSecBtn}"/>
                                    <Button Name="IsoInspectBtn" Grid.Column="4" Content="Sürümleri Tara" Style="{StaticResource IsoPrimaryBtn}"/>
                                </Grid>

                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="150"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="İşlenecek Windows Sürümü:" Foreground="#C8C8C8" FontSize="12" VerticalAlignment="Center"/>
                                    <ComboBox Name="IsoEditionCombo" Grid.Column="1" Height="30"/>
                                </Grid>
                                <TextBlock Name="IsoImageInfoTxt" Text="Önce bir .iso dosyası seçip 'Sürümleri Tara' butonuna basın (install.wim ve install.esd desteklenir)."
                                           FontSize="11.5" Foreground="#9A9A9A" TextWrapping="Wrap"/>
                            </StackPanel>
                        </Border>

                        <!-- SHA-256 DOĞRULAMA -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="SHA-256 Hash Güvenlik Doğrulama" FontSize="13.5" FontWeight="SemiBold" Foreground="#4ADE80" Margin="0,0,0,4"/>
                                <TextBlock Text="Microsoft indirme sayfasındaki 'İndirmenizi doğrulayın' (Verify your download) SHA-256 değerini aşağıya yapıştırıp tek tıkla karşılaştırın (boş bırakırsanız dosyanın SHA-256 özeti hesaplanır)."
                                           FontSize="11.5" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,0,0,8"/>
                                <Grid Margin="0,0,0,6">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBox Name="IsoExpectedHashBox" Grid.Column="0" FontFamily="Cascadia Mono, Consolas" FontSize="11.5" ToolTip="Microsoft resmi 64 karakterlik SHA-256 hash değeri"/>
                                    <Button Name="IsoVerifyHashBtn" Grid.Column="2" Content="SHA-256 Doğrula" Style="{StaticResource IsoSecBtn}"/>
                                </Grid>
                                <TextBlock Name="IsoHashResultTxt" Text="Hazır." FontSize="11.5" Foreground="#A0A0A0" TextWrapping="Wrap"/>
                            </StackPanel>
                        </Border>

                        <!-- ÇIKTI & SIKIŞTIRMA SEÇİMİ -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13">
                            <StackPanel>
                                <TextBlock Text="Çıktı ISO Konumu &amp; Sıkıştırma Biçimi" FontSize="13.5" FontWeight="SemiBold" Foreground="#FFFFFF" Margin="0,0,0,8"/>
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBox Name="IsoOutputPathBox" Grid.Column="0"/>
                                    <Button Name="IsoBrowseOutBtn" Grid.Column="2" Content="Kaydet Yeri..." Style="{StaticResource IsoSecBtn}"/>
                                </Grid>
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="150"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="İmaj Sıkıştırma Modu:" Foreground="#C8C8C8" FontSize="12" VerticalAlignment="Center"/>
                                    <ComboBox Name="IsoCompressCombo" Grid.Column="1" Height="30" SelectedIndex="0">
                                        <ComboBoxItem Content="install.esd (Compress:recovery) — En Küçük ISO Boyutu (FAT32 &lt;4GB uyumlu, yavaş)" Tag="ESD"/>
                                        <ComboBoxItem Content="install.wim (Compress:max) — Hızlı Derleme &amp; Düzenlenebilir (biraz daha büyük)" Tag="WIM"/>
                                    </ComboBox>
                                </Grid>
                                <TextBlock Name="IsoEstDetailTxt" Text="Canlı tahmini boyut özeti: Temizlik sekmesinden seçtiğiniz kutucuklara göre burada güncellenir."
                                           FontSize="11.5" Foreground="#22D3EE" TextWrapping="Wrap" Margin="0,8,0,0"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 2: KUTUCUKLU İMAJ TEMİZLİĞİ (TAMAMI BAŞLANGIÇTA İŞARETSİZ) -->
            <TabItem Header="2. İmaj Temizliği">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                    <DockPanel Grid.Row="0" Margin="0,0,0,10">
                        <TextBlock Name="CleanSelectedCntTxt" DockPanel.Dock="Right" Text="0 seçenek aktif" Foreground="#22D3EE" FontSize="12" FontWeight="SemiBold" VerticalAlignment="Center" Margin="10,0,0,0"/>
                        <WrapPanel>
                            <Button Name="IsoPickSafeBtn" Content="Güvenli Önerilenleri Seç" Style="{StaticResource IsoPrimaryBtn}" Margin="0,0,8,4"/>
                            <Button Name="IsoClearCleanBtn" Content="Seçimi Temizle" Style="{StaticResource IsoSecBtn}" Margin="0,0,0,4"/>
                        </WrapPanel>
                    </DockPanel>

                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                        <StackPanel>
                            <TextBlock Text="GÜVENLİ ÇEVRİMDIŞI TEMİZLİK (Windows Update, Defender, .NET, WebView2 ve Temel Uygulamalar Korunur)" FontSize="11" FontWeight="SemiBold" Foreground="#4ADE80" Margin="2,0,0,6"/>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Düşük Risk · ~350-600 MB]" Foreground="#4ADE80" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanAppx" IsChecked="False" Content="Bloatware AppX paketlerini imajdan kökten sil (Teams, Clipchamp, Copilot, Bing, Outlook New, Solitaire vb.)"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Düşük Risk · ~150-300 MB]" Foreground="#4ADE80" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanCaps" IsChecked="False" Content="Gereksiz Windows Yetenekleri &amp; Özellikleri (IE11, Steps Recorder, WordPad, Math Recognizer, Fax/Scan, XPS, WorkFolders)"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Düşük Risk · ~150-400 MB]" Foreground="#4ADE80" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanLangExtras" IsChecked="False" Content="Kullanılmayan El Yazısı / OCR / TTS / Konuşma Dil Paketleri (Handwriting, Speech, TTS, OCR — Temel dil &amp; fontlar korunur)"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Düşük Risk · ~50-150 MB]" Foreground="#4ADE80" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanLegacyDrivers" IsChecked="False" Content="Gömülü 3. parti eski yazıcı/faks/modem sürücüleri &amp; Faks servisi (Çekirdek DriverStore &amp; Print to PDF korunur)"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Düşük Risk · ~250-500 MB]" Foreground="#4ADE80" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanAiOneDrive" IsChecked="False" Content="24H2/25H2 Yerel AI / Recall bileşenleri, OneDrive yükleyicisi ve ekstra 4K duvar kağıtları"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,10">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Düşük Risk · ~400-1200 MB]" Foreground="#4ADE80" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanWinSxS" IsChecked="False" Content="WinSxS bileşen deposu temizliği (DISM /Cleanup-Image /StartComponentCleanup /ResetBase)"/>
                                </DockPanel>
                            </Border>

                            <TextBlock Text="İHTİYACA BAĞLI İLERİ SEÇENEKLER (Yalnızca ne yaptığınızı biliyorsanız işaretleyin)" FontSize="11" FontWeight="SemiBold" Foreground="#FBBF24" Margin="2,2,0,6"/>

                            <Border Background="#211D16" BorderBrush="#52401E" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Orta Risk · ~450 MB]" Foreground="#FBBF24" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanEdge" IsChecked="False" Content="Microsoft Edge ana tarayıcısını kaldır (WebView2 korunur — alternatif tarayıcı yüklemeniz önerilir)"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#241919" BorderBrush="#5C2B2B" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[İleri Risk · ~500 MB]" Foreground="#F87171" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanWinRE" IsChecked="False" Content="winre.wim Kurtarma Ortamını kaldır (UYARI: Windows Kurtarma / Başlangıç Onarma menüsü kalkar)"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#211D16" BorderBrush="#52401E" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Orta Risk · ~80 MB]" Foreground="#FBBF24" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanHelloFace" IsChecked="False" Content="Hello.Face bileşenini kaldır (UYARI: IR kameralı laptoplarda Windows Hello Yüz Tanıma çalışmaz)"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#241919" BorderBrush="#5C2B2B" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,10">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[İleri Risk · ~350 MB]" Foreground="#F87171" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkCleanStoreXbox" IsChecked="False" Content="Microsoft Store &amp; Xbox paketlerini kaldır (UYARI: Store/Game Pass kalkar; Winget seçiliyse AppInstaller korunur)"/>
                                </DockPanel>
                            </Border>

                            <TextBlock Text="KURULUM SONRASI OTOMATİK SİSTEM KÜÇÜLTME (FirstLogonCommands — Kurulu Diskte Büyük Kazanç)" FontSize="11" FontWeight="SemiBold" Foreground="#22D3EE" Margin="2,2,0,6"/>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Düşük Risk · Kurulu -2.5 GB]" Foreground="#60CDFF" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkPostCompactOS" IsChecked="False" Content="CompactOS (LZX sıkıştırma) — Sistem dosyalarını ilk açılışta şeffaf şekilde sıkıştır"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,5">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Düşük Risk · Kurulu -6 GB]" Foreground="#60CDFF" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkPostReservedOff" IsChecked="False" Content="Reserved Storage (Ayrılmış Depolama) kapat — Windows Update için ayrılan ~6-7 GB alanı serbest bırak"/>
                                </DockPanel>
                            </Border>

                            <Border Background="#1D1D1D" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="10,7">
                                <DockPanel>
                                    <TextBlock DockPanel.Dock="Right" Text="[Orta Risk · Kurulu -6..16 GB]" Foreground="#FBBF24" FontSize="11" VerticalAlignment="Center" Margin="10,0,0,0"/>
                                    <CheckBox Name="ChkPostHiberOff" IsChecked="False" Content="Hazırda Bekletme (hiberfil.sys) kapat (Masaüstü PC için ideal; laptoplarda Uyku/Hızlı Başlatma tercih edilebilir)"/>
                                </DockPanel>
                            </Border>
                        </StackPanel>
                    </ScrollViewer>
                </Grid>
            </TabItem>

            <!-- TAB 3: AKILLI AUTOUNATTEND.XML & OOBE -->
            <TabItem Header="3. autounattend.xml &amp; OOBE">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <DockPanel>
                                <Button Name="IsoPreviewXmlBtn" DockPanel.Dock="Right" Content="autounattend.xml Önizle" Style="{StaticResource IsoSecBtn}" Margin="10,0,0,0"/>
                                <CheckBox Name="ChkWriteAutounattend" IsChecked="True" FontWeight="SemiBold" Foreground="#22D3EE"
                                          Content="ISO kök dizinine akıllı autounattend.xml dosyası oluştur ve göm"/>
                            </DockPanel>
                        </Border>

                        <!-- KLAVYE & BÖLGE -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Klavye Düzeni &amp; Bölge / Saat Dilimi" FontSize="13" FontWeight="SemiBold" Foreground="#FFFFFF" Margin="0,0,0,6"/>
                                <CheckBox Name="ChkAskLocale" IsChecked="True" Content="Klavye ve bölgeyi kurulum sırasında bana sor (OOBE dil/klavye ekranı açık kalır)" Margin="0,0,0,8"/>
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="16"/>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="Klavye:" Foreground="#B8B8B8" VerticalAlignment="Center" Margin="0,0,8,0"/>
                                    <ComboBox Name="CmbKeyboard" Grid.Column="1" Height="30" SelectedIndex="0" IsEnabled="False">
                                        <ComboBoxItem Content="Türkçe Q (041f:0000041f)" Tag="TR-Q"/>
                                        <ComboBoxItem Content="Türkçe F (041f:0001041f)" Tag="TR-F"/>
                                        <ComboBoxItem Content="İngilizce ABD — EN-US (0409:00000409)" Tag="EN-US"/>
                                    </ComboBox>
                                    <TextBlock Grid.Column="3" Text="Saat Dilimi:" Foreground="#B8B8B8" VerticalAlignment="Center" Margin="0,0,8,0"/>
                                    <ComboBox Name="CmbTimeZone" Grid.Column="4" Height="30" SelectedIndex="0" IsEnabled="False">
                                        <ComboBoxItem Content="Türkiye (Turkey Standard Time / UTC+3)" Tag="Turkey Standard Time"/>
                                        <ComboBoxItem Content="Evrensel Saat (UTC)" Tag="UTC"/>
                                    </ComboBox>
                                </Grid>
                            </StackPanel>
                        </Border>

                        <!-- KULLANICI ADI & HESAP -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Yerel Hesap &amp; Bilgisayar Adı" FontSize="13" FontWeight="SemiBold" Foreground="#FFFFFF" Margin="0,0,0,6"/>
                                <CheckBox Name="ChkAskUser" IsChecked="True" Content="Kullanıcı adını kurulum sırasında kendim gireyim (BypassNRO ile Microsoft hesabı istemeden Yerel Hesap)" Margin="0,0,0,8"/>
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="16"/>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="Yerel Kullanıcı Adı:" Foreground="#B8B8B8" VerticalAlignment="Center" Margin="0,0,8,0"/>
                                    <TextBox Name="TxtLocalUser" Grid.Column="1" Text="Kullanici" IsEnabled="False"/>
                                    <TextBlock Grid.Column="3" Text="Bilgisayar Adı:" Foreground="#B8B8B8" VerticalAlignment="Center" Margin="0,0,8,0"/>
                                    <TextBox Name="TxtComputerName" Grid.Column="4" Text="WINLAB-PC" IsEnabled="False"/>
                                </Grid>
                                <TextBlock Text="İpucu: 'Kendim gireyim' seçiliyken kurulumda Ethernet kablosunu çekmek en temiz yerel hesap akışını sağlar."
                                           FontSize="11" Foreground="#888888" Margin="0,6,0,0"/>
                            </StackPanel>
                        </Border>

                        <!-- BYPASS & GİZLİLİK & BITLOCKER -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13">
                            <StackPanel>
                                <TextBlock Text="OOBE Kısayolları, Donanım Bypass &amp; BitLocker Koruması" FontSize="13" FontWeight="SemiBold" Foreground="#FFFFFF" Margin="0,0,0,8"/>
                                <CheckBox Name="ChkSkipMsa" IsChecked="True" Content="Microsoft hesabı zorunluluğu ve gizlilik/reklam ekranlarını atla (BypassNRO + ProtectYourPC=3)" Margin="0,0,0,8"/>
                                <CheckBox Name="ChkBypassHw" IsChecked="True" Content="TPM 2.0 / Secure Boot / 4 GB RAM / CPU engelini kaldır (LabConfig Bypass)" Margin="0,0,0,10"/>

                                <Border Background="#2A1E14" BorderBrush="#92400E" BorderThickness="1" CornerRadius="6" Padding="10">
                                    <StackPanel>
                                        <CheckBox Name="ChkDisableBitLocker" IsChecked="True" FontWeight="SemiBold" Foreground="#FDE68A"
                                                  Content="Otomatik BitLocker Şifrelemeyi Kapat (PreventDeviceEncryption=1)"/>
                                        <TextBlock Text="⚠ UYARI: Bu ayar yalnızca yeni kurulumda otomatik şifrelemeyi engeller; D: gibi diğer disk/bölümlerdeki mevcut BitLocker kilidini çözmez. Format öncesi diğer bölümlerin 48 haneli kurtarma anahtarını yedekleyin veya şifresini kapatın."
                                                   FontSize="11.5" Foreground="#FCD34D" TextWrapping="Wrap" Margin="25,6,0,0" LineHeight="17"/>
                                    </StackPanel>
                                </Border>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- TAB 4: SÜRÜCÜ & ARAÇ GÖMME -->
            <TabItem Header="4. Sürücü &amp; Araç Gömme">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <!-- SÜRÜCÜ GÖMME -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Mevcut PC Sürücülerini ISO'ya Göm (Export-WindowsDriver -&gt; DISM /Add-Driver)" FontSize="13.5" FontWeight="SemiBold" Foreground="#22D3EE"/>
                                <TextBlock Text="Yeni kurulumda Wi-Fi/Ethernet sürücüsüz kalmamak ve Intel VMD / NVMe SSD'nin kurulum ekranında görünmesi için mevcut bilgisayardaki çalışan sürücüleri imaja (ve boot.wim Index 2'ye) gömer."
                                           FontSize="11.5" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,3,0,9"/>
                                <ComboBox Name="CmbDriverMode" Height="30" SelectedIndex="0">
                                    <ComboBoxItem Content="Sürücü gömme kapalı (Saf ISO — Farklı bilgisayarlara kurulum için önerilen)" Tag="None"/>
                                    <ComboBoxItem Content="Yalnızca Wi-Fi / Ethernet + NVMe / Intel VMD Depolama Sürücüleri (install.wim + boot.wim)" Tag="NetStorage"/>
                                    <ComboBoxItem Content="Bu PC'deki Tüm 3. Parti Sürücüleri Göm (Aynı PC'ye hızlı format için)" Tag="AllThirdParty"/>
                                </ComboBox>
                            </StackPanel>
                        </Border>

                        <!-- WINLAB MASAÜSTÜ KOPYASI -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="Araç Kopyalama ($OEM$)" FontSize="13.5" FontWeight="SemiBold" Foreground="#FFFFFF" Margin="0,0,0,6"/>
                                <CheckBox Name="ChkEmbedMiniDebloat" IsChecked="False"
                                          Content="WinLab'ı kurulan Windows'un Masaüstüne ($OEM$\...\Desktop\WinLab) otomatik kopyala"/>
                            </StackPanel>
                        </Border>

                        <!-- İLK AÇILIŞ WINGET UYGULAMALARI -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock Text="İlk Açılışta İsteğe Bağlı Temel Uygulama Kurulumu (Winget)" FontSize="13.5" FontWeight="SemiBold" Foreground="#4ADE80"/>
                                <TextBlock Text="İnternet bağlantısı algılandığında ilk masaüstü açılışında seçilen uygulamaları sessizce kurar (tümü başlangıçta işaretsizdir)."
                                           FontSize="11.5" Foreground="#9A9A9A" TextWrapping="Wrap" Margin="0,3,0,9"/>
                                <WrapPanel>
                                    <CheckBox Name="ChkWgFirefox" IsChecked="False" Content="Mozilla Firefox" Margin="0,0,18,6"/>
                                    <CheckBox Name="ChkWgBrave" IsChecked="False" Content="Brave Tarayıcı" Margin="0,0,18,6"/>
                                    <CheckBox Name="ChkWg7Zip" IsChecked="False" Content="7-Zip" Margin="0,0,18,6"/>
                                    <CheckBox Name="ChkWgVlc" IsChecked="False" Content="VLC Media Player" Margin="0,0,18,6"/>
                                    <CheckBox Name="ChkWgVcRedist" IsChecked="False" Content="Visual C++ Redist All-in-One" Margin="0,0,0,6"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>

                        <!-- ISO ETİKETİ & STAGING -->
                        <Border Background="#1D1D1D" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="8" Padding="13">
                            <StackPanel>
                                <TextBlock Text="ISO Etiketi &amp; Gelişmiş Derleme Seçenekleri" FontSize="13.5" FontWeight="SemiBold" Foreground="#FFFFFF" Margin="0,0,0,8"/>
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="150"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Grid.Column="0" Text="ISO Birim Etiketi:" Foreground="#B8B8B8" VerticalAlignment="Center"/>
                                    <TextBox Name="TxtVolumeLabel" Grid.Column="1" Text="WINLAB_WIN"/>
                                </Grid>
                                <CheckBox Name="ChkKeepStaging" IsChecked="False" Content="ISO derlendikten sonra geçici ISO klasörünü de sakla (oscdimg.exe yoksa otomatik saklanır)"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>
        </TabControl>

        <!-- CANLI İLERLEME & LOG PANELİ -->
        <Border Grid.Row="3" Background="#121212" BorderBrush="#2A2A2A" BorderThickness="1" CornerRadius="6" Margin="0,10,0,0">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>
                <DockPanel Grid.Row="0" Margin="10,6,10,4" LastChildFill="False">
                    <TextBlock Name="IsoStepTxt" DockPanel.Dock="Left" Text="Hazır — Kaynak ISO seçip ayarları belirleyin" FontSize="11.5" FontWeight="SemiBold" Foreground="#22D3EE" VerticalAlignment="Center"/>
                    <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                        <Button Name="IsoClearLogBtn" Content="Günlüğü Temizle" Style="{StaticResource IsoSecBtn}" Padding="8,2" FontSize="10.5"/>
                    </StackPanel>
                </DockPanel>
                <ProgressBar Name="IsoProgressBar" Grid.Row="1" Height="4" Minimum="0" Maximum="100" Value="0" Background="#222222" Foreground="#22D3EE" BorderThickness="0"/>
                <TextBox Name="IsoLogBox" Grid.Row="2" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                         Background="Transparent" Foreground="#D4D4D4" BorderThickness="0" Padding="10,6"
                         FontFamily="Cascadia Mono, Consolas" FontSize="11" VerticalContentAlignment="Top"/>
            </Grid>
        </Border>

        <!-- FOOTER -->
        <DockPanel Grid.Row="4" Margin="0,10,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="10,0,0,0">
                <Button Name="IsoCancelBtn" Content="İptal Et" Style="{StaticResource IsoDangerBtn}" Margin="0,0,8,0" Visibility="Collapsed" IsEnabled="False"/>
                <Button Name="IsoCleanupWimBtn" Content="Takılı WIM Temizle" Style="{StaticResource IsoSecBtn}" Margin="0,0,8,0"
                        ToolTip="Yarıda kalmış DISM mount klasörlerini güvenli şekilde temizler (/Cleanup-Mountpoints)"/>
                <Button Name="IsoStartBtn" Content="Özel ISO Oluşturmayı Başlat" Style="{StaticResource IsoPrimaryBtn}" Margin="0,0,8,0"/>
                <Button Name="IsoCloseBtn" Content="Kapat" Style="{StaticResource IsoSecBtn}" Padding="16,7"/>
            </StackPanel>
            <TextBlock Name="IsoStatusTxt" Text="Hazır — Tüm ağır DISM / ISO işlemleri arka planda çalışır (UI donmaz)."
                       FontSize="11.5" Foreground="#9A9A9A" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$xDoc = $dlgXml
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xDoc))
    $dlg.Owner = $sync.Window

    $bc = New-Object System.Windows.Media.BrushConverter

    # Kontroller
    $oscdimgBadge    = $dlg.FindName("OscdimgBadge")
    $oscdimgBadgeTxt = $dlg.FindName("OscdimgBadgeTxt")
    $estSummaryBadge = $dlg.FindName("IsoEstSummaryBadge")
    $blBanner        = $dlg.FindName("BitLockerAlertBanner")
    $blTxt           = $dlg.FindName("BitLockerAlertTxt")

    $srcPathBox      = $dlg.FindName("IsoSourcePathBox")
    $browseBtn       = $dlg.FindName("IsoBrowseBtn")
    $inspectBtn      = $dlg.FindName("IsoInspectBtn")
    $editionCombo    = $dlg.FindName("IsoEditionCombo")
    $imgInfoTxt      = $dlg.FindName("IsoImageInfoTxt")
    $expHashBox      = $dlg.FindName("IsoExpectedHashBox")
    $verifyHashBtn   = $dlg.FindName("IsoVerifyHashBtn")
    $hashResTxt      = $dlg.FindName("IsoHashResultTxt")
    $outPathBox      = $dlg.FindName("IsoOutputPathBox")
    $browseOutBtn    = $dlg.FindName("IsoBrowseOutBtn")
    $compressCombo   = $dlg.FindName("IsoCompressCombo")
    $estDetailTxt    = $dlg.FindName("IsoEstDetailTxt")

    $chkCleanAppx       = $dlg.FindName("ChkCleanAppx")
    $chkCleanCaps       = $dlg.FindName("ChkCleanCaps")
    $chkCleanLangExtras = $dlg.FindName("ChkCleanLangExtras")
    $chkCleanLegacyDrv  = $dlg.FindName("ChkCleanLegacyDrivers")
    $chkCleanAiOneDrive = $dlg.FindName("ChkCleanAiOneDrive")
    $chkCleanWinSxS     = $dlg.FindName("ChkCleanWinSxS")
    $chkCleanEdge       = $dlg.FindName("ChkCleanEdge")
    $chkCleanWinRE      = $dlg.FindName("ChkCleanWinRE")
    $chkCleanHelloFace  = $dlg.FindName("ChkCleanHelloFace")
    $chkCleanStoreXbox  = $dlg.FindName("ChkCleanStoreXbox")
    $chkPostCompactOS   = $dlg.FindName("ChkPostCompactOS")
    $chkPostReservedOff = $dlg.FindName("ChkPostReservedOff")
    $chkPostHiberOff    = $dlg.FindName("ChkPostHiberOff")
    $cleanSelCntTxt     = $dlg.FindName("CleanSelectedCntTxt")

    $chkWriteAuto       = $dlg.FindName("ChkWriteAutounattend")
    $chkAskLocale       = $dlg.FindName("ChkAskLocale")
    $cmbKeyboard        = $dlg.FindName("CmbKeyboard")
    $cmbTimeZone        = $dlg.FindName("CmbTimeZone")
    $chkAskUser         = $dlg.FindName("ChkAskUser")
    $txtLocalUser       = $dlg.FindName("TxtLocalUser")
    $txtComputerName    = $dlg.FindName("TxtComputerName")
    $chkSkipMsa         = $dlg.FindName("ChkSkipMsa")
    $chkBypassHw        = $dlg.FindName("ChkBypassHw")
    $chkDisableBL       = $dlg.FindName("ChkDisableBitLocker")

    $cmbDriverMode      = $dlg.FindName("CmbDriverMode")
    $chkEmbedMini       = $dlg.FindName("ChkEmbedMiniDebloat")
    $chkWgFirefox       = $dlg.FindName("ChkWgFirefox")
    $chkWgBrave         = $dlg.FindName("ChkWgBrave")
    $chkWg7Zip          = $dlg.FindName("ChkWg7Zip")
    $chkWgVlc           = $dlg.FindName("ChkWgVlc")
    $chkWgVcRedist      = $dlg.FindName("ChkWgVcRedist")
    $txtVolLabel        = $dlg.FindName("TxtVolumeLabel")
    $chkKeepStaging     = $dlg.FindName("ChkKeepStaging")

    $stepTxt            = $dlg.FindName("IsoStepTxt")
    $progBar            = $dlg.FindName("IsoProgressBar")
    $logBox             = $dlg.FindName("IsoLogBox")
    $statusTxt          = $dlg.FindName("IsoStatusTxt")
    $startBtn           = $dlg.FindName("IsoStartBtn")
    $cancelBtn          = $dlg.FindName("IsoCancelBtn")
    $cleanupWimBtn      = $dlg.FindName("IsoCleanupWimBtn")
    $closeBtn           = $dlg.FindName("IsoCloseBtn")

    $isoState = [hashtable]::Synchronized(@{
        IsRunning       = $false
        CancelRequested = $false
        ActiveProc      = $null
        MountDir        = $null
        IsMounted       = $false
        Editions        = @()
        HashState       = $null
        WorkerPS        = $null
        WorkerRS        = $null
    })

    $outPathBox.Text = Join-Path ([Environment]::GetFolderPath("Desktop")) ("WinLab_Windows_" + (Get-Date -Format "yyyyMMdd") + ".iso")

    $appendUiLog = {
        param([string]$Level, [string]$Msg)
        $ts = Get-Date -Format "HH:mm:ss"
        $line = "[$ts] [$Level] $Msg"
        $logBox.AppendText("$line`r`n")
        $logBox.ScrollToEnd()
        $statusTxt.Text = $Msg
        Write-DebloatLog -Level $Level -Message "[ISO Stüdyosu] $Msg"
    }

    # Canli tahmini boyut kazanci hesaplayici
    $cleanBoxes = @(
        @{ Box = $chkCleanAppx;       IsoMB = 260;  InstMB = 550 },
        @{ Box = $chkCleanCaps;       IsoMB = 140;  InstMB = 280 },
        @{ Box = $chkCleanLangExtras; IsoMB = 180;  InstMB = 380 },
        @{ Box = $chkCleanLegacyDrv;  IsoMB = 60;   InstMB = 140 },
        @{ Box = $chkCleanAiOneDrive; IsoMB = 220;  InstMB = 480 },
        @{ Box = $chkCleanWinSxS;     IsoMB = 450;  InstMB = 1100 },
        @{ Box = $chkCleanEdge;       IsoMB = 200;  InstMB = 460 },
        @{ Box = $chkCleanWinRE;      IsoMB = 480;  InstMB = 520 },
        @{ Box = $chkCleanHelloFace;  IsoMB = 40;   InstMB = 80 },
        @{ Box = $chkCleanStoreXbox;  IsoMB = 180;  InstMB = 360 },
        @{ Box = $chkPostCompactOS;   IsoMB = 0;    InstMB = 2600 },
        @{ Box = $chkPostReservedOff; IsoMB = 0;    InstMB = 6200 },
        @{ Box = $chkPostHiberOff;    IsoMB = 0;    InstMB = 6500 }
    )

    $updateEstimates = {
        $isoMB = 0; $instMB = 0; $cnt = 0
        foreach ($entry in $cleanBoxes) {
            if ($entry.Box.IsChecked) {
                $cnt++
                $isoMB  += $entry.IsoMB
                $instMB += $entry.InstMB
            }
        }
        $esdBonus = if ($compressCombo.SelectedItem -and $compressCombo.SelectedItem.Tag -eq "ESD") { 950 } else { 0 }
        $isoTotalMB = $isoMB + $esdBonus
        $isoStr  = if ($isoTotalMB -ge 1024) { "$([math]::Round($isoTotalMB / 1024.0, 2)) GB" } else { "$isoTotalMB MB" }
        $instStr = if ($instMB -ge 1024) { "$([math]::Round($instMB / 1024.0, 1)) GB" } else { "$instMB MB" }
        $cleanSelCntTxt.Text  = "$cnt seçenek aktif"
        $estSummaryBadge.Text = "Tahmini Kazanç: ISO -$isoStr | Disk -$instStr"
        $estDetailTxt.Text    = "Canlı tahmin ($cnt temizlik seçili): ISO boyutunda ~$isoStr, kurulu Windows diskinde ~$instStr tahmini kazanç (tek sürüm ayıklama + seçili sıkıştırma dahil)."
    }
    foreach ($entry in $cleanBoxes) {
        $entry.Box.Add_Checked($updateEstimates)
        $entry.Box.Add_Unchecked($updateEstimates)
    }
    $compressCombo.Add_SelectionChanged($updateEstimates)

    # Tab 1: Resmi Microsoft ISO & ADK indirme butonlari (yalnizca microsoft.com)
    $dlg.FindName("IsoDownloadWin11Btn").Add_Click({
        try { Start-Process "https://www.microsoft.com/software-download/windows11" } catch {}
    })
    $dlg.FindName("IsoDownloadWin10Btn").Add_Click({
        try { Start-Process "https://www.microsoft.com/software-download/windows10" } catch {}
    })
    $dlg.FindName("IsoDownloadAdkBtn").Add_Click({
        try { Start-Process "https://learn.microsoft.com/windows-hardware/get-started/adk-install" } catch {}
    })

    # Tab 2: Guvenli onerilenleri sec / Temizle
    $dlg.FindName("IsoPickSafeBtn").Add_Click({
        $chkCleanAppx.IsChecked       = $true
        $chkCleanCaps.IsChecked       = $true
        $chkCleanLangExtras.IsChecked = $true
        $chkCleanLegacyDrv.IsChecked  = $true
        $chkCleanAiOneDrive.IsChecked = $true
        $chkCleanWinSxS.IsChecked     = $true
        $chkCleanEdge.IsChecked       = $false
        $chkCleanWinRE.IsChecked      = $false
        $chkCleanHelloFace.IsChecked  = $false
        $chkCleanStoreXbox.IsChecked  = $false
        $chkPostCompactOS.IsChecked   = $true
        $chkPostReservedOff.IsChecked = $true
        $chkPostHiberOff.IsChecked    = $false
        & $updateEstimates
    })
    $dlg.FindName("IsoClearCleanBtn").Add_Click({
        foreach ($entry in $cleanBoxes) { $entry.Box.IsChecked = $false }
        & $updateEstimates
    })

    # Tab 3: Dinamik kutucuk -> alt kontrol kilitleme
    $syncOobeControls = {
        $cmbKeyboard.IsEnabled     = -not [bool]$chkAskLocale.IsChecked
        $cmbTimeZone.IsEnabled     = -not [bool]$chkAskLocale.IsChecked
        $txtLocalUser.IsEnabled    = -not [bool]$chkAskUser.IsChecked
        $txtComputerName.IsEnabled = -not [bool]$chkAskUser.IsChecked
    }
    $chkAskLocale.Add_Checked($syncOobeControls)
    $chkAskLocale.Add_Unchecked($syncOobeControls)
    $chkAskUser.Add_Checked($syncOobeControls)
    $chkAskUser.Add_Unchecked($syncOobeControls)

    # ISO & Kaydet yeri secicileri
    $browseBtn.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog
        $ofd.Filter = "Windows ISO İmajı (*.iso)|*.iso"
        $ofd.Title  = "Resmi Windows 10/11 .ISO Dosyasını Seçin"
        if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $srcPathBox.Text = $ofd.FileName
            $baseName = [System.IO.Path]::GetFileNameWithoutExtension($ofd.FileName)
            $outPathBox.Text = Join-Path ([Environment]::GetFolderPath("Desktop")) ("${baseName}_WinLab.iso")
            $editionCombo.Items.Clear()
            $isoState.Editions = @()
            $imgInfoTxt.Text = "ISO seçildi. Sürümleri listelemek için 'Sürümleri Tara' butonuna basın."
        }
    })
    $browseOutBtn.Add_Click({
        $sfd = New-Object System.Windows.Forms.SaveFileDialog
        $sfd.Filter = "Önyüklenebilir ISO (*.iso)|*.iso"
        $sfd.FileName = if ($outPathBox.Text) { [System.IO.Path]::GetFileName($outPathBox.Text) } else { "WinLab_Windows.iso" }
        if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $outPathBox.Text = $sfd.FileName
        }
    })

    # ISO Surum Tarama (Arka plan, gecici Mount -> Get-WindowsImage -> garantili Dismount)
    $inspectBtn.Add_Click({
        $isoPath = $srcPathBox.Text.Trim()
        if (-not $isoPath -or (-not (Test-Path -LiteralPath $isoPath))) {
            $imgInfoTxt.Text = "Lütfen önce geçerli bir .iso dosyası seçin."
            return
        }
        $imgInfoTxt.Text = "ISO geçici bağlanıp içindeki sürümler (install.wim / install.esd) taranıyor..."
        $editionCombo.Items.Clear()
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $inspectBtn -StatusLabel $statusTxt -BusyText "ISO bağlanıp sürümler okunuyor..." -RawOutput -Variables @{ IsoPath = $isoPath } -WorkScript {
            $mounted = $false
            try {
                $null = Mount-DiskImage -ImagePath $IsoPath -PassThru -ErrorAction Stop
                $mounted = $true
                $driveRoot = $null
                for ($i = 0; $i -lt 20; $i++) {
                    $vol = Get-DiskImage -ImagePath $IsoPath -ErrorAction SilentlyContinue | Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter } | Select-Object -First 1
                    if ($vol -and $vol.DriveLetter) { $driveRoot = "$($vol.DriveLetter):"; break }
                    Start-Sleep -Milliseconds 250
                }
                if (-not $driveRoot) { throw "ISO sürücü harfi atanamadı." }

                $foundImg = $null; $imgKind = ""; $isDual = $false
                foreach ($probe in @(
                    @{ P = "$driveRoot\sources\install.wim"; K = "WIM"; D = $false },
                    @{ P = "$driveRoot\sources\install.esd"; K = "ESD"; D = $false },
                    @{ P = "$driveRoot\x64\sources\install.wim"; K = "WIM"; D = $true },
                    @{ P = "$driveRoot\x64\sources\install.esd"; K = "ESD"; D = $true }
                )) {
                    if (Test-Path -LiteralPath $probe.P) { $foundImg = $probe.P; $imgKind = $probe.K; $isDual = $probe.D; break }
                }
                if (-not $foundImg) { throw "ISO içinde install.wim veya install.esd bulunamadı." }

                $editions = @()
                foreach ($img in @(Get-WindowsImage -ImagePath $foundImg -ErrorAction Stop)) {
                    $det = Get-WindowsImage -ImagePath $foundImg -Index $img.ImageIndex -ErrorAction Stop
                    $archStr = switch ($det.Architecture) { 9 { "amd64" } 12 { "arm64" } 0 { "x86" } default { "amd64" } }
                    $editions += [PSCustomObject]@{
                        Index        = [int]$det.ImageIndex
                        ImageName    = $det.ImageName
                        EditionId    = $det.EditionId
                        Version      = $det.Version
                        Architecture = $archStr
                        SizeGB       = [math]::Round($det.ImageSize / 1GB, 2)
                        Languages    = (@($det.Languages) -join ", ")
                    }
                }
                return [PSCustomObject]@{
                    Kind     = $imgKind
                    IsDual   = $isDual
                    IsoGB    = [math]::Round((Get-Item -LiteralPath $IsoPath).Length / 1GB, 2)
                    Editions = $editions
                }
            } finally {
                if ($mounted) { try { Dismount-DiskImage -ImagePath $IsoPath -ErrorAction SilentlyContinue | Out-Null } catch {} }
            }
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) {
                $imgInfoTxt.Text = "ISO analiz hatası: $err"
                & $appendUiLog "ERROR" "ISO analiz hatası: $err"
                return
            }
            $editionCombo.Items.Clear()
            $isoState.Editions = @($res.Editions)
            $proIdx = 0
            for ($i = 0; $i -lt $isoState.Editions.Count; $i++) {
                $ed = $isoState.Editions[$i]
                $ci = New-Object System.Windows.Controls.ComboBoxItem
                $ci.Content = "Index $($ed.Index) — $($ed.ImageName)  ($($ed.SizeGB) GB · $($ed.Architecture) · v$($ed.Version) · $($ed.Languages))"
                $ci.Tag     = $ed
                [void]$editionCombo.Items.Add($ci)
                if ($ed.ImageName -match '\bPro\b' -and $proIdx -eq 0) { $proIdx = $i }
            }
            if ($editionCombo.Items.Count -gt 0) { $editionCombo.SelectedIndex = $proIdx }
            $dualNote = if ($res.IsDual) { " · Çift mimarili ISO (x64 seçilecek)" } else { "" }
            $imgInfoTxt.Text = "✓ ISO ($($res.IsoGB) GB · $($res.Kind)$dualNote) tarandı: $($isoState.Editions.Count) sürüm bulundu. Yalnızca seçilen tek Index işlenecek."
            & $appendUiLog "OK" "ISO tarandı ($($res.Kind), $($isoState.Editions.Count) sürüm)."
        }
    })

    # Streaming SHA-256 Dogrulama (Arka Plan, Canli % Ilerleme)
    $verifyHashBtn.Add_Click({
        $isoPath = $srcPathBox.Text.Trim()
        if (-not $isoPath -or (-not (Test-Path -LiteralPath $isoPath))) {
            $hashResTxt.Text = "Önce doğrulamak istediğiniz .iso dosyasını seçin."
            $hashResTxt.Foreground = $bc.ConvertFromString("#FBBF24")
            return
        }
        $expected = $expHashBox.Text.Trim()
        $hState = [hashtable]::Synchronized(@{ Percent = 0; Cancel = $false })
        $isoState.HashState = $hState
        $hashResTxt.Text = "SHA-256 hesaplanıyor (%0)..."
        $hashResTxt.Foreground = $bc.ConvertFromString("#22D3EE")
        $progBar.Value = 0

        $hTimer = New-Object System.Windows.Threading.DispatcherTimer
        $hTimer.Interval = [TimeSpan]::FromMilliseconds(200)
        $hTimer.Add_Tick({
            $progBar.Value = $hState.Percent
            $hashResTxt.Text = "SHA-256 hesaplanıyor (%$($hState.Percent))..."
        }.GetNewClosure())
        $hTimer.Start()

        $fnDef = (Get-Item "function:Get-IsoFileSha256").Definition
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $verifyHashBtn -StatusLabel $statusTxt -BusyText "ISO SHA-256 özeti arka planda hesaplanıyor..." -RawOutput -Variables @{ IsoPath = $isoPath; Expected = $expected; HState = $hState; FnDef = $fnDef } -WorkScript {
            Invoke-Expression ("function Get-IsoFileSha256 {`n" + $FnDef + "`n}")
            return (Get-IsoFileSha256 -FilePath $IsoPath -State $HState -ExpectedHash $Expected)
        } -OnCompleted {
            param($res, $err)
            $hTimer.Stop()
            $progBar.Value = 100
            $isoState.HashState = $null
            if ($err -and (-not $res)) {
                $hashResTxt.Text = "SHA-256 hatası: $err"
                $hashResTxt.Foreground = $bc.ConvertFromString("#F87171")
                return
            }
            if (-not $res.FormatValid) {
                $hashResTxt.Text = "⚠ Girilen beklenen değer geçerli 64 haneli SHA-256 değil.`nHesaplanan SHA-256: $($res.ActualHash)"
                $hashResTxt.Foreground = $bc.ConvertFromString("#FBBF24")
            } elseif ($res.IsMatch -eq $true) {
                $hashResTxt.Text = "✓ EŞLEŞTİ — Resmi Microsoft ISO doğrulandı!`nSHA-256: $($res.ActualHash)"
                $hashResTxt.Foreground = $bc.ConvertFromString("#4ADE80")
                & $appendUiLog "OK" "ISO SHA-256 doğrulandı (EŞLEŞTİ): $($res.ActualHash)"
            } elseif ($res.IsMatch -eq $false) {
                $hashResTxt.Text = "✗ EŞLEŞMEDİ! Dosya bozuk veya değiştirilmiş olabilir.`nHesaplanan: $($res.ActualHash)"
                $hashResTxt.Foreground = $bc.ConvertFromString("#F87171")
                & $appendUiLog "ERROR" "ISO SHA-256 EŞLEŞMEDİ! Hesaplanan: $($res.ActualHash)"
            } else {
                $hashResTxt.Text = "✓ Hesaplanan SHA-256: $($res.ActualHash)"
                $hashResTxt.Foreground = $bc.ConvertFromString("#22D3EE")
                & $appendUiLog "INFO" "ISO SHA-256 hesaplandı: $($res.ActualHash)"
            }
        }
    })

    # Config toplayici yardimci
    $collectIsoConfig = {
        $selEd = if ($editionCombo.SelectedItem) { $editionCombo.SelectedItem.Tag } else { $null }
        $wgList = @()
        if ($chkWgFirefox.IsChecked)  { $wgList += "Mozilla.Firefox" }
        if ($chkWgBrave.IsChecked)    { $wgList += "Brave.Brave" }
        if ($chkWg7Zip.IsChecked)     { $wgList += "7zip.7zip" }
        if ($chkWgVlc.IsChecked)      { $wgList += "VideoLAN.VLC" }
        if ($chkWgVcRedist.IsChecked) { $wgList += "abbodi1406.vcredist" }

        $outIso = $outPathBox.Text.Trim()
        $outDrive = if ($outIso -and $outIso -match '^[A-Za-z]:\\') { [System.IO.Path]::GetPathRoot($outIso) } else { "$env:SystemDrive\" }
        $workDir = Join-Path $outDrive "WinLab_ISO_Work"

        return @{
            SourceIsoPath          = $srcPathBox.Text.Trim()
            OutputIsoPath          = $outIso
            WorkDir                = $workDir
            ScriptRoot             = $sync.ScriptRoot
            CompiledScriptPath     = $PSCommandPath
            SelectedIndex          = if ($selEd) { [int]$selEd.Index } else { 0 }
            Architecture           = if ($selEd) { [string]$selEd.Architecture } else { "amd64" }
            ImageLanguage          = if ($selEd) { [string]$selEd.Languages } else { "tr-TR" }
            CompressionMode        = if ($compressCombo.SelectedItem) { [string]$compressCombo.SelectedItem.Tag } else { "ESD" }
            CleanAppx              = [bool]$chkCleanAppx.IsChecked
            CleanCapabilities      = [bool]$chkCleanCaps.IsChecked
            CleanLangExtras        = [bool]$chkCleanLangExtras.IsChecked
            CleanLegacyDrivers     = [bool]$chkCleanLegacyDrv.IsChecked
            CleanAiOneDrive        = [bool]$chkCleanAiOneDrive.IsChecked
            CleanWinSxS            = [bool]$chkCleanWinSxS.IsChecked
            CleanEdge              = [bool]$chkCleanEdge.IsChecked
            CleanWinRE             = [bool]$chkCleanWinRE.IsChecked
            CleanHelloFace         = [bool]$chkCleanHelloFace.IsChecked
            CleanStoreXbox         = [bool]$chkCleanStoreXbox.IsChecked
            PostCompactOS          = [bool]$chkPostCompactOS.IsChecked
            PostReservedStorageOff = [bool]$chkPostReservedOff.IsChecked
            PostHibernationOff     = [bool]$chkPostHiberOff.IsChecked
            WriteAutounattend      = [bool]$chkWriteAuto.IsChecked
            AskLocaleInOobe        = [bool]$chkAskLocale.IsChecked
            KeyboardLayout         = if ($cmbKeyboard.SelectedItem) { [string]$cmbKeyboard.SelectedItem.Tag } else { "TR-Q" }
            TimeZone               = if ($cmbTimeZone.SelectedItem) { [string]$cmbTimeZone.SelectedItem.Tag } else { "Turkey Standard Time" }
            AskUserInOobe          = [bool]$chkAskUser.IsChecked
            LocalUserName          = $txtLocalUser.Text
            ComputerName           = $txtComputerName.Text
            SkipMsaAndPrivacy      = [bool]$chkSkipMsa.IsChecked
            BypassHwChecks         = [bool]$chkBypassHw.IsChecked
            DisableBitLocker       = [bool]$chkDisableBL.IsChecked
            DriverMode             = if ($cmbDriverMode.SelectedItem) { [string]$cmbDriverMode.SelectedItem.Tag } else { "None" }
            EmbedMiniDebloatDesktop= [bool]$chkEmbedMini.IsChecked
            WingetApps             = $wgList
            VolumeLabel            = $txtVolLabel.Text
            KeepStagingFolder      = [bool]$chkKeepStaging.IsChecked
        }
    }

    # autounattend.xml Onizleme
    $dlg.FindName("IsoPreviewXmlBtn").Add_Click({
        try {
            $cfg = & $collectIsoConfig
            $xmlOut = Build-IsoAutounattendXml -Config $cfg
            $px = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="autounattend.xml Önizleme" Width="760" Height="540"
        WindowStartupLocation="CenterOwner" Background="#181818" Foreground="#F3F3F3" FontFamily="Segoe UI Variable Text, Segoe UI">
    <Grid Margin="14">
        <Grid.RowDefinitions>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <TextBox Name="XmlPrevBox" Grid.Row="0" IsReadOnly="True" TextWrapping="NoWrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                 Background="#0E0E0E" Foreground="#D4D4D4" BorderBrush="#2E2E2E" BorderThickness="1" Padding="10" FontFamily="Cascadia Mono, Consolas" FontSize="11.5"/>
        <DockPanel Grid.Row="1" Margin="0,10,0,0" LastChildFill="False">
            <Button Name="XmlCopyBtn" DockPanel.Dock="Left" Content="Panoya Kopyala" Padding="12,6" Background="#262626" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
            <Button Name="XmlCloseBtn" DockPanel.Dock="Right" Content="Kapat" Padding="14,6" Background="#262626" Foreground="#F3F3F3" BorderBrush="#3A3A3A" Cursor="Hand"/>
        </DockPanel>
    </Grid>
</Window>
"@
            [xml]$pDoc = $px
            $pWin = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $pDoc))
            $pWin.Owner = $dlg
            $pWin.FindName("XmlPrevBox").Text = $xmlOut
            $pWin.FindName("XmlCopyBtn").Add_Click({ try { [System.Windows.Clipboard]::SetText($xmlOut) } catch {} }.GetNewClosure())
            $pWin.FindName("XmlCloseBtn").Add_Click({ $pWin.Close() })
            [void]$pWin.ShowDialog()
        } catch {
            & $appendUiLog "ERROR" "XML önizleme hatası: $($_.Exception.Message)"
        }
    })

    # Takili WIM Temizle
    $cleanupWimBtn.Add_Click({
        $ans = [System.Windows.MessageBox]::Show("Yarıda kalmış DISM mount noktaları (/Cleanup-Mountpoints) temizlenecek. Devam edilsin mi?", "DISM Mount Temizliği", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }
        Invoke-UiAsyncTask -OwnerWindow $dlg -TriggerButton $cleanupWimBtn -StatusLabel $statusTxt -BusyText "DISM mount noktaları temizleniyor..." -WorkScript {
            $out = & dism.exe /Cleanup-Mountpoints 2>&1 | Out-String
            return $out.Trim()
        } -OnCompleted {
            param($res, $err)
            if ($err -and (-not $res)) { & $appendUiLog "WARN" "DISM Cleanup uyarısı: $err" }
            else { & $appendUiLog "OK" "DISM /Cleanup-Mountpoints tamamlandı." }
        }
    })

    $dlg.FindName("IsoClearLogBtn").Add_Click({ $logBox.Clear() })

    # ANA ISO DERLEME RUNSPACE'I (CreateRunspace($Host) ile canli konsol + modal log)
    $startBtn.Add_Click({
        if ($isoState.IsRunning) { return }
        $cfg = & $collectIsoConfig
        if (-not $cfg.SourceIsoPath -or (-not (Test-Path -LiteralPath $cfg.SourceIsoPath))) {
            [System.Windows.MessageBox]::Show("Lütfen önce 1. sekmeden geçerli bir Windows .iso dosyası seçin.", "ISO Seçilmedi", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        if ($cfg.SelectedIndex -lt 1) {
            [System.Windows.MessageBox]::Show("Lütfen 1. sekmeden 'Sürümleri Tara' butonuna basıp işlenecek Windows sürümünü (Index) seçin.", "Sürüm Seçilmedi", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        if (-not $cfg.OutputIsoPath) {
            [System.Windows.MessageBox]::Show("Lütfen geçerli bir çıktı .iso kayıt yolu belirleyin.", "Çıktı Yolu Eksik", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }

        $compLabel = if ($cfg.CompressionMode -eq "ESD") { "install.esd (En küçük boyut)" } else { "install.wim (Hızlı)" }
        $confirm = "Özel Windows ISO oluşturulacak:`n• Kaynak: $([System.IO.Path]::GetFileName($cfg.SourceIsoPath)) (Index $($cfg.SelectedIndex))`n• Sıkıştırma: $compLabel`n• Çıktı: $($cfg.OutputIsoPath)`n`nİşlem arka planda çalışır (pencere donmaz) ve sıkıştırma moduna göre 5–20 dk sürebilir. Başlatılsın mı?"
        if ([System.Windows.MessageBox]::Show($confirm, "ISO Stüdyosu — Derleme Onayı", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question) -ne [System.Windows.MessageBoxResult]::Yes) {
            return
        }

        $isoState.IsRunning       = $true
        $isoState.CancelRequested = $false
        $startBtn.IsEnabled       = $false
        $inspectBtn.IsEnabled     = $false
        $cleanupWimBtn.IsEnabled  = $false
        $cancelBtn.Visibility     = [System.Windows.Visibility]::Visible
        $cancelBtn.IsEnabled      = $true
        $progBar.Value            = 0
        $stepTxt.Text             = "ISO derleme boru hattı başlatılıyor..."

        $rs = [runspacefactory]::CreateRunspace($Host)
        $rs.ApartmentState = "STA"
        $rs.ThreadOptions  = "ReuseThread"
        $rs.Open()
        $rs.SessionStateProxy.SetVariable("sync", $sync)
        $rs.SessionStateProxy.SetVariable("isoState", $isoState)
        $rs.SessionStateProxy.SetVariable("isoCfg", $cfg)
        $rs.SessionStateProxy.SetVariable("isoUi", @{
            Window      = $dlg
            LogBox      = $logBox
            ProgressBar = $progBar
            StatusTxt   = $statusTxt
            StepTxt     = $stepTxt
        })

        foreach ($fnName in @(
            "Write-DebloatLog", "Find-OscdimgPath", "Remove-OfflineProtectedPath",
            "Dismount-OfflineRegistryHive", "Invoke-IsoExternalProcess",
            "Build-IsoFirstLogonScript", "Build-IsoAutounattendXml", "Invoke-IsoStudioBuildPipeline"
        )) {
            $cmdItem = Get-Item "function:$fnName" -ErrorAction SilentlyContinue
            if ($cmdItem) {
                $rs.SessionStateProxy.InvokeProvider.Item.Set("function:$fnName", $cmdItem.Definition)
            }
        }

        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        $isoState.WorkerPS = $ps
        $isoState.WorkerRS = $rs

        [void]$ps.AddScript({
            $logCb = {
                param([string]$lvl, [string]$msg)
                Write-DebloatLog -Level $lvl -Message "[ISO] $msg"
                if ($isoUi.Window -and (-not $isoUi.Window.Dispatcher.HasShutdownStarted)) {
                    $ts = Get-Date -Format "HH:mm:ss"
                    $ln = "[$ts] [$lvl] $msg"
                    $mCopy = $msg
                    try {
                        $null = $isoUi.Window.Dispatcher.BeginInvoke([action]{
                            try {
                                $isoUi.LogBox.AppendText("$ln`r`n")
                                $isoUi.LogBox.ScrollToEnd()
                                $isoUi.StatusTxt.Text = $mCopy
                            } catch {}
                        }.GetNewClosure())
                    } catch {}
                }
            }
            $progCb = {
                param([int]$pct, [string]$st)
                if ($isoUi.Window -and (-not $isoUi.Window.Dispatcher.HasShutdownStarted)) {
                    $pCopy = $pct; $sCopy = $st
                    try {
                        $null = $isoUi.Window.Dispatcher.BeginInvoke([action]{
                            try {
                                $isoUi.ProgressBar.Value = $pCopy
                                $isoUi.StepTxt.Text = $sCopy
                            } catch {}
                        }.GetNewClosure())
                    } catch {}
                }
            }
            try {
                $res = Invoke-IsoStudioBuildPipeline -Config $isoCfg -IsoState $isoState -LogCallback $logCb -ProgressCallback $progCb
                return [PSCustomObject]@{ Success = $true; Cancelled = $false; Result = $res; Error = $null }
            } catch {
                $errMsg = $_.Exception.Message
                $isCan  = ($errMsg -eq "USER_CANCELLED")
                if ($isCan) {
                    & $logCb "WARN" "ISO derlemesi kullanıcı tarafından iptal edildi; tüm mount ve hive kilitleri temizlendi."
                } else {
                    & $logCb "ERROR" "ISO derleme hatası: $errMsg"
                }
                return [PSCustomObject]@{ Success = $false; Cancelled = $isCan; Result = $null; Error = $errMsg }
            } finally {
                $isoState.IsRunning = $false
            }
        })

        $handle = $ps.BeginInvoke()
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(250)
        $wCtx = @{ PS = $ps; RS = $rs; Handle = $handle; Timer = $timer }
        $timer.Add_Tick({
            if ($wCtx.Handle.IsCompleted -or ($dlg.Dispatcher.HasShutdownStarted)) {
                $wCtx.Timer.Stop()
                $outcome = $null
                try {
                    $out = $wCtx.PS.EndInvoke($wCtx.Handle)
                    if ($out -and $out.Count -gt 0) { $outcome = $out[0] }
                } catch {}
                try { $wCtx.PS.Dispose() } catch {}
                try { $wCtx.RS.Close(); $wCtx.RS.Dispose() } catch {}
                $isoState.WorkerPS  = $null
                $isoState.WorkerRS  = $null
                $isoState.IsRunning = $false

                if (-not $dlg.Dispatcher.HasShutdownStarted -and $dlg.IsLoaded) {
                    $startBtn.IsEnabled      = $true
                    $inspectBtn.IsEnabled    = $true
                    $cleanupWimBtn.IsEnabled = $true
                    $cancelBtn.IsEnabled     = $false
                    $cancelBtn.Visibility    = [System.Windows.Visibility]::Collapsed

                    if ($outcome -and $outcome.Success) {
                        $r = $outcome.Result
                        if ($r.IsoCreated) {
                            [System.Windows.MessageBox]::Show("Özel önyüklenebilir Windows ISO başarıyla oluşturuldu!`n`nKonum: $($r.OutputPath)`nBoyut: $($r.SizeGB) GB", "ISO Stüdyosu — Tamamlandı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
                        } else {
                            [System.Windows.MessageBox]::Show("İmaj başarıyla özelleştirildi ancak oscdimg.exe (Windows ADK) bulunamadığı için .iso paketlenemedi.`n`nHazır ISO klasörü ve install dosyası korundu:`n$($r.StagingDir)`n`nWindows ADK (Deployment Tools) kurup tekrar çalıştırabilir veya bu klasörü doğrudan kullanabilirsiniz.", "Hazır ISO Klasörü Saklandı", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
                        }
                    } elseif ($outcome -and $outcome.Cancelled) {
                        $stepTxt.Text = "İptal edildi — Tüm geçici bağlantılar temizlendi."
                    } elseif ($outcome -and $outcome.Error) {
                        $stepTxt.Text = "Hata oluştu (geçici kilitler temizlendi)."
                        [System.Windows.MessageBox]::Show("ISO derleme sırasında hata oluştu (tüm mount ve hive bağlantıları güvenle temizlendi):`n`n$($outcome.Error)", "ISO Stüdyosu Hatası", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
                    }
                }
            }
        }.GetNewClosure())
        $timer.Start()
    })

    $cancelBtn.Add_Click({
        $isoState.CancelRequested = $true
        $cancelBtn.IsEnabled      = $false
        $stepTxt.Text             = "İptal ediliyor — Bağlı WIM ve kayıt defteri kilitleri güvenle çözülüyor..."
        try { if ($isoState.ActiveProc -and (-not $isoState.ActiveProc.HasExited)) { $isoState.ActiveProc.Kill() } } catch {}
    })

    $closeBtn.Add_Click({ $dlg.Close() })

    $dlg.Add_Closing({
        param($s, $e)
        if ($isoState.HashState) { $isoState.HashState.Cancel = $true }
        if ($isoState.IsRunning) {
            $ans = [System.Windows.MessageBox]::Show(
                "ISO derleme işlemi hâlâ devam ediyor! Pencereyi kapatırsanız işlem iptal edilip bağlı WIM güvenle çözülmeye çalışılacak. Yine de kapatmak istiyor musunuz?",
                "ISO Stüdyosu — İşlem Sürüyor",
                [System.Windows.MessageBoxButton]::YesNo,
                [System.Windows.MessageBoxImage]::Warning
            )
            if ($ans -ne [System.Windows.MessageBoxResult]::Yes) {
                $e.Cancel = $true
                return
            }
            $isoState.CancelRequested = $true
            try { if ($isoState.ActiveProc -and (-not $isoState.ActiveProc.HasExited)) { $isoState.ActiveProc.Kill() } } catch {}
        }
    })

    # Acilista arka planda oscdimg ve canli BitLocker kontrolu (pencere aninda acilir)
    $dlg.Add_ContentRendered({
        & $updateEstimates
        & $syncOobeControls

        $oscPath = Find-OscdimgPath -ScriptRoot $sync.ScriptRoot
        if ($oscPath) {
            $oscdimgBadge.Background   = $bc.ConvertFromString("#143521")
            $oscdimgBadge.BorderBrush  = $bc.ConvertFromString("#2E5B3E")
            $oscdimgBadgeTxt.Foreground = $bc.ConvertFromString("#4ADE80")
            $oscdimgBadgeTxt.Text      = "oscdimg: Hazır"
            $oscdimgBadge.ToolTip      = $oscPath
        } else {
            $oscdimgBadge.Background   = $bc.ConvertFromString("#382D16")
            $oscdimgBadge.BorderBrush  = $bc.ConvertFromString("#78551B")
            $oscdimgBadgeTxt.Foreground = $bc.ConvertFromString("#FBBF24")
            $oscdimgBadgeTxt.Text      = "oscdimg: Yok (ADK Gerekir)"
            $oscdimgBadge.ToolTip      = "oscdimg.exe bulunamadı; yine de hazır ISO klasörü + install.esd üretilebilir."
        }

        $blFnDef = (Get-Item "function:Get-LiveBitLockerDrives").Definition
        Invoke-UiAsyncTask -OwnerWindow $dlg -RawOutput -Variables @{ BlFnDef = $blFnDef } -WorkScript {
            Invoke-Expression ("function Get-LiveBitLockerDrives {`n" + $BlFnDef + "`n}")
            return ,(Get-LiveBitLockerDrives)
        } -OnCompleted {
            param($res, $err)
            $drives = @($res | Where-Object { $_ })
            if ($drives.Count -gt 0) {
                $drvList = ($drives -join ", ")
                $blTxt.Text = "⚠ CANLI BITLOCKER UYARISI: Bu bilgisayarda $drvList sürücüsünde BitLocker / Cihaz Şifrelemesi şu an AKTİF! Format öncesi bu sürücülerin 48 haneli kurtarma anahtarını mutlaka yedekleyin veya şifrelemesini kapatın."
                $blBanner.Visibility = [System.Windows.Visibility]::Visible
            }
        }
    })

    [void]$dlg.ShowDialog()
}
