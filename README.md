# study.gg — сайт команды NoLimit (Órleu Hack 2026)

Сайт: **https://ikami1121.github.io**

Здесь лежит только готовая сборка сайта для GitHub Pages. Исходный код — в репозитории команды
`hackathon-kz/orleu-hack-2026-153-nolimit` (ветка `main`), коммит сборки записан в `.source-commit`.

Как собрано (`.build/build-pages.sh`):

1. Чистая копия кода из коммита `main`, установка по `package-lock.json`, `npm run build`.
2. Серверных функций `/api` на GitHub Pages нет, поэтому в `index.html` вставлен маленький скрипт
   (`.build/api-shim.html`): запросы к `/api` получают те же ответы, что и сервер study.gg без подключённых
   ключей, — `503 STORAGE_NOT_CONFIGURED` (классы, синхронизация, наборы класса) и `503 AI_NOT_CONFIGURED`
   (генератор и отчёт ИИ). Остальной код не меняется.
3. `404.html` и копии `index.html` для адресов `/pitch`, `/student`, `/teacher` и др. — чтобы прямые ссылки
   открывали приложение.
