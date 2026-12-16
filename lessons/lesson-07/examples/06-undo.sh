#!/usr/bin/env bash
# Урок 7 · Откаты
#
# Что внутри: `commit --amend`; три режима `reset`; чего не делает `restore`
# и `reset --hard`; `reflog` — вернуть потерянный коммит; `revert` — отменить
# отправленное. Граница — push.
#
# Запуск:     bash lessons/lesson-07/examples/06-undo.sh
# Песочница:  /tmp/wl-git-examples/07-undo — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/07-undo
rm -rf "$sandbox" && mkdir -p "$sandbox/student" && cd "$sandbox/student"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Bob"
git config user.email "bob@example.com"
printf 'tea 50\ncoffee 65\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"
git init -q --bare -b main ../server.git
git remote add origin ../server.git
git push -q -u origin main

# ── `amend` — поправить последний коммит ──────────
# Делает новый коммит вместо последнего: прежнее содержимое плюс индекс.
section "amend"
run 'echo "lemonade 70" >> menu.txt'
run 'git commit -q -am "меню: лимонд"'
run 'git log --oneline -1'                 # → … меню: лимонд
run 'git commit -q --amend -m "меню: лимонад"'
run 'git log --oneline -2'                 # → SHA другой: это новый коммит
# Забыли файл: `git add ФАЙЛ`, потом `git commit --amend --no-edit`.

# ── `reset` — вернуть ветку назад ──────────
# Во всех режимах ветка уходит на коммит назад. Разница — куда девается правка:
#   --soft                   в индекс           M_
#   без флага (--mixed)      в файл, не в индекс _M
#   --hard                   выброшена          (пусто)
# Файлы в папке меняет только --hard.
section "reset: три режима"
run 'echo "ice 5" >> menu.txt && git commit -q -am "меню: лёд"'
run 'git reset -q --soft HEAD~1'
run 'git status --short'                   # → "M  menu.txt"  правка в индексе
run 'git restore --staged menu.txt'
run 'git status --short'                   # → " M menu.txt"  убрали из индекса, в файле осталась
run 'git commit -q -am "меню: лёд"'
run 'git reset -q HEAD~1'
run 'git status --short'                   # → " M menu.txt"  сразу в файл
run 'git commit -q -am "меню: лёд"'
run 'echo "ask about sugar" > notes.txt'
run 'git reset -q --hard HEAD~1'
run 'git status --short'                   # → ?? notes.txt   лёд выброшен, новый файл --hard не трогает
run 'tail -1 menu.txt'                     # → lemonade 70
run 'rm notes.txt'

# ── `restore`: чего он не делает ──────────
#   git restore ФАЙЛ           выбросить правку из папки (файл остаётся отслеживаемым)
#   git restore --staged ФАЙЛ  убрать правку из индекса в папку
# Новые файлы (`??`) он не трогает вовсе: git их не знает.

# ── `reflog` — вернуть потерянный коммит ──────────
# Журнал: где был HEAD после каждого действия. Только на вашей машине,
# записи живут 30–90 дней. HEAD~1 — коммит назад по истории,
# HEAD@{1} — шаг назад по журналу.
section "reflog"
run 'git reflog -2'                        # → HEAD@{0}: reset…, HEAD@{1}: commit: меню: лёд
run "git reset -q --hard 'HEAD@{1}'"       # кавычки нужны: в PowerShell {} — особые символы
run 'git log --oneline -1'                 # → … меню: лёд   вернулся
run 'tail -1 menu.txt'                     # → ice 5
# Вернуть можно только закоммиченное. Правку, выброшенную до коммита
# через `restore` или `--hard`, не вернёт ничто.

# ── `revert` — отменить отправленное ──────────
# Новый коммит с обратной правкой. История только растёт, поэтому `push`
# проходит, и у тех, кто уже скачал, ничего не ломается.
section "revert"
run 'git push -q'
run 'git revert --no-edit HEAD'
run 'git log --format=%s -3'               # → Revert "меню: лёд", меню: лёд, меню: лимонад
run 'tail -1 menu.txt'                     # → lemonade 70
run 'git push -q'
# Граница — push:
#   коммит ещё не отправлен   amend, reset — можно переписывать
#   коммит уже отправлен      revert — только добавлять
