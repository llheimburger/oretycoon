Add-Type -AssemblyName System.Drawing

function New-AppIcon {
    param(
        [int]$Size,
        [string]$OutPath
    )

    $bmp = New-Object System.Drawing.Bitmap $Size, $Size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

    $rect = New-Object System.Drawing.Rectangle 0, 0, $Size, $Size
    $orange = [System.Drawing.Color]::FromArgb(255, 230, 126, 34)
    $gold = [System.Drawing.Color]::FromArgb(255, 241, 196, 15)
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $orange, $gold, 45)
    $g.FillRectangle($brush, $rect)

    $scale = $Size / 64.0
    $dark = [System.Drawing.Color]::FromArgb(255, 26, 26, 26)
    $darkBrush = New-Object System.Drawing.SolidBrush $dark

    $shaftRect = New-Object System.Drawing.RectangleF ([float](24*$scale)), ([float](4*$scale)), ([float](16*$scale)), ([float](18*$scale))
    $g.FillRectangle($darkBrush, $shaftRect)

    $tipPoints = @(
        (New-Object System.Drawing.PointF ([float](18 * $scale)), ([float](22 * $scale)))
        (New-Object System.Drawing.PointF ([float](46 * $scale)), ([float](22 * $scale)))
        (New-Object System.Drawing.PointF ([float](32 * $scale)), ([float](60 * $scale)))
    )
    $g.FillPolygon($darkBrush, $tipPoints)

    $bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
    Write-Output "Saved $OutPath"
}

$assetsDir = Join-Path $PSScriptRoot "assets"
New-AppIcon -Size 180 -OutPath (Join-Path $assetsDir "icon-180.png")
New-AppIcon -Size 192 -OutPath (Join-Path $assetsDir "icon-192.png")
New-AppIcon -Size 512 -OutPath (Join-Path $assetsDir "icon-512.png")
