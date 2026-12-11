<#
  Генерация схемы для страницы разработки «Автоматическое резервирование по поступлению»:
    img/work-078-pipeline.png — схема «поступление → отбор → сортировка → резерв → журнал»

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\make-work-078.ps1
#>
Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

function Get-HtmlColor([string]$hex) { return [System.Drawing.ColorTranslator]::FromHtml($hex) }

$bg      = Get-HtmlColor '#eef1f4'
$card    = Get-HtmlColor '#ffffff'
$accent  = Get-HtmlColor '#0284c7'
$text    = Get-HtmlColor '#1f2937'
$muted   = Get-HtmlColor '#5b6472'
$border  = Get-HtmlColor '#d5dbe2'

# ------------------------------------------------------------------------ холст
$w = 1200
$h = 430
$bmp = New-Object System.Drawing.Bitmap($w, $h)
$g   = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$g.Clear($bg)

# мягкое свечение сверху
$glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$glowPath.AddEllipse(320, -420, 900, 700)
$glow = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
$glow.CenterColor    = [System.Drawing.Color]::FromArgb(60, $accent)
$glow.SurroundColors = @([System.Drawing.Color]::FromArgb(0, $accent))
$g.FillPath($glow, $glowPath)

$titleFont  = New-Object System.Drawing.Font('Segoe UI', 25, [System.Drawing.FontStyle]::Bold)
$stepFont   = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)
$bodyFont   = New-Object System.Drawing.Font('Segoe UI', 12.5, [System.Drawing.FontStyle]::Regular)
$numFont    = New-Object System.Drawing.Font('Segoe UI', 18, [System.Drawing.FontStyle]::Bold)
$bottomFont = New-Object System.Drawing.Font('Segoe UI', 14, [System.Drawing.FontStyle]::Regular)

$textBrush   = New-Object System.Drawing.SolidBrush($text)
$mutedBrush  = New-Object System.Drawing.SolidBrush($muted)
$accBrush    = New-Object System.Drawing.SolidBrush($accent)
$whiteBrush  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$cardBrush   = New-Object System.Drawing.SolidBrush($card)
$borderPen   = New-Object System.Drawing.Pen($border, 2)
$arrowPen    = New-Object System.Drawing.Pen($accent, 3)
$arrowPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round

$g.DrawString('Товар пришёл — резерв встал в заказы', $titleFont, $textBrush, 40, 28)

# ---------------------------------------------------------------------- шаги
$steps = @(
  @{ T = 'Поступление';  B = 'Приходный ордер: склад и номенклатура прихода'; C = '#0284c7' },
  @{ T = 'Отбор';        B = 'Тот же склад, статус «К обеспечению», вариант обеспечения'; C = '#0284c7' },
  @{ T = 'Сортировка';   B = 'По проценту оплаты, затем по дате отгрузки'; C = '#16a34a' },
  @{ T = 'Резерв';       B = 'Типовое действие «Резервировать» по строкам заказа'; C = '#0284c7' },
  @{ T = 'Журнал';       B = 'Распределено и осталось, ошибки по заказам'; C = '#16a34a' }
)

$cardW = 200
$cardH = 214
$gap   = 30
$left  = 40
$top   = 100

for ($i = 0; $i -lt $steps.Count; $i++) {
  $x = $left + $i * ($cardW + $gap)
  $rect = New-Object System.Drawing.Rectangle($x, $top, $cardW, $cardH)
  $radius = 18
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddArc($rect.X, $rect.Y, $radius, $radius, 180, 90)
  $path.AddArc($rect.Right - $radius, $rect.Y, $radius, $radius, 270, 90)
  $path.AddArc($rect.Right - $radius, $rect.Bottom - $radius, $radius, $radius, 0, 90)
  $path.AddArc($rect.X, $rect.Bottom - $radius, $radius, $radius, 90, 90)
  $path.CloseFigure()
  $g.FillPath($cardBrush, $path)
  $g.DrawPath($borderPen, $path)

  $stepColor = Get-HtmlColor $steps[$i].C
  $numBrush = New-Object System.Drawing.SolidBrush($stepColor)
  $g.FillEllipse($numBrush, ($x + 18), ($top + 18), 38, 38)
  $g.DrawString([string]($i + 1), $numFont, $whiteBrush, ($x + 28), ($top + 23))

  $g.DrawString($steps[$i].T, $stepFont, $textBrush, ($x + 18), ($top + 70))

  # описание с переносом по словам
  $words = $steps[$i].B -split ' '
  $lines = @()
  $line  = ''
  $maxW  = $cardW - 36
  foreach ($word in $words) {
    $tryLine = if ($line) { "$line $word" } else { $word }
    if (($g.MeasureString($tryLine, $bodyFont).Width -le $maxW) -or (-not $line)) {
      $line = $tryLine
    } else {
      $lines += $line
      $line = $word
    }
  }
  if ($line) { $lines += $line }
  $y = $top + 100
  foreach ($l in $lines) {
    $g.DrawString($l, $bodyFont, $mutedBrush, ($x + 18), $y)
    $y += 21
  }

  if ($i -lt $steps.Count - 1) {
    $ax1 = $x + $cardW + 7
    $ax2 = $x + $cardW + $gap - 7
    $ay  = $top + [int]($cardH / 2)
    $g.DrawLine($arrowPen, $ax1, $ay, ($ax2 - 5), $ay)
    $tri = @(
      (New-Object System.Drawing.Point($ax2, $ay)),
      (New-Object System.Drawing.Point(($ax2 - 10), ($ay - 6))),
      (New-Object System.Drawing.Point(($ax2 - 10), ($ay + 6)))
    )
    $g.FillPolygon($accBrush, $tri)
  }

  $numBrush.Dispose(); $path.Dispose()
}

$g.DrawString('Автоматически при проведении прихода или вручную из формы · конфигурация не меняется', $bottomFont, $mutedBrush, 40, 348)
$g.DrawString('qwerty-it.ru', $bottomFont, $accBrush, 40, 384)

$outPath = Join-Path $imgDir 'work-078-pipeline.png'
$bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)

$titleFont.Dispose(); $stepFont.Dispose(); $bodyFont.Dispose(); $numFont.Dispose(); $bottomFont.Dispose()
$textBrush.Dispose(); $mutedBrush.Dispose(); $accBrush.Dispose(); $whiteBrush.Dispose(); $cardBrush.Dispose()
$borderPen.Dispose(); $arrowPen.Dispose(); $glow.Dispose(); $glowPath.Dispose(); $g.Dispose(); $bmp.Dispose()

$info = Get-Item -LiteralPath $outPath
Write-Output ('{0}  ({1} байт)' -f $info.Name, $info.Length)
