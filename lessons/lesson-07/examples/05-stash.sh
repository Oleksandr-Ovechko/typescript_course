#!/usr/bin/env bash
# Урок 7 · `pull` поверх своих правок, `stash`
#
# Что внутри: `pull` отказался из-за незакоммиченной правки; `stash push`,
# `list`, `pull`, `stash pop`; несколько отложенных правок и `apply` по номеру;
# отложить один файл; `drop` печатает SHA, по нему правку можно вернуть.
#
# Запуск:     bash lessons/lesson-07/examples/05-stash.sh
# Песочница:  /tmp/wl-git-examples/07-stash — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/07-stash
rm -rf "$sandbox" && mkdir -p "$sandbox/cafe" && cd "$sandbox/cafe"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
refuse() { printf '\n$ %s\n' "$1"; if eval "$1"; then echo "!! ожидали отказ"; exit 1; fi; }
section() { printf '\n── %s ──────────\n' "$1"; }
setup() { git config user.name "$1"; git config user.email "$2"; git config pull.rebase false; }

# Автор, сервер и вы — как в 04-remote.sh, но без вывода.
git init -q -b main
setup "Ann" "ann@example.com"
printf 'tea 45\ncoffee 65\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"
git init -q --bare -b main ../server.git
git remote add origin ../server.git
git push -q -u origin main
cd .. && git clone -q server.git student && cd student
setup "Bob" "bob@example.com"

# ── `pull` отказался ──────────
# Автор поменял первую строку, вы дописали последнюю. Git смотрит
# на файл целиком: `pull` его перепишет, а в нём незакоммиченная правка.
section "pull отказался"
run "cd ../cafe && sed -i.bak 's/tea 45/tea 50/' menu.txt && rm menu.txt.bak"
run 'git commit -q -am "чай снова подорожал" && git push -q && cd ../student'
run 'echo "lemonade 70" >> menu.txt'
refuse 'git pull -q'    # → error: Your local changes … would be overwritten by merge … Aborting
run 'cat menu.txt'      # → tea 45 … lemonade 70: файл не тронут, правка цела
# Слова «конфликт» в сообщении нет: git отказался и ничего не сделал.

# ── `stash` — убрать правку в сторону и вернуть ──────────
section "stash push, pull, stash pop"
run 'git stash push -m "лимонад"'
run 'git stash list'          # → stash@{0}: On main: лимонад
run 'git status --short'      # → (пусто): мешать нечему
run 'git pull -q'
run 'git stash pop'           # → вернуть последнее и убрать из списка
run 'cat menu.txt'            # → tea 50 автора и ваш lemonade 70
# Если бы правки были в одном месте, `pop` дал бы конфликт, а запись
# осталась бы в списке — ничего не потеряется. Конфликты — урок 8.

# ── Несколько отложенных правок ──────────
# Список работает как массив: `push` кладёт наверх, `pop` снимает верхнюю.
# Номер 0 — последняя. `apply` возвращает правку, но оставляет её в списке.
section "Несколько отложенных"
run 'git stash push -q -m "лимонад"'
run 'echo "mulled wine 95" >> menu.txt'
run 'git stash push -q -m "глинтвейн"'
run 'git stash list'          # → stash@{0}: глинтвейн, stash@{1}: лимонад
run 'git stash apply -q 1'    # то же, что 'stash@{1}': вернуть лимонад
run 'git diff'                # → +lemonade 70
run 'git stash list'          # → обе записи на месте
run 'git restore menu.txt'

# ── Отложить один файл ──────────
# После `--` перечисляют файлы: остальные правки остаются в папке.
# В VS Code похожее делает Stash Staged — откладывает только индекс.
section "Отложить один файл"
run 'echo "Thursday: closed" > notes.txt && git add notes.txt'
run 'echo "juice 80" >> menu.txt'
run 'git stash push -q -m "только меню" -- menu.txt'
run 'git status --short'      # → A  notes.txt   menu.txt отложен, notes.txt остался
run 'git restore --staged notes.txt && rm notes.txt'

# ── `drop` печатает SHA ──────────
# `drop` удаляет запись без применения. В сообщении — SHA отложенной правки:
# пока git не почистил мусор, `git stash apply SHA` её вернёт.
section "drop и SHA"
run 'git stash list'          # → только меню, глинтвейн, лимонад
dropped=$(git stash drop)
printf '\n$ git stash drop\n%s\n' "$dropped"   # → Dropped refs/stash@{0} (SHA)
sha=${dropped##*(}; sha=${sha%)}
run "git stash apply -q $sha"
run 'git diff'                # → +juice 80 — вернулся
