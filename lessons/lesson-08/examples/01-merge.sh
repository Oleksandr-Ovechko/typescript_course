#!/usr/bin/env bash
# Урок 8 · Слияние своих веток
#
# Что внутри: fast-forward — ветка просто передвинулась; коммит слияния —
# когда обе ветки ушли вперёд; история рисунком; `merge` вливает В текущую
# ветку; слитую ветку можно удалить, неслитую git не отдаст.
#
# Запуск:     bash lessons/lesson-08/examples/01-merge.sh
# Песочница:  /tmp/wl-git-examples/08-merge — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/08-merge
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
refuse() { printf '\n$ %s\n' "$1"; if eval "$1"; then echo "!! ожидали отказ"; exit 1; fi; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"
printf 'tea 40\ncoffee 60\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"

# ── Fast-forward ──────────
# В main после ответвления своих коммитов нет: сливать нечего, git
# передвигает main на коммит dessert.
section "Fast-forward"
run 'git switch -q -c dessert'
run 'echo "cake 60" >> menu.txt && git commit -q -am "десерт: торт"'
run 'git switch -q main'
run 'git merge dessert'              # → Fast-forward
run 'git log --oneline --decorate'   # → два коммита, main и dessert на одном; нового нет

# ── Коммит слияния ──────────
# Обе ветки ушли вперёд — передвинуть нельзя. Git делает новый коммит
# с двумя родителями. Правки в разных местах файла он складывает сам.
section "Коммит слияния"
run 'git switch -q -c breakfast'
run 'echo "omelet 70" >> menu.txt && git commit -q -am "завтрак: омлет"'
run 'git switch -q main'
run "sed -i.bak 's/tea 40/tea 45/' menu.txt && rm menu.txt.bak"
run 'git commit -q -am "чай подорожал"'
run 'git merge --no-edit breakfast'  # → Merge made by the 'ort' strategy.
run 'cat menu.txt'                   # → и tea 45, и omelet 70
run 'git log --oneline --decorate --graph'   # → линия разошлась и сошлась
run 'git log -1 --format="%s: родителей %p"'  # → два SHA: у обычного коммита был бы один

# ── Направление ──────────
# `git merge ВЕТКА` меняет только ту ветку, на которой вы стоите.
section "Направление"
run 'git switch -q breakfast'
run 'head -1 menu.txt'               # → tea 40: breakfast слияние не затронуло
run 'git switch -q main'

# ── Удалить ветку ──────────
# `branch -d` удаляет имя ветки, коммиты остаются в main. Ветку, которую
# никуда не влили, git удалять отказывается: её коммиты потерялись бы.
section "Удалить ветку"
run 'git branch -d dessert breakfast'
run 'git switch -q -c idea && echo "soup 110" >> menu.txt && git commit -q -am "идея: суп"'
run 'git switch -q main'
refuse 'git branch -d idea'          # → error: … 'idea' is not fully merged
run 'git branch'                     # → idea на месте
