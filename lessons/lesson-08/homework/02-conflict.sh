#!/usr/bin/env bash
# Домашка урока 8 · задание 2 · конфликт: получить, выйти, решить до конца
#
#   bash lessons/lesson-08/homework/02-conflict.sh          собрать ситуацию
#   bash lessons/lesson-08/homework/02-conflict.sh check    проверить, что вышло
#
# Песочница: /tmp/wl-git-homework/08-conflict.

set -e
sandbox=/tmp/wl-git-homework/08-conflict

if [ "$1" = "check" ]; then
  cd "$sandbox"
  sale=$(cat .git/homework-sale)
  ok() { if eval "$2" >/dev/null 2>&1; then echo "true   $1"; else echo "false  $1"; fi; }
  only() { [ "$(grep -c "^$1 " menu.txt)" = 1 ] && grep -qx "$1 $2" menu.txt; }   # ровно одна строка
  ok "выход был: merge --abort есть в журнале" 'git reflog | grep -q "reset: moving to HEAD$"'
  ok "ветка sale влита в main" "git merge-base --is-ancestor $sale main"
  ok "есть коммит слияния с веткой sale" "git log main --merges --format=%P | grep -q ' $sale$'"
  ok "кофе один и стоит 55" 'only coffee 55'
  ok "какао одно и стоит 60" 'only cocoa 60'
  ok "маркеров в файле нет" '! grep -qE "^(<<<<<<<|=======|>>>>>>>)" menu.txt'
  ok "список stash пуст" '[ -z "$(git stash list)" ]'
  ok "всё закоммичено: git status --short пуст" '[ -z "$(git status --short)" ] && [ ! -e .git/MERGE_HEAD ]'
  exit 0
fi

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"
edit() { sed -i.bak "s/$1/$2/" menu.txt && rm menu.txt.bak; }

git init -q -b main
git config user.name "You"
git config user.email "you@example.com"
printf 'tea 45\ncoffee 60\nbun 25\nmilk 15\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"

git switch -q -c sale
edit "coffee 60" "coffee 50"
git commit -q -am "акция: кофе 50"
git switch -q main
edit "coffee 60" "coffee 65"
git commit -q -am "кофе подорожал"

edit "cocoa 55" "cocoa 60"
git stash push -q -m "какао 60"
edit "cocoa 55" "cocoa 58"
git commit -q -am "какао 58"
git reflog expire --expire=now HEAD          # для check: журнал начинается с вас
git rev-parse sale > .git/homework-sale      # для check: ветку можно удалить

echo "Готово: $sandbox"
echo "Ветка sale ждёт слияния, в stash лежит «какао 60». Начните с:"
echo "  cd $sandbox"
echo "  git log --oneline --graph --all"
