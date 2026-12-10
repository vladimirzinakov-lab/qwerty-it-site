<#
  Подготовка скриншотов обработки «Коэффициент остатка + прогноз закупок» для сайта.
  Исходники берутся из папки со скринами, результат кладётся в img/ с именами,
  которые использует страница works-stock-forecast.html:

    img/work-053-4-report-real.png — общий вид отчёта Excel
    img/work-053-4-window.png      — окно результата: период, пороги, ИИ-итог
    img/work-053-4-form.png        — форма обработки: ключ API и кнопки запуска
    img/work-053-4-email.png       — письмо закупщику с вложением

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots.ps1 -SourceDir "D:\Скрины"
#>
param(
  [string]$SourceDir = (Join-Path $env:USERPROFILE 'Desktop\Скрины для сайта')
)

Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

# Ширина подбирается под вёрстку: общий вид — wide-скриншот, остальные — по колонке контейнера.
$map = @(
  @{ Src = 'Общий вид.png';      Dst = 'work-053-4-report-real.jpg'; Width = 1800 },
  @{ Src = 'Фрагмент.png';       Dst = 'work-053-4-form.png';        Width = 1240 },
  @{ Src = 'Фрагмент 2.png';     Dst = 'work-053-4-window.png';      Width = 1160 },
  @{ Src = 'письмо в почте.png'; Dst = 'work-053-4-email.jpg';       Width = 1100 }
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
    # Крупные широкие скриншоты отдаём в JPEG (PNG после интерполяции весит ~1 МБ),
    # компактные фрагменты — в PNG, чтобы текст оставался резким.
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
