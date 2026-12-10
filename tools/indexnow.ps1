<#
  Отправка URL сайта в IndexNow — протокол, который поддерживают Яндекс, Bing, Seznam, Naver.
  Один POST уведомляет все эти поисковики; ссылки в robots.txt и sitemap.xml при этом не меняются.

  Подготовка (уже сделано в проекте):
    <key>.txt в корне сайта с содержимым ключа — поисковик проверяет, что домен наш;
    tools/indexnow.json — host, key, keyLocation, endpoint.

  Запуск (из корня проекта):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools\indexnow.ps1
    powershell ... -File tools\indexnow.ps1 -DryRun                  # показать URL без отправки
    powershell ... -File tools\indexnow.ps1 -FromGit                 # только .html из последнего коммита
    powershell ... -File tools\indexnow.ps1 -FromGit -GitRange 'HEAD~3 HEAD'   # .html из последних трёх коммитов
    powershell ... -File tools\indexnow.ps1 -Urls https://qwerty-it.ru/works.html
    powershell ... -File tools\indexnow.ps1 -Endpoint https://yandex.com/indexnow

  Ответы сервиса: 200/202 — принято, 400 — неверный запрос, 403 — ключ не найден,
  422 — URL не принадлежит хосту, 429 — слишком часто. Скрипт завершает работу с кодом 1 при ошибке.
#>
param(
  [string[]]$Urls,
  [switch]$FromGit,
  [string]$GitRange = 'HEAD~1 HEAD',
  [switch]$DryRun,
  [switch]$Force,
  [string]$Endpoint
)

$ErrorActionPreference = 'Stop'

function Stop-WithError([string]$Message) {
  Write-Host "Ошибка: $Message"
  exit 1
}

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$root = if ((Split-Path -Leaf $scriptDir) -eq 'tools') { Split-Path -Parent $scriptDir } else { $scriptDir }

$configPath = Join-Path $scriptDir 'indexnow.json'
if (-not (Test-Path -LiteralPath $configPath)) { Stop-WithError "нет конфигурации: $configPath" }
$cfg = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($Endpoint) { $cfg.endpoint = $Endpoint }

$siteUrl = "https://$($cfg.host)"

# --- какие URL отправляем
if (-not $Urls -or $Urls.Count -eq 0) {
  if ($FromGit) {
    $rangeArgs = $GitRange -split '\s+'
    $changed = @()
    try {
      $changed = & git -C $root diff --name-only @rangeArgs 2>$null
    } catch {
      Stop-WithError "git не смог разобрать диапазон '$GitRange': $($_.Exception.Message)"
    }
    if ($LASTEXITCODE -ne 0) { Stop-WithError "неверный диапазон коммитов: $GitRange" }
    $Urls = @($changed | Where-Object { $_ -like '*.html' } | ForEach-Object {
      $path = $_.TrimStart('./')
      if ($path -eq 'index.html') { "$siteUrl/" } else { "$siteUrl/$path" }
    })
    if (-not $Urls -or $Urls.Count -eq 0) { Stop-WithError 'в последнем коммите нет изменённых .html' }
  } else {
    $sitemapPath = Join-Path $root 'sitemap.xml'
    if (-not (Test-Path -LiteralPath $sitemapPath)) { Stop-WithError "нет sitemap: $sitemapPath" }
    $sitemap = [xml](Get-Content -LiteralPath $sitemapPath -Raw -Encoding UTF8)
    $Urls = @($sitemap.urlset.url | ForEach-Object { $_.loc })
  }
}

$Urls = @($Urls | Where-Object { $_ } | Select-Object -Unique)
if ($Urls.Count -gt 10000) { Stop-WithError "IndexNow принимает не более 10 000 URL за запрос (передано $($Urls.Count))" }

$foreign = @($Urls | Where-Object { $_ -notlike "$siteUrl/*" })
if ($foreign.Count -gt 0) { Stop-WithError "URL вне домена $($cfg.host): $($foreign -join ', ')" }

Write-Host "IndexNow: $($Urls.Count) URL для домена $($cfg.host), endpoint $($cfg.endpoint)"
$Urls | Select-Object -First 10 | ForEach-Object { Write-Host "  $_" }
if ($Urls.Count -gt 10) { Write-Host "  ... и ещё $($Urls.Count - 10)" }

if ($DryRun) {
  Write-Host 'DryRun: отправка не выполнялась.'
  exit 0
}

# --- проверяем, что файл ключа уже опубликован
try {
  $probe = Invoke-WebRequest -Uri $cfg.keyLocation -UseBasicParsing -TimeoutSec 30
  $keyBody = ($probe.Content).Trim()
} catch {
  Stop-WithError "ключевой файл недоступен: $($cfg.keyLocation). Сначала опубликуйте сайт (git push), затем повторите."
}
if ($keyBody -ne $cfg.key) {
  $msg = "содержимое $($cfg.keyLocation) не совпадает с ключом из indexnow.json"
  if (-not $Force) { Stop-WithError $msg } else { Write-Warning $msg }
}

# --- отправка
$payload = @{
  host        = $cfg.host
  key         = $cfg.key
  keyLocation = $cfg.keyLocation
  urlList     = @($Urls)
} | ConvertTo-Json -Depth 4

$body = [Text.Encoding]::UTF8.GetBytes($payload)
$status = 0

try {
  $response = Invoke-WebRequest -Uri $cfg.endpoint -Method Post -ContentType 'application/json; charset=utf-8' `
    -Body $body -UseBasicParsing -TimeoutSec 60
  $status = [int]$response.StatusCode
} catch {
  $response = $_.Exception.Response
  if ($response) {
    $status = [int]$response.StatusCode
    $reader = New-Object IO.StreamReader($response.GetResponseStream())
    $text = $reader.ReadToEnd()
    $reader.Close()
    Write-Warning "HTTP $status $($response.StatusDescription) — $text"
  } else {
    throw $_.Exception.Message
  }
}

switch ($status) {
  200 { Write-Host 'Готово: 200 OK — IndexNow принял URL и передал поисковикам.'; exit 0 }
  202 { Write-Host 'Готово: 202 Accepted — URL приняты, проверка ключа ещё идёт.'; exit 0 }
  400 { Write-Host 'Ошибка: 400 — неверный формат запроса.'; exit 1 }
  403 { Write-Host 'Ошибка: 403 — поисковик не нашёл ключ по keyLocation.'; exit 1 }
  422 { Write-Host 'Ошибка: 422 — URL не принадлежат указанному хосту или ключ не совпал.'; exit 1 }
  429 { Write-Host 'Ошибка: 429 — слишком много запросов, повторите позже.'; exit 1 }
  default { Write-Host "Ответ: HTTP $status"; exit 0 }
}
