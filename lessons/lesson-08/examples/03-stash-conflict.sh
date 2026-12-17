#!/usr/bin/env bash
# Урок 8 · Конфликт после `stash pop`
#
# Что внутри: отложенная правка и новый коммит меняют одну строку; маркеры
# `Updated upstream` и `Stashed changes`; запись остаётся в списке;
# `merge --abort` здесь не работает — как выйти иначе.
#
# Запуск:     bash lessons/lesson-08/examples/03-stash-conflict.sh
# Песочница:  /tmp/wl-git-examples/08-stash — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/08-stash
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
refuse() { printf '\n$ %s\n' "$1"; if eval "$1"; then echo "!! ожидали отказ"; exit 1; fi; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"
printf 'tea 45\ncoffee 65\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"

# ── Отложили, а строка изменилась ──────────
section "Конфликт при stash pop"
run "sed -i.bak 's/coffee 65/coffee 70/' menu.txt && rm menu.txt.bak"
run 'git stash push -m "кофе 70"'
run "sed -i.bak 's/coffee 65/coffee 75/' menu.txt && rm menu.txt.bak"
run 'git commit -q -am "кофе 75"'
refuse 'git stash pop'               # → CONFLICT … The stash entry is kept in case you need it again.
run 'cat menu.txt'
#   <<<<<<< Updated upstream   то, что в последнем коммите
#   =======
#   >>>>>>> Stashed changes    то, что было отложено
run 'git stash list'                 # → запись на месте: pop не удаляет её при конфликте

# ── Передумали ──────────
# Слияния веток здесь нет, поэтому `merge --abort` не поможет. Вернуть файл
# к последнему коммиту — `restore` из `HEAD`; правка останется в stash.
section "Выйти"
refuse 'git merge --abort'           # → fatal: There is no merge to abort
run 'git restore --source=HEAD --staged --worktree menu.txt'
run 'git status --short'             # → (пусто)
run 'git stash list'                 # → кофе 70 всё ещё здесь

# ── Решили ──────────
section "Решить"
refuse 'git stash pop'
run "printf 'tea 45\ncoffee 70\ncocoa 55\n' > menu.txt"
run 'git add menu.txt'
run 'git commit -q -m "кофе 70"'
run 'git stash drop'                 # → запись удаляем сами, когда решение закоммичено
run 'git stash list'                 # → (пусто)
run 'git log --oneline --graph'      # → прямая линия: коммита слияния здесь не бывает
