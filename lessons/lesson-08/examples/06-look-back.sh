#!/usr/bin/env bash
# Урок 8 · Посмотреть назад: `detached HEAD`, `blame`, `log`
#
# Что внутри: встать на старый коммит и вернуться; коммит без ветки и как его
# сохранить; кто последним менял строку; когда строка появилась или исчезла.
#
# Запуск:     bash lessons/lesson-08/examples/06-look-back.sh
# Песочница:  /tmp/wl-git-examples/08-look-back — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/08-look-back
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"
git config advice.detachedHead false
printf 'tea 40\ncoffee 60\njuice 80\n' > menu.txt
git add menu.txt
git commit -q -m "меню"
sed -i.bak 's/tea 40/tea 45/' menu.txt && rm menu.txt.bak
git -c user.name="Bob" commit -q -am "чай подорожал"
printf 'tea 45\ncoffee 60\n' > menu.txt
git commit -q -am "сок больше не продаём"

# ── `detached HEAD` ──────────
# Обычно HEAD указывает на ветку. Здесь — прямо на коммит: ветки под вами нет.
section "detached HEAD"
run 'git switch --detach HEAD~2'
run 'cat menu.txt'                   # → tea 40, juice 80: файлы того коммита
run 'git status'                     # → HEAD detached at …
run 'git switch -'                   # → назад, на main

# ── Коммит без ветки ──────────
# Коммитить тут можно, но новый коммит не принадлежит ни одной ветке.
# Сохранить его — создать ветку, не уходя: `git switch -c ИМЯ`.
section "Коммит без ветки"
run 'git switch -q --detach HEAD~1'
run 'echo "soup 110" >> menu.txt && git commit -q -am "суп"'
run 'git branch --contains HEAD'     # → (HEAD detached …): ни одной ветки
run 'git switch -c soup'
run 'git branch --contains HEAD'     # → soup
run 'git switch -q main'
# Ушли без ветки — коммит ещё можно найти через `git reflog`.

# ── Кто менял строку ──────────
# У каждой НЫНЕШНЕЙ строки — последний коммит, который её менял. Прежних
# версий строки и удалённых строк здесь нет.
section "blame"
run 'git blame menu.txt'             # → tea 45 — Bob, coffee 60 — Ann; про juice ни слова

# ── Когда строка появилась или исчезла ──────────
section "log -S и log -p"
run 'git log -S "juice" --oneline'   # → где сок появился и где исчез
run 'git log -p --oneline -- menu.txt'   # → вся история файла, с диффом каждого коммита
