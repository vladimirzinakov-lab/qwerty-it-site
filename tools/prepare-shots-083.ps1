<#
  Подготовка скриншотов обработки «Рабочее место: Обработка документов» (083) для сайта.
  Исходники берутся из папки со скринами, результат кладётся в img/ с именами,
  которые использует страница works-doc-workplace.html:

    img/work-083-main.png     — главная вкладка: отборы и дерево заказов
    img/work-083-rows.png     — раскрытые строки номенклатуры
    img/work-083-actions.png  — меню «Действия»
    img/work-083-print.png    — меню «Печать»
    img/work-083-settings.png — вкладка «Настройки» с комплектами документов
    img/work-083-statuses.png — индикаторы, когда документов не хватает

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-083.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-083.ps1 -SourceDir "D:\Скрины"
#>
param(
  [string]$SourceDir = 'E:\_Обмен\Скрины для РМ Продажи'
)

Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

# Ширина равна исходной: скриншоты 1С и так под размер колонки контейнера (1100–1200 px).
$map = @(
  @{ Src = '2026-12-11_10-06-15.png'; Dst = 'work-083-main.png';     Width = 1198 },
  @{ Src = '2026-12-11_10-08-47.png'; Dst = 'work-083-rows.png';     Width = 1178 },
  @{ Src = '2026-12-11_10-07-37.png'; Dst = 'work-083-actions.png';  Width = 887 },
  @{ Src = '2026-12-11_10-07-58.png'; Dst = 'work-083-print.png';    Width = 1117 },
  @{ Src = '2026-12-11_10-07-12.png'; Dst = 'work-083-settings.png'; Width = 833 },
  @{ Src = '2026-12-11_10-10-11.png'; Dst = 'work-083-statuses.png'; Width = 1003 }
)

foreach ($item in $map) {
  $src = Join-Path $SourceDir $item.Src
  if (-not (Test-Path -LiteralPath $src)) {
    Write-Warning "нет файла: $src"
    continue
  }

  $dst = Join-Path $imgDir $item.Dst
  $img = [System.Drawing.Image]::FromFile($src)
  try {
    $w = [Math]::Min($item.Width, $img.Width)
    $h = [int][Math]::Round($img.Height * $w / $img.Width)

    # 24 бита без альфы: скриншотам она не нужна, а PNG получается в 3-4 раза легче.
    $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    try {
      $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
      $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
      $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
      $g.DrawImage($img, 0, 0, $w, $h)
    } finally {
      $g.Dispose()
    }
    $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()

    $size = [int]((Get-Item -LiteralPath $dst).Length / 1KB)
    Write-Host ("{0} -> {1} ({2}x{3}, {4} KB)" -f $item.Src, $item.Dst, $w, $h, $size)
  } finally {
    $img.Dispose()
  }
}
