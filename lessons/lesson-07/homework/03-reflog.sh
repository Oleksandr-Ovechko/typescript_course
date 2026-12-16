#!/usr/bin/env bash
# Домашка урока 7 · задание 3 · потерять коммит через `reset --hard` и вернуть
#
#   bash lessons/lesson-07/homework/03-reflog.sh          собрать песочницу
#   bash lessons/lesson-07/homework/03-reflog.sh check    проверить, что вышло
#
# Песочница: /tmp/wl-git-homework/07-reflog.

set -e
sandbox=/tmp/wl-git-homework/07-reflog

if [ "$1" = "check" ]; then
  cd "$sandbox"
  ok() { if eval "$2" >/dev/null 2>&1; then echo "true   $1"; else echo "false  $1"; fi; }
  ok "reset --hard сделан: в журнале есть «reset: moving to HEAD~2»" 'git reflog | grep -q "reset: moving to HEAD~2"'
  ok "main снова на последнем коммите" '[ "$(git rev-parse main)" = "$(cat .git/homework-tip)" ]'
  ok "в истории снова три коммита" '[ "$(git rev-list --count main)" = 3 ]'
  ok "в файле снова пунш (punch 90)" 'grep -qx "punch 90" menu.txt'
  ok "в файле снова глинтвейн (mulled wine 95)" 'grep -qx "mulled wine 95" menu.txt'
  ok "папка чистая: git status --short пуст" '[ -z "$(git status --short)" ]'
  exit 0
fi

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
rm -rf "$sandbox" && mkdir -p "$sandbox" && cd "$sandbox"
git init -q -b main
git config user.name "You"
git config user.email "you@example.com"

printf 'tea 40\ncoffee 65\n' > menu.txt
git add menu.txt
git commit -q -m "меню"
echo "punch 90" >> menu.txt
git commit -q -am "зима: пунш"
echo "mulled wine 95" >> menu.txt
git commit -q -am "зима: глинтвейн"
git rev-parse main > .git/homework-tip    # для check: куда должна вернуться ветка

echo "Готово: $sandbox"
echo "Три коммита: меню, пунш, глинтвейн. Начните с:"
echo "  cd $sandbox"
echo "  git log --oneline"
