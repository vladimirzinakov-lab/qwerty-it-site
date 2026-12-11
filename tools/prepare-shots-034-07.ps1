<#
  Скриншоты обработки «Загрузка XL Отчет комиссионера» для сайта.

    img/work-034-07-source.png — вкладка «Исходные данные»: настройки и соответствие колонок
    img/work-034-07-load.png   — вкладка «Загрузка»: файл, таблица, статусы строк
    img/work-034-07-final.jpg  — вкладка «Итоговая таблица»: продажи, возвраты, «К переносу»

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-034-07.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-034-07.ps1 -SourceDir "D:\Скрины"
#>
param(
  [string]$SourceDir = 'E:\_Обмен\034-07 Загрузка XL Отчет комиссионера\Скриншоты'
)

Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

$map = @(
  @{ Src = '2026-12-11_20-18-35.png'; Dst = 'work-034-07-source.png'; Width = 888 },
  @{ Src = '2026-12-11_20-20-57.png'; Dst = 'work-034-07-load.png';   Width = 1100 },
  @{ Src = '2026-12-11_20-35-25.png'; Dst = 'work-034-07-final.jpg';  Width = 1200 }
)

$jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
  Where-Object { $_.MimeType -eq 'image/jpeg' }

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

    # 24 бита без альфы: скриншотам она не нужна, а файл получается в 3-4 раза легче.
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
    # Широкая итоговая таблица уходит в JPEG (PNG весит очень много), остальное — в PNG.
    if ($item.Dst -like '*.jpg') {
      $codecParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
      $codecParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
        [System.Drawing.Imaging.Encoder]::Quality, [int64]88)
      $bmp.Save($dst, $jpegCodec, $codecParams)
      $codecParams.Dispose()
    } else {
      $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    $bmp.Dispose()

    $size = [int]((Get-Item -LiteralPath $dst).Length / 1KB)
    Write-Host ("{0} -> {1} ({2}x{3}, {4} KB)" -f $item.Src, $item.Dst, $w, $h, $size)
  } finally {
    $img.Dispose()
  }
}
