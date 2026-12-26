<#
.SYNOPSIS
    WinLab için harici bağımlılık olmadan çoklu çözünürlüklü (.ico) marka ikonu üretir.
.DESCRIPTION
    .NET System.Drawing + Drawing2D (AntiAlias) kullanarak koyu modern kalkan ve
    camgöbeği/mor gradyan şimşek simgeli 16x16, 32x32, 48x48 (32-bit BGRA DIB + AND maske)
    ve 256x256 (PNG-in-ICO) çözünürlüklerini içeren geçerli bir Windows .ico dosyası oluşturur.
.EXAMPLE
    .\scripts\Build-AppIcon.ps1
#>
param(
    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName PresentationCore

$repoRoot = Split-Path -Path $PSScriptRoot -Parent
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $repoRoot "assets\winlab.ico"
}

$outDir = Split-Path -Path $OutputPath -Parent
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) {
    [void][System.IO.Directory]::CreateDirectory($outDir)
}

function New-ShieldGraphicsPath {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddBezier(128.0, 14.0, 168.0, 14.0, 204.0, 32.0, 224.0, 50.0)
    $path.AddLine(224.0, 50.0, 220.0, 126.0)
    $path.AddBezier(220.0, 126.0, 218.0, 180.0, 176.0, 220.0, 128.0, 242.0)
    $path.AddBezier(128.0, 242.0, 80.0, 220.0, 38.0, 180.0, 36.0, 126.0)
    $path.AddLine(36.0, 126.0, 32.0, 50.0)
    $path.AddBezier(32.0, 50.0, 52.0, 32.0, 88.0, 14.0, 128.0, 14.0)
    $path.CloseFigure()
    return $path
}

function New-BoltGraphicsPath {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $pts = [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF(146.0, 52.0)),
        (New-Object System.Drawing.PointF(80.0, 138.0)),
        (New-Object System.Drawing.PointF(122.0, 138.0)),
        (New-Object System.Drawing.PointF(106.0, 206.0)),
        (New-Object System.Drawing.PointF(178.0, 112.0)),
        (New-Object System.Drawing.PointF(136.0, 112.0))
    )
    $path.AddPolygon($pts)
    return $path
}

function New-AppIconBitmap {
    param(
        [Parameter(Mandatory = $true)][int]$Size
    )

    # Küçük boyutlarda (16/32/48) daha keskin kenar ve yumuşak anti-aliasing için supersampling uygula
    $renderSize = if ($Size -lt 128) { $Size * 4 } else { $Size }
    $hiBmp = New-Object System.Drawing.Bitmap($renderSize, $renderSize, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = $null
    $shieldPath = $null
    $boltPath = $null
    $shieldBgBrush = $null
    $glassBrush = $null
    $rimBrush = $null
    $rimPen = $null
    $innerPen = $null
    $glowPenOuter = $null
    $glowPenInner = $null
    $boltBrush = $null
    $boltRimPen = $null
    $accentDotBrush = $null

    try {
        $g = [System.Drawing.Graphics]::FromImage($hiBmp)
        $g.Clear([System.Drawing.Color]::Transparent)
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

        $scale = [float]($renderSize / 256.0)
        $g.ScaleTransform($scale, $scale)

        $shieldPath = New-ShieldGraphicsPath
        $boltPath = New-BoltGraphicsPath

        # 1. Koyu modern kalkan dolgusu (slate -> midnight -> deep indigo)
        $shieldBgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            (New-Object System.Drawing.PointF(32.0, 14.0)),
            (New-Object System.Drawing.PointF(224.0, 242.0)),
            [System.Drawing.Color]::FromArgb(255, 30, 41, 59),
            [System.Drawing.Color]::FromArgb(255, 30, 27, 75)
        )
        $bgBlend = New-Object System.Drawing.Drawing2D.ColorBlend(3)
        $bgBlend.Positions = [float[]]@(0.0, 0.52, 1.0)
        $bgBlend.Colors = [System.Drawing.Color[]]@(
            [System.Drawing.Color]::FromArgb(255, 30, 41, 59),
            [System.Drawing.Color]::FromArgb(255, 15, 23, 42),
            [System.Drawing.Color]::FromArgb(255, 30, 27, 75)
        )
        $shieldBgBrush.InterpolationColors = $bgBlend
        $g.FillPath($shieldBgBrush, $shieldPath)

        # 2. Üst-sol Fluent cam yansıması (kalkan içine kırpılmış)
        $savedState = $g.Save()
        try {
            $g.SetClip($shieldPath)
            $glassBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
                (New-Object System.Drawing.PointF(24.0, 14.0)),
                (New-Object System.Drawing.PointF(180.0, 150.0)),
                [System.Drawing.Color]::FromArgb(40, 255, 255, 255),
                [System.Drawing.Color]::FromArgb(0, 255, 255, 255)
            )
            $g.FillEllipse($glassBrush, -16.0, -34.0, 210.0, 165.0)
        }
        finally {
            $g.Restore($savedState)
        }

        # 3. Kalkan kenar çerçevesi (camgöbeği -> indigo -> mor gradyan)
        $rimWidth = if ($Size -le 16) { 16.0 } elseif ($Size -le 32) { 13.0 } else { 10.5 }
        $rimBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            (New-Object System.Drawing.PointF(32.0, 14.0)),
            (New-Object System.Drawing.PointF(224.0, 242.0)),
            [System.Drawing.Color]::FromArgb(255, 6, 182, 212),
            [System.Drawing.Color]::FromArgb(255, 139, 92, 246)
        )
        $rimBlend = New-Object System.Drawing.Drawing2D.ColorBlend(3)
        $rimBlend.Positions = [float[]]@(0.0, 0.5, 1.0)
        $rimBlend.Colors = [System.Drawing.Color[]]@(
            [System.Drawing.Color]::FromArgb(255, 34, 211, 238),
            [System.Drawing.Color]::FromArgb(255, 99, 102, 241),
            [System.Drawing.Color]::FromArgb(255, 139, 92, 246)
        )
        $rimBrush.InterpolationColors = $rimBlend

        $rimPen = New-Object System.Drawing.Pen($rimBrush, [float]$rimWidth)
        $rimPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
        $g.DrawPath($rimPen, $shieldPath)

        if ($Size -ge 32) {
            $innerPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(115, 2, 6, 23), 3.0)
            $innerPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
            $g.DrawPath($innerPen, $shieldPath)
        }

        # 4. Şimşek altında yumuşak neon parlama (32px ve üzeri)
        if ($Size -ge 32) {
            $glowPenOuter = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(34, 139, 92, 246), 24.0)
            $glowPenOuter.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
            $g.DrawPath($glowPenOuter, $boltPath)

            $glowPenInner = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(58, 6, 182, 212), 12.0)
            $glowPenInner.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
            $g.DrawPath($glowPenInner, $boltPath)
        }

        # 5. Camgöbeği -> Mor gradyan şimşek dolgusu
        $boltBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            (New-Object System.Drawing.PointF(80.0, 52.0)),
            (New-Object System.Drawing.PointF(178.0, 206.0)),
            [System.Drawing.Color]::FromArgb(255, 34, 211, 238),
            [System.Drawing.Color]::FromArgb(255, 139, 92, 246)
        )
        $boltBlend = New-Object System.Drawing.Drawing2D.ColorBlend(4)
        $boltBlend.Positions = [float[]]@(0.0, 0.35, 0.72, 1.0)
        $boltBlend.Colors = [System.Drawing.Color[]]@(
            [System.Drawing.Color]::FromArgb(255, 103, 232, 249),
            [System.Drawing.Color]::FromArgb(255, 6, 182, 212),
            [System.Drawing.Color]::FromArgb(255, 99, 102, 241),
            [System.Drawing.Color]::FromArgb(255, 139, 92, 246)
        )
        $boltBrush.InterpolationColors = $boltBlend
        $g.FillPath($boltBrush, $boltPath)

        # 6. Şimşek üzerinde ince parlak kontur + küçük optimizasyon kıvılcımı
        $boltRimWidth = if ($Size -le 16) { 3.5 } else { 2.4 }
        $boltRimPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(165, 224, 242, 254), [float]$boltRimWidth)
        $boltRimPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
        $g.DrawPath($boltRimPen, $boltPath)

        if ($Size -ge 48) {
            $accentDotBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(215, 103, 232, 249))
            $g.FillEllipse($accentDotBrush, 174.0, 66.0, 12.0, 12.0)
        }

        if ($renderSize -eq $Size) {
            $result = $hiBmp
            $hiBmp = $null
            return $result
        }

        $finalBmp = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $fg = $null
        try {
            $fg = [System.Drawing.Graphics]::FromImage($finalBmp)
            $fg.Clear([System.Drawing.Color]::Transparent)
            $fg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $fg.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $fg.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $fg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $fg.DrawImage($hiBmp, 0, 0, $Size, $Size)
        }
        finally {
            if ($fg) { $fg.Dispose() }
        }
        return $finalBmp
    }
    finally {
        if ($accentDotBrush) { $accentDotBrush.Dispose() }
        if ($boltRimPen) { $boltRimPen.Dispose() }
        if ($boltBrush) { $boltBrush.Dispose() }
        if ($glowPenInner) { $glowPenInner.Dispose() }
        if ($glowPenOuter) { $glowPenOuter.Dispose() }
        if ($innerPen) { $innerPen.Dispose() }
        if ($rimPen) { $rimPen.Dispose() }
        if ($rimBrush) { $rimBrush.Dispose() }
        if ($glassBrush) { $glassBrush.Dispose() }
        if ($shieldBgBrush) { $shieldBgBrush.Dispose() }
        if ($boltPath) { $boltPath.Dispose() }
        if ($shieldPath) { $shieldPath.Dispose() }
        if ($g) { $g.Dispose() }
        if ($hiBmp) { $hiBmp.Dispose() }
    }
}

function ConvertTo-IconDibBytes {
    param(
        [Parameter(Mandatory = $true)][System.Drawing.Bitmap]$Bitmap
    )

    $w = $Bitmap.Width
    $h = $Bitmap.Height
    $xorSize = $w * $h * 4
    $andRowBytes = [int]([Math]::Ceiling($w / 32.0) * 4)
    $andSize = $andRowBytes * $h

    $ms = New-Object System.IO.MemoryStream
    $bw = New-Object System.IO.BinaryWriter($ms)
    try {
        # BITMAPINFOHEADER (40 bayt)
        $bw.Write([uint32]40)                 # biSize
        $bw.Write([int32]$w)                  # biWidth
        $bw.Write([int32]($h * 2))            # biHeight (XOR + AND)
        $bw.Write([uint16]1)                  # biPlanes
        $bw.Write([uint16]32)                 # biBitCount
        $bw.Write([uint32]0)                  # biCompression (BI_RGB)
        $bw.Write([uint32]($xorSize + $andSize)) # biSizeImage
        $bw.Write([int32]0)                   # biXPelsPerMeter
        $bw.Write([int32]0)                   # biYPelsPerMeter
        $bw.Write([uint32]0)                  # biClrUsed
        $bw.Write([uint32]0)                  # biClrImportant

        # XOR pikselleri: bottom-up BGRA
        for ($y = $h - 1; $y -ge 0; $y--) {
            for ($x = 0; $x -lt $w; $x++) {
                $px = $Bitmap.GetPixel($x, $y)
                $bw.Write([byte]$px.B)
                $bw.Write([byte]$px.G)
                $bw.Write([byte]$px.R)
                $bw.Write([byte]$px.A)
            }
        }

        # AND maskesi: bottom-up, 4-bayt hizalı satırlar (alpha < 128 -> bit 1 = saydam)
        for ($y = $h - 1; $y -ge 0; $y--) {
            $andRow = New-Object byte[] $andRowBytes
            for ($x = 0; $x -lt $w; $x++) {
                $px = $Bitmap.GetPixel($x, $y)
                if ($px.A -lt 128) {
                    $byteIdx = [int][Math]::Floor($x / 8)
                    $bitMask = [byte](1 -shl (7 - ($x % 8)))
                    $andRow[$byteIdx] = [byte]($andRow[$byteIdx] -bor $bitMask)
                }
            }
            $bw.Write($andRow)
        }

        $bw.Flush()
        [byte[]]$outBytes = $ms.ToArray()
        return ,$outBytes
    }
    finally {
        $bw.Dispose()
        $ms.Dispose()
    }
}

function ConvertTo-IconPngBytes {
    param(
        [Parameter(Mandatory = $true)][System.Drawing.Bitmap]$Bitmap
    )

    $ms = New-Object System.IO.MemoryStream
    try {
        $Bitmap.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
        [byte[]]$outBytes = $ms.ToArray()
        return ,$outBytes
    }
    finally {
        $ms.Dispose()
    }
}

$targetSizes = @(16, 32, 48, 256)
$entries = New-Object System.Collections.ArrayList

foreach ($sz in $targetSizes) {
    $bmp = New-AppIconBitmap -Size $sz
    try {
        if ($sz -ge 256) {
            [byte[]]$payload = ConvertTo-IconPngBytes -Bitmap $bmp
        }
        else {
            [byte[]]$payload = ConvertTo-IconDibBytes -Bitmap $bmp
        }
        [void]$entries.Add(@{
            Size  = $sz
            Bytes = $payload
        })
    }
    finally {
        $bmp.Dispose()
    }
}

# Çoklu çözünürlüklü .ico dosyasını binary olarak yaz
$icoMs = New-Object System.IO.MemoryStream
$icoBw = New-Object System.IO.BinaryWriter($icoMs)
try {
    $count = $entries.Count
    # ICONDIR başlığı (6 bayt)
    $icoBw.Write([uint16]0)       # idReserved
    $icoBw.Write([uint16]1)       # idType (1 = ICO)
    $icoBw.Write([uint16]$count)  # idCount

    $offset = [uint32](6 + (16 * $count))
    foreach ($entry in $entries) {
        $sz = [int]$entry.Size
        [byte[]]$data = $entry.Bytes
        $dimByte = if ($sz -ge 256) { [byte]0 } else { [byte]$sz }

        $icoBw.Write($dimByte)                 # bWidth
        $icoBw.Write($dimByte)                 # bHeight
        $icoBw.Write([byte]0)                  # bColorCount
        $icoBw.Write([byte]0)                  # bReserved
        $icoBw.Write([uint16]1)                # wPlanes
        $icoBw.Write([uint16]32)               # wBitCount
        $icoBw.Write([uint32]$data.Length)     # dwBytesInRes
        $icoBw.Write([uint32]$offset)          # dwImageOffset

        $offset = [uint32]($offset + $data.Length)
    }

    foreach ($entry in $entries) {
        [byte[]]$data = $entry.Bytes
        $icoBw.Write($data)
    }

    $icoBw.Flush()
    [System.IO.File]::WriteAllBytes($OutputPath, $icoMs.ToArray())
}
finally {
    $icoBw.Dispose()
    $icoMs.Dispose()
}

# Üretim sonrası çift doğrulama: System.Drawing.Icon + WPF IconBitmapDecoder
$verifyIcon = New-Object System.Drawing.Icon($OutputPath)
try {
    if ($verifyIcon.Width -le 0 -or $verifyIcon.Height -le 0) {
        throw "System.Drawing.Icon doğrulaması geçersiz boyut döndürdü."
    }
}
finally {
    $verifyIcon.Dispose()
}

$verifyFs = [System.IO.File]::OpenRead($OutputPath)
try {
    $decoder = New-Object System.Windows.Media.Imaging.IconBitmapDecoder(
        $verifyFs,
        [System.Windows.Media.Imaging.BitmapCreateOptions]::PreservePixelFormat,
        [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
    )
    $frameSizes = @($decoder.Frames | ForEach-Object { [int]$_.PixelWidth } | Sort-Object -Unique)
    foreach ($reqSize in $targetSizes) {
        if ($frameSizes -notcontains $reqSize) {
            throw "Üretilen .ico dosyasında eksik boyut tespit edildi: ${reqSize}x${reqSize} (Mevcut: $($frameSizes -join ', '))"
        }
    }
}
finally {
    $verifyFs.Dispose()
}

$fileLen = (Get-Item -LiteralPath $OutputPath).Length
$dimLabel = ($targetSizes | ForEach-Object { "${_}x${_}" }) -join ", "
Write-Host ("[OK] Çoklu çözünürlüklü ikon oluşturuldu: {0} ({1} bayt | Boyutlar: {2})" -f $OutputPath, $fileLen, $dimLabel) -ForegroundColor Green
