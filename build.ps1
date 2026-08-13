# Builds index.html from template.html by inlining the paintings.
#
# The twelve source PNGs are ~2.5 MB each. They are resized to 1100px wide,
# re-encoded as JPEG and embedded as data: URIs, so the finished game is one
# self-contained file that works from a folder, from Netlify Drop, or offline.
#
#   powershell -ExecutionPolicy Bypass -File build.ps1

param(
    # Where the twelve source paintings live. They are not in the repository —
    # index.html already carries them, so a clone only needs this to re-encode.
    [string]$Source = "C:\Users\Ninfa\Downloads\Images Jigzaw",
    [int]$Width = 1100,
    [int]$Quality = 84
)

Add-Type -AssemblyName System.Drawing

$here  = Split-Path -Parent $MyInvocation.MyCommand.Path
$src   = $Source
$width = $Width
$qual  = $Quality

if (-not (Test-Path $src)) {
    throw "Source folder not found: $src`nPass one with -Source '<path to the twelve paintings>'."
}

$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$files = Get-ChildItem $src -File -Include *.png,*.jpg,*.jpeg -Recurse:$false | Sort-Object Name
if ($files.Count -eq 0) { $files = Get-ChildItem $src -File | Sort-Object Name }

$imgs  = New-Object System.Collections.Generic.List[string]
$glows = New-Object System.Collections.Generic.List[string]

foreach ($f in $files) {
    $img = [System.Drawing.Image]::FromFile($f.FullName)
    $nh  = [int][Math]::Round($img.Height * $width / $img.Width)

    $bmp = New-Object System.Drawing.Bitmap $width, $nh
    $g   = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.SmoothingMode     = 'HighQuality'
    $g.PixelOffsetMode   = 'HighQuality'
    $g.DrawImage($img, 0, 0, $width, $nh)

    $ps = New-Object System.Drawing.Imaging.EncoderParameters 1
    $ps.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]$qual)
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, $codec, $ps)
    $imgs.Add("data:image/jpeg;base64," + [Convert]::ToBase64String($ms.ToArray()))
    $kb = [math]::Round($ms.Length / 1KB)
    $ms.Dispose()

    # A representative colour for the frame's glow. Averaging the whole picture
    # was tried first and gave twelve identical beiges — opposite colours cancel
    # each other out. So: bucket the pixels by hue, weight each by how vivid it
    # is, and take the winning bucket's own average.
    $small = New-Object System.Drawing.Bitmap 60, 34
    $g2 = [System.Drawing.Graphics]::FromImage($small)
    $g2.InterpolationMode = 'HighQualityBicubic'
    $g2.DrawImage($bmp, 0, 0, 60, 34)
    $bw = New-Object 'double[]' 36
    $br = New-Object 'double[]' 36
    $bg = New-Object 'double[]' 36
    $bb = New-Object 'double[]' 36
    for ($y = 0; $y -lt 34; $y++) {
        for ($x = 0; $x -lt 60; $x++) {
            $c = $small.GetPixel($x, $y)
            $sat = $c.GetSaturation(); $bri = $c.GetBrightness()
            if ($sat -lt 0.18 -or $bri -lt 0.12 -or $bri -gt 0.95) { continue }
            $i = [int][Math]::Floor($c.GetHue() / 10) % 36
            $w = $sat * $sat * (1 - [Math]::Abs($bri - 0.55))
            $bw[$i] += $w; $br[$i] += $c.R * $w; $bg[$i] += $c.G * $w; $bb[$i] += $c.B * $w
        }
    }
    $top = 0
    for ($i = 1; $i -lt 36; $i++) { if ($bw[$i] -gt $bw[$top]) { $top = $i } }
    if ($bw[$top] -le 0) { $r = 200; $gg = 168; $b = 90 }        # a picture with no colour in it
    else { $r = [int]($br[$top]/$bw[$top]); $gg = [int]($bg[$top]/$bw[$top]); $b = [int]($bb[$top]/$bw[$top]) }
    # lift it to a consistent brightness so dark canvases still cast a glow
    $peak = [Math]::Max(1, [Math]::Max($r, [Math]::Max($gg, $b)))
    $k = 215.0 / $peak
    $r = [Math]::Min(255, [int]($r * $k)); $gg = [Math]::Min(255, [int]($gg * $k)); $b = [Math]::Min(255, [int]($b * $k))
    $glows.Add("rgba($r,$gg,$b,.45)")

    Write-Output ("{0,-52} {1}x{2}  {3} KB  rgb({4},{5},{6})" -f $f.Name, $width, $nh, $kb, $r, $gg, $b)
    $g2.Dispose(); $small.Dispose(); $g.Dispose(); $bmp.Dispose(); $img.Dispose()
}

$json = '{img:["' + ($imgs -join '","') + '"],glow:["' + ($glows -join '","') + '"]}'

$tpl = Get-Content (Join-Path $here 'template.html') -Raw -Encoding UTF8
if ($tpl -notmatch [regex]::Escape('/*__ART__*/{}')) { throw "Injection token not found in template.html" }
$out = $tpl.Replace('/*__ART__*/{}', $json)

$dest = Join-Path $here 'index.html'
[System.IO.File]::WriteAllText($dest, $out, (New-Object System.Text.UTF8Encoding $false))

# A second copy for publishing as an Artifact, which supplies its own
# <!doctype>/<html>/<head>/<body> and wants only the page content.
$frag = $out
foreach ($t in '<!doctype html>', '</head>', '<head>', '</body>', '<body>', '</html>') {
    $frag = $frag -replace [regex]::Escape($t), ''
}
$frag = $frag -replace '(?i)<html[^>]*>', '' -replace '(?i)<meta[^>]*>', ''
$frag = $frag.Trim()
$fragPath = Join-Path $here 'artifact.html'
[System.IO.File]::WriteAllText($fragPath, $frag, (New-Object System.Text.UTF8Encoding $false))

Write-Output ""
Write-Output ("index.html    " + [math]::Round((Get-Item $dest).Length / 1MB, 2) + " MB, " + $files.Count + " paintings")
Write-Output ("artifact.html " + [math]::Round((Get-Item $fragPath).Length / 1MB, 2) + " MB")
