#!/usr/bin/env bash
# Урок 7 · Ветки
#
# Что внутри: ветка — указатель на коммит; `switch` меняет файлы на диске;
# новый файл переезжает с вами; правку в файле, который на ветках разный,
# git не затрёт — откажется; `git restore` и новые файлы.
#
# Запуск:     bash lessons/lesson-07/examples/03-branches.sh
# Песочница:  /tmp/wl-git-examples/07-branches — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/07-branches
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
# Для команды, которая должна отказаться: без этого `set -e` остановил бы скрипт.
refuse() { printf '\n$ %s\n' "$1"; if eval "$1"; then echo "!! ожидали отказ"; exit 1; fi; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"
printf 'tea 40\ncoffee 65\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"

# ── Ветка — указатель на коммит ──────────
# Ветка — не копия папки, а имя, которое указывает на один коммит.
# После нового коммита имя переезжает на него. HEAD — где вы сейчас.
section "Ветка — указатель на коммит"
run 'git switch -c winter'
run 'echo "punch 90" >> menu.txt'
run 'git commit -q -am "зима: пунш"'
run 'git log --oneline --decorate'   # → (HEAD -> winter) пунш, ниже (main) меню
# Сдвинулась только winter. main остался, где был.

# ── Переключение меняет файлы на диске ──────────
# Каждый коммит — снимок всех файлов. `switch` достаёт из `.git` снимок
# коммита, на который указывает ветка, и кладёт файлы в папку.
section "Переключение меняет файлы"
run 'git switch main'
run 'cat menu.txt'                # → без пунша
run 'git switch winter'
run 'cat menu.txt'                # → с пуншем: он в коммите на winter

# ── Незакоммиченная правка при переключении ──────────
# Правило: git переносит правку с собой, если переключение её не затрёт,
# и отказывается, если затрёт. Это не конфликт: git просто ничего не делает.
section "Новый файл переезжает с вами"
run 'git switch main'
run 'echo "ask about sugar" > notes.txt'
run 'git switch winter'
run 'git status --short'          # → ?? notes.txt   переключение его не касается

section "Правка в файле, который на ветках разный"
run 'git switch main'
# Правим ПЕРВУЮ строку, а winter отличается ПОСЛЕДНЕЙ — всё равно отказ:
# git смотрит на файл целиком, а не на строки.
run "sed -i.bak 's/tea 40/tea 41/' menu.txt && rm menu.txt.bak"
refuse 'git switch winter'        # → error: Your local changes … would be overwritten by checkout
run 'git status --short'          # → " M menu.txt" и "?? notes.txt" — ничего не тронуто

# ── `git restore` ──────────
# `git restore ФАЙЛ` возвращает файл к индексу: правка выброшена навсегда.
section "git restore"
run 'git restore menu.txt'
run 'git status --short'          # → ?? notes.txt   правки в menu.txt нет
# Новый файл `restore` не трогает: git о нём ничего не знает.
refuse 'git restore notes.txt'    # → error: pathspec 'notes.txt' did not match any file(s) known to git
run 'ls'                          # → menu.txt notes.txt   файл на месте
# Удалить новый файл — `rm notes.txt`. В VS Code его удаляет кнопка
# Discard Changes: у файла с меткой U она стирает сам файл.
run 'rm notes.txt'
run 'git switch winter'           # → теперь проходит
