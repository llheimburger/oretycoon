Add-Type -AssemblyName System.Drawing

function New-OreTexture {
    param(
        [string]$OutPath,
        [int]$Seed,
        [System.Drawing.Color[]]$StoneShades,
        [System.Drawing.Color]$OreCore,
        [System.Drawing.Color]$OreHighlight,
        [System.Drawing.Color]$OreShadow,
        [int]$ClusterCount
    )

    $size = 16
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $rand = New-Object System.Random $Seed

    for ($y = 0; $y -lt $size; $y++) {
        for ($x = 0; $x -lt $size; $x++) {
            $shade = $StoneShades[$rand.Next(0, $StoneShades.Length)]
            $bmp.SetPixel($x, $y, $shade)
        }
    }

    for ($c = 0; $c -lt $ClusterCount; $c++) {
        $cx = $rand.Next(2, $size - 2)
        $cy = $rand.Next(2, $size - 2)

        $offsets = @(@(0,0), @(1,0), @(0,1), @(-1,0), @(0,-1))
        foreach ($off in $offsets) {
            $px = $cx + $off[0]
            $py = $cy + $off[1]
            if ($px -ge 0 -and $px -lt $size -and $py -ge 0 -and $py -lt $size) {
                $bmp.SetPixel($px, $py, $OreCore)
            }
        }

        if (($cx - 1) -ge 0 -and ($cy - 1) -ge 0) { $bmp.SetPixel($cx - 1, $cy - 1, $OreHighlight) }
        if (($cx + 1) -lt $size -and ($cy + 1) -lt $size) { $bmp.SetPixel($cx + 1, $cy + 1, $OreShadow) }
    }

    $bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

function C($hex) {
    $r = [Convert]::ToInt32($hex.Substring(0,2), 16)
    $g = [Convert]::ToInt32($hex.Substring(2,2), 16)
    $b = [Convert]::ToInt32($hex.Substring(4,2), 16)
    return [System.Drawing.Color]::FromArgb(255, $r, $g, $b)
}

$assetsDir = Join-Path $PSScriptRoot "assets"

$ores = @(
    @{ Id="coal";    Seed=1;  Stone=@("7a7a7a","6e6e6e","828282"); Core="1a1a1a"; Hi="333333"; Sh="000000"; Clusters=6 }
    @{ Id="copper";  Seed=2;  Stone=@("8a7060","7d6555","96796a"); Core="c87f4a"; Hi="e0a06a"; Sh="8a5227"; Clusters=6 }
    @{ Id="iron";    Seed=3;  Stone=@("8f8f8a","83837e","999992"); Core="e8d2a0"; Hi="f7ecc8"; Sh="8a6d3a"; Clusters=6 }
    @{ Id="lapis";   Seed=4;  Stone=@("33415e","2a3652","3c4a6a"); Core="2d5be0"; Hi="5c85ff"; Sh="1a3aa0"; Clusters=7 }
    @{ Id="gold";    Seed=5;  Stone=@("8a8070","7d7364","96897a"); Core="f1c40f"; Hi="ffe066"; Sh="b8930a"; Clusters=6 }
    @{ Id="emerald"; Seed=6;  Stone=@("2f4a3a","26402f","365647"); Core="2ecc71"; Hi="58e08f"; Sh="178a4a"; Clusters=6 }
    @{ Id="diamond"; Seed=7;  Stone=@("2a2f36","23272d","31373f"); Core="5ce1e6"; Hi="9df0f2"; Sh="2a9aa0"; Clusters=7 }

    @{ Id="dirt";       Seed=8;  Stone=@("6b4a2f","5c3f28","7a5636"); Core="4a3320"; Hi="8a6440"; Sh="3a2818"; Clusters=0  }
    @{ Id="gravel";     Seed=9;  Stone=@("8a8a86","7d7d78","96968f"); Core="5a5a54"; Hi="a8a8a0"; Sh="3a3a36"; Clusters=4  }
    @{ Id="stone";      Seed=10; Stone=@("8a8a8a","7e7e7e","969696"); Core="6a6a6a"; Hi="a0a0a0"; Sh="4a4a4a"; Clusters=2  }
    @{ Id="sand";       Seed=11; Stone=@("dcd0a0","d0c290","e0d4aa"); Core="c8b878"; Hi="ece0b8"; Sh="a89858"; Clusters=0  }
    @{ Id="clay";       Seed=12; Stone=@("9aa0a8","8d939c","a6acb4"); Core="7a828c"; Hi="b4bac2"; Sh="606870"; Clusters=0  }
    @{ Id="granite";    Seed=13; Stone=@("8a6f6a","7d625d","96796a"); Core="c9908a"; Hi="e0b0ac"; Sh="8a5a54"; Clusters=5  }
    @{ Id="redstone";   Seed=14; Stone=@("5a4a4a","4e3e3e","665454"); Core="ff3b3b"; Hi="ff7b6b"; Sh="a01818"; Clusters=6  }
    @{ Id="amethyst";   Seed=15; Stone=@("4a3a5a","3e304e","564466"); Core="9b5ce6"; Hi="c090ff"; Sh="6a2fae"; Clusters=7  }
    @{ Id="netherrack"; Seed=16; Stone=@("6e2f28","622a24","7a352e"); Core="3a1512"; Hi="8a4038"; Sh="200a08"; Clusters=3  }
    @{ Id="quartz";     Seed=17; Stone=@("7a4038","6e3830","864840"); Core="e8dcc8"; Hi="f7f0e0"; Sh="b0a48c"; Clusters=6  }
    @{ Id="glowstone";  Seed=18; Stone=@("8a7a4a","7d6e40","968454"); Core="ffe066"; Hi="fff2b0"; Sh="c9a020"; Clusters=6  }
    @{ Id="nethergold"; Seed=19; Stone=@("7a3830","6e322a","865038"); Core="f1c40f"; Hi="ffe066"; Sh="a3800a"; Clusters=5  }
    @{ Id="blackstone"; Seed=20; Stone=@("2a2a2e","242428","303034"); Core="1a1a1c"; Hi="4a4a50"; Sh="000000"; Clusters=5  }
    @{ Id="magma";      Seed=21; Stone=@("2a1a1a","241515","301f1f"); Core="ff6b1a"; Hi="ffb347"; Sh="a03c00"; Clusters=6  }
    @{ Id="obsidian";   Seed=22; Stone=@("241030","1e0c28","2a1438"); Core="120818"; Hi="4a2a60"; Sh="000000"; Clusters=3  }
    @{ Id="enderpearl"; Seed=23; Stone=@("1a3a38","15302e","203f3c"); Core="2ee6c8"; Hi="7bffec"; Sh="0a8a76"; Clusters=6  }
    @{ Id="chorus";     Seed=24; Stone=@("4a2a48","402240","54324e"); Core="c060c8"; Hi="e0a0e8"; Sh="7a2f82"; Clusters=6  }
    @{ Id="netherite";  Seed=25; Stone=@("3a2e28","33281f","41332a"); Core="574539"; Hi="8a7565"; Sh="2a2018"; Clusters=5  }
)

foreach ($ore in $ores) {
    $stoneColors = @($ore.Stone | ForEach-Object { C $_ })
    New-OreTexture `
        -OutPath (Join-Path $assetsDir ("ore-" + $ore.Id + ".png")) `
        -Seed $ore.Seed `
        -StoneShades $stoneColors `
        -OreCore (C $ore.Core) `
        -OreHighlight (C $ore.Hi) `
        -OreShadow (C $ore.Sh) `
        -ClusterCount $ore.Clusters
    Write-Output ("Saved ore-" + $ore.Id + ".png")
}
