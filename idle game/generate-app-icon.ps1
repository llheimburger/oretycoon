Add-Type -AssemblyName System.Drawing

$assetsDir = Join-Path $PSScriptRoot "assets"
$source = [System.Drawing.Image]::FromFile((Join-Path $assetsDir "ore-coal.png"))

function New-ScaledIcon {
    param(
        [int]$Size,
        [string]$OutPath
    )
    $bmp = New-Object System.Drawing.Bitmap $Size, $Size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
    $g.DrawImage($source, 0, 0, $Size, $Size)
    $bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
}

New-ScaledIcon -Size 180 -OutPath (Join-Path $assetsDir "icon-180.png")
New-ScaledIcon -Size 192 -OutPath (Join-Path $assetsDir "icon-192.png")
New-ScaledIcon -Size 512 -OutPath (Join-Path $assetsDir "icon-512.png")

$source.Dispose()
Write-Output "App icons regenerated from ore-coal.png"
