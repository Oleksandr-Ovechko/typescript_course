#!/usr/bin/env bash
# Урок 8 · `worktree` — вторая папка того же репозитория
#
# Что внутри: вторая папка на своей ветке; одну ветку в двух папках git
# не открывает; коммит из второй папки виден в истории, но не в файлах, пока
# его не влили; как убрать папку.
#
# Запуск:     bash lessons/lesson-08/examples/07-worktree.sh
# Песочница:  /tmp/wl-git-examples/08-worktree — сносится в начале и остаётся после.

set -e
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
sandbox=/tmp/wl-git-examples/08-worktree
rm -rf "$sandbox" && mkdir -p "$sandbox/cafe" && cd "$sandbox/cafe"

run() { printf '\n$ %s\n' "$1"; eval "$1"; }
refuse() { printf '\n$ %s\n' "$1"; if eval "$1"; then echo "!! ожидали отказ"; exit 1; fi; }
section() { printf '\n── %s ──────────\n' "$1"; }

git init -q -b main
git config user.name "Ann"
git config user.email "ann@example.com"
printf 'tea 45\ncoffee 70\n' > menu.txt
git add menu.txt
git commit -q -m "меню"

# ── Вторая папка ──────────
# У вас незаконченная правка, а срочно нужно исправить другое. Вместо
# `stash` — вторая папка, на своей ветке.
section "Вторая папка"
run 'echo "soup 110" >> menu.txt'                  # работа не закончена
run 'git worktree add -b hotfix ../hotfix'         # новая папка и новая ветка hotfix
run 'git worktree list'                            # → cafe [main], hotfix [hotfix]
run 'cat ../hotfix/menu.txt'                       # → супа нет: папка собрана из коммита

# ── Одна ветка — одна папка ──────────
section "Одна ветка — одна папка"
refuse 'git worktree add ../second main'           # → fatal: 'main' is already used by worktree at …

# ── История общая, файлы свои ──────────
section "История общая, файлы свои"
run 'cd ../hotfix && echo "water 10" >> menu.txt && git commit -q -am "срочно: вода" && cd ../cafe'
run 'git log --oneline --decorate --all'           # → коммит hotfix виден: репозиторий один
run 'cat menu.txt'                                 # → воды нет: она в ветке hotfix
run 'git restore menu.txt'                         # суп больше не нужен
run 'git merge hotfix'                             # → Fast-forward
run 'cat menu.txt'                                 # → теперь есть water 10

# ── Убрать ──────────
section "Убрать папку"
run 'git worktree remove ../hotfix'                # папка удалена, ветка осталась
run 'git branch'                                   # → hotfix, main
run 'git branch -d hotfix'
# Удалили папку руками — запись о ней уберёт `git worktree prune`.
