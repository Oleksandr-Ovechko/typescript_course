#!/usr/bin/env bash
# Урок 7 · Коммит: файлы → индекс → история
#
# Что внутри: первый коммит; коды `git status --short`; `add` берёт файл
# таким, каков он в эту секунду; `>` и `>>`; что `-am` делает с новым файлом;
# `.gitignore`.
#
# Запуск:     bash lessons/lesson-07/examples/01-commit.sh
# Песочница:  /tmp/wl-git-examples/07-commit — сносится в начале и остаётся
#             после: зайдите туда и повторите команды руками.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/07-commit
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"

# Печатает команду, как в терминале, и выполняет её.
run() { printf '\n$ %s\n' "$1"; eval "$1"; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"

# ── Первый коммит ──────────
# Файл проходит три места: папка → `git add` → индекс → `git commit` → история.
section "Первый коммит"
run 'echo "tea 40" > menu.txt'
run 'git status --short'          # → ?? menu.txt   git за файлом не следит
run 'git add menu.txt'
run 'git status --short'          # → A  menu.txt   в индексе, новый
run 'git commit -q -m "меню: чай"'
run 'git status --short'          # → (пусто)       папка, индекс и коммит совпадают

# ── `>` и `>>` ──────────
# `>` записывает файл заново, стирая прежнее. `>>` дописывает строку в конец.
section "> и >>"
run 'echo "draft" > scratch.txt'
run 'echo "second" > scratch.txt'
run 'cat scratch.txt'             # → second         первая строка стёрта
run 'echo "third" >> scratch.txt'
run 'cat scratch.txt'             # → second, third
rm scratch.txt

# ── `add` берёт файл, каков он сейчас ──────────
# Две колонки `--short`: левая — индекс, правая — файл в папке.
section "add берёт файл, каков он сейчас"
run 'echo "coffee 60" >> menu.txt'
run 'git add menu.txt'
run 'echo "cocoa 55" >> menu.txt'
run 'git status --short'          # → MM menu.txt   кофе в индексе, какао — только в файле
run 'git commit -q -m "меню: кофе"'
run 'git show HEAD:menu.txt'      # → tea 40, coffee 60   какао в коммит не попало
run 'git status --short'          # → " M menu.txt"  какао осталось в файле

# ── Коды `git status --short` ──────────
#   ??  файл новый, git о нём не знает (неотслеживаемый)
#   A   новый файл добавлен в индекс
#    M  файл отслеживается, правка есть только в папке (изменённый)
#   M   правка в индексе, войдёт в коммит
#   MM  часть правки в индексе, часть — только в папке
# «Неотслеживаемый» — только `??`. Файл с ` M` git знает, просто правка
# ещё не в индексе.

# ── `-am` и новый файл ──────────
# `-a` добавляет правки в файлах, которые git уже знает. Новые — нет.
section "-am и новый файл"
run 'echo "ask about sugar" > notes.txt'
run 'git commit -q -am "меню: какао"'
run 'git status --short'          # → ?? notes.txt   menu.txt ушёл в коммит, notes.txt — нет
# В VS Code кнопка Commit All по умолчанию берёт и новые файлы — это отличие.

# ── `.gitignore` ──────────
# Список того, что git не должен замечать. На файл, за которым git уже
# следит, не действует.
section ".gitignore"
run 'echo "notes.txt" > .gitignore'
run 'git status --short'          # → ?? .gitignore   notes.txt пропал из списка
