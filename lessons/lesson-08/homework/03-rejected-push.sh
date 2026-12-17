#!/usr/bin/env bash
# Домашка урока 8 · задание 3 · отклонённый push
#
#   bash lessons/lesson-08/homework/03-rejected-push.sh          собрать ситуацию
#   bash lessons/lesson-08/homework/03-rejected-push.sh check    проверить, что вышло
#
# Песочница: /tmp/wl-git-homework/08-push. Работать в папке student.

set -e
sandbox=/tmp/wl-git-homework/08-push

if [ "$1" = "check" ]; then
  cd "$sandbox/student"
  ok() { if eval "$2" >/dev/null 2>&1; then echo "true   $1"; else echo "false  $1"; fi; }
  server() { git --git-dir=../server.git "$@"; }
  author=$(cat .git/homework-author); yours=$(cat .git/homework-yours)
  ok "коммит автора на сервере цел" "server merge-base --is-ancestor $author main"
  ok "ваш коммит на сервере, тот же самый" "server merge-base --is-ancestor $yours main"
  ok "на сервере есть коммит слияния" '[ -n "$(server log main --merges --format=%h)" ]'
  ok "ваша main и main на сервере совпадают" '[ "$(git rev-parse main)" = "$(server rev-parse main)" ]'
  ok "в файле и чай автора (tea 50), и ваше печенье (cookie 30)" 'grep -qx "tea 50" menu.txt && grep -qx "cookie 30" menu.txt'
  ok "папка чистая: git status --short пуст" '[ -z "$(git status --short)" ]'
  exit 0
fi

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
rm -rf "$sandbox" && mkdir -p "$sandbox/cafe" && cd "$sandbox/cafe"
setup() { git config user.name "$1"; git config user.email "$2"; git config pull.rebase false; }

git init -q -b main
setup "Ann" "ann@example.com"
printf 'tea 45\ncoffee 70\ncocoa 55\n' > menu.txt
git add menu.txt
git commit -q -m "меню"
git init -q --bare -b main ../server.git
git remote add origin ../server.git
git push -q -u origin main
cd .. && git clone -q server.git student
cd student && setup "You" "you@example.com"

echo "cookie 30" >> menu.txt
git commit -q -am "меню: печенье"

cd ../cafe
sed -i.bak 's/tea 45/tea 50/' menu.txt && rm menu.txt.bak
git commit -q -am "чай 50"
git push -q
git rev-parse main > ../student/.git/homework-author    # для check
git -C ../student rev-parse main > ../student/.git/homework-yours

echo "Готово: $sandbox"
echo "В student — ваш коммит «меню: печенье», ещё не отправленный. Начните с:"
echo "  cd $sandbox/student"
echo "  git status"
echo "  git push"
