#!/usr/bin/env bash
# Урок 8 · `rebase`
#
# Что внутри: `rebase` вместо слияния — прямая история и новые SHA;
# конфликт при `rebase` и выход; что будет, если сделать `rebase` ветки,
# которая уже на сервере.
#
# Запуск:     bash lessons/lesson-08/examples/05-rebase.sh
# Песочница:  /tmp/wl-git-examples/08-rebase — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/08-rebase
rm -rf "$sandbox" && mkdir -p "$sandbox/cafe" && cd "$sandbox/cafe"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
refuse() { printf '\n$ %s\n' "$1"; if eval "$1"; then echo "!! ожидали отказ"; exit 1; fi; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"
printf 'tea 40\ncoffee 60\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"
git init -q --bare -b main ../server.git
git remote add origin ../server.git
git push -q -u origin main

# ── Прямая история ──────────
# Ветки меняют разные файлы, поэтому `rebase` проходит без вопросов.
section "rebase без конфликта"
run 'git switch -q -c autumn'
run 'echo "pumpkin pie 80" >> menu.txt && git commit -q -am "осень: пирог"'
run 'git switch -q main'
run 'echo "wash cups" > todo.txt && git add todo.txt && git commit -q -m "список дел"'
run 'git switch -q autumn'
run 'git log --oneline --decorate --graph --all'   # → две линии
run 'git rebase -q main'
run 'git log --oneline --decorate --graph --all'   # → одна; у «осень: пирог» другой SHA

# ── Конфликт при rebase ──────────
# `rebase` переносит коммиты по одному и может остановиться на каждом.
section "rebase с конфликтом"
run 'git switch -q -c spring'
run "sed -i.bak 's/tea 40/tea 35/' menu.txt && rm menu.txt.bak && git commit -q -am 'весна: чай 35'"
run 'git switch -q main'
run "sed -i.bak 's/tea 40/tea 45/' menu.txt && rm menu.txt.bak && git commit -q -am 'чай подорожал'"
run 'git switch -q spring'
refuse 'git rebase main'             # → CONFLICT … could not apply … весна: чай 35
run 'git rebase --abort'             # → всё как до rebase
run 'git status --short --branch'    # → ## spring, чисто
# Решить: поправить файл, `git add`, `git rebase --continue` — и так на каждом
# коммите, где он остановится.

# ── Ветка уже на сервере ──────────
# Коммиты после `rebase` новые, а на сервере лежат старые. Обычный push
# отклонят, останется только --force. Поэтому отправленную ветку, с которой
# работает кто-то ещё, не перебазируют.
section "rebase отправленной ветки"
run 'git switch -q autumn && git push -q -u origin autumn'
run 'git switch -q main && echo "closed on Monday" > notes.txt && git add notes.txt && git commit -q -m "заметка"'
run 'git switch -q autumn'
run 'git rebase -q main'             # → прошло: пирог и чай в разных местах файла
refuse 'git push'                    # → ! [rejected] autumn -> autumn (non-fast-forward)
run 'git log --format="%h %s" -1 origin/autumn'   # → на сервере — старый коммит «осень: пирог»
run 'git log --format="%h %s" -1 autumn'          # → у вас — новый: подпись та же, SHA другой
# С веткой, где работаете только вы, выход — `git push --force-with-lease`:
# он откажется, если на сервере появилось что-то, чего вы не видели.
run 'git push -q --force-with-lease'
