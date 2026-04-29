Add-Type -AssemblyName System.Drawing

function New-Canvas($width, $height, $path, [scriptblock]$draw) {
  $bitmap = New-Object System.Drawing.Bitmap($width, $height)
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $draw.Invoke($graphics, $width, $height)
  $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $graphics.Dispose()
  $bitmap.Dispose()
}

function Brush($hex) {
  return New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($hex))
}

function PenColor($hex, $width) {
  return New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml($hex), $width)
}

function Fill-RoundedRect($g, $brush, $x, $y, $w, $h, $r) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddArc($x, $y, $r, $r, 180, 90)
  $path.AddArc($x + $w - $r, $y, $r, $r, 270, 90)
  $path.AddArc($x + $w - $r, $y + $h - $r, $r, $r, 0, 90)
  $path.AddArc($x, $y + $h - $r, $r, $r, 90, 90)
  $path.CloseFigure()
  $g.FillPath($brush, $path)
  $path.Dispose()
}

function Draw-Background($g, $w, $h, $dark) {
  $rect = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
  $top = if ($dark) { "#20120f" } else { "#f7ead8" }
  $bottom = if ($dark) { "#69301f" } else { "#dab383" }
  $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, [System.Drawing.ColorTranslator]::FromHtml($top), [System.Drawing.ColorTranslator]::FromHtml($bottom), 35)
  $g.FillRectangle($brush, $rect)
  $brush.Dispose()
}

function Draw-Burger($g, $cx, $cy, $scale, $variant) {
  $shadow = Brush "#00000044"
  $g.FillEllipse($shadow, $cx - 220 * $scale, $cy + 155 * $scale, 440 * $scale, 58 * $scale)
  Fill-RoundedRect $g (Brush "#d99a45") ($cx - 185 * $scale) ($cy - 142 * $scale) (370 * $scale) (100 * $scale) (76 * $scale)
  $g.FillEllipse((Brush "#f4c167"), $cx - 150 * $scale, $cy - 155 * $scale, 300 * $scale, 90 * $scale)
  for ($i = -120; $i -le 120; $i += 48) {
    $g.FillEllipse((Brush "#fff1c9"), $cx + $i * $scale, $cy - 120 * $scale, 18 * $scale, 8 * $scale)
  }
  Fill-RoundedRect $g (Brush "#4b271d") ($cx - 198 * $scale) ($cy - 45 * $scale) (396 * $scale) (62 * $scale) (24 * $scale)
  Fill-RoundedRect $g (Brush "#f2b739") ($cx - 185 * $scale) ($cy - 2 * $scale) (370 * $scale) (42 * $scale) (12 * $scale)
  if ($variant -eq "green") {
    Fill-RoundedRect $g (Brush "#2f6f4e") ($cx - 205 * $scale) ($cy - 70 * $scale) (410 * $scale) (30 * $scale) (14 * $scale)
    Fill-RoundedRect $g (Brush "#bb3b31") ($cx - 168 * $scale) ($cy + 38 * $scale) (336 * $scale) (28 * $scale) (14 * $scale)
  } else {
    Fill-RoundedRect $g (Brush "#8d261c") ($cx - 166 * $scale) ($cy - 78 * $scale) (332 * $scale) (30 * $scale) (14 * $scale)
    if ($variant -eq "bacon") {
      Fill-RoundedRect $g (Brush "#9e2f20") ($cx - 150 * $scale) ($cy - 88 * $scale) (300 * $scale) (18 * $scale) (8 * $scale)
      Fill-RoundedRect $g (Brush "#e17740") ($cx - 144 * $scale) ($cy - 84 * $scale) (288 * $scale) (5 * $scale) (4 * $scale)
    }
  }
  Fill-RoundedRect $g (Brush "#e6a04f") ($cx - 178 * $scale) ($cy + 55 * $scale) (356 * $scale) (62 * $scale) (30 * $scale)
  Fill-RoundedRect $g (Brush "#bd6f31") ($cx - 166 * $scale) ($cy + 95 * $scale) (332 * $scale) (30 * $scale) (16 * $scale)
}

function Draw-Fries($g, $cx, $cy, $scale) {
  $g.FillEllipse((Brush "#00000035"), $cx - 150 * $scale, $cy + 120 * $scale, 300 * $scale, 38 * $scale)
  for ($i = -110; $i -le 110; $i += 32) {
    Fill-RoundedRect $g (Brush "#f6c85a") ($cx + $i * $scale) ($cy - 130 * $scale + (($i % 3) * 8)) (24 * $scale) (230 * $scale) (8 * $scale)
  }
  Fill-RoundedRect $g (Brush "#c94123") ($cx - 132 * $scale) ($cy - 4 * $scale) (264 * $scale) (156 * $scale) (22 * $scale)
  Fill-RoundedRect $g (Brush "#f05a28") ($cx - 106 * $scale) ($cy + 22 * $scale) (212 * $scale) (38 * $scale) (12 * $scale)
}

function Draw-Shake($g, $cx, $cy, $scale) {
  $g.FillEllipse((Brush "#00000035"), $cx - 115 * $scale, $cy + 150 * $scale, 230 * $scale, 36 * $scale)
  Fill-RoundedRect $g (Brush "#f0dfc9") ($cx - 100 * $scale) ($cy - 80 * $scale) (200 * $scale) (240 * $scale) (28 * $scale)
  Fill-RoundedRect $g (Brush "#d8a970") ($cx - 84 * $scale) ($cy - 42 * $scale) (168 * $scale) (52 * $scale) (16 * $scale)
  Fill-RoundedRect $g (Brush "#ffffff") ($cx - 88 * $scale) ($cy - 138 * $scale) (176 * $scale) (68 * $scale) (32 * $scale)
  $g.DrawLine((PenColor "#c94123" (10 * $scale)), $cx + 42 * $scale, $cy - 190 * $scale, $cx + 82 * $scale, $cy + 78 * $scale)
}

New-Canvas 1600 1000 "assets/hero-burger.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $true
  Draw-Burger $g 980 480 1.45 "bacon"
  Draw-Fries $g 420 610 1.05
  $g.FillRectangle((Brush "#00000033"), 0, 760, $w, 240)
}

New-Canvas 900 675 "assets/burger-smash.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $false
  Draw-Burger $g 450 338 1.15 "smash"
}

New-Canvas 900 675 "assets/burger-bacon.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $false
  Draw-Burger $g 450 338 1.18 "bacon"
}

New-Canvas 900 675 "assets/burger-green.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $false
  Draw-Burger $g 450 338 1.12 "green"
}

New-Canvas 900 675 "assets/fries.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $false
  Draw-Fries $g 450 350 1.4
}

New-Canvas 900 675 "assets/onion-rings.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $false
  $g.FillEllipse((Brush "#00000035"), 230, 520, 440, 42)
  for ($i = 0; $i -lt 5; $i++) {
    $x = 180 + $i * 92
    $y = 260 + (($i % 2) * 55)
    $g.FillEllipse((Brush "#d68c2f"), $x, $y, 180, 180)
    $g.FillEllipse((Brush "#f7ead8"), $x + 44, $y + 44, 92, 92)
  }
}

New-Canvas 900 675 "assets/shake.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $false
  Draw-Shake $g 450 340 1.35
}

New-Canvas 900 675 "assets/combo-classic.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $true
  Draw-Burger $g 310 360 0.78 "smash"
  Draw-Fries $g 640 370 0.72
}

New-Canvas 900 675 "assets/combo-double.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $true
  Draw-Burger $g 290 350 0.86 "bacon"
  Draw-Shake $g 650 350 0.78
}

New-Canvas 1600 900 "assets/storefront.png" {
  param($g, $w, $h)
  Draw-Background $g $w $h $true
  $g.FillRectangle((Brush "#2a1813"), 190, 240, 1220, 520)
  $g.FillRectangle((Brush "#f5b642"), 250, 300, 1100, 120)
  $font = New-Object System.Drawing.Font("Arial", 58, [System.Drawing.FontStyle]::Bold)
  $g.DrawString("BRASA BURGER", $font, (Brush "#201611"), 470, 322)
  $font.Dispose()
  $g.FillRectangle((Brush "#171210"), 360, 480, 290, 280)
  $g.FillRectangle((Brush "#3d6f68"), 760, 480, 420, 210)
  $g.FillEllipse((Brush "#f5b642"), 1200, 190, 90, 90)
}
