#!/usr/bin/env bash
# Урок 8 · Отклонённый push
#
# Что внутри: сервер ушёл вперёд — `push` отклонён; `pull` сливает, а не
# перезаписывает; конфликт при `pull`; чем опасен `push --force` и у кого
# остаётся чужой коммит.
#
# Запуск:     bash lessons/lesson-08/examples/04-push-rejected.sh
# Песочница:  /tmp/wl-git-examples/08-push — сносится в начале и остаётся после.
#             Внутри три папки: cafe (автор), server.git (вместо GitHub), student (вы).

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/08-push
rm -rf "$sandbox" && mkdir -p "$sandbox/cafe" && cd "$sandbox/cafe"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
refuse() { printf '\n$ %s\n' "$1"; if eval "$1"; then echo "!! ожидали отказ"; exit 1; fi; }
section() { printf '\n── %s ──────────\n' "$1"; }
setup() { git config user.name "$1"; git config user.email "$2"; git config pull.rebase false; }

# Автор, сервер и вы — как в уроке 7, без вывода.
git init -q -b main
setup "Ann" "ann@example.com"
printf 'tea 45\ncoffee 70\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"
git init -q --bare -b main ../server.git
git remote add origin ../server.git
git push -q -u origin main
cd .. && git clone -q server.git student && cd student
setup "Bob" "bob@example.com"

# ── Push отклонён ──────────
# Автор отправил свой коммит раньше. Строки разные, но git до файла даже
# не дошёл: на сервере есть коммит, которого у вас нет.
section "Push отклонён"
run 'echo "cookie 30" >> menu.txt && git commit -q -am "меню: печенье"'
run "cd ../cafe && sed -i.bak 's/tea 45/tea 50/' menu.txt && rm menu.txt.bak"
run 'git commit -q -am "чай 50" && git push -q && cd ../student'
refuse 'git push'                    # → ! [rejected] main -> main (fetch first)
run 'git log --oneline -1'           # → печенье: ваш коммит на месте, он просто не отправлен

# ── `pull`, потом `push` ──────────
section "pull и push"
run 'git pull -q --no-edit'
run 'cat menu.txt'                   # → и tea 50 автора, и ваше печенье
run 'git push -q'
run 'git log --oneline --decorate --graph'   # → ваш коммит, серверный и коммит слияния

# ── Одна и та же строка ──────────
# Тогда `pull` остановится на конфликте. Решается так же, как при `merge`.
section "Конфликт при pull"
run 'cd ../cafe && git pull -q'
run "sed -i.bak 's/cocoa 55/cocoa 60/' menu.txt && rm menu.txt.bak && git commit -q -am 'какао 60' && git push -q"
run "cd ../student && sed -i.bak 's/cocoa 55/cocoa 50/' menu.txt && rm menu.txt.bak && git commit -q -am 'какао 50'"
refuse 'git push -q'
refuse 'git pull -q --no-edit'       # → CONFLICT (content)
run "printf 'tea 50\ncoffee 70\ncocoa 60\ncookie 30\n' > menu.txt"
run 'git add menu.txt && git commit -q --no-edit && git push -q'
run 'git status'                     # → up to date with 'origin/main'

# ── Чем опасен `--force` ──────────
# `--force` ставит ветку на сервере на ваш коммит, даже если там были чужие.
# Здесь можно: песочница. На общей ветке — никогда.
section "push --force"
run 'cd ../cafe && git pull -q && echo "soup 110" >> menu.txt && git commit -q -am "меню: суп" && git push -q'
run 'cd ../student && echo "salad 95" >> menu.txt && git commit -q -am "меню: салат"'
refuse 'git push -q'
run 'git push -q --force'            # → прошло
run 'git --git-dir=../server.git log --format=%s -2'   # → супа на сервере нет
run 'git -C ../cafe log --format=%s -1'                # → «меню: суп» остался у автора
