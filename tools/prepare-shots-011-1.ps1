<#
  Скриншот формы обработки «Автоматическое закрытие заказов клиента» для сайта.

    img/work-011-1-form.png — форма: период, регион, «Заполнить заказы», «Закрыть заказы», список заказов

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-011-1.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-011-1.ps1 -SourceDir "D:\Скрины"
#>
param(
  [string]$SourceDir = 'E:\_Обмен\011-1 Автоматическое закрытие заказов\011-1 Скрины'
)

Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

$map = @(
  @{ Src = '2026-12-11_12-03-40.png'; Dst = 'work-011-1-form.png'; Width = 1030 }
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
    $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()

    $size = [int]((Get-Item -LiteralPath $dst).Length / 1KB)
    Write-Host ("{0} -> {1} ({2}x{3}, {4} KB)" -f $item.Src, $item.Dst, $w, $h, $size)
  } finally {
    $img.Dispose()
  }
}
