# Задание 1. Повторить урок с прогнозом

Повторите слияния руками, команда за командой. **Перед каждой строкой
с `→ прогноз:` остановитесь** и впишите сюда, что напечатает последняя
команда. Потом нажмите Enter и сравните. Не совпало — допишите рядом, почему.

Работаем в новой папке `~/git-lesson-8`, песочница урока 7 не нужна.
Начать заново: `cd ~`, `rm -rf git-lesson-8`.
🪟 На Windows — в Git Bash.

Пустой вывод — тоже прогноз: так и пишите, «ничего».

## Подготовка

```bash
cd ~
mkdir git-lesson-8
cd git-lesson-8
git init -b main
echo "tea 40" > menu.txt
echo "coffee 60" >> menu.txt
echo "cocoa 55" >> menu.txt
git add menu.txt
git commit -m "меню"
```

## Что уйдёт в коммит

```bash
echo "bun 25" >> menu.txt
git add menu.txt
git diff
```
→ прогноз:

```bash
git diff --staged
```
→ прогноз (какая строка с `+`):

```bash
git commit -m "меню: булочка"
```

## Fast-forward или коммит слияния

```bash
git switch -c dessert
echo "cake 60" >> menu.txt
git commit -am "десерт: торт"
git switch main
git merge --no-edit dessert
```
→ прогноз (`Fast-forward` или `Merge made by…`? почему?):

```bash
git log --oneline
```
→ прогноз (сколько коммитов):

```bash
git switch -c breakfast
echo "omelet 70" >> menu.txt
git commit -am "завтрак: омлет"
git switch main
```

В редакторе поменяйте `tea 40` → `tea 45` и сохраните.

```bash
git commit -am "чай подорожал"
git merge --no-edit breakfast
```
→ прогноз (`Fast-forward` или `Merge made by…`? почему?):

```bash
cat menu.txt
```
→ прогноз (первая и последняя строки):

```bash
git log --oneline --graph
```
→ прогноз (сколько коммитов; подпись верхнего):

## Соседние строки

```bash
git switch -c sale
```

В редакторе поменяйте `coffee 60` → `coffee 50` и сохраните.

```bash
git commit -am "акция: кофе 50"
git switch main
```

В редакторе поменяйте `cocoa 55` → `cocoa 58` и сохраните. Это **другая**
строка, соседняя с кофе.

```bash
git commit -am "какао подорожало"
git merge --no-edit sale
```
→ прогноз (сольётся само или конфликт? почему?):

```bash
git status --short
```
→ прогноз:

```bash
git merge --abort
cat menu.txt
```
→ прогноз (цены кофе и какао):

## Когда слияние закончено

```bash
git merge --no-edit sale
```

В редакторе оставьте `coffee 50` и `cocoa 58`, уберите все три маркера
и сохраните.

```bash
git add menu.txt
git status
```
→ прогноз (слияние закончено? какая строка об этом скажет?):

```bash
git commit --no-edit
git merge --abort
```
→ прогноз:

## `merge` поверх своей правки

```bash
git switch -c juice
echo "juice 80" >> menu.txt
git commit -am "меню: сок"
git switch main
echo "lemonade 70" >> menu.txt
git merge juice
```
→ прогноз (сольётся, конфликт или отказ?):

```bash
git status --short
```
→ прогноз:

## Вопрос в конце

Коллега решил конфликт в Merge Editor, нажал **Complete Merge** и говорит:
«Готово, ветка влита». Что ему проверить и чего может не хватать?

Ответ:
