<#
  Скриншоты обработки «Отслеживание наличия товара у поставщиков» для сайта.

    img/work-58-form.jpg   — форма: кнопки «Заполнить», «Отправить почту», «Выполнить все операции» и таблица
    img/work-58-letter.jpg — письмо в почте: тема, «Требуется» и поставщики с наличием и ценой

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-58.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-58.ps1 -SourceDir "D:\Скрины"
#>
param(
  [string]$SourceDir = 'E:\_Обмен\58 Проект Ловушка\Скрин'
)

Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

$map = @(
  @{ Src = '2026-12-11_21-01-19.png';           Dst = 'work-58-form.jpg';   Width = 1200 },
  # письмо лежит не в папке скриншотов формы, поэтому путь полный
  @{ Src = 'E:\_Обмен\как выглядит письмо.png'; Dst = 'work-58-letter.jpg'; Width = 850 }
)

$jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
  Where-Object { $_.MimeType -eq 'image/jpeg' }

foreach ($item in $map) {
  # Src бывает относительным (к SourceDir) или полным путём — так письмо можно брать из любой папки
  $src = if ([System.IO.Path]::IsPathRooted($item.Src)) { $item.Src } else { Join-Path $SourceDir $item.Src }
  if (-not (Test-Path -LiteralPath $src)) {
    Write-Warning "нет файла: $src"
    continue
  }

  $dst = Join-Path $imgDir $item.Dst
  $img = [System.Drawing.Image]::FromFile($src)
  try {
    $w = [Math]::Min($item.Width, $img.Width)
    $h = [int][Math]::Round($img.Height * $w / $img.Width)

    # 24 бита без альфы: скриншоту она не нужна, а файл получается в 3-4 раза легче.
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
