#!/usr/bin/env bash
# Домашка урока 7 · задание 2 · `pull` отказался — вернуть правку через `stash`
#
#   bash lessons/lesson-07/homework/02-stash.sh          собрать ситуацию
#   bash lessons/lesson-07/homework/02-stash.sh check    проверить, что вышло
#
# Песочница: /tmp/wl-git-homework/07-stash. Работать в папке student.

set -e
sandbox=/tmp/wl-git-homework/07-stash

if [ "$1" = "check" ]; then
  cd "$sandbox/student"
  ok() { if eval "$2" >/dev/null 2>&1; then echo "true   $1"; else echo "false  $1"; fi; }
  ok "ветка догнала сервер: main = origin/main" '[ "$(git rev-parse main)" = "$(git rev-parse origin/main)" ]'
  ok "в файле чай от автора (tea 50)" 'grep -qx "tea 50" menu.txt'
  ok "в файле ваш лимонад (lemonade 70)" 'grep -qx "lemonade 70" menu.txt'
  ok "в файле ваш сок (juice 80)" 'grep -qx "juice 80" menu.txt'
  ok "список stash пуст" '[ -z "$(git stash list)" ]'
  ok "правки не закоммичены: в истории только коммиты автора" '[ "$(git log --format=%an | sort -u)" = "Ann" ]'
  exit 0
fi

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
rm -rf "$sandbox" && mkdir -p "$sandbox/cafe" && cd "$sandbox/cafe"
setup() { git config user.name "$1"; git config user.email "$2"; git config pull.rebase false; }

git init -q -b main
setup "Ann" "ann@example.com"
printf 'tea 45\ncoffee 65\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"
git init -q --bare -b main ../server.git
git remote add origin ../server.git
git push -q -u origin main
cd .. && git clone -q server.git student
cd student && setup "You" "you@example.com" && cd ../cafe

sed -i.bak 's/tea 45/tea 50/' menu.txt && rm menu.txt.bak
git commit -q -am "чай подорожал"
git push -q

cd ../student
printf 'lemonade 70\njuice 80\n' >> menu.txt

echo "Готово: $sandbox"
echo "Автор отправил на сервер новую цену чая. У вас в student — две"
echo "незакоммиченные строки в menu.txt. Начните с:"
echo "  cd $sandbox/student"
echo "  git status"
