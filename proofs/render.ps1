param(
  [string]$TxtPath,
  [string]$PngPath,
  [string]$Title
)

Add-Type -AssemblyName System.Drawing

$text = Get-Content -Path $TxtPath -Raw -Encoding utf8
if ($null -eq $text) { $text = "" }

# Measure first, with a monospace font.
$fontFamily = "Consolas"
$fontSize = 14
$titleFontSize = 18
$font = New-Object System.Drawing.Font($fontFamily, $fontSize, [System.Drawing.FontStyle]::Regular)
$titleFont = New-Object System.Drawing.Font($fontFamily, $titleFontSize, [System.Drawing.FontStyle]::Bold)
$lineHeight = [int]($font.GetHeight() + 2)
$titleHeight = [int]($titleFont.GetHeight() + 10)
$padding = 24

# Normalize line endings to LF
$text = $text -replace "`r`n", "`n"
$text = $text -replace "`r", "`n"
$lines = $text.Split("`n")

# Measure widest line
$tmpBmp = New-Object System.Drawing.Bitmap 1, 1
$tmpGfx = [System.Drawing.Graphics]::FromImage($tmpBmp)
$titleWidth = $tmpGfx.MeasureString($Title, $titleFont).Width
$maxWidth = $titleWidth
foreach ($line in $lines) {
  $sz = $tmpGfx.MeasureString($line, $font)
  if ($sz.Width -gt $maxWidth) { $maxWidth = $sz.Width }
}
$tmpGfx.Dispose()
$tmpBmp.Dispose()

$width = [int]($maxWidth + ($padding * 2) + 20)
if ($width -lt 1200) { $width = 1200 }
$height = [int]($titleHeight + ($lines.Count * $lineHeight) + ($padding * 2) + 20)
if ($height -lt 400) { $height = 400 }

$bmp = New-Object System.Drawing.Bitmap $width, $height
$gfx = [System.Drawing.Graphics]::FromImage($bmp)
$gfx.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$gfx.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

# Background: near-white, slight warmth.
$bg = [System.Drawing.Color]::FromArgb(248, 248, 246)
$gfx.Clear($bg)

# Title bar
$titleBg = [System.Drawing.Color]::FromArgb(30, 30, 32)
$titleBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(240, 240, 235))
$titleBar = New-Object System.Drawing.Rectangle 0, 0, $width, ($titleHeight + ($padding / 2))
$titleBgBrush = New-Object System.Drawing.SolidBrush($titleBg)
$gfx.FillRectangle($titleBgBrush, $titleBar)
$gfx.DrawString($Title, $titleFont, $titleBrush, [float]$padding, [float]($padding / 4))

# Body text
$fg = [System.Drawing.Color]::FromArgb(24, 24, 24)
$fgBrush = New-Object System.Drawing.SolidBrush($fg)
$y = [float]($titleHeight + ($padding / 2) + $padding)
foreach ($line in $lines) {
  $gfx.DrawString($line, $font, $fgBrush, [float]$padding, $y)
  $y += $lineHeight
}

$bmp.Save($PngPath, [System.Drawing.Imaging.ImageFormat]::Png)
$gfx.Dispose()
$bmp.Dispose()
$titleBgBrush.Dispose()
$titleBrush.Dispose()
$fgBrush.Dispose()
$font.Dispose()
$titleFont.Dispose()

Write-Host "wrote $PngPath"
