# qwerty-it.ru — сайт «Владимир — 1С-программист»

Статический сайт-визитка: чистый HTML + CSS + минимум JS. Без сборки, без зависимостей, без npm.

- Сайт: https://qwerty-it.ru
- Репозиторий: https://github.com/vladimirzinakov-lab/qwerty-it-site

## Структура

```
index.html        главная: AI-агент для 1С, услуги, «почему я», шаги, FAQ, отзывы, контакты
ai-agents.html    «Школа AI-агентов для 1С»: навыки агента, пример работы, обучение, конфигурации
works.html        «Мои разработки»: принципы, карточки разработок, кому полезно, контакты
works-stock-forecast.html  разработка «Коэффициент остатка + прогноз закупок»: как работает, отчёт,
                  цифры прогона, ограничения, скачивание примера и инструкции
works-doc-workplace.html   разработка «Рабочее место: Обработка документов»: вкладки, действия,
                  передача товаров между организациями, печать комплектом, ограничения
works-mcp-max-bot.html     разработка «MCP-сервер для 1С и MAX-бот»: протокол и публикация,
                  94 инструмента, безопасность доступа, бот в MAX, скриншоты переписки
works-auto-close-orders.html  разработка «Автоматическое закрытие заказов клиента»: окно дат,
                  проверка документов-оснований, правила отсечек, лог и два режима запуска
works-auto-place-orders.html  разработка «Автоматическое размещение заказов клиента»: отбор
                  заказов «к обеспечению», расчёт вариантов обеспечения, запись с проведением
works-auto-reserve.html       разработка «Автоматическое резервирование по поступлению»: отбор по
                  приходному ордеру, приоритеты, типовое действие «Резервировать», журнал
works-debt-report.html        разработка «Задолженность клиентов с рассылкой»: отчёт из регистров
                  расчётов, просрочка и график погашения, персональные письма менеджерам
works-xl-commissioner-report.html  разработка «Загрузка XL Отчет комиссионера»: чтение Excel,
                  сопоставление с заказами и реализациями, наборы, возвраты, документ комиссионера
works-stock-trap.html         разработка «Ловушка: наличие товара у поставщиков»: строки планов
                  закупок, прайсы поставщиков, требуемое количество, письма по триггерам
team.html         «Команда под проект» (пирамида ролей, индексируется)
404.html          страница «не найдено» (абсолютные пути, работает на любом URL)
css/style.css     общие стили для всех страниц
js/main.js        год в подвале, мобильное меню, появление блоков при скролле
img/              аватары ролей (512x512), og-image.jpg (1200x630), favicon.png (192x192),
                  chatbot-max.png / chatbot-max-case.png — скриншоты работы AI-агента в MAX,
                  work-053-4-pipeline.png / work-053-4-report.png — иллюстрации страницы разработки,
                  work-053-4-report-real.jpg / work-053-4-window.png / work-053-4-form.png / work-053-4-email.jpg —
                  скриншоты реального запуска обработки 053-4,
                  work-083-main.png / work-083-rows.png / work-083-actions.png / work-083-print.png /
                  work-083-settings.png / work-083-statuses.png — скриншоты обработки 083
                  «Рабочее место: Обработка документов»,
                  work-mcp-max-chat.jpg / work-mcp-max-greeting.png / work-mcp-max-reply.png /
                  work-mcp-max-readonly.png / work-mcp-max-access.png — переписка с ботом в MAX,
                  work-011-1-form.png / work-011-1-pipeline.png — форма и схема работы обработки 011-1,
                  work-012-form.png / work-012-pipeline.png — форма и схема работы обработки 012,
                  work-078-form.png / work-078-pipeline.png — форма и схема работы обработки 078,
                  work-053-01-report.png / work-053-01-pipeline.png — отчёт и схема работы обработки 053-01,
                  work-034-07-source.png / work-034-07-load.png / work-034-07-final.jpg /
                  work-034-07-pipeline.png — вкладки и схема работы обработки 034-07,
                  work-58-form.jpg / work-58-letter.jpg / work-58-pipeline.png — форма, письмо
                  и схема работы обработки 58 «Ловушка»
files/            файлы для скачивания: stock-forecast-example.xlsx (обезличенный пример отчёта),
                  stock-forecast-guide.xlsx (инструкция, 10 листов)
tools/make-images.ps1  генератор og-image.jpg и favicon.png
tools/make-work-images.ps1  схема работы обработки 053-4 (img/work-053-4-pipeline.png)
tools/make-report-mock.ps1  макет отчёта на вымышленных данных (img/work-053-4-report.png)
tools/prepare-shots.ps1 подготовка скриншотов обработки 053-4 из папки со скринами в img/
tools/prepare-shots-083.ps1 подготовка скриншотов обработки 083 («Рабочее место: Обработка документов»)
                  из папки со скринами в img/
tools/prepare-shots-mcp.ps1 подготовка скриншотов бота в MAX («MCP-сервер для 1С и MAX-бот»)
                  из папки со скринами в img/
tools/prepare-shots-011-1.ps1  скриншот формы обработки 011-1 («Автоматическое закрытие заказов клиента»)
tools/make-work-011-1.ps1      схема работы обработки 011-1 (img/work-011-1-pipeline.png)
tools/prepare-shots-012.ps1    скриншот формы обработки 012 («Автоматическое размещение заказов клиента»)
tools/make-work-012.ps1        схема работы обработки 012 (img/work-012-pipeline.png)
tools/prepare-shots-078.ps1    скриншот формы обработки 078 («Автоматическое резервирование»)
tools/make-work-078.ps1        схема работы обработки 078 (img/work-078-pipeline.png)
tools/prepare-shots-053-01.ps1 скриншот отчёта обработки 053-01 («Задолженность клиентов»)
tools/make-work-053-01.ps1     схема работы обработки 053-01 (img/work-053-01-pipeline.png)
tools/prepare-shots-034-07.ps1 скриншоты вкладок обработки 034-07 («Загрузка XL Отчет комиссионера»)
tools/make-work-034-07.ps1     схема работы обработки 034-07 (img/work-034-07-pipeline.png)
tools/prepare-shots-58.ps1     скриншот формы обработки 58 «Ловушка»
tools/make-work-58.ps1         схема работы обработки 58 (img/work-58-pipeline.png)
tools/indexnow.ps1    отправка URL в IndexNow (Яндекс, Bing, Seznam, Naver)
tools/indexnow.json   host, ключ IndexNow, keyLocation, endpoint
tools/make-avatars.ps1 нарезка квадратных аватаров ролей из исходных фото
tools/check.ps1        проверка ссылок, классов и служебных файлов
tools/serve.js         локальный статический сервер без зависимостей
<key>.txt          файл подтверждения IndexNow: содержит ключ, лежит в корне сайта
robots.txt        индексация + директива Sitemap
sitemap.xml       карта сайта (главная, ai-agents.html, works.html, works-stock-forecast.html,
                  works-doc-workplace.html, works-mcp-max-bot.html, works-auto-close-orders.html,
                  works-auto-place-orders.html, works-auto-reserve.html, works-debt-report.html,
                  works-xl-commissioner-report.html, works-stock-trap.html, team.html)
CNAME             домен для GitHub Pages
.nojekyll         отключает Jekyll: страницы отдаются как есть, без дублей URL без .html
```

## Локальный просмотр

Достаточно открыть `index.html` в браузере. Для просмотра «как на сервере» (с корректным 404):

```powershell
node tools\serve.js 8123     # → http://localhost:8123
# или
python -m http.server 8000   # → http://localhost:8000
```

## Проверка перед публикацией

```powershell
powershell -NoProfile -Command "Get-Content -LiteralPath tools\check.ps1 -Raw -Encoding UTF8 | Invoke-Expression"
```

Скрипт проверяет: незаполненные маркеры, остатки `example.com`, битые локальные ссылки и картинки, якоря (включая `page.html#id`), классы без стилей в CSS, баланс скобок в CSS и парных тегов в HTML, наличие обязательных файлов, директивы `robots.txt`/`sitemap.xml`/`CNAME`. Отчёт дублируется в `%TEMP%\qwerty-check.log`.

## Публикация на GitHub Pages

1. `git push -u origin main`
2. В репозитории: **Settings → Pages → Source: Deploy from a branch → main / (root)**.
3. Файл `CNAME` уже содержит `qwerty-it.ru` — домен подхватится автоматически.
4. У регистратора DNS: `A`-записи на IP GitHub Pages (`185.199.108.153`, `.109.153`, `.110.153`, `.111.153`) и `CNAME` для `www` → `vladimirzinakov-lab.github.io`.
5. **Enforce HTTPS** уже включён: `http://qwerty-it.ru` редиректит на `https://` (проверено).

## Индексация и IndexNow

Что настроено на сайте: `robots.txt` разрешает обход и указывает `sitemap.xml`; на каждой странице
`<meta name="robots" content="index, follow">` и абсолютный `canonical`; `404.html` закрыт
`noindex`; `http://` и `www` редиректят на `https://qwerty-it.ru`; URL без `.html`, которые отдаёт
GitHub Pages, склеиваются `canonical`-ссылкой.

Чтобы Яндекс и Bing быстрее узнавали об изменениях, после публикации отправьте URL в IndexNow —
один запрос уходит сразу в Яндекс, Bing, Seznam и Naver:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\indexnow.ps1 -DryRun   # список URL без отправки
powershell -NoProfile -ExecutionPolicy Bypass -File tools\indexnow.ps1            # все URL из sitemap.xml
powershell -NoProfile -ExecutionPolicy Bypass -File tools\indexnow.ps1 -FromGit   # только .html из последнего коммита
powershell -NoProfile -ExecutionPolicy Bypass -File tools\indexnow.ps1 -FromGit -GitRange 'HEAD~3 HEAD'   # .html из трёх последних коммитов
```

Ключ и его адрес — в `tools/indexnow.json`; одноимённый файл `<key>.txt` в корне сайта содержит
этот ключ (поисковик проверяет его перед приёмом). Скрипт сам проверяет доступность ключа и
завершается с кодом 1, если файл ещё не опубликован. Ответы: `200`/`202` — принято, `403` — ключ
не найден, `422` — URL не принадлежат домену, `429` — слишком часто.

Переобход отдельных страниц по-прежнему можно запросить вручную: Яндекс.Вебмастер →
«Переобход страниц», Google Search Console → «Проверка URL → Запросить индексирование».

## Перегенерация картинок

```powershell
powershell -ExecutionPolicy Bypass -File tools\make-images.ps1
```

Если политика выполнения блокирует `.ps1`:

```powershell
powershell -NoProfile -Command "Get-Content -LiteralPath tools\make-images.ps1 -Raw -Encoding UTF8 | Invoke-Expression"
```

## Что уже учтено

- Домен `qwerty-it.ru` во всех мета-тегах, canonical, JSON-LD, `sitemap.xml`, `robots.txt`.
- Open Graph / Twitter Card с реальным `img/og-image.jpg` 1200×630 — корректное превью в Telegram, WhatsApp, VK.
- Локальные фото (`img/*.jpg`) вместо внешнего хотлинка Unsplash; `width`/`height` + `loading="lazy"` + `decoding="async"`.
- Общий `css/style.css` для всех страниц — стили больше не дублируются.
- Доступность: `aria-label` у навигации, `aria-controls`/`aria-expanded` у бургера, `aria-current="page"` у активного пункта, `aria-hidden` у декоративных emoji, закрытие меню по Esc.
- SEO: заголовки ≤65 символов и описания ≤160 символов; хлебные крошки (видимые + `BreadcrumbList`) на всех страницах, кроме главной и 404; блок «Другие разработки» перелинковывает страницы между собой; `max-image-preview:large, max-snippet:-1` в `meta robots`; `image` и `inLanguage` в JSON-LD обработок.
- Одна и та же навигация на всех страницах; `team.html` открыт для индексации (`index, follow`, canonical, включён в `sitemap.xml`, не закрыт в `robots.txt`).
- Кейсы на главной убраны: разработки живут в разделе `works.html` («Мои разработки») и на отдельных страницах.
- HTTPS принудительный, все страницы и ассеты отдаются по `https://`.
- Единый `<body class="page-home|page-team">` — разница вёрстки страниц решается модификатором, а не копией CSS.

## Что осталось сделать по контенту

- **Отзывы** на главной — демонстрационные (в коде помечен `TODO`). Заменить на реальные, с согласия клиентов.
- **Фото ролей** — все шесть ролей закрыты фото; при появлении реальных людей заменить файлы в `img/` (см. раздел «Фото ролей»).
- Домен, телефон и почта указаны реальные — при смене контактов обновить `index.html` (JSON-LD, блок контактов) и `sitemap.xml`.

## Фото ролей

Все шесть ролей закрыты фотографиями — квадратные кропы 512×512 в `img/`:

| Роль | Файл | Исходник |
|---|---|---|
| Руководитель проекта | `img/pm.jpg` | `Руководитель проекта.jpg` |
| Тимлид | `img/teamlead.jpg` | готовый портрет |
| 1С-программист | `img/programmer.jpg` | `f2.jpg` |
| Консультант / бизнес-аналитик | `img/analyst.jpg` | `f4.jpg` |
| First Line Support | `img/support.jpg` | готовый портрет |
| Тестировщик | `img/qa.jpg` | `f6.jpg` |

Не использованы: `f1.jpg`, `f5.jpg`, `f7.jpg` (резерв) и `f3.jpg` — 361×209, слишком мелкое для аватара.

### Пересобрать или заменить фото

```powershell
# исходники по умолчанию: E:\_ОБМЕН\Фото для сайта
powershell -NoProfile -Command "Get-Content -LiteralPath tools\make-avatars.ps1 -Raw -Encoding UTF8 | Invoke-Expression"

# другой каталог с исходниками
powershell -NoProfile -Command "$sourceDir='D:\фото'; Get-Content -LiteralPath tools\make-avatars.ps1 -Raw -Encoding UTF8 | Invoke-Expression"
```

В таблице `$jobs` внутри скрипта для каждого фото заданы `FaceX`/`FaceY` (центр лица в исходнике) и `Box` (сторона квадрата) — так кадр встаёт по лицу. Чтобы поменять раскладку ролей, достаточно поправить пары «исходник → файл» в этой таблице.

Если фото уже квадратное, можно просто положить файл 512×512 (минимум 400×400) в `img/` и поменять `src` в `team.html` (аватар 180×180) и в блоке «Команда под проект» на главной (аватар 100×100):

```html
<img class="role-avatar avatar-photo" src="img/programmer.jpg" width="180" height="180"
     alt="1С-программист" loading="lazy" decoding="async">
```

После замены запустите `tools/check.ps1` — она поймает опечатки в путях.

### Кэш изображений

В разметке у аватаров стоит версия в URL: `img/pm.jpg?v=2`. GitHub Pages отдаёт картинки с `Cache-Control: max-age=600`, поэтому при замене файла **увеличивайте номер версии** во всех `src` (например, `?v=3`) — иначе браузеры до 10 минут показывают старое фото. Страницу после деплоя тоже лучше открыть заново (Ctrl+F5).
