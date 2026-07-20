Add-Type -AssemblyName System.Drawing

function C($hex) {
    $r = [Convert]::ToInt32($hex.Substring(0,2), 16)
    $gg = [Convert]::ToInt32($hex.Substring(2,2), 16)
    $b = [Convert]::ToInt32($hex.Substring(4,2), 16)
    return [System.Drawing.Color]::FromArgb(255, $r, $gg, $b)
}

function New-PixelIcon {
    param(
        [string]$OutPath,
        [scriptblock]$Draw
    )
    $size = 16
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::None
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
    $g.Clear([System.Drawing.Color]::Transparent)
    & $Draw $g
    $bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
}

function Pt($x, $y) { return New-Object System.Drawing.Point $x, $y }

# ---------- Shape library (each draws inside a 16x16 canvas) ----------

function Draw-Pickaxe($g, $head, $handle) {
    $hp = New-Object System.Drawing.Pen((C $handle), 2)
    $g.DrawLine($hp, 4, 12, 11, 5)
    $hb = New-Object System.Drawing.SolidBrush (C $head)
    $g.FillPolygon($hb, @((Pt 1 6), (Pt 7 1), (Pt 10 4), (Pt 4 9)))
    $g.FillPolygon($hb, @((Pt 15 6), (Pt 9 1), (Pt 6 4), (Pt 12 9)))
}

function Draw-Cart($g, $body, $metal) {
    $bb = New-Object System.Drawing.SolidBrush (C $body)
    $g.FillRectangle($bb, 2, 6, 12, 6)
    $mb = New-Object System.Drawing.SolidBrush (C $metal)
    $g.FillRectangle($mb, 1, 5, 14, 2)
    $wb = New-Object System.Drawing.SolidBrush (C "1a1a1a")
    $g.FillEllipse($wb, 2, 11, 4, 4)
    $g.FillEllipse($wb, 10, 11, 4, 4)
}

function Draw-Worker($g, $suit, $skin) {
    $sk = New-Object System.Drawing.SolidBrush (C $skin)
    $g.FillEllipse($sk, 5, 2, 6, 6)
    $sb = New-Object System.Drawing.SolidBrush (C $suit)
    $g.FillRectangle($sb, 4, 8, 8, 6)
    $hb = New-Object System.Drawing.SolidBrush (C "e67e22")
    $g.FillRectangle($hb, 4, 2, 8, 2)
}

function Draw-Sieve($g, $ring, $mesh) {
    $rp = New-Object System.Drawing.Pen((C $ring), 2)
    $g.DrawEllipse($rp, 2, 3, 12, 10)
    $mp = New-Object System.Drawing.Pen((C $mesh), 1)
    $g.DrawLine($mp, 5, 5, 11, 11)
    $g.DrawLine($mp, 11, 5, 5, 11)
    $g.DrawLine($mp, 8, 4, 8, 12)
}

function Draw-Drill($g, $body, $tip) {
    $bb = New-Object System.Drawing.SolidBrush (C $body)
    $g.FillRectangle($bb, 6, 1, 4, 7)
    $tb = New-Object System.Drawing.SolidBrush (C $tip)
    $g.FillPolygon($tb, @((Pt 4 8), (Pt 12 8), (Pt 8 15)))
    $lp = New-Object System.Drawing.Pen((C "00000055"), 1)
}

function Draw-Rail($g, $tie, $rail) {
    $tp = New-Object System.Drawing.Pen((C $tie), 2)
    for ($x = 2; $x -le 14; $x += 4) { $g.DrawLine($tp, $x, 3, $x, 13) }
    $rp = New-Object System.Drawing.Pen((C $rail), 1)
    $g.DrawLine($rp, 1, 5, 15, 5)
    $g.DrawLine($rp, 1, 11, 15, 11)
}

function Draw-Flask($g, $glass, $liquid) {
    $gb = New-Object System.Drawing.SolidBrush (C $glass)
    $g.FillRectangle($gb, 6, 2, 4, 4)
    $g.FillPolygon($gb, @((Pt 3 14), (Pt 13 14), (Pt 11 7), (Pt 5 7)))
    $lb = New-Object System.Drawing.SolidBrush (C $liquid)
    $g.FillPolygon($lb, @((Pt 4 13), (Pt 12 13), (Pt 10.5 9), (Pt 5.5 9)))
}

function Draw-Wave($g, $water, $foam) {
    $wp = New-Object System.Drawing.Pen((C $water), 2)
    $g.DrawArc($wp, 1, 4, 6, 4, 180, 180)
    $g.DrawArc($wp, 7, 4, 6, 4, 0, 180)
    $g.DrawArc($wp, 1, 9, 6, 4, 180, 180)
    $g.DrawArc($wp, 7, 9, 6, 4, 0, 180)
    $fb = New-Object System.Drawing.SolidBrush (C $foam)
    $g.FillRectangle($fb, 1, 12, 14, 2)
}

function Draw-Magnifier($g, $rim, $handle) {
    $rp = New-Object System.Drawing.Pen((C $rim), 2)
    $g.DrawEllipse($rp, 2, 2, 8, 8)
    $hp = New-Object System.Drawing.Pen((C $handle), 2)
    $g.DrawLine($hp, 9, 9, 14, 14)
}

function Draw-Smelter($g, $pot, $glow) {
    $pb = New-Object System.Drawing.SolidBrush (C $pot)
    $g.FillPolygon($pb, @((Pt 3 5), (Pt 13 5), (Pt 11 14), (Pt 5 14)))
    $gb = New-Object System.Drawing.SolidBrush (C $glow)
    $g.FillRectangle($gb, 5, 6, 6, 3)
}

function Draw-Stall($g, $roof, $base) {
    $rb = New-Object System.Drawing.SolidBrush (C $roof)
    $g.FillPolygon($rb, @((Pt 1 6), (Pt 8 1), (Pt 15 6)))
    $bb = New-Object System.Drawing.SolidBrush (C $base)
    $g.FillRectangle($bb, 3, 7, 3, 7)
    $g.FillRectangle($bb, 10, 7, 3, 7)
    $g.FillRectangle($bb, 3, 12, 10, 2)
}

function Draw-Blade($g, $blade, $handle) {
    $bp = New-Object System.Drawing.Pen((C $blade), 3)
    $g.DrawLine($bp, 2, 14, 13, 3)
    $hp = New-Object System.Drawing.Pen((C $handle), 3)
    $g.DrawLine($hp, 2, 14, 5, 11)
}

function Draw-Crystal($g, $core, $hi) {
    $cb = New-Object System.Drawing.SolidBrush (C $core)
    $g.FillPolygon($cb, @((Pt 8 1), (Pt 12 6), (Pt 8 15), (Pt 4 6)))
    $hb = New-Object System.Drawing.SolidBrush (C $hi)
    $g.FillPolygon($hb, @((Pt 8 1), (Pt 10 6), (Pt 8 9), (Pt 6 6)))
}

function Draw-Tnt($g, $red, $white) {
    $wb = New-Object System.Drawing.SolidBrush (C $white)
    $g.FillRectangle($wb, 2, 2, 12, 12)
    $rb = New-Object System.Drawing.SolidBrush (C $red)
    $g.FillRectangle($rb, 2, 2, 12, 3)
    $g.FillRectangle($rb, 2, 7, 12, 3)
    $g.FillRectangle($rb, 2, 12, 12, 2)
    $fp = New-Object System.Drawing.Pen((C "3a2a1a"), 1)
    $g.DrawLine($fp, 8, 2, 10, 0)
}

function Draw-Circuit($g, $dust, $node) {
    $dp = New-Object System.Drawing.Pen((C $dust), 2)
    $g.DrawLine($dp, 1, 13, 6, 8)
    $g.DrawLine($dp, 6, 8, 9, 11)
    $g.DrawLine($dp, 9, 11, 14, 3)
    $nb = New-Object System.Drawing.SolidBrush (C $node)
    $g.FillEllipse($nb, 4, 6, 3, 3)
    $g.FillEllipse($nb, 12, 1, 3, 3)
}

function Draw-Diamond($g, $core, $hi) {
    $cb = New-Object System.Drawing.SolidBrush (C $core)
    $g.FillPolygon($cb, @((Pt 8 1), (Pt 14 6), (Pt 8 15), (Pt 2 6)))
    $hb = New-Object System.Drawing.SolidBrush (C $hi)
    $g.FillPolygon($hb, @((Pt 8 1), (Pt 11 6), (Pt 8 6), (Pt 5 6)))
}

function Draw-Crown($g, $gold, $hi) {
    $gb = New-Object System.Drawing.SolidBrush (C $gold)
    $g.FillPolygon($gb, @((Pt 2 14), (Pt 2 8), (Pt 5 11), (Pt 8 5), (Pt 11 11), (Pt 14 8), (Pt 14 14)))
    $hb = New-Object System.Drawing.SolidBrush (C $hi)
    $g.FillEllipse($hb, 7, 3, 3, 3)
}

$assetsDir = Join-Path $PSScriptRoot "assets"

# ---------- Core UI icons ----------
New-PixelIcon (Join-Path $assetsDir "icon-shop.png")       { param($g) Draw-Pickaxe $g "b0b0b0" "8b5a2b" }
New-PixelIcon (Join-Path $assetsDir "icon-multiplier.png") { param($g) Draw-Diamond $g "7ec8e3" "d4f1f7" }
New-PixelIcon (Join-Path $assetsDir "icon-premium.png")    { param($g) Draw-Crown   $g "f1c40f" "fff2b0" }
New-PixelIcon (Join-Path $assetsDir "icon-clickmult.png")  { param($g) Draw-Pickaxe $g "e67e22" "8b5a2b" }

# ---------- Generator icons per mine (3 tiers each) ----------
New-PixelIcon (Join-Path $assetsDir "gen-coal-1.png")    { param($g) Draw-Pickaxe $g "8b5a2b" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-coal-2.png")    { param($g) Draw-Cart    $g "5a4a3a" "7a1a1a" }
New-PixelIcon (Join-Path $assetsDir "gen-coal-3.png")    { param($g) Draw-Worker  $g "3a3a3a" "d9a066" }

New-PixelIcon (Join-Path $assetsDir "gen-copper-1.png")  { param($g) Draw-Pickaxe $g "9a9a9a" "8b5a2b" }
New-PixelIcon (Join-Path $assetsDir "gen-copper-2.png")  { param($g) Draw-Sieve   $g "c87f4a" "8a5227" }
New-PixelIcon (Join-Path $assetsDir "gen-copper-3.png")  { param($g) Draw-Worker  $g "8a5227" "d9a066" }

New-PixelIcon (Join-Path $assetsDir "gen-iron-1.png")    { param($g) Draw-Pickaxe $g "e8d2a0" "8b5a2b" }
New-PixelIcon (Join-Path $assetsDir "gen-iron-2.png")    { param($g) Draw-Drill   $g "8f8f8a" "e8d2a0" }
New-PixelIcon (Join-Path $assetsDir "gen-iron-3.png")    { param($g) Draw-Rail    $g "6b4423" "e8d2a0" }

New-PixelIcon (Join-Path $assetsDir "gen-lapis-1.png")   { param($g) Draw-Pickaxe $g "2d5be0" "5c85ff" }
New-PixelIcon (Join-Path $assetsDir "gen-lapis-2.png")   { param($g) Draw-Flask   $g "5c85ff" "2d5be0" }
New-PixelIcon (Join-Path $assetsDir "gen-lapis-3.png")   { param($g) Draw-Wave    $g "2d5be0" "5c85ff" }

New-PixelIcon (Join-Path $assetsDir "gen-gold-1.png")    { param($g) Draw-Sieve   $g "f1c40f" "b8930a" }
New-PixelIcon (Join-Path $assetsDir "gen-gold-2.png")    { param($g) Draw-Magnifier $g "f1c40f" "8b5a2b" }
New-PixelIcon (Join-Path $assetsDir "gen-gold-3.png")    { param($g) Draw-Smelter $g "5a5a5a" "f1c40f" }

New-PixelIcon (Join-Path $assetsDir "gen-emerald-1.png") { param($g) Draw-Stall   $g "8b5a2b" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-emerald-2.png") { param($g) Draw-Blade   $g "2ecc71" "8b5a2b" }
New-PixelIcon (Join-Path $assetsDir "gen-emerald-3.png") { param($g) Draw-Crystal $g "2ecc71" "58e08f" }

New-PixelIcon (Join-Path $assetsDir "gen-diamond-1.png") { param($g) Draw-Drill   $g "3a3a3a" "5ce1e6" }
New-PixelIcon (Join-Path $assetsDir "gen-diamond-2.png") { param($g) Draw-Tnt     $g "e03c3c" "f5f5f5" }
New-PixelIcon (Join-Path $assetsDir "gen-diamond-3.png") { param($g) Draw-Crystal $g "5ce1e6" "9df0f2" }

New-PixelIcon (Join-Path $assetsDir "gen-dirt-1.png")       { param($g) Draw-Pickaxe $g "8a6440" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-dirt-2.png")       { param($g) Draw-Cart    $g "6b4423" "8a6440" }
New-PixelIcon (Join-Path $assetsDir "gen-dirt-3.png")       { param($g) Draw-Worker  $g "5c3f28" "d9a066" }

New-PixelIcon (Join-Path $assetsDir "gen-gravel-1.png")     { param($g) Draw-Pickaxe $g "a8a8a0" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-gravel-2.png")     { param($g) Draw-Sieve   $g "a8a8a0" "5a5a54" }
New-PixelIcon (Join-Path $assetsDir "gen-gravel-3.png")     { param($g) Draw-Cart    $g "5a5a54" "a8a8a0" }

New-PixelIcon (Join-Path $assetsDir "gen-stone-1.png")      { param($g) Draw-Pickaxe $g "a0a0a0" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-stone-2.png")      { param($g) Draw-Drill   $g "6a6a6a" "a0a0a0" }
New-PixelIcon (Join-Path $assetsDir "gen-stone-3.png")      { param($g) Draw-Worker  $g "6a6a6a" "d9a066" }

New-PixelIcon (Join-Path $assetsDir "gen-sand-1.png")       { param($g) Draw-Pickaxe $g "ece0b8" "8b5a2b" }
New-PixelIcon (Join-Path $assetsDir "gen-sand-2.png")       { param($g) Draw-Sieve   $g "c8b878" "a89858" }
New-PixelIcon (Join-Path $assetsDir "gen-sand-3.png")       { param($g) Draw-Cart    $g "a89858" "ece0b8" }

New-PixelIcon (Join-Path $assetsDir "gen-clay-1.png")       { param($g) Draw-Pickaxe $g "b4bac2" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-clay-2.png")       { param($g) Draw-Smelter $g "7a828c" "b4bac2" }
New-PixelIcon (Join-Path $assetsDir "gen-clay-3.png")       { param($g) Draw-Smelter $g "606870" "e67e22" }

New-PixelIcon (Join-Path $assetsDir "gen-granite-1.png")    { param($g) Draw-Pickaxe $g "c9908a" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-granite-2.png")    { param($g) Draw-Drill   $g "8a5a54" "e0b0ac" }
New-PixelIcon (Join-Path $assetsDir "gen-granite-3.png")    { param($g) Draw-Worker  $g "8a5a54" "d9a066" }

New-PixelIcon (Join-Path $assetsDir "gen-redstone-1.png")   { param($g) Draw-Pickaxe $g "ff3b3b" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-redstone-2.png")   { param($g) Draw-Circuit $g "ff3b3b" "ff7b6b" }
New-PixelIcon (Join-Path $assetsDir "gen-redstone-3.png")   { param($g) Draw-Circuit $g "a01818" "ff3b3b" }

New-PixelIcon (Join-Path $assetsDir "gen-amethyst-1.png")   { param($g) Draw-Pickaxe $g "9b5ce6" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-amethyst-2.png")   { param($g) Draw-Drill   $g "6a2fae" "c090ff" }
New-PixelIcon (Join-Path $assetsDir "gen-amethyst-3.png")   { param($g) Draw-Crystal $g "9b5ce6" "c090ff" }

New-PixelIcon (Join-Path $assetsDir "gen-netherrack-1.png") { param($g) Draw-Pickaxe $g "8a4038" "3a1512" }
New-PixelIcon (Join-Path $assetsDir "gen-netherrack-2.png") { param($g) Draw-Sieve   $g "8a4038" "3a1512" }
New-PixelIcon (Join-Path $assetsDir "gen-netherrack-3.png") { param($g) Draw-Worker  $g "622a24" "d9a066" }

New-PixelIcon (Join-Path $assetsDir "gen-quartz-1.png")     { param($g) Draw-Pickaxe $g "e8dcc8" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-quartz-2.png")     { param($g) Draw-Crystal $g "e8dcc8" "f7f0e0" }
New-PixelIcon (Join-Path $assetsDir "gen-quartz-3.png")     { param($g) Draw-Stall   $g "8a4038" "3a1512" }

New-PixelIcon (Join-Path $assetsDir "gen-glowstone-1.png")  { param($g) Draw-Pickaxe $g "ffe066" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-glowstone-2.png")  { param($g) Draw-Flask   $g "fff2b0" "ffe066" }
New-PixelIcon (Join-Path $assetsDir "gen-glowstone-3.png")  { param($g) Draw-Smelter $g "7d6e40" "ffe066" }

New-PixelIcon (Join-Path $assetsDir "gen-nethergold-1.png") { param($g) Draw-Pickaxe $g "f1c40f" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-nethergold-2.png") { param($g) Draw-Stall   $g "865038" "f1c40f" }
New-PixelIcon (Join-Path $assetsDir "gen-nethergold-3.png") { param($g) Draw-Smelter $g "5a5a5a" "f1c40f" }

New-PixelIcon (Join-Path $assetsDir "gen-blackstone-1.png") { param($g) Draw-Pickaxe $g "8a8a90" "3a3a3e" }
New-PixelIcon (Join-Path $assetsDir "gen-blackstone-2.png") { param($g) Draw-Drill   $g "1a1a1c" "8a8a90" }
New-PixelIcon (Join-Path $assetsDir "gen-blackstone-3.png") { param($g) Draw-Worker  $g "242428" "8a8a90" }

New-PixelIcon (Join-Path $assetsDir "gen-magma-1.png")      { param($g) Draw-Pickaxe $g "ff6b1a" "3a2018" }
New-PixelIcon (Join-Path $assetsDir "gen-magma-2.png")      { param($g) Draw-Cart    $g "3a2018" "ff6b1a" }
New-PixelIcon (Join-Path $assetsDir "gen-magma-3.png")      { param($g) Draw-Smelter $g "2a1a1a" "ff6b1a" }

New-PixelIcon (Join-Path $assetsDir "gen-obsidian-1.png")   { param($g) Draw-Drill   $g "241030" "8a4dc0" }
New-PixelIcon (Join-Path $assetsDir "gen-obsidian-2.png")   { param($g) Draw-Blade   $g "8a4dc0" "241030" }
New-PixelIcon (Join-Path $assetsDir "gen-obsidian-3.png")   { param($g) Draw-Tnt     $g "8a4dc0" "1a0a24" }

New-PixelIcon (Join-Path $assetsDir "gen-enderpearl-1.png") { param($g) Draw-Magnifier $g "2ee6c8" "0a8a76" }
New-PixelIcon (Join-Path $assetsDir "gen-enderpearl-2.png") { param($g) Draw-Crystal   $g "2ee6c8" "7bffec" }
New-PixelIcon (Join-Path $assetsDir "gen-enderpearl-3.png") { param($g) Draw-Worker    $g "0a8a76" "2ee6c8" }

New-PixelIcon (Join-Path $assetsDir "gen-chorus-1.png")     { param($g) Draw-Pickaxe $g "c060c8" "6b4423" }
New-PixelIcon (Join-Path $assetsDir "gen-chorus-2.png")     { param($g) Draw-Rail    $g "7a2f82" "e0a0e8" }
New-PixelIcon (Join-Path $assetsDir "gen-chorus-3.png")     { param($g) Draw-Worker  $g "402240" "e0a0e8" }

New-PixelIcon (Join-Path $assetsDir "gen-netherite-1.png")  { param($g) Draw-Sieve   $g "7a6858" "2a2018" }
New-PixelIcon (Join-Path $assetsDir "gen-netherite-2.png")  { param($g) Draw-Smelter $g "3a3a3e" "e67e22" }
New-PixelIcon (Join-Path $assetsDir "gen-netherite-3.png")  { param($g) Draw-Blade   $g "7a6858" "3a2e28" }

Write-Output "Done."
