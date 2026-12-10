# Dibuja la portada del mod (media\portada.png). Sin recursos del juego.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$T = (Resolve-Path "$PSScriptRoot\..").Path
New-Item -ItemType Directory -Force "$T\media" | Out-Null

$W, $H = 1920, 1080
$bmp = [Drawing.Bitmap]::new($W, $H)
$g = [Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'

function Color($hex, $alfa = 255) {
    $c = [Drawing.ColorTranslator]::FromHtml($hex)
    [Drawing.Color]::FromArgb($alfa, $c.R, $c.G, $c.B)
}
function Pincel($hex, $alfa = 255) { [Drawing.SolidBrush]::new((Color $hex $alfa)) }
function Pluma($hex, $grosor, $alfa = 255) {
    $p = [Drawing.Pen]::new((Color $hex $alfa), $grosor)
    $p.StartCap = 'Round'; $p.EndCap = 'Round'
    $p
}
function Circulo($pluma, $x, $y, $r) { $g.DrawEllipse($pluma, [single]($x - $r), [single]($y - $r), [single](2 * $r), [single](2 * $r)) }
function Punto($pincel, $x, $y, $r) { $g.FillEllipse($pincel, [single]($x - $r), [single]($y - $r), [single](2 * $r), [single](2 * $r)) }

# Fondo
$g.Clear((Color '#0b0d10'))
$cx, $cy = 1400, 540
$halo = [Drawing.Drawing2D.GraphicsPath]::new()
$halo.AddEllipse($cx - 760, $cy - 760, 1520, 1520)
$brillo = [Drawing.Drawing2D.PathGradientBrush]::new($halo)
$brillo.CenterColor = Color '#1c222a'
$brillo.SurroundColors = [Drawing.Color[]]@((Color '#0b0d10' 0))
$g.FillPath($brillo, $halo)

# La mira: patrón rojo (apuntando) y naranja (cadera)
Circulo (Pluma '#ff8a2a' 2 70) $cx $cy 330
Circulo (Pluma '#ff3b30' 2 130) $cx $cy 175
foreach ($a in 0, 90, 180, 270) {
    $c = [math]::Cos($a * [math]::PI / 180); $s = [math]::Sin($a * [math]::PI / 180)
    $g.DrawLine((Pluma '#e8eaed' 5 210), [single]($cx + $c * 48), [single]($cy + $s * 48), [single]($cx + $c * 105), [single]($cy + $s * 105))
}
Punto (Pincel '#ff3b30' 45) $cx $cy 34
Punto (Pincel '#ff3b30') $cx $cy 13

# Culatazos en ocho direcciones: trazo desde el centro y punto de impacto
$golpes = @(
    @(2, 150, '#ff3b30'), @(47, 128, '#ff3b30'), @(88, 160, '#ff3b30'), @(137, 118, '#ff3b30'),
    @(183, 142, '#ff3b30'), @(226, 165, '#ff3b30'), @(268, 124, '#ff3b30'), @(318, 150, '#ff3b30'),
    @(24, 312, '#ff8a2a'), @(112, 285, '#ff8a2a'), @(204, 322, '#ff8a2a'), @(291, 298, '#ff8a2a')
)
foreach ($h in $golpes) {
    $rad = $h[0] * [math]::PI / 180; $r = $h[1]
    $x = $cx + [math]::Cos($rad) * $r; $y = $cy - [math]::Sin($rad) * $r
    if ($r -gt 200) { $g.DrawLine((Pluma $h[2] 3 55), [single]($cx + [math]::Cos($rad) * 118), [single]($cy - [math]::Sin($rad) * 118), [single]$x, [single]$y) }
    Punto (Pincel $h[2] 235) $x $y 10
}

# Texto
function Texto($texto, $tam, $hex, $x, $y, $estilo = 'Bold', $fuente = 'Bahnschrift') {
    $f = [Drawing.Font]::new($fuente, [single]$tam, [Drawing.FontStyle]$estilo, [Drawing.GraphicsUnit]::Pixel)
    $g.DrawString($texto, $f, (Pincel $hex), [single]$x, [single]$y, [Drawing.StringFormat]::GenericTypographic)
}
Texto 'READY OR NOT  ·  MOD' 34 '#8a929c' 150 288 'Regular'
Texto 'RoN BLACK' 150 '#f2f3f5' 142 345
Texto 'RECOIL' 232 '#ff3b30' 138 495
$g.FillRectangle((Pincel '#ff8a2a'), 148, 745, 120, 6)
Texto 'Trained hands. No endless climb.' 40 '#b9c0c8' 148 778 'Regular'

$salida = "$T\media\portada.png"
$bmp.Save($salida, [Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"{0}: {1:N0} bytes" -f $salida, (Get-Item $salida).Length
