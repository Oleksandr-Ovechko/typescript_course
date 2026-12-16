# Задание 1. Повторить урок с прогнозом

Повторите урок в своей песочнице `~/git-lesson`, команда за командой.
**Перед каждой строкой с `→ прогноз:` остановитесь** и впишите сюда, что
она напечатает. Потом нажмите Enter и сравните. Не совпало — допишите
рядом, почему.

Начать заново можно в любой момент: `cd ~`, `rm -rf git-lesson`.
🪟 В Git Bash всё как здесь. В PowerShell — таблица «Если вы на Windows»
в [конспекте](../README.md#если-вы-на-windows).

Пустой вывод — тоже прогноз: так и пишите, «ничего».

## Коммит

```bash
cd ~
mkdir git-lesson
cd git-lesson
mkdir cafe
cd cafe
git init -b main
echo "tea 40" > menu.txt
git status --short
```
→ прогноз:

```bash
git add menu.txt
git status --short
```
→ прогноз:

```bash
git commit -m "меню: чай"
echo "coffee 60" >> menu.txt
git add menu.txt
echo "cocoa 55" >> menu.txt
git status --short
```
→ прогноз:

```bash
git commit -m "меню: кофе"
git status --short
```
→ прогноз:

## Дифф

```bash
git diff
```
→ прогноз (какие строки с `+` или `-`):

```bash
git add menu.txt
git diff
```
→ прогноз:

```bash
git diff --staged
```
→ прогноз:

```bash
git commit -m "меню: какао"
```

## `-am` и новый файл

```bash
echo "ask about sugar" > notes.txt
echo "water 10" >> menu.txt
git commit -am "вода и заметка"
git status --short
```
→ прогноз:

```bash
git restore notes.txt
```
→ прогноз:

```bash
rm notes.txt
```

## Ветки

```bash
git switch -c winter
echo "punch 90" >> menu.txt
git commit -am "зима: пунш"
git switch main
cat menu.txt
```
→ прогноз (последняя строка файла):

```bash
echo "tea 41" > tmp.txt
echo "tea 42" > tmp.txt
cat tmp.txt
```
(разминка: что делает `>`) → прогноз:

```bash
rm tmp.txt
```

```bash
echo "juice 80" >> menu.txt
git switch winter
```
→ прогноз (пройдёт или откажется? почему?):

```bash
git restore menu.txt
git switch winter
git switch main
```

## Сервер

```bash
git init --bare -b main ../server.git
git remote add origin ../server.git
git push -u origin main
cd ..
git clone server.git student
cd cafe
echo "cake 120" >> menu.txt
git commit -am "меню: торт"
git push
cd ../student
git status
```
→ прогноз (что в строке `Your branch is …`):

```bash
git fetch
git status
```
→ прогноз:

```bash
cat menu.txt
```
→ прогноз (последняя строка):

```bash
git pull
cat menu.txt
```
→ прогноз (последняя строка):

## Откаты

```bash
echo "ice 5" >> menu.txt
git commit -am "меню: лёд"
git reset --soft HEAD~1
git status --short
```
→ прогноз:

```bash
git commit -am "меню: лёд"
git reset HEAD~1
git status --short
```
→ прогноз:

```bash
git commit -am "меню: лёд"
git reset --hard HEAD~1
git status --short
cat menu.txt
```
→ прогноз (`status` и последняя строка файла):

```bash
git reflog -2
git reset --hard 'HEAD@{1}'
cat menu.txt
```
→ прогноз (последняя строка):

```bash
git push
git revert --no-edit HEAD
git log --oneline -3
```
→ прогноз (подписи трёх коммитов сверху вниз):

## Вопрос в конце

После `git reset HEAD~1` правка «ice 5» оказалась в файле. Файл
`menu.txt` в этот момент неотслеживаемый или изменённый? Как это видно
по `git status --short`?

Ответ:
