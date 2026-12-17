#!/usr/bin/env bash
# Урок 8 · Конфликт
#
# Что внутри: конфликт и маркеры в файле; `merge --abort`; решение до конца —
# файл, `add`, КОММИТ; что будет, если коммит забыть; соседние строки;
# `merge` поверх незакоммиченной правки — это отказ, а не конфликт.
#
# Запуск:     bash lessons/lesson-08/examples/02-conflict.sh
# Песочница:  /tmp/wl-git-examples/08-conflict — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/08-conflict
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
refuse() { printf '\n$ %s\n' "$1"; if eval "$1"; then echo "!! ожидали отказ"; exit 1; fi; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"
printf 'tea 45\ncoffee 60\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"

# ── Откуда берётся ──────────
# Обе ветки поменяли одну и ту же строку. Чья цена верная, git не знает.
section "Конфликт"
run 'git switch -q -c sale'
run "sed -i.bak 's/coffee 60/coffee 50/' menu.txt && rm menu.txt.bak"
run 'git commit -q -am "акция: кофе 50"'
run 'git switch -q main'
run "sed -i.bak 's/coffee 60/coffee 65/' menu.txt && rm menu.txt.bak"
run 'git commit -q -am "кофе подорожал"'
refuse 'git merge sale'              # → CONFLICT (content): Merge conflict in menu.txt
run 'git status --short'             # → UU menu.txt: изменён с обеих сторон
run 'cat menu.txt'
#   <<<<<<< HEAD      начало вашего варианта (main)
#   coffee 65
#   =======           граница
#   coffee 50
#   >>>>>>> sale      конец входящего варианта (sale)

# ── Передумали ──────────
section "merge --abort"
run 'git merge --abort'
run 'git status --short'             # → (пусто)
run 'cat menu.txt'                   # → coffee 65, маркеров нет: всё как до merge

# ── Решили, но коммита нет ──────────
# `add` (и кнопка Complete Merge) значит «файл решён», но слияние ещё
# открыто. Пока коммита нет, `--abort` срабатывает — и выбрасывает решение.
section "Решили, но коммита нет"
refuse 'git merge sale'
run "printf 'tea 45\ncoffee 55\ncocoa 55\n' > menu.txt"   # решили: 55
run 'git add menu.txt'
run 'git status'                     # → All conflicts fixed but you are still merging.
run 'git merge --abort'              # → молча
run 'cat menu.txt'                   # → coffee 65: решения больше нет
run 'git branch --no-merged'         # → sale: ветка так и не влита

# ── Решаем до конца ──────────
section "Решаем до конца"
refuse 'git merge sale'
run "printf 'tea 45\ncoffee 55\ncocoa 55\n' > menu.txt"
run 'git add menu.txt'
run 'git commit --no-edit'           # → Merge branch 'sale' — вот теперь слито
run 'git log --oneline --decorate --graph'
run 'git branch --no-merged'         # → (пусто)
refuse 'git merge --abort'           # → fatal: There is no merge to abort
# После коммита отменяют уже не слияние, а коммит: `git reset --hard HEAD~1`,
# пока не отправили.

# ── Соседние строки ──────────
# Конфликт бывает и на соседних строках. Чтобы git сложил правки сам, между
# ними должна остаться хотя бы одна нетронутая строка.
section "Соседние строки"
run 'git switch -q -c tea'
run "sed -i.bak 's/tea 45/tea 47/' menu.txt && rm menu.txt.bak && git commit -q -am 'чай 47'"   # строка 1
run 'git switch -q main'
run "sed -i.bak 's/coffee 55/coffee 58/' menu.txt && rm menu.txt.bak && git commit -q -am 'кофе 58'"   # строка 2
refuse 'git merge tea'               # → CONFLICT: строки 1 и 2 рядом
run 'git merge --abort'

section "Между правками есть строка"
run 'git reset -q --hard HEAD~1'     # убрали «кофе 58»
run "sed -i.bak 's/cocoa 55/cocoa 57/' menu.txt && rm menu.txt.bak && git commit -q -am 'какао 57'"   # строка 3
run 'git merge -q --no-edit tea'     # → строки 1 и 3: слилось само
run 'cat menu.txt'                   # → tea 47, coffee 55, cocoa 57

# ── `merge` поверх незакоммиченной правки ──────────
# Здесь слияние даже не началось — прерывать нечего.
section "Незакоммиченная правка"
run 'git switch -q -c juice && echo "juice 80" >> menu.txt && git commit -q -am "сок"'
run 'git switch -q main'
run 'echo "lemonade 70" >> menu.txt'
refuse 'git merge juice'             # → Your local changes … would be overwritten by merge
refuse 'git merge --abort'           # → fatal: There is no merge to abort
run 'git status --short'             # → " M menu.txt": правка цела
# Что делать: `git stash push`, `git merge`, `git stash pop` — см. 03-stash-conflict.sh
