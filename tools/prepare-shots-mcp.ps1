<#
  Подготовка скриншотов разработки «MCP-сервер для 1С + MAX-бот» для сайта.
  Исходники берутся из папки со скринами, результат кладётся в img/ с именами,
  которые использует страница works-mcp-max-bot.html:

    img/work-mcp-max-chat.jpg      — окно MAX: разбор Excel и список возможностей бота
    img/work-mcp-max-greeting.png  — приветствие бота со списком подсказок
    img/work-mcp-max-reply.png     — приветствие с перечнем задач (вариант ответа)
    img/work-mcp-max-readonly.png  — ответ «работаю в режиме чтения»
    img/work-mcp-max-access.png    — отказ в доступе для постороннего

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-mcp.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\prepare-shots-mcp.ps1 -SourceDir "D:\Скрины"
#>
param(
  [string]$SourceDir = 'E:\_Обмен\MCP Сервер и MAX бот\Скрины для Макс бота'
)

Add-Type -AssemblyName System.Drawing

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }
$imgDir = Join-Path $root 'img'
if (-not (Test-Path -LiteralPath $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }

# Ширина равна исходной: скриншоты мессенджера и так под размер колонки.
$map = @(
  @{ Src = '2026-12-11_11-54-00.png'; Dst = 'work-mcp-max-chat.jpg';     Width = 639 },
  @{ Src = '2026-12-11_11-51-40.png'; Dst = 'work-mcp-max-greeting.png'; Width = 645 },
  @{ Src = '2026-12-11_11-52-33.png'; Dst = 'work-mcp-max-reply.png';    Width = 528 },
  @{ Src = '2026-12-11_11-53-13.png'; Dst = 'work-mcp-max-readonly.png'; Width = 549 },
  @{ Src = '2026-12-11_11-52-59.png'; Dst = 'work-mcp-max-access.png';   Width = 630 }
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
    # Высокое окно переписки отдаём в JPEG (PNG весит ~400 КБ), короткие ответы — в PNG, чтобы текст был резким.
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
