#!/usr/bin/env bash
# Урок 7 · Как читать дифф
#
# Что внутри: `git diff` против `git diff --staged`; что значат строки
# заголовка; почему исправленная строка — это `-` и `+`; что такое
# `\ No newline at end of file`.
#
# Запуск:     bash lessons/lesson-07/examples/02-diff.sh
# Песочница:  /tmp/wl-git-examples/07-diff — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/07-diff
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"
printf 'tea 40\ncoffee 60\n' > menu.txt
git add menu.txt
git commit -q -m "меню: чай и кофе"

# ── `git diff` — только то, чего нет в индексе ──────────
#   git diff           файлы в папке  против индекса          «что я ещё не добавил»
#   git diff --staged  индекс         против последнего коммита «что уйдёт в коммит»
section "git diff и git diff --staged"
run 'echo "cocoa 55" >> menu.txt'
run 'git diff'                    # → +cocoa 55      правка в папке, в индексе её нет
run 'git add menu.txt'
run 'git diff'                    # → (пусто)        правка уже в индексе
run 'git diff --staged'           # → +cocoa 55      вот она, уйдёт в коммит
# Пустой `git diff` не значит «изменений нет». Всё сразу, и в индексе,
# и в папке, показывает `git diff HEAD`.
run 'git commit -q -m "меню: какао"'

# ── Заголовок диффа ──────────
#   diff --git a/menu.txt b/menu.txt   две версии одного файла: a — было, b — стало
#   index 1a2b3c4..5d6e7f8 100644      номера этих двух версий файла (не коммитов)
#   --- a/menu.txt / +++ b/menu.txt    какая версия помечается `-`, какая `+`
#   @@ -1,3 +1,3 @@                    было 3 строки с 1-й, стало 3 строки с 1-й
# В простом `git diff` коммитов нет вообще: сравниваются индекс и папка.
section "Исправленная строка — это - и +"
run "sed -i.bak 's/coffee 60/coffee 65/' menu.txt && rm menu.txt.bak"   # то же, что поправить в редакторе
run 'git diff'                    # → -coffee 60 / +coffee 65
run 'git diff | sed -n "s/^index \([0-9a-f]*\)\.\..*/\1/p" | xargs git cat-file -t'   # → blob   версия файла, не коммит
# «Изменённой строки» в диффе нет: старая удалена, новая добавлена.
run 'git commit -q -am "кофе подорожал"'

# ── `\ No newline at end of file` ──────────
# В конце файла нет перевода строки. Так бывает, если дописывать в редакторе.
# Тогда дописанная строка тянет за собой и предыдущую: у той меняется конец.
section "No newline at end of file"
run "printf 'tea 40\ncoffee 65\ncocoa 55' > menu.txt && git commit -q -am 'без перевода строки в конце'"
run 'echo "" >> menu.txt && echo "juice 80" >> menu.txt'
run 'git diff'                    # → -cocoa 55, \ No newline…, +cocoa 55, +juice 80
