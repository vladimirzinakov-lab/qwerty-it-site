<#
  Скриншот формы обработки «Автоматическое резервирование» для сайта.

    img/work-078-form.png — форма: документ приёмки, «Заполнить», «Выполнить резервирование», таблица заказов

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-078.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-078.ps1 -SourceDir "D:\Скрины"
#>
param(
  [string]$SourceDir = 'E:\_Обмен\078 Автоматическое резервироние по поступлению'
)

Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

$map = @(
  @{ Src = 'Скриншот.png'; Dst = 'work-078-form.png'; Width = 1243 }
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
