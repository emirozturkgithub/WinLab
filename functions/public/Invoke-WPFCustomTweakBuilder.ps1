function Invoke-WPFCustomTweakBuilder {
    $xamlStr = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Özel Ayar Oluşturucu (Custom Tweak Studio)"
        Height="700" Width="1020" MinHeight="600" MinWidth="880"
        WindowStartupLocation="CenterOwner" Background="#161616" Foreground="#F3F3F3"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Window.Resources>
        <Style x:Key="CbPrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#A78BFA"/>
            <Setter Property="Foreground" Value="#0A0A0A"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Padding" Value="16,8"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#C4B5FD"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="CbSecBtn" TargetType="Button">
            <Setter Property="Background" Value="#262626"/>
            <Setter Property="Foreground" Value="#EAEAEA"/>
            <Setter Property="BorderBrush" Value="#383838"/>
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
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#333333"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="CbDangerBtn" TargetType="Button" BasedOn="{StaticResource CbSecBtn}">
            <Setter Property="Background" Value="#341919"/>
            <Setter Property="Foreground" Value="#FCA5A5"/>
            <Setter Property="BorderBrush" Value="#5C2626"/>
        </Style>
        <Style TargetType="TextBox">
            <Setter Property="Background" Value="#101010"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="BorderBrush" Value="#333333"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="CaretBrush" Value="#A78BFA"/>
            <Setter Property="Padding" Value="8,6"/>
            <Setter Property="FontSize" Value="12"/>
        </Style>
        <Style TargetType="ComboBoxItem">
            <Setter Property="Background" Value="#1E1E1E"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="Padding" Value="8,6"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBoxItem">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="Bd" Property="Background" Value="#332652"/></Trigger>
                            <Trigger Property="IsSelected" Value="True"><Setter TargetName="Bd" Property="Background" Value="#2D2345"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="ComboBox">
            <Setter Property="Background" Value="#1E1E1E"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="BorderBrush" Value="#383838"/>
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
                                                <TextBlock Grid.Column="1" Text="▾" Foreground="#B8B8B8" HorizontalAlignment="Center" VerticalAlignment="Center" FontSize="11"/>
                                            </Grid>
                                        </Border>
                                    </ControlTemplate>
                                </ToggleButton.Template>
                            </ToggleButton>
                            <ContentPresenter x:Name="ContentSite" IsHitTestVisible="False" Content="{TemplateBinding SelectionBoxItem}"
                                              ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" Margin="9,4,26,4" VerticalAlignment="Center" HorizontalAlignment="Left"/>
                            <Popup x:Name="Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Fade">
                                <Grid MinWidth="{TemplateBinding ActualWidth}" MaxHeight="{TemplateBinding MaxDropDownHeight}">
                                    <Border Background="#1E1E1E" BorderBrush="#444444" BorderThickness="1" CornerRadius="5">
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
        <Style TargetType="ListBoxItem">
            <Setter Property="Background" Value="#1E1E1E"/>
            <Setter Property="Foreground" Value="#F3F3F3"/>
            <Setter Property="Padding" Value="10,8"/>
            <Setter Property="Margin" Value="0,0,0,5"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ListBoxItem">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="#2E2E2E" BorderThickness="1" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#272727"/></Trigger>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#251C38"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#A78BFA"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- HEADER -->
        <DockPanel Grid.Row="0" Margin="0,0,0,12" LastChildFill="False">
            <StackPanel DockPanel.Dock="Left">
                <TextBlock Text="Özel Ayar Oluşturucu (Custom Tweak Studio)" FontSize="18" FontWeight="SemiBold" Foreground="#A78BFA"/>
                <TextBlock Name="CbSubTxt" Text="Kendi Registry veya PowerShell ayarlarınızı ekleyin; anında ana listeye yansır ve JSON olarak paylaşılabilir." FontSize="12" Foreground="#9A9A9A" Margin="0,3,0,0"/>
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                <Button Name="CbImportBtn" Content="JSON İçe Aktar" Style="{StaticResource CbSecBtn}" Margin="0,0,6,0"/>
                <Button Name="CbExportBtn" Content="JSON Dışa Aktar" Style="{StaticResource CbSecBtn}"/>
            </StackPanel>
        </DockPanel>

        <!-- BODY -->
        <Grid Grid.Row="1">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="270"/>
                <ColumnDefinition Width="14"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>

            <!-- LEFT: SAVED CUSTOM TWEAKS -->
            <Border Grid.Column="0" Background="#121212" BorderBrush="#2A2A2A" BorderThickness="1" CornerRadius="8" Padding="10">
                <DockPanel>
                    <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8" LastChildFill="False">
                        <TextBlock Name="CbListHeader" DockPanel.Dock="Left" Text="Özel Ayarlarım (0)" FontSize="12.5" FontWeight="SemiBold" Foreground="#D8D8D8" VerticalAlignment="Center"/>
                        <Button Name="CbNewBtn" DockPanel.Dock="Right" Content="+ Yeni" Style="{StaticResource CbSecBtn}" Padding="9,3" FontSize="11"/>
                    </DockPanel>
                    <Button Name="CbDeleteBtn" DockPanel.Dock="Bottom" Content="Seçili Özel Ayarı Sil" Style="{StaticResource CbDangerBtn}" Margin="0,8,0,0" IsEnabled="False"/>
                    <ListBox Name="CbList" Background="Transparent" BorderThickness="0" ScrollViewer.HorizontalScrollBarVisibility="Disabled"/>
                </DockPanel>
            </Border>

            <!-- RIGHT: EDITOR FORM -->
            <Border Grid.Column="2" Background="#121212" BorderBrush="#2A2A2A" BorderThickness="1" CornerRadius="8" Padding="14">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <StackPanel>
                        <Grid Margin="0,0,0,10">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="180"/>
                            </Grid.ColumnDefinitions>
                            <StackPanel Grid.Column="0">
                                <TextBlock Text="Ayar Adı *" FontSize="11.5" Foreground="#B8B8B8" Margin="0,0,0,4"/>
                                <TextBox Name="CbNameBox"/>
                            </StackPanel>
                            <StackPanel Grid.Column="2">
                                <TextBlock Text="Ayar ID (Otomatik custom-*)" FontSize="11.5" Foreground="#B8B8B8" Margin="0,0,0,4"/>
                                <TextBox Name="CbIdBox"/>
                            </StackPanel>
                        </Grid>

                        <TextBlock Text="Açıklama" FontSize="11.5" Foreground="#B8B8B8" Margin="0,0,0,4"/>
                        <TextBox Name="CbDescBox" Margin="0,0,0,10"/>

                        <Grid Margin="0,0,0,12">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="130"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="140"/>
                            </Grid.ColumnDefinitions>
                            <StackPanel Grid.Column="0">
                                <TextBlock Text="Kategori" FontSize="11.5" Foreground="#B8B8B8" Margin="0,0,0,4"/>
                                <ComboBox Name="CbTabCombo"/>
                            </StackPanel>
                            <StackPanel Grid.Column="2">
                                <TextBlock Text="Seviye" FontSize="11.5" Foreground="#B8B8B8" Margin="0,0,0,4"/>
                                <ComboBox Name="CbTierCombo"/>
                            </StackPanel>
                            <StackPanel Grid.Column="4" VerticalAlignment="Bottom">
                                <CheckBox Name="CbRestartExpChk" Content="Explorer Yenile" IsChecked="False" Foreground="#D4D4D4" FontSize="12" Margin="4,0,0,6"/>
                            </StackPanel>
                        </Grid>

                        <!-- KIND SWITCHER -->
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,10">
                            <Button Name="CbModeRegBtn" Content="Registry Ayarı" Style="{StaticResource CbSecBtn}" Margin="0,0,6,0"/>
                            <Button Name="CbModePsBtn" Content="PowerShell Betiği" Style="{StaticResource CbSecBtn}"/>
                        </StackPanel>

                        <!-- REGISTRY SECTION -->
                        <Border Name="CbRegSection" Background="#171717" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="12">
                            <StackPanel>
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="110"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0">
                                        <TextBlock Text="Kök (Hive)" FontSize="11" Foreground="#A8A8A8" Margin="0,0,0,3"/>
                                        <ComboBox Name="CbRegHiveCombo"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="2">
                                        <TextBlock Text="Alt Yol (örn: Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced)" FontSize="11" Foreground="#A8A8A8" Margin="0,0,0,3"/>
                                        <TextBox Name="CbRegSubPathBox"/>
                                    </StackPanel>
                                </Grid>

                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="125"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0">
                                        <TextBlock Text="Değer Adı (Value Name)" FontSize="11" Foreground="#A8A8A8" Margin="0,0,0,3"/>
                                        <TextBox Name="CbRegNameBox"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="2">
                                        <TextBlock Text="Veri Tipi" FontSize="11" Foreground="#A8A8A8" Margin="0,0,0,3"/>
                                        <ComboBox Name="CbRegTypeCombo"/>
                                    </StackPanel>
                                </Grid>

                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0">
                                        <TextBlock Text="Uygulama Değeri (Apply Value)" FontSize="11" Foreground="#A8A8A8" Margin="0,0,0,3"/>
                                        <TextBox Name="CbRegApplyBox"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="2">
                                        <TextBlock Text="Geri Alma Değeri (Undo Value)" FontSize="11" Foreground="#A8A8A8" Margin="0,0,0,3"/>
                                        <TextBox Name="CbRegUndoBox"/>
                                    </StackPanel>
                                </Grid>

                                <DockPanel Margin="0,2,0,8" LastChildFill="False">
                                    <CheckBox Name="CbRegDelUndoChk" DockPanel.Dock="Left" Content="Geri alırken bu Registry değerini sil (deleteOnUndo)" IsChecked="False" Foreground="#CFCFCF" FontSize="11.5" VerticalAlignment="Center"/>
                                    <Button Name="CbAddRegRowBtn" DockPanel.Dock="Right" Content="+ Kayıt Satırı Ekle" Style="{StaticResource CbSecBtn}" Padding="10,4" FontSize="11.5"/>
                                </DockPanel>

                                <TextBlock Text="Eklenen Registry Satırları (Tek ayara birden fazla satır ekleyebilirsiniz; satıra çift tıklayıp çıkarın):" FontSize="11" Foreground="#8E8E8E" Margin="0,0,0,4"/>
                                <ListBox Name="CbRegEntriesList" Height="110" Background="#0E0E0E" BorderBrush="#2A2A2A" BorderThickness="1"/>
                            </StackPanel>
                        </Border>

                        <!-- POWERSHELL SECTION -->
                        <Border Name="CbPsSection" Visibility="Collapsed" Background="#171717" BorderBrush="#2C2C2C" BorderThickness="1" CornerRadius="6" Padding="12">
                            <StackPanel>
                                <TextBlock Text="Uygulama Betiği (Apply — PowerShell 5.1)" FontSize="11.5" Foreground="#C4B5FD" Margin="0,0,0,4"/>
                                <TextBox Name="CbPsApplyBox" Height="110" AcceptsReturn="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" FontFamily="Cascadia Mono, Consolas" Margin="0,0,0,10"/>
                                <TextBlock Text="Geri Alma Betiği (Undo — İsteğe bağlı)" FontSize="11.5" Foreground="#A8A8A8" Margin="0,0,0,4"/>
                                <TextBox Name="CbPsUndoBox" Height="95" AcceptsReturn="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" FontFamily="Cascadia Mono, Consolas"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </Border>
        </Grid>

        <!-- FOOTER -->
        <DockPanel Grid.Row="2" Margin="0,12,0,0" LastChildFill="False">
            <TextBlock Name="CbStatusTxt" DockPanel.Dock="Left" Text="Depolama: %LOCALAPPDATA%\WinLab\custom-tweaks.json" FontSize="11.5" Foreground="#9A9A9A" VerticalAlignment="Center"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button Name="CbCloseBtn" Content="Kapat" Style="{StaticResource CbSecBtn}" Margin="0,0,8,0"/>
                <Button Name="CbSaveBtn" Content="Kaydet ve Listeye Ekle" Style="{StaticResource CbPrimaryBtn}"/>
            </StackPanel>
        </DockPanel>
    </Grid>
</Window>
"@

    [xml]$doc = $xamlStr
    $win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $doc))
    $win.Owner = $sync.Window

    $cbList       = $win.FindName("CbList")
    $listHeader   = $win.FindName("CbListHeader")
    $newBtn       = $win.FindName("CbNewBtn")
    $delBtn       = $win.FindName("CbDeleteBtn")
    $importBtn    = $win.FindName("CbImportBtn")
    $exportBtn    = $win.FindName("CbExportBtn")
    $nameBox      = $win.FindName("CbNameBox")
    $idBox        = $win.FindName("CbIdBox")
    $descBox      = $win.FindName("CbDescBox")
    $tabCombo     = $win.FindName("CbTabCombo")
    $tierCombo    = $win.FindName("CbTierCombo")
    $restartChk   = $win.FindName("CbRestartExpChk")
    $modeRegBtn   = $win.FindName("CbModeRegBtn")
    $modePsBtn    = $win.FindName("CbModePsBtn")
    $regSection   = $win.FindName("CbRegSection")
    $psSection    = $win.FindName("CbPsSection")
    $regHiveCombo = $win.FindName("CbRegHiveCombo")
    $regSubBox    = $win.FindName("CbRegSubPathBox")
    $regNameBox   = $win.FindName("CbRegNameBox")
    $regTypeCombo = $win.FindName("CbRegTypeCombo")
    $regApplyBox  = $win.FindName("CbRegApplyBox")
    $regUndoBox   = $win.FindName("CbRegUndoBox")
    $regDelChk    = $win.FindName("CbRegDelUndoChk")
    $addRegRowBtn = $win.FindName("CbAddRegRowBtn")
    $regList      = $win.FindName("CbRegEntriesList")
    $psApplyBox   = $win.FindName("CbPsApplyBox")
    $psUndoBox    = $win.FindName("CbPsUndoBox")
    $statusTxt    = $win.FindName("CbStatusTxt")
    $saveBtn      = $win.FindName("CbSaveBtn")
    $closeBtn     = $win.FindName("CbCloseBtn")

    $bConv = New-Object System.Windows.Media.BrushConverter

    foreach ($t in @("Özel Ayarlar", "Gizlilik", "GPU", "Oyun & Ses", "Güç & İşlemci", "Performans", "Disk & Bellek", "Tarayıcılar", "Uygulamalar", "Servisler", "Sistem & Güvenlik", "Arayüz", "Ağ & Güncelleme", "Görevler", "Bakım")) {
        [void]$tabCombo.Items.Add($t)
    }
    $tabCombo.SelectedIndex = 0

    foreach ($tr in @("Özel", "Low", "Medium", "High", "Ultra")) { [void]$tierCombo.Items.Add($tr) }
    $tierCombo.SelectedIndex = 0

    foreach ($hv in @("HKCU:\", "HKLM:\", "HKCR:\")) { [void]$regHiveCombo.Items.Add($hv) }
    $regHiveCombo.SelectedIndex = 0

    foreach ($rt in @("DWord", "String", "QWord", "ExpandString")) { [void]$regTypeCombo.Items.Add($rt) }
    $regTypeCombo.SelectedIndex = 0

    $builderState = @{
        Mode       = "Registry"
        Tweaks     = New-Object System.Collections.ArrayList
        RegEntries = New-Object System.Collections.ArrayList
        EditingId  = ""
    }

    $setEditorMode = {
        param([string]$ModeName)
        $builderState.Mode = $ModeName
        if ($ModeName -eq "Registry") {
            $regSection.Visibility = [System.Windows.Visibility]::Visible
            $psSection.Visibility  = [System.Windows.Visibility]::Collapsed
            $modeRegBtn.BorderBrush = $bConv.ConvertFromString("#A78BFA")
            $modeRegBtn.Foreground  = $bConv.ConvertFromString("#C4B5FD")
            $modePsBtn.BorderBrush  = $bConv.ConvertFromString("#383838")
            $modePsBtn.Foreground   = $bConv.ConvertFromString("#EAEAEA")
        } else {
            $regSection.Visibility = [System.Windows.Visibility]::Collapsed
            $psSection.Visibility  = [System.Windows.Visibility]::Visible
            $modePsBtn.BorderBrush  = $bConv.ConvertFromString("#A78BFA")
            $modePsBtn.Foreground   = $bConv.ConvertFromString("#C4B5FD")
            $modeRegBtn.BorderBrush = $bConv.ConvertFromString("#383838")
            $modeRegBtn.Foreground  = $bConv.ConvertFromString("#EAEAEA")
        }
    }

    $refreshRegListUI = {
        $regList.Items.Clear()
        foreach ($r in $builderState.RegEntries) {
            $uTxt = if ($r.deleteOnUndo) { "(Geri Al: Sil)" } else { "(Geri Al: $($r.undoValue))" }
            $lbi = New-Object System.Windows.Controls.ListBoxItem
            $lbi.Tag     = $r
            $lbi.Content = "$($r.path)\$($r.name) = $($r.applyValue) [$($r.type)] $uTxt"
            $lbi.FontFamily = New-Object System.Windows.Media.FontFamily("Cascadia Mono, Consolas")
            $lbi.FontSize   = 11
            [void]$regList.Items.Add($lbi)
        }
    }

    $clearForm = {
        $builderState.EditingId = ""
        $nameBox.Text = ""
        $idBox.Text   = ""
        $descBox.Text = ""
        $tabCombo.SelectedIndex  = 0
        $tierCombo.SelectedIndex = 0
        $restartChk.IsChecked    = $false
        $regHiveCombo.SelectedIndex = 0
        $regSubBox.Text   = ""
        $regNameBox.Text  = ""
        $regTypeCombo.SelectedIndex = 0
        $regApplyBox.Text = "1"
        $regUndoBox.Text  = "0"
        $regDelChk.IsChecked = $false
        $builderState.RegEntries.Clear()
        & $refreshRegListUI
        $psApplyBox.Text = ""
        $psUndoBox.Text  = ""
        $delBtn.IsEnabled = $false
        & $setEditorMode "Registry"
    }

    $refreshCustomListUI = {
        $cbList.Items.Clear()
        $listHeader.Text = "Özel Ayarlarım ($($builderState.Tweaks.Count))"
        foreach ($tw in $builderState.Tweaks) {
            $lbi = New-Object System.Windows.Controls.ListBoxItem
            $lbi.Tag = $tw
            $sp = New-Object System.Windows.Controls.StackPanel
            $t1 = New-Object System.Windows.Controls.TextBlock
            $t1.Text = "$($tw.name)"; $t1.FontSize = 12.5; $t1.FontWeight = "Medium"; $t1.TextTrimming = "CharacterEllipsis"
            $kindLbl = if ($tw.psCommands -and $tw.psCommands.Count -gt 0) { "PowerShell" } else { "Registry ($($tw.registry.Count))" }
            $t2 = New-Object System.Windows.Controls.TextBlock
            $t2.Text = "$($tw.tab) · $kindLbl"; $t2.FontSize = 11; $t2.Foreground = $bConv.ConvertFromString("#9A9A9A")
            [void]$sp.Children.Add($t1)
            [void]$sp.Children.Add($t2)
            $lbi.Content = $sp
            [void]$cbList.Items.Add($lbi)
        }
    }

    $parseTypedValue = {
        param([string]$RawVal, [string]$TypeName)
        if ($TypeName -eq "DWord") {
            $parsed = 0
            if ([int64]::TryParse($RawVal.Trim(), [ref]$parsed)) { return $parsed }
            return 0
        } elseif ($TypeName -eq "QWord") {
            $parsedQ = 0
            if ([int64]::TryParse($RawVal.Trim(), [ref]$parsedQ)) { return $parsedQ }
            return 0
        }
        return $RawVal
    }

    $buildRegEntryFromInputs = {
        $sub = $regSubBox.Text.Trim().TrimStart('\')
        $valName = $regNameBox.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($sub) -or [string]::IsNullOrWhiteSpace($valName)) { return $null }
        $hive = "$($regHiveCombo.SelectedItem)"
        $rType = "$($regTypeCombo.SelectedItem)"
        $fullPath = if ($sub -match '^(HKCU|HKLM|HKCR):\\') { $sub } else { "$hive$sub" }
        return [PSCustomObject]@{
            path         = $fullPath
            name         = $valName
            type         = $rType
            applyValue   = (& $parseTypedValue $regApplyBox.Text $rType)
            undoValue    = (& $parseTypedValue $regUndoBox.Text $rType)
            deleteOnUndo = [bool]$regDelChk.IsChecked
        }
    }

    $modeRegBtn.Add_Click({ & $setEditorMode "Registry" })
    $modePsBtn.Add_Click({ & $setEditorMode "PowerShell" })

    $addRegRowBtn.Add_Click({
        $entry = & $buildRegEntryFromInputs
        if (-not $entry) {
            [System.Windows.MessageBox]::Show("Registry alt yolu ve Değer Adı boş bırakılamaz.", "Özel Ayar Oluşturucu", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }
        [void]$builderState.RegEntries.Add($entry)
        & $refreshRegListUI
        $regNameBox.Text = ""
        $statusTxt.Text  = "Registry satırı eklendi ($($builderState.RegEntries.Count) satır)."
    })

    $regList.Add_MouseDoubleClick({
        $sel = $regList.SelectedItem
        if ($sel -and $sel.Tag) {
            [void]$builderState.RegEntries.Remove($sel.Tag)
            & $refreshRegListUI
        }
    })

    $cbList.Add_SelectionChanged({
        $sel = $cbList.SelectedItem
        if (-not $sel -or -not $sel.Tag) { $delBtn.IsEnabled = $false; return }
        $tw = $sel.Tag
        $builderState.EditingId = [string]$tw.id
        $nameBox.Text = [string]$tw.name
        $idBox.Text   = [string]$tw.id
        $descBox.Text = [string]$tw.description
        $tabCombo.SelectedItem  = if ($tabCombo.Items.Contains($tw.tab)) { $tw.tab } else { "Özel Ayarlar" }
        $tierCombo.SelectedItem = if ($tierCombo.Items.Contains($tw.tier)) { $tw.tier } else { "Özel" }
        $restartChk.IsChecked   = [bool]$tw.restartExplorer
        $delBtn.IsEnabled       = $true

        $builderState.RegEntries.Clear()
        if ($tw.registry -and $tw.registry.Count -gt 0) {
            foreach ($r in $tw.registry) { [void]$builderState.RegEntries.Add($r) }
        }
        & $refreshRegListUI

        if ($tw.psCommands -and $tw.psCommands.Count -gt 0) {
            $psApplyBox.Text = [string]$tw.psCommands[0].apply
            $psUndoBox.Text  = [string]$tw.psCommands[0].undo
            & $setEditorMode "PowerShell"
        } else {
            $psApplyBox.Text = ""
            $psUndoBox.Text  = ""
            & $setEditorMode "Registry"
        }
    })

    $newBtn.Add_Click({
        $cbList.SelectedItem = $null
        & $clearForm
        [void]$nameBox.Focus()
    })

    $saveBtn.Add_Click({
        $nm = $nameBox.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($nm)) {
            [System.Windows.MessageBox]::Show("Lütfen bir Ayar Adı girin.", "Özel Ayar Oluşturucu", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
            return
        }

        $regArr = @()
        $psArr  = @()

        if ($builderState.Mode -eq "Registry") {
            if ($builderState.RegEntries.Count -eq 0) {
                $inlineEntry = & $buildRegEntryFromInputs
                if ($inlineEntry) { [void]$builderState.RegEntries.Add($inlineEntry); & $refreshRegListUI }
            }
            if ($builderState.RegEntries.Count -eq 0) {
                [System.Windows.MessageBox]::Show("En az 1 geçerli Registry yolu ve Değer Adı girin.", "Özel Ayar Oluşturucu", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
                return
            }
            $regArr = @($builderState.RegEntries)
        } else {
            $apScript = $psApplyBox.Text.Trim()
            $unScript = $psUndoBox.Text.Trim()
            if ([string]::IsNullOrWhiteSpace($apScript)) {
                [System.Windows.MessageBox]::Show("Lütfen PowerShell Uygulama Betiği (Apply) girin.", "Özel Ayar Oluşturucu", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
                return
            }
            $psArr = @([PSCustomObject]@{ apply = $apScript; undo = $unScript })
        }

        $rawObj = [PSCustomObject]@{
            id              = $idBox.Text.Trim()
            name            = $nm
            tab             = "$($tabCombo.SelectedItem)"
            tier            = "$($tierCombo.SelectedItem)"
            description     = $descBox.Text.Trim()
            registry        = $regArr
            psCommands      = $psArr
            restartExplorer = [bool]$restartChk.IsChecked
        }
        $norm = Normalize-CustomTweakObject -RawObj $rawObj

        # Aynı ID varsa güncelle, yoksa ekle
        $updated = $false
        for ($i = 0; $i -lt $builderState.Tweaks.Count; $i++) {
            if ($builderState.Tweaks[$i].id -eq $norm.id -or ($builderState.EditingId -and $builderState.Tweaks[$i].id -eq $builderState.EditingId)) {
                $builderState.Tweaks[$i] = $norm
                $updated = $true
                break
            }
        }
        if (-not $updated) { [void]$builderState.Tweaks.Add($norm) }

        try {
            $savedPath = Save-CustomTweaksList -Tweaks @($builderState.Tweaks)
            if (Get-Command Sync-CustomTweaksToUI -ErrorAction SilentlyContinue) {
                Sync-CustomTweaksToUI
            }
            & $refreshCustomListUI
            $builderState.EditingId = $norm.id
            $idBox.Text = $norm.id
            $statusTxt.Text = "Kaydedildi: $($norm.name) -> $savedPath"
            Write-DebloatLog -Level "OK" -Message "Özel ayar kaydedildi ve ana listeye eklendi: $($norm.name) ($($norm.id))"
        }
        catch {
            [System.Windows.MessageBox]::Show("Özel ayar kaydedilemedi: $($_.Exception.Message)", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
        }
    })

    $delBtn.Add_Click({
        $sel = $cbList.SelectedItem
        if (-not $sel -or -not $sel.Tag) { return }
        $tw = $sel.Tag
        $ans = [System.Windows.MessageBox]::Show("'$($tw.name)' özel ayarını silmek istiyor musunuz?", "Özel Ayar Sil", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
        if ($ans -ne [System.Windows.MessageBoxResult]::Yes) { return }

        [void]$builderState.Tweaks.Remove($tw)
        try {
            [void](Save-CustomTweaksList -Tweaks @($builderState.Tweaks))
            if (Get-Command Sync-CustomTweaksToUI -ErrorAction SilentlyContinue) {
                Sync-CustomTweaksToUI
            }
            & $refreshCustomListUI
            & $clearForm
            $statusTxt.Text = "Özel ayar silindi: $($tw.name)"
            Write-DebloatLog -Level "INFO" -Message "Özel ayar silindi: $($tw.name) ($($tw.id))"
        } catch {
            $statusTxt.Text = "Silme hatası: $($_.Exception.Message)"
        }
    })

    $exportBtn.Add_Click({
        if ($builderState.Tweaks.Count -eq 0) {
            [System.Windows.MessageBox]::Show("Dışa aktarılacak kayıtlı özel ayar yok.", "JSON Dışa Aktar", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
            return
        }
        $dlg = New-Object System.Windows.Forms.SaveFileDialog
        $dlg.Filter   = "Özel Ayarlar JSON (*.json)|*.json"
        $dlg.FileName = "custom-tweaks.json"
        if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try {
                $json = ConvertTo-Json -InputObject @($builderState.Tweaks) -Depth 8
                Set-Content -LiteralPath $dlg.FileName -Value $json -Encoding UTF8
                $statusTxt.Text = "Dışa aktarıldı ($($builderState.Tweaks.Count) ayar): $($dlg.FileName)"
                Write-DebloatLog -Level "OK" -Message "Özel ayarlar JSON olarak dışa aktarıldı: $($dlg.FileName)"
            } catch {
                [System.Windows.MessageBox]::Show("Dışa aktarılamadı: $($_.Exception.Message)", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
            }
        }
    })

    $importBtn.Add_Click({
        $dlg = New-Object System.Windows.Forms.OpenFileDialog
        $dlg.Filter = "Özel Ayarlar JSON (*.json)|*.json"
        if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            try {
                $raw = Get-Content -LiteralPath $dlg.FileName -Raw -Encoding UTF8 -ErrorAction Stop
                $parsed = $raw | ConvertFrom-Json -ErrorAction Stop
                $added = 0
                foreach ($item in @($parsed)) {
                    $norm = Normalize-CustomTweakObject -RawObj $item
                    if (-not $norm) { continue }
                    $foundIdx = -1
                    for ($i = 0; $i -lt $builderState.Tweaks.Count; $i++) {
                        if ($builderState.Tweaks[$i].id -eq $norm.id) { $foundIdx = $i; break }
                    }
                    if ($foundIdx -ge 0) { $builderState.Tweaks[$foundIdx] = $norm } else { [void]$builderState.Tweaks.Add($norm) }
                    $added++
                }
                if ($added -gt 0) {
                    [void](Save-CustomTweaksList -Tweaks @($builderState.Tweaks))
                    if (Get-Command Sync-CustomTweaksToUI -ErrorAction SilentlyContinue) {
                        Sync-CustomTweaksToUI
                    }
                    & $refreshCustomListUI
                    $statusTxt.Text = "$added özel ayar içe aktarıldı ve ana listeye eklendi."
                    Write-DebloatLog -Level "OK" -Message "$added özel ayar içe aktarıldı: $($dlg.FileName)"
                } else {
                    $statusTxt.Text = "Dosyada geçerli özel ayar bulunamadı."
                }
            } catch {
                [System.Windows.MessageBox]::Show("İçe aktarılamadı: $($_.Exception.Message)", "Hata", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
            }
        }
    })

    $closeBtn.Add_Click({ $win.Close() })

    # Başlangıçta kayıtlı özel ayarları yükle
    foreach ($tw in @(Get-CustomTweaksList)) { [void]$builderState.Tweaks.Add($tw) }
    & $refreshCustomListUI
    & $clearForm
    $statusTxt.Text = "Depolama: $(Get-CustomTweaksFilePath)"

    [void]$win.ShowDialog()
}
