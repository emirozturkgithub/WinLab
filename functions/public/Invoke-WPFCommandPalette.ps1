function Invoke-WPFCommandPalette {
    $pal = $sync.ThemePal
    if (-not $pal) {
        $pal = @{ WinBg = "#1C1C1C"; SideBg = "#141414"; Border = "#2E2E2E"; RowBg = "#242424"; RowHover = "#2C2C2C"; Text = "#F3F3F3"; Sub = "#9A9A9A"; BarBg = "#141414" }
    }
    $accent = if ($sync.AccentHex) { $sync.AccentHex } else { "#60CDFF" }
    $isLight = ($sync.CurrentTheme -eq "Light")
    $selBg   = if ($isLight) { "#DBEAFE" } else { "#1E3342" }
    $selFg   = if ($isLight) { "#0F172A" } else { "#FFFFFF" }
    $hoverBg = if ($isLight) { "#EEF2F7" } else { "#272727" }
    $isEn    = ($sync.CurrentLang -eq "EN")

    $phText  = if ($isEn) { "Type to jump to any tweak, Pro Hub or action..." } else { "Ayar, Pro Merkez veya aksiyon ara (örn: telemetri, iso, drift, gpu)..." }
    $hintTxt = if ($isEn) { "↑/↓ Navigate  ·  Enter Open / Jump  ·  Esc Close" } else { "↑/↓ Gezin  ·  Enter Aç / Atla  ·  Esc Kapat" }

    $xamlStr = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Komut Paleti" Width="660" SizeToContent="Height" MaxHeight="520"
        WindowStartupLocation="CenterOwner" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" ShowInTaskbar="False" ResizeMode="NoResize"
        FontFamily="Segoe UI Variable Text, Segoe UI"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Window.Resources>
        <Style TargetType="ListBoxItem">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="$($pal.Text)"/>
            <Setter Property="Padding" Value="12,8"/>
            <Setter Property="Margin" Value="4,1"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ListBoxItem">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="$hoverBg"/>
                            </Trigger>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="$selBg"/>
                                <Setter Property="Foreground" Value="$selFg"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>
    <Border Background="$($pal.WinBg)" BorderBrush="$accent" BorderThickness="1.5" CornerRadius="10" Margin="8">
        <Border.Effect>
            <DropShadowEffect BlurRadius="22" ShadowDepth="4" Opacity="0.55" Color="#000000"/>
        </Border.Effect>
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <Border Grid.Row="0" Background="$($pal.SideBg)" BorderBrush="$($pal.Border)" BorderThickness="0,0,0,1" CornerRadius="10,10,0,0" Padding="14,12">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <TextBlock Grid.Column="0" Text="⌘" FontSize="15" Foreground="$accent" FontWeight="Bold" VerticalAlignment="Center" Margin="0,0,10,0"/>
                    <TextBlock Name="PalettePlaceholder" Grid.Column="1" Text="$phText" Foreground="$($pal.Sub)" FontSize="14" VerticalAlignment="Center" IsHitTestVisible="False"/>
                    <TextBox Name="PaletteSearchBox" Grid.Column="1" Background="Transparent" Foreground="$($pal.Text)" CaretBrush="$accent" BorderThickness="0" FontSize="14" VerticalContentAlignment="Center"/>
                    <Border Grid.Column="2" Background="$($pal.RowBg)" BorderBrush="$($pal.Border)" BorderThickness="1" CornerRadius="4" Padding="6,2" Margin="8,0,0,0" VerticalAlignment="Center">
                        <TextBlock Text="ESC" FontSize="10" Foreground="$($pal.Sub)" FontWeight="SemiBold"/>
                    </Border>
                </Grid>
            </Border>

            <ListBox Name="PaletteList" Grid.Row="1" MaxHeight="360" Background="Transparent" BorderThickness="0"
                     Padding="4,6" ScrollViewer.HorizontalScrollBarVisibility="Disabled"
                     ScrollViewer.VerticalScrollBarVisibility="Auto"/>

            <Border Grid.Row="2" Background="$($pal.SideBg)" BorderBrush="$($pal.Border)" BorderThickness="0,1,0,0" CornerRadius="0,0,10,10" Padding="14,8">
                <DockPanel LastChildFill="False">
                    <TextBlock Name="PaletteCountTxt" DockPanel.Dock="Left" Text="" FontSize="11" Foreground="$($pal.Sub)" VerticalAlignment="Center"/>
                    <TextBlock DockPanel.Dock="Right" Text="$hintTxt" FontSize="11" Foreground="$($pal.Sub)" VerticalAlignment="Center"/>
                </DockPanel>
            </Border>
        </Grid>
    </Border>
</Window>
"@

    [xml]$doc = $xamlStr
    $win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $doc))
    $win.Owner = $sync.Window

    $searchBox  = $win.FindName("PaletteSearchBox")
    $placeholder = $win.FindName("PalettePlaceholder")
    $listBox    = $win.FindName("PaletteList")
    $countTxt   = $win.FindName("PaletteCountTxt")
    $bConv      = New-Object System.Windows.Media.BrushConverter

    # Birleşik arama indeksi oluştur (Pro Merkezler + Hızlı Aksiyonlar + Tüm Tweakler)
    $allItems = New-Object System.Collections.ArrayList

    $hubDefs = @(
        @{ Kind = "Hub"; Target = "Invoke-WPFIsoStudio";          Title = "ISO Stüdyosu (Windows 10/11 Özel ISO)";    Sub = "Resmi ISO doğrulama, çevrimdışı DISM küçültme & autounattend"; Badge = "HUB"; BadgeColor = "#22D3EE"; Keys = "iso studio microwin dism wim esd autounattend" },
        @{ Kind = "Hub"; Target = "Invoke-WPFSetupDriverHub";     Title = "Kurulum & Sürücü Merkezi (Winget & Driver)"; Sub = "Winget uygulama kurulum/güncelleme, sürücü yedek, VC++/DLL, WU kilidi & autounattend"; Badge = "HUB"; BadgeColor = "#38BDF8"; Keys = "kurulum surucu driver winget install upgrade backup pnputil vcredist dotnet directx wu autounattend usb" },
        @{ Kind = "Hub"; Target = "Invoke-WPFTimeMachine";        Title = "Zaman Makinesi (Oturum Geri Dönüş)";        Sub = "session-snapshot.json yedeklerinden tek tıkla geri dön";       Badge = "HUB"; BadgeColor = "#F59E0B"; Keys = "zaman makinesi time machine snapshot backup geri don yedek" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDriftGuard";         Title = "Drift Guard (Windows Update Denetimi)";     Sub = "Windows'un geri açtığı ayarları yakala ve tekrar kapat";       Badge = "HUB"; BadgeColor = "#34D399"; Keys = "drift guard update bozulan ayarlar koruma denetim" },
        @{ Kind = "Hub"; Target = "Invoke-WPFCustomTweakBuilder"; Title = "Özel Ayar Oluşturucu (Custom Tweak)";       Sub = "Kendi Registry veya PowerShell ayarını oluştur ve paylaş";     Badge = "HUB"; BadgeColor = "#A78BFA"; Keys = "custom tweak ozel ayar olusturucu json registry powershell" },
        @{ Kind = "Hub"; Target = "Invoke-WPFSmartWizard";        Title = "Akıllı Kurulum Sihirbazı";                  Sub = "Donanım ve kullanım tarzına göre rehberli ayar seçimi";        Badge = "HUB"; BadgeColor = "#60CDFF"; Keys = "sihirbaz wizard akilli kurulum" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiagnosticsHub";     Title = "Sistem Teşhis & Sağlık Merkezi";            Sub = "Donanım, Performans Karnesi, Event Çevirmen, HTML Rapor, Uyku, RAM, VBS & Hayalet Aygıt"; Badge = "HUB"; BadgeColor = "#38BDF8"; Keys = "teshis diagnostics health smart pil bsod boot" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      Title = "Gizlilik & Ağ Güvenlik Merkezi";            Sub = "Gizlilik skoru, İzin Merkezi, Hosts Kalkanı, Tarayıcı, USBSTOR, 4625, Kalıcılık, Port, Wi-Fi & MTR"; Badge = "HUB"; BadgeColor = "#C084FC"; Keys = "guvenlik privacy network firewall doh wifi hosts usb rdp port mtr" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 1;  Title = "Uygulama İzin Merkezi (Kamera/Konum/Bildirim)"; Sub = "Kamera, Mikrofon, Konum, Bildirim ve Arka Plan izinlerini yönet"; Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "izin permission kamera mikrofon konum location bildirim arka plan consentstore" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 2;  Title = "İmzasız .exe & SHA-256 / VirusTotal Kontrolü";  Sub = "İmzasız süreç tara, SHA-256 hesapla ve VirusTotal'da sorgula";   Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "imzasiz unsigned sha256 hash virustotal dosya tarama" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 5;  Title = "Ortam Bazlı Ağ Profilleri (Oyun / Ev / Kafe)";  Sub = "Tek tıkla DNS, SMB, Ağ Keşfi ve Private/Public profil geçişi";    Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "ag profil network profile oyun ev kafe gaming home cafe dns firewall" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 6;  Title = "Seçmeli hosts Reklam & Telemetri Kalkanı";      Sub = "Orijinal hosts yedekli seçmeli Telemetri ve Reklam kalkanı";      Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "hosts reklam adblock telemetri kalkan shield engel" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 7;  Title = "Tarayıcı Gizlilik & Önbellek Merkezi";          Sub = "Chrome/Edge/Brave/Firefox telemetri politikaları ve önbellek";    Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "tarayici browser chrome edge brave firefox onbellek cache gizlilik politika" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 8;  Title = "USB Geçmişi Dedektörü (USBSTOR)";               Sub = "PC'ye takılmış flash bellek ve harici disk geçmişini listele";    Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "usb usbstor flash bellek gecmis adli denetim" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 9;  Title = "Başarısız Giriş & RDP Denemesi (Event 4625)";   Sub = "Security Event 4625 giriş ve RDP brute-force kayıtlarını tara";   Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "rdp 4625 basarisiz giris logon brute force guvenlik gunluk" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 10; Title = "Derin Kalıcılık (WMI / IFEO / AppInit_DLLs)";   Sub = "WMI abonelikleri, IFEO Debugger ve AppInit_DLLs adli taraması";   Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "kalicilik persistence wmi subscription ifeo debugger appinit zararli" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 11; Title = "Açık Port, SMB & Localhost Dev Port Yöneticisi";Sub = "Dinleyen açık portlar, dev portları (3000/5173/8080) ve SMB";     Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "port acik port listen localhost dev 3000 8080 smb paylasim" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 12; Title = "Wi-Fi Kanal Çakışması & 5/6 GHz Analizcisi";    Sub = "En boş 2.4/5 GHz kanal önerisi ve Wi-Fi Preferred Band ayarı";    Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "wifi kanal channel bssid 2.4 5ghz 6ghz cakisma bant" },
        @{ Kind = "Hub"; Target = "Invoke-WPFPrivacyNetHub";      InitialTab = 13; Title = "MTR Hop / Bufferbloat & DNS/VPN Sızıntı Testi"; Sub = "Canlı hop gecikme/kayıp, Bufferbloat notu ve IPv4/IPv6 sızıntı";  Badge = "LAB"; BadgeColor = "#C084FC"; Keys = "mtr traceroute hop bufferbloat ping dns vpn ipv6 sizinti leak" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRepairStudio";       Title = "Kurtarma, Masaüstü, Ses & Araçlar Merkezi"; Sub = "Hızlı Düzelt, UEFI/Güvenli Mod, Görünüm, Sağ Tık, Ses, Bluetooth, Monitör Hz, Düzen Yedek, Pencere, Lisans & God Mode"; Badge = "HUB"; BadgeColor = "#FBBF24"; Keys = "kurtarma repair sfc dism sag tik bios ses bluetooth monitor hz masaustu pencere lisans bitlocker god mode" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRepairStudio";       InitialTab = 3;  Title = "Ses & Mikrofon Stüdyosu (Ducking / Servis)";    Sub = "İletişimde %80 ses kısma ayarı, kayıt/çıkış aygıtları ve Audiosrv yenile"; Badge = "LAB"; BadgeColor = "#FBBF24"; Keys = "ses audio mikrofon ducking audiosrv mmsys iletisim %80 kis" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRepairStudio";       InitialTab = 4;  Title = "Bluetooth & Kablosuz Cihaz Merkezi (Pil)";      Sub = "Eşleşmiş Bluetooth aygıtları, DEVPKEY pil yüzdesi ve USB güç tasarrufu";  Badge = "LAB"; BadgeColor = "#FBBF24"; Keys = "bluetooth kablosuz pil battery usb suspend selective kulaklik fare" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRepairStudio";       InitialTab = 5;  Title = "Monitör Yenileme Hızı (Hz), HDR & Çoklu Ekran"; Sub = "15 sn güvenli geri dönüşlü Hz geçişi, DisplaySwitch modları ve HDR";      Badge = "LAB"; BadgeColor = "#FBBF24"; Keys = "monitor hz refresh rate hdr displayswitch coklu ekran uzat yinele" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRepairStudio";       InitialTab = 6;  Title = "Masaüstü Simge & Görev Çubuğu Düzeni Yedek";    Sub = "ItemPos/IconLayouts ve görev çubuğu düzenini JSON olarak yedekle/yükle";  Badge = "LAB"; BadgeColor = "#FBBF24"; Keys = "masaustu desktop simge ikon icon layout gorev cubugu taskbar yedek" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRepairStudio";       InitialTab = 7;  Title = "Pencere Sabitleyici (Always-on-Top) & Şeffaflık"; Sub = "Açık pencereleri her zaman üstte sabitle ve %25-%100 saydamlık ayarla"; Badge = "LAB"; BadgeColor = "#FBBF24"; Keys = "pencere window always on top topmost sabitle saydamlik seffaflik opacity" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRepairStudio";       InitialTab = 8;  Title = "Windows Lisans & BitLocker Kurtarma Yedeği";    Sub = "OEM ürün anahtarı (OA3x) ve BitLocker anahtarlarını salt-okunur yedekle"; Badge = "LAB"; BadgeColor = "#FBBF24"; Keys = "lisans license key oem oa3x bitlocker kurtarma anahtar yedek txt" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRepairStudio";       InitialTab = 9;  Title = "Gizli Windows Çekmecesi (God Mode Paneli)";     Sub = "Güvenilirlik/Kaynak İzleyici, Disk Yönetimi, gpedit, Event Viewer, God Mode"; Badge = "LAB"; BadgeColor = "#FBBF24"; Keys = "god mode gizli araclar cekmece perfmon resmon gpedit diskmgmt eventvwr msinfo32" },
        @{ Kind = "Hub"; Target = "Invoke-WPFGamingHub";          Title = "Oyuncu Stüdyosu & Redist";                  Sub = "Redist, Turbo, Ping/NIC, CPU Güç/Sıcaklık, Mouse Hz & Ölü Piksel Testi"; Badge = "HUB"; BadgeColor = "#4ADE80"; Keys = "oyun gaming redist directx fps ping nic" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiagnosticsHub";     InitialTab = 6;  Title = "Performans Karnesi (Önce / Sonra)";        Sub = "Boot, Boşta RAM, İşlem/Servis ve Ping fark tablosu (benchmarks.json)"; Badge = "LAB"; BadgeColor = "#38BDF8"; Keys = "performans karne benchmark once sonra boot ram ping" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiagnosticsHub";     InitialTab = 7;  Title = "Event Viewer Türkçe Çevirmeni";            Sub = "Kernel-Power 41, WHEA, GPU, Disk ve BSOD olaylarını sade Türkçe oku"; Badge = "LAB"; BadgeColor = "#38BDF8"; Keys = "event viewer olay gunlugu turkce cevirmen kernel power whea nvlddmkm bsod" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiagnosticsHub";     InitialTab = 8;  Title = "PC Sağlık Raporu (HTML Dışa Aktar)";       Sub = "Tek dosyalık, JS'siz, tema-okunaklı tam sistem sağlık raporu üret"; Badge = "LAB"; BadgeColor = "#38BDF8"; Keys = "html saglik raporu export rapor health report" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiagnosticsHub";     InitialTab = 9;  Title = "Modern Standby & Uyku Sızıntısı Analizi";  Sub = "Bilgisayarı uykudan uyandıran aygıtlar, zamanlayıcılar ve SleepStudy"; Badge = "LAB"; BadgeColor = "#38BDF8"; Keys = "uyku sleep modern standby lastwake wake_armed sleepstudy sizinti" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiagnosticsHub";     InitialTab = 10; Title = "RAM Sızıntısı İzleyici";                   Sub = "10/30 sn aralıkla büyüyen (delta +MB) süreçleri canlı takip et"; Badge = "LAB"; BadgeColor = "#38BDF8"; Keys = "ram sizinti memory leak monitor surec process delta" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiagnosticsHub";     InitialTab = 11; Title = "VBS / Bellek Bütünlüğü & Boot (BCD)";      Sub = "HVCI / Çekirdek Yalıtımı durumu ve bcdedit açılış zaman aşımı"; Badge = "LAB"; BadgeColor = "#38BDF8"; Keys = "vbs hvci bellek butunlugu core isolation bcd bcdedit timeout hypervisor" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiagnosticsHub";     InitialTab = 12; Title = "Hayalet (Ghost) Aygıt Temizleyici";        Sub = "Takılı olmayan gizli USB/Ekran/Ses/Ağ aygıtlarını pnputil ile temizle"; Badge = "LAB"; BadgeColor = "#38BDF8"; Keys = "hayalet ghost aygit device pnp usb pnputil temizle" },
        @{ Kind = "Hub"; Target = "Invoke-WPFGamingHub";          InitialTab = 5;  Title = "Gizli CPU Güç & Sıcaklık Stüdyosu";        Sub = "Laptop/Masaüstü CPU Boost Modu & Maks. Frekans (MHz) kontrolü"; Badge = "LAB"; BadgeColor = "#4ADE80"; Keys = "cpu guc sicaklik boost mode frequency mhz laptop termal powercfg" },
        @{ Kind = "Hub"; Target = "Invoke-WPFGamingHub";          InitialTab = 6;  Title = "Mouse Hz (Polling Rate) & Çift Tık Testi"; Sub = "Canlı/Maks fare Hz ölçümü ve <80 ms çift tık arıza dedektifi"; Badge = "LAB"; BadgeColor = "#4ADE80"; Keys = "mouse fare hz polling rate cift tik double click test" },
        @{ Kind = "Hub"; Target = "Invoke-WPFGamingHub";          InitialTab = 7;  Title = "Ölü Piksel & Ekran Işık Sızması Testi";    Sub = "Tam ekran saf renk döngüsü (Siyah/Beyaz/RGB/Gri, ESC ile çıkış)"; Badge = "LAB"; BadgeColor = "#4ADE80"; Keys = "olu piksel dead pixel ips glow ekran monitor isik sizmasi test" },
        @{ Kind = "Hub"; Target = "Invoke-WPFAppxManager";        Title = "AppX Silici (UWP Bloatware)";               Sub = "Yüklü Microsoft Store uygulamalarını tek tıkla kaldır";        Badge = "ARAÇ"; BadgeColor = "#94A3B8"; Keys = "appx uwp store silici kaldir" },
        @{ Kind = "Hub"; Target = "Invoke-WPFStartupManager";     Title = "Başlangıç Yöneticisi";                      Sub = "Windows açılışında çalışan programları yönet";                 Badge = "ARAÇ"; BadgeColor = "#94A3B8"; Keys = "startup baslangic acilis" },
        @{ Kind = "Hub"; Target = "Invoke-WPFServiceManager";     Title = "Servis Yöneticisi";                         Sub = "Windows servislerinin başlangıç türünü yönet";                 Badge = "ARAÇ"; BadgeColor = "#94A3B8"; Keys = "servis service services" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiskCleaner";        Title = "Süper Depolama & Temizlik Merkezi";           Sub = "Önbellek, Kopya Dosya, Hayalet Artık, Pagefile, Program Artıkları, Symlink, Dosya Kilidi, WSL2 .vhdx & Pano"; Badge = "HUB"; BadgeColor = "#60CDFF"; Keys = "disk temizleyici cleaner temp cache artik symlink junction kilit wsl vhdx pano thumbcache iconcache" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiskCleaner";        InitialTab = 4;  Title = "Kaldırılmış Program / Oyun Artığı Avcısı";     Sub = "AppData/ProgramData/Belgeler altındaki sahipsiz (>20 MB) artıkları tara"; Badge = "LAB"; BadgeColor = "#60CDFF"; Keys = "artik leftover kalinti appdata programdata belgeler oyun program temizle" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiskCleaner";        InitialTab = 5;  Title = "Symlink Klasör Taşıyıcı (C: -> D:)";           Sub = "Robocopy + doğrulama + şeffaf mklink /J junction oluştur ve geri taşı";  Badge = "LAB"; BadgeColor = "#60CDFF"; Keys = "symlink junction mklink klasor tasi robocopy disk c d tasima" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiskCleaner";        InitialTab = 6;  Title = "Dosya Kilidi Bulucu & Kırıcı (Unlocker)";      Sub = "Restart Manager (rstrtmgr.dll) ile 'dosya kullanılıyor' kilidini çöz";    Badge = "LAB"; BadgeColor = "#60CDFF"; Keys = "dosya kilidi file lock unlocker rstrtmgr kullanimda surec pid" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiskCleaner";        InitialTab = 7;  Title = "WSL2 / Docker .vhdx Sıkıştırıcı & .wslconfig"; Sub = "wsl --shutdown + diskpart compact vdisk ve RAM/CPU .wslconfig düzenle";  Badge = "LAB"; BadgeColor = "#60CDFF"; Keys = "wsl wsl2 docker vhdx compact sikistir diskpart wslconfig ram cpu" },
        @{ Kind = "Hub"; Target = "Invoke-WPFDiskCleaner";        InitialTab = 8;  Title = "Pano, Küçük Resim (thumbcache) & Simge Önbelleği"; Sub = "Pano, thumbcache*.db ve iconcache*.db boyutlarını gör ve seçmeli sıfırla"; Badge = "LAB"; BadgeColor = "#60CDFF"; Keys = "pano clipboard thumbcache iconcache simge onizleme onbellek explorer" },
        @{ Kind = "Hub"; Target = "Invoke-WPFTaskManager";        Title = "Zamanlanmış Görev Yöneticisi";              Sub = "Telemetri ve arka plan görevlerini incele";                    Badge = "ARAÇ"; BadgeColor = "#94A3B8"; Keys = "gorev task scheduler" },
        @{ Kind = "Hub"; Target = "Invoke-WPFRamBooster";         Title = "RAM Boşaltıcı (Standby List)";              Sub = "Boşta tutulan belleği anında temizle";                         Badge = "ARAÇ"; BadgeColor = "#94A3B8"; Keys = "ram bellek memory boost" },
        @{ Kind = "Hub"; Target = "Invoke-WPFUpdateManager";      Title = "Windows Update Yöneticisi";                 Sub = "Güncelleme politikaları ve erteleme ayarları";                 Badge = "ARAÇ"; BadgeColor = "#94A3B8"; Keys = "windows update guncelleme" },
        @{ Kind = "Hub"; Target = "Invoke-WPFOptionalFeatures";   Title = "İsteğe Bağlı Özellikler (Bileşen Sil)";     Sub = "Windows isteğe bağlı yetenek ve bileşenlerini yönet";          Badge = "ARAÇ"; BadgeColor = "#94A3B8"; Keys = "optional features bilesen" },
        @{ Kind = "Hub"; Target = "Invoke-WPFScanSystem";         Title = "Sistemi Tara (F5)";                         Sub = "Hangi ayarların sistemde aktif olduğunu tara";                 Badge = "EYLEM"; BadgeColor = "#60CDFF"; Keys = "tara scan f5 durum kontrol" },
        @{ Kind = "Action"; Target = "Diff";                      Title = "Önizle (Canlı Diff Modalı)";                Sub = "Seçili ayarların gerçek Mevcut -> Yeni değer farklarını gör";  Badge = "EYLEM"; BadgeColor = "#60CDFF"; Keys = "diff onizle preview degisiklik" },
        @{ Kind = "Action"; Target = "Theme";                     Title = "Tema Değiştir (Dark / AMOLED / Light / Accent)"; Sub = "Uygulama temasını sıradaki temaya geçir";                 Badge = "EYLEM"; BadgeColor = "#60CDFF"; Keys = "tema theme dark light amoled accent" },
        @{ Kind = "Action"; Target = "Lang";                      Title = "Dil Değiştir (TR / EN)";                    Sub = "Arayüz dilini Türkçe / İngilizce arasında çevir";              Badge = "EYLEM"; BadgeColor = "#60CDFF"; Keys = "dil lang english turkce" },
        @{ Kind = "Hub";    Target = "Invoke-WPFAbout";           Title = $(if ($isEn) { "About WinLab & Disclaimer" } else { "Hakkında & Sorumluluk Reddi (WinLab)" }); Sub = $(if ($isEn) { "Developer Emir Öztürk, version info, active development notice and AS-IS disclaimer" } else { "Geliştirici Emir Öztürk, sürüm bilgisi, geliştirme uyarısı ve sorumluluk reddi" }); Badge = $(if ($isEn) { "INFO" } else { "BİLGİ" }); BadgeColor = "#F59E0B"; Keys = "hakkinda about gelistirici developer emir ozturk sorumluluk reddi disclaimer lisans uyari surum info" }
    )

    foreach ($h in $hubDefs) {
        [void]$allItems.Add([PSCustomObject]@{
            Kind       = $h.Kind
            Target     = $h.Target
            Title      = $h.Title
            Sub        = $h.Sub
            Badge      = $h.Badge
            BadgeColor = $h.BadgeColor
            InitialTab = $h.InitialTab
            SearchKey  = "$($h.Title) $($h.Sub) $($h.Keys)".ToLower()
            Priority   = 0
        })
    }

    foreach ($r in $sync.TweakRows.Values) {
        $tw = $r.TweakObj
        $riskColor = switch ($r.RiskLevel) {
            "Red"    { "#F87171" }
            "Yellow" { "#FBBF24" }
            default  { "#4ADE80" }
        }
        $chkMark = if ($r.CheckBox.IsChecked) { "✓ " } else { "" }
        [void]$allItems.Add([PSCustomObject]@{
            Kind       = "Tweak"
            Target     = [string]$tw.id
            Title      = "$chkMark$($tw.name)"
            Sub        = "$($tw.tab)  ·  $($tw.tier)  ·  $($tw.id)"
            Badge      = "$($tw.tab)"
            BadgeColor = $riskColor
            SearchKey  = "$($tw.id) $($r.SearchText)".ToLower()
            Priority   = 1
        })
    }

    $state = @{ Ready = $false; Closing = $false }

    $renderResults = {
        param([string]$q)
        $listBox.Items.Clear()
        $clean = $q.Trim().ToLower()
        $tokens = @()
        if (-not [string]::IsNullOrWhiteSpace($clean)) {
            $tokens = @($clean -split '\s+' | Where-Object { $_ -ne "" })
        }

        $matches = New-Object System.Collections.ArrayList
        $totalMatched = 0
        foreach ($it in $allItems) {
            if ($tokens.Count -eq 0) {
                if ($it.Priority -eq 0) {
                    $totalMatched++
                    if ($matches.Count -lt 35) { [void]$matches.Add($it) }
                }
                continue
            }
            $ok = $true
            foreach ($tk in $tokens) {
                if (-not $it.SearchKey.Contains($tk)) { $ok = $false; break }
            }
            if ($ok) {
                $totalMatched++
                if ($matches.Count -lt 35) { [void]$matches.Add($it) }
            }
        }

        $subBrush = $bConv.ConvertFromString($pal.Sub)
        $bdBrush  = $bConv.ConvertFromString($pal.Border)
        $bgBadge  = $bConv.ConvertFromString($pal.RowBg)

        foreach ($m in $matches) {
            $lbi = New-Object System.Windows.Controls.ListBoxItem
            $lbi.Tag = $m

            $g = New-Object System.Windows.Controls.Grid
            $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
            $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = [System.Windows.GridLength]::Auto
            [void]$g.ColumnDefinitions.Add($c0)
            [void]$g.ColumnDefinitions.Add($c1)

            $sp = New-Object System.Windows.Controls.StackPanel
            $t1 = New-Object System.Windows.Controls.TextBlock
            $t1.Text = $m.Title; $t1.FontSize = 13; $t1.FontWeight = "Medium"; $t1.TextTrimming = "CharacterEllipsis"
            $t2 = New-Object System.Windows.Controls.TextBlock
            $t2.Text = $m.Sub; $t2.FontSize = 11; $t2.Foreground = $subBrush; $t2.TextTrimming = "CharacterEllipsis"; $t2.Margin = New-Object System.Windows.Thickness(0, 1, 0, 0)
            [void]$sp.Children.Add($t1)
            [void]$sp.Children.Add($t2)
            [System.Windows.Controls.Grid]::SetColumn($sp, 0)
            [void]$g.Children.Add($sp)

            $bd = New-Object System.Windows.Controls.Border
            $bd.CornerRadius = New-Object System.Windows.CornerRadius(4)
            $bd.Background   = $bgBadge
            $bd.BorderBrush  = $bdBrush
            $bd.BorderThickness = New-Object System.Windows.Thickness(1)
            $bd.Padding      = New-Object System.Windows.Thickness(7, 2, 7, 2)
            $bd.Margin       = New-Object System.Windows.Thickness(10, 0, 0, 0)
            $bd.VerticalAlignment = "Center"
            $bt = New-Object System.Windows.Controls.TextBlock
            $bt.Text = $m.Badge; $bt.FontSize = 10.5; $bt.FontWeight = "SemiBold"
            $bt.Foreground = $bConv.ConvertFromString($m.BadgeColor)
            $bd.Child = $bt
            [System.Windows.Controls.Grid]::SetColumn($bd, 1)
            [void]$g.Children.Add($bd)

            $lbi.Content = $g
            [void]$listBox.Items.Add($lbi)
        }

        if ($listBox.Items.Count -gt 0) {
            $listBox.SelectedIndex = 0
        }
        if ($tokens.Count -eq 0) {
            $countTxt.Text = if ($isEn) { "Quick Hubs & Actions ($($allItems.Count) total indexed)" } else { "Hızlı Merkezler & Aksiyonlar (Toplam $($allItems.Count) kayıt)" }
        } else {
            $countTxt.Text = if ($isEn) { "Showing $($matches.Count) of $totalMatched matches" } else { "$totalMatched eşleşmeden $($matches.Count) tanesi gösteriliyor" }
        }
    }

    $executeSelected = {
        $selItem = $listBox.SelectedItem
        if (-not $selItem -or -not $selItem.Tag) { return }
        $meta = $selItem.Tag
        $state.Closing = $true
        $win.Close()

        $sync.Window.Dispatcher.BeginInvoke([action]{
            try {
                if ($meta.Kind -eq "Hub") {
                    if (Get-Command $meta.Target -ErrorAction SilentlyContinue) {
                        if ($null -ne $meta.InitialTab) {
                            & $meta.Target -InitialTab ([int]$meta.InitialTab)
                        } else {
                            & $meta.Target
                        }
                    }
                } elseif ($meta.Kind -eq "Action") {
                    switch ($meta.Target) {
                        "Diff"  { Show-PreApplyDiffModal }
                        "Theme" { $sync.ThemeCycleBtn.RaiseEvent((New-Object System.Windows.RoutedEventArgs ([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))) }
                        "Lang"  { $sync.LangToggleBtn.RaiseEvent((New-Object System.Windows.RoutedEventArgs ([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))) }
                    }
                } elseif ($meta.Kind -eq "Tweak") {
                    if (Get-Command Select-AndFocusTweak -ErrorAction SilentlyContinue) {
                        Select-AndFocusTweak -TweakId $meta.Target
                    }
                }
            } catch {
                Write-DebloatLog -Level "ERROR" -Message "Komut paleti yürütme hatası: $($_.Exception.Message)"
            }
        }.GetNewClosure())
    }

    $searchBox.Add_TextChanged({
        $placeholder.Visibility = if ([string]::IsNullOrEmpty($searchBox.Text)) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        & $renderResults $searchBox.Text
    })

    $searchBox.Add_PreviewKeyDown({
        param($s, $e)
        if ($e.Key -eq [System.Windows.Input.Key]::Down) {
            if ($listBox.Items.Count -gt 0) {
                $next = [Math]::Min($listBox.SelectedIndex + 1, $listBox.Items.Count - 1)
                $listBox.SelectedIndex = $next
                $listBox.ScrollIntoView($listBox.SelectedItem)
            }
            $e.Handled = $true
        } elseif ($e.Key -eq [System.Windows.Input.Key]::Up) {
            if ($listBox.Items.Count -gt 0) {
                $prev = [Math]::Max($listBox.SelectedIndex - 1, 0)
                $listBox.SelectedIndex = $prev
                $listBox.ScrollIntoView($listBox.SelectedItem)
            }
            $e.Handled = $true
        } elseif ($e.Key -eq [System.Windows.Input.Key]::Enter) {
            $e.Handled = $true
            & $executeSelected
        } elseif ($e.Key -eq [System.Windows.Input.Key]::Escape) {
            $e.Handled = $true
            $state.Closing = $true
            $win.Close()
        }
    })

    $listBox.Add_MouseDoubleClick({ & $executeSelected })
    $listBox.Add_PreviewKeyDown({
        param($s, $e)
        if ($e.Key -eq [System.Windows.Input.Key]::Enter) {
            $e.Handled = $true
            & $executeSelected
        } elseif ($e.Key -eq [System.Windows.Input.Key]::Escape) {
            $e.Handled = $true
            $state.Closing = $true
            $win.Close()
        }
    })

    $win.Add_ContentRendered({
        & $renderResults ""
        [void]$searchBox.Focus()
        $state.Ready = $true
    })

    $win.Add_Deactivated({
        if ($state.Ready -and (-not $state.Closing)) {
            $state.Closing = $true
            try { $win.Close() } catch { }
        }
    })

    [void]$win.ShowDialog()
}
