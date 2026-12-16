#!/usr/bin/env bash
# Урок 7 · Сервер, `fetch`, `pull`
#
# Что внутри: сервер в соседней папке, `push -u`, `clone`; `git status` до
# и после `fetch`; `fetch` не трогает файлы; `pull` = `fetch` + слияние;
# если свою правку закоммитить, `pull` её не перезапишет, а сольёт.
#
# Запуск:     bash lessons/lesson-07/examples/04-remote.sh
# Песочница:  /tmp/wl-git-examples/07-remote — сносится в начале и остаётся после.
#             Внутри три папки: cafe (автор), server.git (вместо GitHub), student (вы).

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/07-remote
rm -rf "$sandbox" && mkdir -p "$sandbox/cafe" && cd "$sandbox/cafe"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
section() { printf '\n── %s ──────────\n' "$1"; }
# Настройки в каждом репозитории свои: скрипт не зависит от ваших глобальных.
setup() { git config user.name "$1"; git config user.email "$2"; git config pull.rebase false; }

git init -q -b main
setup "Ann" "ann@example.com"
printf 'tea 40\ncoffee 65\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"

# ── Сервер в соседней папке ──────────
#   cafe (автор) ── push ──►  server.git  ── fetch / pull ──►  student (вы)
section "Сервер в соседней папке"
run 'git init -q --bare -b main ../server.git'   # только история, без файлов
run 'git remote add origin ../server.git'         # origin — просто имя адреса
run 'git push -q -u origin main'                  # -u: запомнить пару main ↔ origin/main
run 'cd .. && git clone -q server.git student && cd student'
setup "Bob" "bob@example.com"
run 'git remote -v'                               # → origin …/server.git (fetch) и (push)

# ── `fetch` — узнать, не трогая файлы ──────────
section "fetch"
run "cd ../cafe && sed -i.bak 's/tea 40/tea 45/' menu.txt && rm menu.txt.bak"
run 'git commit -q -am "чай подорожал" && git push -q && cd ../student'
run 'git status'        # → up to date: status сравнивает с записью origin/main, на сервер не ходит
run 'git fetch -q'
run 'git status'        # → behind 'origin/main' by 1 commit: запись обновилась
run 'cat menu.txt'      # → tea 40: файлы fetch не трогает
run 'git diff main origin/main'   # → -tea 40 / +tea 45: что приедет

# ── `pull` = `fetch` + слияние ──────────
section "pull"
run 'git pull -q'
run 'cat menu.txt'      # → tea 45
# Fast-forward: своих коммитов не было, ветка просто передвинулась вперёд.

# ── Свою правку закоммитили — `pull` сливает ──────────
# `pull` не перезаписывает ваши коммиты. Он соединяет две истории: ваш
# коммит остаётся, рядом встаёт серверный, сверху — коммит слияния.
# Если обе правки в одной строке, будет конфликт (урок 8) — тоже без потерь.
section "Свой коммит и pull"
run "cd ../cafe && sed -i.bak 's/tea 45/tea 50/' menu.txt && rm menu.txt.bak"
run 'git commit -q -am "чай снова подорожал" && git push -q && cd ../student'
run 'echo "lemonade 70" >> menu.txt'
run 'git commit -q -am "меню: лимонад"'
run 'git pull -q --no-edit'       # --no-edit: подпись коммита слияния по умолчанию
run 'cat menu.txt'                # → tea 50 с сервера И lemonade 70 ваш
run 'git log --oneline --graph'   # → коммит слияния с двумя родителями
