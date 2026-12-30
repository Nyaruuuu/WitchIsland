# Recreate the brass and enamel rose emblem from the same radial motif as IslandFrame.
param([Parameter(Mandatory)][string]$OutputPath)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$art=[Drawing.Bitmap]::new(1024,1024,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g=[Drawing.Graphics]::FromImage($art)
$g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.CompositingQuality=[Drawing.Drawing2D.CompositingQuality]::HighQuality
$g.PixelOffsetMode=[Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.TranslateTransform(512,512)
function Get-RoseColor([string]$Hex){[Drawing.ColorTranslator]::FromHtml('#'+$Hex)}
function New-RoseBrush([string]$A,[string]$B,[single]$Size,[single]$Rotation=64){
    [Drawing.Drawing2D.LinearGradientBrush]::new([Drawing.RectangleF]::new(-$Size,-$Size,2*$Size,2*$Size),(Get-RoseColor $A),(Get-RoseColor $B),$Rotation)
}
function Add-RoseDisk([single]$R,[string]$A,[string]$B){
    $t=New-RoseBrush $A $B $R
    $g.FillEllipse($t,-$R,-$R,2*$R,2*$R)
    $t.Dispose()
}
function Add-RoseStar([single]$X,[single]$Y,[single]$W,[single]$H,[string]$A){
    $t=[Drawing.SolidBrush]::new((Get-RoseColor $A))
    $points=[Drawing.PointF[]]::new(8)
    for($j=0;$j -lt 8;$j++){
        $scale=if($j%2){.37}else{1.0}
        $angle=$j*[Math]::PI*.25
        $points[$j]=[Drawing.PointF]::new(($X+$W*$scale*[Math]::Cos($angle)),($Y+$H*$scale*[Math]::Sin($angle)))
    }
    $g.FillPolygon($t,$points);$t.Dispose()
}
function Add-RoseWhorl([single]$R,[single]$Shift,[string]$A,[string]$B,[string]$Line,[single]$Edge){
    $w=$g.Save()
    $g.RotateTransform($Shift)
    for($i=0;$i -lt 5;$i++){
        $path=[Drawing.Drawing2D.GraphicsPath]::new()
        $path.AddBezier(0,-.08*$R,-.42*$R,-.27*$R,-.58*$R,-.90*$R,-.15*$R,-.98*$R)
        $path.AddBezier(-.15*$R,-.98*$R,-.058*$R,-1.01*$R,-.04*$R,-.94*$R,0,-.92*$R)
        $path.AddBezier(0,-.92*$R,.04*$R,-.94*$R,.058*$R,-1.01*$R,.15*$R,-.98*$R)
        $path.AddBezier(.15*$R,-.98*$R,.48*$R,-.92*$R,.53*$R,-.38*$R,0,-.08*$R)
        $path.CloseFigure()
        $t=[Drawing.Drawing2D.LinearGradientBrush]::new([Drawing.PointF]::new(-.2*$R,-$R),[Drawing.PointF]::new(.22*$R,-.2*$R),(Get-RoseColor $A),(Get-RoseColor $B))
        $g.FillPath($t,$path)
        $pen=[Drawing.Pen]::new((Get-RoseColor $Line),$Edge);$pen.LineJoin=[Drawing.Drawing2D.LineJoin]::Round
        $g.DrawPath($pen,$path)
        $pen.Dispose();$t.Dispose();$path.Dispose()
        $g.RotateTransform(72)
    }
    $g.Restore($w)
}
Add-RoseDisk 467 '281629' '110E1D'
Add-RoseDisk 452 'FFEEB4' '98673D'
Add-RoseDisk 430 '3B2035' '181321'
Add-RoseDisk 406 'BB8056' 'FFE7AD'
Add-RoseDisk 399 '49263D' '150D1D'
for($i=0;$i -lt 10;$i++){
    $g.RotateTransform(36)
    Add-RoseStar 0 -428 42 82 '281728'
    Add-RoseStar 0 -428 31 69 'FFEAB1'
    Add-RoseStar 0 -428 11 34 'B84D53'
}
for($i=0;$i -lt 5;$i++){
    $g.RotateTransform(72)
    Add-RoseStar 189 -262 33 48 'D8AB68'
}
Add-RoseWhorl 354 0 'E06468' '59162F' 'F2C482' 9
Add-RoseWhorl 252 36 'B43856' '4B0E2A' 'FFDD9A' 9
Add-RoseWhorl 157 6 'F3997C' '911C43' 'F6D99F' 8
Add-RoseDisk 67 '73253B' '53172E'
Add-RoseStar 0 0 54 77 'FFEAAC'
$g.Dispose()
$path=[IO.Path]::GetFullPath($OutputPath)
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
if([IO.Path]::GetFileName($path) -ne "Emblem.png"){throw 'Expected Emblem.png'}
$thumb=[Drawing.Bitmap]::new(512,512,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
$draw=[Drawing.Graphics]::FromImage($thumb)
$draw.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$draw.DrawImage($art,0,0,512,512)
$thumb.Save($path,[Drawing.Imaging.ImageFormat]::Png)
$thumb.Dispose();$draw.Dispose();$art.Dispose()
$path