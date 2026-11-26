#!/usr/bin/env bash
# Собирает study.gg из коммита команды для GitHub Pages.
# usage: build-pages.sh <путь к клону репозитория команды> <коммит> <папка вывода>
set -euo pipefail

REPO="$1"
COMMIT="$2"
OUT="$3"
TOOLS="$(cd "$(dirname "$0")" && pwd)"

[ -e "$OUT" ] && { echo "Папка вывода уже есть: $OUT" >&2; exit 1; }
mkdir -p "$OUT/src" "$OUT/site"

# 1. Чистая копия кода ровно из этого коммита (без локальных файлов, .env и node_modules).
git -C "$REPO" archive "$COMMIT" | tar -x -C "$OUT/src"

# 2. Ответы /api как у сервера без ключей — вставляем перед скриптом приложения (ровно одно место).
python3 -I - "$OUT/src/index.html" "$TOOLS/api-shim.html" <<'PY'
import sys
page, shim = sys.argv[1], open(sys.argv[2], encoding='utf-8').read()
html = open(page, encoding='utf-8').read()
marker = '    <script type="module" src="/src/main.tsx"></script>'
assert html.count(marker) == 1, 'не нашёл скрипт приложения в index.html'
open(page, 'w', encoding='utf-8').write(html.replace(marker, shim + marker))
PY

# 3. Установка ровно по package-lock.json и сборка (в сборку входит замер веса с бюджетом 200 КБ).
cd "$OUT/src"
npm ci --no-audit --no-fund
npm run build

# 4. Сайт для GitHub Pages.
cp -R dist/. "$OUT/site/"
cd "$OUT/site"
touch .nojekyll                       # отдавать файлы как есть, без Jekyll
cp index.html 404.html                # любой другой адрес (/student/pack/…, /teacher/class/…) открывает приложение
# Статичные адреса приложения отдаём с кодом 200 и без перенаправлений: /pitch сравнивается точно.
for route in pitch student student/me student/class teacher teacher/demo teacher/generate; do
  mkdir -p "$(dirname "$route")"
  cp index.html "$route.html"
done
echo "$COMMIT" > .source-commit
