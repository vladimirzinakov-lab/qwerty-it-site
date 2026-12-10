<#
  Генерация макета отчёта для страницы разработки:
    img/work-053-4-report.png — «как выглядит отчёт» на вымышленных данных

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\make-report-mock.ps1
#>
Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

function Get-HtmlColor([string]$hex) { return [System.Drawing.ColorTranslator]::FromHtml($hex) }

$accent  = Get-HtmlColor '#0284c7'
$accent2 = Get-HtmlColor '#16a34a'
$text    = Get-HtmlColor '#1f2937'
$muted   = Get-HtmlColor '#5b6472'
$border  = Get-HtmlColor '#d5dbe2'
$white   = [System.Drawing.Color]::White
$aiBg    = Get-HtmlColor '#eaf3fb'
$rowRed  = Get-HtmlColor '#fdecec'
$rowYel  = Get-HtmlColor '#fff7e6'
$rowGrn  = Get-HtmlColor '#eaf7ef'
$redBr   = New-Object System.Drawing.SolidBrush((Get-HtmlColor '#b91c1c'))
$brownBr = New-Object System.Drawing.SolidBrush((Get-HtmlColor '#b45309'))

$w = 1200
$h = 600
$bmp = New-Object System.Drawing.Bitmap($w, $h)
$g   = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$g.Clear($white)

$titleFont = New-Object System.Drawing.Font('Segoe UI', 21, [System.Drawing.FontStyle]::Bold)
$subFont   = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Regular)
$aiFont    = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Regular)
$headFont  = New-Object System.Drawing.Font('Segoe UI', 11, [System.Drawing.FontStyle]::Bold)
$cellFont  = New-Object System.Drawing.Font('Segoe UI', 11, [System.Drawing.FontStyle]::Regular)
$smallFont = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Regular)

$textBrush  = New-Object System.Drawing.SolidBrush($text)
$mutedBrush = New-Object System.Drawing.SolidBrush($muted)
$accBrush   = New-Object System.Drawing.SolidBrush($accent)
$greenBrush = New-Object System.Drawing.SolidBrush($accent2)
$whiteBrush = New-Object System.Drawing.SolidBrush($white)
$aiBrush    = New-Object System.Drawing.SolidBrush($aiBg)
$borderPen  = New-Object System.Drawing.Pen($border, 1)
$accPen     = New-Object System.Drawing.Pen($accent, 2)

$g.DrawString('Коэффициент остатка + прогноз закупок', $titleFont, $textBrush, 30, 22)
$g.DrawString('Период продаж: 01.07.2026 — 10.12.2026 (6 мес.)  ·  остатки на 10.12.2026  ·  склады: Основной, Склад №2', $subFont, $mutedBrush, 30, 58)

# --- сводка ИИ
$g.FillRectangle($aiBrush, 30, 88, 1140, 72)
$g.DrawRectangle($accPen, 30, 88, 1140, 72)
$g.DrawString('Итог (анализ ИИ)', $aiFont, $accBrush, 42, 96)
$g.DrawString('Срочно заказать 6 позиций: плитка 60×60 заканчивается 04.01, в пути нет. Товар в пути по 14 позициям —', $aiFont, $textBrush, 42, 118)
$g.DrawString('заказ не нужен, партии избыточны. Затоваривание по 9 позициям мозаики: остатка больше года продаж.', $aiFont, $textBrush, 42, 136)

# --- таблица
$cols = @(
  @{ T = 'Артикул';      W = 90 },
  @{ T = 'Наименование'; W = 400 },
  @{ T = 'Остаток';      W = 70 },
  @{ T = 'В пути';       W = 70 },
  @{ T = 'Средние';      W = 84 },
  @{ T = 'Коэф.';        W = 70 },
  @{ T = 'Хватит до';    W = 96 },
  @{ T = 'К заказу';     W = 84 },
  @{ T = 'Оценка ИИ';    W = 176 }
)

$rows = @(
  @{ C = @('АРТ-014','Плитка настенная «Белая», 60×60, 1 сорт','0','0','12,5','0,0','04.01.2027','34','Дефицит'); K = 'red' },
  @{ C = @('АРТ-019','Клей для плитки «Максимум», 25 кг','15','0','9,0','1,7','11.01.2027','5','Дефицит'); K = 'red' },
  @{ C = @('АРТ-021','Керамогранит «Серый», 60×60, полированный','8','40','1,3','6,0','12.02.2027','0','На грани'); K = 'yel' },
  @{ C = @('АРТ-030','Гидроизоляция обмазочная, 20 кг','4','0','0,8','5,0','15.01.2027','0','На грани'); K = 'yel' },
  @{ C = @('АРТ-003','Плинтус керамический «Дуб», 8×60','240','0','20,0','12,0','22.12.2026','0','Норма'); K = 'grn' },
  @{ C = @('АРТ-011','Затирка «Серая», 2 кг','60','20','5,0','16,0','05.02.2027','0','Норма'); K = 'grn' },
  @{ C = @('АРТ-007','Мозаика «Морская», 30×30','120','0','4,0','30,0','27.01.2027','0','Затоваривание'); K = 'yel' }
)

$tableTop = 174
$headH    = 34
$rowH     = 34
$left     = 30
$totalW   = 0
foreach ($c in $cols) { $totalW += $c.W }

$g.FillRectangle($accBrush, $left, $tableTop, $totalW, $headH)
$x = $left
foreach ($c in $cols) {
  $g.DrawString($c.T, $headFont, $whiteBrush, ($x + 6), ($tableTop + 9))
  $x += $c.W
}

$y = $tableTop + $headH
foreach ($r in $rows) {
  $bg = switch ($r.K) { 'red' { $rowRed } 'yel' { $rowYel } 'grn' { $rowGrn } default { $white } }
  $bgBrush = New-Object System.Drawing.SolidBrush($bg)
  $g.FillRectangle($bgBrush, $left, $y, $totalW, $rowH)
  $x = $left
  for ($i = 0; $i -lt $cols.Count; $i++) {
    $val = $r.C[$i]
    $brush = $textBrush
    if ($i -eq 8) {
      $brush = switch ($val) {
        'Дефицит'       { $redBr }
        'На грани'      { $brownBr }
        'Норма'         { $greenBrush }
        default         { $mutedBrush }
      }
    }
    $g.DrawString($val, $cellFont, $brush, ($x + 6), ($y + 9))
    $x += $cols[$i].W
  }
  $g.DrawLine($borderPen, $left, ($y + $rowH), ($left + $totalW), ($y + $rowH))
  $bgBrush.Dispose()
  $y += $rowH
}

$x = $left
for ($i = 0; $i -le $cols.Count; $i++) {
  $g.DrawLine($borderPen, $x, $tableTop, $x, $y)
  if ($i -lt $cols.Count) { $x += $cols[$i].W }
}
$g.DrawLine($borderPen, $left, $tableTop, ($left + $totalW), $tableTop)
$g.DrawRectangle($borderPen, $left, $tableTop, $totalW, ($y - $tableTop))

$g.DrawString('К заказу по отобранным позициям: 543 шт.  ·  строк в отчёте: 248 из 1 724  ·  ИИ: 5 пакетов, 248 оценок', $subFont, $textBrush, 30, ($y + 14))
$g.DrawString('Пример на вымышленных данных — реальные артикулы и цены не показываются', $smallFont, $mutedBrush, 30, ($y + 40))
$g.DrawString('qwerty-it.ru', $smallFont, $accBrush, 1096, ($y + 40))

$outPath = Join-Path $imgDir 'work-053-4-report.png'
$bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)

$titleFont.Dispose(); $subFont.Dispose(); $aiFont.Dispose(); $headFont.Dispose(); $cellFont.Dispose(); $smallFont.Dispose()
$textBrush.Dispose(); $mutedBrush.Dispose(); $accBrush.Dispose(); $whiteBrush.Dispose(); $aiBrush.Dispose()
$greenBrush.Dispose(); $redBr.Dispose(); $brownBr.Dispose()
$borderPen.Dispose(); $accPen.Dispose(); $g.Dispose(); $bmp.Dispose()

$info = Get-Item -LiteralPath $outPath
Write-Output ('{0}  ({1} байт)' -f $info.Name, $info.Length)

