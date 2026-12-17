# Урок 8. Git: слияние, конфликт, отклонённый push, pull request

Всё держится на двух мыслях:

1. **Слияние заканчивается коммитом.** Если обе ветки ушли вперёд, git
   делает коммит с двумя родителями. При конфликте он останавливается
   на полпути и ждёт: вы решаете, что останется в файле, и **сами делаете
   этот коммит**;
2. **Отказ, конфликт и отклонённый push — три разные вещи.** Отказ: git
   ничего не начал. Конфликт: начал и ждёт решения. Отклонённый push:
   на сервере есть коммит, которого у вас нет, — сначала заберите его.

**Прошли** откаты урока 7, слияние веток, конфликт, отклонённый push, pull
request, а ещё `rebase`, `detached HEAD`, `blame` и `worktree`. **Не успели**
показать конфликт, решённый до конца, и конфликт после `stash pop` — оба
разобраны ниже. Конфликт — главное в этом уроке и главное задание домашки.

Несколько мест ниже сформулированы точнее, чем прозвучали на занятии.
Если запомнилось иначе — верьте конспекту и проверьте в песочнице.

Запись занятия — в чате группы. [Домашка](homework/README.md) ·
[примеры](examples/README.md).

## Содержание

- [Что уточнили к уроку 7](#что-уточнили-к-уроку-7)
  - [`git diff` после `add`](#git-diff-после-add)
  - [`amend` — вместо, а не поверх](#amend--вместо-а-не-поверх)
  - [Что вернёт `reflog`, а что нет](#что-вернёт-reflog-а-что-нет)
- [Слияние своих веток](#слияние-своих-веток)
  - [Fast-forward — ветка передвинулась](#fast-forward--ветка-передвинулась)
  - [Коммит слияния](#коммит-слияния)
- [Конфликт](#конфликт)
  - [Откуда берётся](#откуда-берётся)
  - [Выйти: `merge --abort`](#выйти-merge---abort)
  - [Решить до конца](#решить-до-конца)
  - [Complete Merge — это ещё не коммит](#complete-merge--это-ещё-не-коммит)
  - [`merge` отказался: незакоммиченная правка](#merge-отказался-незакоммиченная-правка)
  - [Конфликт после `stash pop`](#конфликт-после-stash-pop)
- [Отклонённый push](#отклонённый-push)
  - [Сервер ушёл вперёд](#сервер-ушёл-вперёд)
  - [`pull` сливает, а не перезаписывает](#pull-сливает-а-не-перезаписывает)
  - [`push --force`](#push---force)
- [Pull request](#pull-request)
  - [Ветка и push](#ветка-и-push)
  - [Страница PR](#страница-pr)
  - [Ревью](#ревью)
  - [Слияние](#слияние)
- [`rebase`](#rebase)
- [`detached HEAD`](#detached-head)
- [Кто и когда: `blame`, `log -S`, `log -p`](#кто-и-когда-blame-log--s-log--p)
- [`worktree` — вторая папка того же репозитория](#worktree--вторая-папка-того-же-репозитория)
- [Итог урока](#итог-урока)
- [Дальше: урок 9](#дальше-урок-9)
- [Словарь терминов](#словарь-терминов)

Ниже `$` — это начало команды, его не печатают. Под командой — её вывод.
SHA у вас будут другими: сверяйте смысл. Место действия — то же меню кафе
и те же три папки, что в [уроке 7](../lesson-07/README.md#сервер-fetch-pull):
`cafe` — автор, `server.git` — сервер, `student` — вы. Цены и коммиты
здесь проще, чем были на экране. Темы целиком, от начала до конца, —
в [примерах](examples/README.md).

**🖱 В VS Code** — где та же кнопка. `⋯` — меню **More Actions…** в панели
**Source Control** (`Ctrl+Shift+G`).

---

## Что уточнили к уроку 7

Команды и кнопки — в [конспекте урока 7](../lesson-07/README.md). Здесь
только то, что легко перепутать.

### `git diff` после `add`

Булочку добавили в индекс, потом дописали мёд:

```console
$ echo "bun 25" >> menu.txt
$ git add menu.txt
$ echo "honey 20" >> menu.txt
$ git status --short
MM menu.txt
$ git diff
diff --git a/menu.txt b/menu.txt
index d916d31..8a48e58 100644
--- a/menu.txt
+++ b/menu.txt
@@ -2,3 +2,4 @@ tea 40
 coffee 60
 cocoa 55
 bun 25
+honey 20
$ git diff --staged
diff --git a/menu.txt b/menu.txt
index 8a107ab..d916d31 100644
--- a/menu.txt
+++ b/menu.txt
@@ -1,3 +1,4 @@
 tea 40
 coffee 60
 cocoa 55
+bun 25
```

`git diff` показал **только мёд**: он сравнивает файл с индексом, а булочка
уже в индексе. Что уйдёт в коммит — `git diff --staged`. Сделать `add`
на всё — и `git diff` будет пустым, хотя правки есть.

```console
$ git restore menu.txt
$ git commit -m "меню: булочка"
[main 1ac0aba] меню: булочка
 1 file changed, 1 insertion(+)
```

`restore` вернул файл **к индексу**: мёд выброшен, булочка осталась. Новый
файл (`??`) он не удалит — ответит ошибкой, потому что git о файле
не знает. Удалить новый файл — `rm`.

### `amend` — вместо, а не поверх

Закоммитили молоко, а в подписи — лишнее какао:

```console
$ echo "milk 15" >> menu.txt
$ git commit -am "меню: молоко и какао"
[main 85b1410] меню: молоко и какао
 1 file changed, 1 insertion(+)
$ git log --oneline
85b1410 (HEAD -> main) меню: молоко и какао
1ac0aba меню: булочка
d379274 (origin/main) меню
$ git commit --amend -m "меню: молоко"
[main e0b67c9] меню: молоко
 Date: Tue Dec 1 10:00:00 2026 +0000
 1 file changed, 1 insertion(+)
$ git log --oneline
e0b67c9 (HEAD -> main) меню: молоко
1ac0aba меню: булочка
d379274 (origin/main) меню
```

Коммитов как было три, так и осталось: новый встал **на место** последнего,
у него другой SHA. `reset` новых коммитов не делает вовсе — он переставляет
ветку на другой коммит.

### Что вернёт `reflog`, а что нет

В журнале — только перемещения `HEAD`: коммиты, переключения, `reset`,
слияния. `git add` и `git restore` туда не попадают.

| Что потеряли | Вернуть |
|---|---|
| коммит: сделали `git reset --hard` | можно: `git reflog`, потом `git reset --hard 'HEAD@{1}'` |
| правку, которую **не коммитили**: `git reset --hard` или `git restore` | **нельзя** |

Поэтому перед `--hard` — `git status`. Если есть что терять, закоммитьте
или отложите в `stash`.

**Граница — push.** Коммит не отправлен — `amend` и `reset`. Отправлен —
`revert`: он добавляет новый коммит с обратной правкой и не переписывает
то, что уже скачали другие.

```console
$ git push
To ../server.git
   d379274..e0b67c9  main -> main
```

---

## Слияние своих веток

Пример: [`01-merge.sh`](examples/01-merge.sh).

### Fast-forward — ветка передвинулась

```console
$ git switch -c dessert
Switched to a new branch 'dessert'
$ echo "cake 60" >> menu.txt
$ git commit -am "десерт: торт"
[dessert 2f31718] десерт: торт
 1 file changed, 1 insertion(+)
$ git switch main
Switched to branch 'main'
Your branch is up to date with 'origin/main'.
$ git merge dessert
Updating e0b67c9..2f31718
Fast-forward
 menu.txt | 1 +
 1 file changed, 1 insertion(+)
$ git log --oneline
2f31718 (HEAD -> main, dessert) десерт: торт
e0b67c9 (origin/main) меню: молоко
1ac0aba меню: булочка
d379274 меню
```

```
до:    меню ◄── булочка ◄── молоко ◄── торт
                              ▲          ▲
                             main     dessert

после: меню ◄── булочка ◄── молоко ◄── торт
                                         ▲
                                   main, dessert
```

| Часть | Что значит |
|---|---|
| `git merge ВЕТКА` | влить указанную ветку **в ту, на которой вы стоите** |
| `Fast-forward` | своих новых коммитов в `main` не было — git просто передвинул её вперёд. Нового коммита нет |

Так же работает `git pull`, когда своих коммитов у вас нет: внутри него
тот же `merge`.

### Коммит слияния

А если вперёд ушли обе ветки?

```console
$ git switch -c breakfast
Switched to a new branch 'breakfast'
$ echo "omelet 70" >> menu.txt
$ git commit -am "завтрак: омлет"
[breakfast 79ef27e] завтрак: омлет
 1 file changed, 1 insertion(+)
$ git switch main
Switched to branch 'main'
Your branch is ahead of 'origin/main' by 1 commit.
  (use "git push" to publish your local commits)
```

В редакторе: `tea 40` → `tea 45`.

```console
$ git commit -am "чай подорожал"
[main c1f5d83] чай подорожал
 1 file changed, 1 insertion(+), 1 deletion(-)
$ git merge --no-edit breakfast
Auto-merging menu.txt
Merge made by the 'ort' strategy.
 menu.txt | 1 +
 1 file changed, 1 insertion(+)
$ git log --oneline --graph -5
*   c1ca489 (HEAD -> main) Merge branch 'breakfast'
|\  
| * 79ef27e (breakfast) завтрак: омлет
* | c1f5d83 чай подорожал
|/  
* 2f31718 (dessert) десерт: торт
* e0b67c9 (origin/main) меню: молоко
$ cat menu.txt
tea 45
coffee 60
cocoa 55
bun 25
milk 15
cake 60
omelet 70
```

| Часть | Что значит |
|---|---|
| `--no-edit` | подпись по умолчанию (`Merge branch 'breakfast'`). Без него откроется вкладка с подписью: закройте её, и команда закончится |
| `git log --graph` | история рисунком: где ветки разошлись и где сошлись |
| `ort` | название способа слияния, который git берёт по умолчанию |

- У коммита слияния **два родителя** — он соединяет две истории. Сами
  коммиты никуда не переносятся и SHA не меняют.
- Правки в разных местах файла git сложил сам: и чай, и омлет на месте.
- Влитую ветку можно удалить: `git branch -d breakfast`. Если
  коммиты ветки больше нигде не сохранены, git откажется.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git merge ВЕТКА` | `⋯` → **Branch** → **Merge…** → выбрать ветку |
| `git log --graph` | раздел **Graph** внизу Source Control |
| `git branch -d` | `⋯` → **Branch** → **Delete Branch…** |

---

## Конфликт

Пример: [`02-conflict.sh`](examples/02-conflict.sh).

### Откуда берётся

Обе ветки поменяли одну и ту же строку: в `sale` кофе стал 50, в `main` — 65.

```console
$ git switch -c sale
Switched to a new branch 'sale'
```

В редакторе: `coffee 60` → `coffee 50`.

```console
$ git commit -am "акция: кофе 50"
[sale b9aaf4f] акция: кофе 50
 1 file changed, 1 insertion(+), 1 deletion(-)
$ git switch main
Switched to branch 'main'
Your branch is ahead of 'origin/main' by 4 commits.
  (use "git push" to publish your local commits)
```

В редакторе: `coffee 60` → `coffee 65`.

```console
$ git commit -am "кофе подорожал"
[main df48078] кофе подорожал
 1 file changed, 1 insertion(+), 1 deletion(-)
$ git merge sale
Auto-merging menu.txt
CONFLICT (content): Merge conflict in menu.txt
Automatic merge failed; fix conflicts and then commit the result.
$ git status --short
UU menu.txt
$ cat menu.txt
tea 45
<<<<<<< HEAD
coffee 65
=======
coffee 50
>>>>>>> sale
cocoa 55
bun 25
milk 15
cake 60
omelet 70
```

| Строка | Что значит |
|---|---|
| `<<<<<<< HEAD` | начало **вашего** варианта — ветки, на которой вы стоите |
| `=======` | граница |
| `>>>>>>> sale` | конец **входящего** варианта — ветки, которую вливаете |
| `UU` | файл изменён с обеих сторон, конфликт не решён |

Конфликт — не поломка: оба варианта в файле, ничего не потеряно. Git просто
не знает, какая цена верная, и спрашивает.

**Когда бывает, а когда нет:**

| Что поменяли ветки | Что будет |
|---|---|
| разные файлы | сольётся само |
| один файл, между правками есть нетронутая строка | сольётся само |
| **соседние** строки одного файла | **конфликт** |
| одну и ту же строку, по-разному | **конфликт** |

### Выйти: `merge --abort`

```console
$ git merge --abort
$ git status --short
$ cat menu.txt
tea 45
coffee 65
cocoa 55
bun 25
milk 15
cake 60
omelet 70
```

Всё как до `merge`. Не понимаете, что происходит, — выходите и начинайте
заново, а не правьте маркеры наугад.

### Решить до конца

Четыре шага: **файл → `add` → коммит → проверить.**

```console
$ git merge sale
Auto-merging menu.txt
CONFLICT (content): Merge conflict in menu.txt
Automatic merge failed; fix conflicts and then commit the result.
```

**Шаг 1. Привести файл к нужному виду** и убрать все три маркера.
Договорились на 55 — значит, вместо пяти строк от `<<<<<<<` до `>>>>>>>`
остаётся одна, `coffee 55`. Брать ровно один из двух вариантов никто
не обязывает.

```console
$ cat menu.txt
tea 45
coffee 55
cocoa 55
bun 25
milk 15
cake 60
omelet 70
```

**Шаг 2. `git add` — «этот файл решён».**

```console
$ git add menu.txt
$ git status
On branch main
Your branch is ahead of 'origin/main' by 5 commits.
  (use "git push" to publish your local commits)

All conflicts fixed but you are still merging.
  (use "git commit" to conclude merge)

Changes to be committed:
	modified:   menu.txt
```

Главное здесь — `All conflicts fixed but you are still merging`: конфликтов
больше нет, но **слияние ещё идёт**. Коммита нет, ветка `sale` не влита.

**Шаг 3. Коммит.** Он и заканчивает слияние.

```console
$ git commit --no-edit
[main 074a99c] Merge branch 'sale'
```

**Шаг 4. Проверить.**

```console
$ git status
On branch main
Your branch is ahead of 'origin/main' by 7 commits.
  (use "git push" to publish your local commits)

nothing to commit, working tree clean
$ git log --oneline --graph -4
*   074a99c (HEAD -> main) Merge branch 'sale'
|\  
| * b9aaf4f (sale) акция: кофе 50
* | df48078 кофе подорожал
|/  
*   c1ca489 Merge branch 'breakfast'
|\  
```

В графе линия `sale` сошлась с `main` — слито.

### Complete Merge — это ещё не коммит

В VS Code конфликт удобно решать в **Merge Editor**: сверху **Incoming**
(входящий вариант) и **Current** (ваш), снизу результат. Кнопка **Complete
Merge** сохраняет файл и делает `git add` — то есть шаги 1 и 2. **Шаг 3
остаётся за вами.**

| Как понять | Слияние открыто | Слияние закончено |
|---|---|---|
| `git status` | `you are still merging` или `You have unmerged paths` | `nothing to commit, working tree clean` |
| `git log --graph` | коммита слияния нет | сверху `Merge branch …` |
| `git branch --no-merged` | ветка в списке | ветки в списке нет |
| `git merge --abort` | **сработает и молча выбросит ваше решение** | `fatal: There is no merge to abort` |

В VS Code подсказка — кнопка в Source Control: пока слияние идёт,
в свежих версиях на месте **✓ Commit** стоит **✓ Continue**. Нажать её —
это и есть коммит.

Последняя строка таблицы — самая дорогая. `--abort` ничего не спрашивает: если
решить конфликт, забыть коммит и набрать его, решение пропадёт, а ветка
останется невлитой. В примере [`02-conflict.sh`](examples/02-conflict.sh)
это раздел «Решили, но коммита нет».

После коммита отменяют уже не слияние, а коммит: пока не отправили —
`git reset --hard HEAD~1`.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| выбрать вариант | строка над `<<<<<<<`: **Accept Current Change** (ваш) · **Accept Incoming Change** (входящий) · **Accept Both Changes** (оба подряд) |
| открыть Merge Editor | **Resolve in Merge Editor** внизу файла с конфликтом |
| `git add` | `+` у файла в группе **Merge Changes**; в Merge Editor — **Complete Merge** |
| `git commit` | **✓ Continue** (или **✓ Commit**) |
| `git merge --abort` | `Ctrl+Shift+P` → **Git: Abort Merge** |

**Accept Both** просто ставит оба варианта друг под другом — в меню окажется
два кофе. После любой кнопки перечитайте файл.

### `merge` отказался: незакоммиченная правка

```console
$ git switch -c juice
Switched to a new branch 'juice'
$ echo "juice 80" >> menu.txt
$ git commit -am "меню: сок"
[juice ffa809a] меню: сок
 1 file changed, 1 insertion(+)
$ git switch main
Switched to branch 'main'
Your branch is ahead of 'origin/main' by 7 commits.
  (use "git push" to publish your local commits)
$ echo "lemonade 70" >> menu.txt
$ git merge juice
Updating 074a99c..ffa809a
error: Your local changes to the following files would be overwritten by merge:
	menu.txt
Please commit your changes or stash them before you merge.
Aborting
$ git merge --abort
fatal: There is no merge to abort (MERGE_HEAD missing).
$ git status --short
 M menu.txt
```

Это **не конфликт**: `Aborting` — слияние даже не началось, файл не тронут.
Поэтому и прерывать нечего, `--abort` отвечает ошибкой. Дальше — как
с `pull` в [уроке 7](../lesson-07/README.md#pull-отказался): закоммитить
правку или `git stash push`, `git merge`, `git stash pop`.

### Конфликт после `stash pop`

Пример: [`03-stash-conflict.sh`](examples/03-stash-conflict.sh).

Отложили правку, а пока она лежала, та же строка поменялась в коммите.
В редакторе: `coffee 55` → `coffee 70`, не коммитить.

```console
$ git stash push -m "кофе 70"
Saved working directory and index state On main: кофе 70
```

В редакторе: `coffee 55` → `coffee 75`.

```console
$ git commit -am "кофе 75"
[main a5fab92] кофе 75
 1 file changed, 1 insertion(+), 1 deletion(-)
$ git stash pop
Auto-merging menu.txt
CONFLICT (content): Merge conflict in menu.txt
On branch main
Your branch is ahead of 'origin/main' by 8 commits.
  (use "git push" to publish your local commits)

Unmerged paths:
  (use "git restore --staged <file>..." to unstage)
  (use "git add <file>..." to mark resolution)
	both modified:   menu.txt

no changes added to commit (use "git add" and/or "git commit -a")
The stash entry is kept in case you need it again.
$ cat menu.txt
tea 45
<<<<<<< Updated upstream
coffee 75
=======
coffee 70
>>>>>>> Stashed changes
cocoa 55
bun 25
milk 15
cake 60
omelet 70
```

Маркеры те же, подписи другие: `Updated upstream` — что в последнем коммите,
`Stashed changes` — что было отложено. Решается так же: поправить файл, `add`,
коммит. Отличий два:

- **запись остаётся в списке** (`The stash entry is kept…`): при конфликте
  `pop` её не удаляет. Удалить самим, когда решение закоммичено;
- **`git merge --abort` здесь не работает**: слияния веток нет. Выйти —
  вернуть файл к последнему коммиту, отложенное останется в списке:
  `git restore --source=HEAD --staged --worktree menu.txt`.

Оставляем 70:

```console
$ git add menu.txt
$ git commit -m "кофе 70"
[main c2ac0e2] кофе 70
 1 file changed, 1 insertion(+), 1 deletion(-)
$ git stash drop
Dropped refs/stash@{0} (ccf59589ce54c5aef0bd2db66afe325ccf5800d5)
```

---

## Отклонённый push

Пример: [`04-push-rejected.sh`](examples/04-push-rejected.sh).

### Сервер ушёл вперёд

Вы в `student` закоммитили печенье, а автор тем временем поднял чай
до 50 и отправил раньше вас.

```console
$ echo "cookie 30" >> menu.txt
$ git commit -am "меню: печенье"
[main 4643c2c] меню: печенье
 1 file changed, 1 insertion(+)
```

```console
$ git push
To /home/you/git-lesson/server.git
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to '/home/you/git-lesson/server.git'
hint: Updates were rejected because the remote contains work that you do not
hint: have locally. This is usually caused by another repository pushing to
hint: the same ref. If you want to integrate the remote changes, use
hint: 'git pull' before pushing again.
hint: See the 'Note about fast-forwards' in 'git push --help' for details.
```

- **Это не конфликт.** Git не сравнивал строки: на сервере есть коммит,
  которого у вас нет, — и этого достаточно.
- **Push не прошёл.** Это не предупреждение: на сервер ничего не попало,
  ваш коммит остался только у вас.

### `pull` сливает, а не перезаписывает

```console
$ git pull --no-edit
From /home/you/git-lesson/server
   c2ac0e2..02aef6f  main       -> origin/main
Auto-merging menu.txt
Merge made by the 'ort' strategy.
 menu.txt | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
$ cat menu.txt
tea 50
coffee 70
cocoa 55
bun 25
milk 15
cake 60
omelet 70
cookie 30
$ git push
To /home/you/git-lesson/server.git
   02aef6f..b08e583  main -> main
$ git log --oneline --graph -4
*   b08e583 (HEAD -> main, origin/main, origin/HEAD) Merge branch 'main' of /home/you/git-lesson/server
|\  
| * 02aef6f чай 50
* | 4643c2c меню: печенье
|/  
* c2ac0e2 кофе 70
```

И чай автора, и ваше печенье на месте. Ваш коммит остался как был, рядом
встал серверный, сверху — коммит слияния. Если обе правки в одной строке,
`pull` остановится на [конфликте](#решить-до-конца): решить, `add`,
коммит — и только потом `push`.

```
push отклонён (fetch first)
   └─► git pull ──► слилось само ────────────────► git push
                └─► конфликт ─► файл, add, commit ─► git push
```

### `push --force`

`--force` ставит ветку на сервере на ваш коммит, **даже если там были
чужие**. С сервера они пропадут, и останутся только в копиях тех, кто
их сделал или успел скачать. На общей ветке — **никогда**. GitHub
по умолчанию не принимает `--force` в защищённую ветку.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git push` | `⋯` → **Push**. При отказе — окно `Can't push refs to remote. Try running "Pull" first to integrate your changes.` |
| `git pull`, потом `git push` | **Sync Changes** — оба сразу |

---

## Pull request

В общих проектах в `main` напрямую обычно не пушат. Отправляют свою ветку
и просят её влить — это и есть pull request. Он не команда git,
а страница GitHub вокруг слияния: дифф, обсуждение, кнопка. Внутри —
тот же `merge`.

### Ветка и push

```bash
git switch main
git pull                          # начать со свежей main
git switch -c menu-lemonade
# правка в редакторе
git add menu.txt
git commit -m "меню: лимонад"
git push -u origin menu-lemonade
```

| Часть | Что значит |
|---|---|
| `git push origin ВЕТКА` | отправить ветку. Если на сервере такой нет — она появится |
| `-u` | запомнить пару «моя ветка — ветка на сервере»: дальше хватит `git push` и `git pull` |

### Страница PR

1. На странице репозитория — жёлтая плашка **Compare & pull request**.
   Если её нет: **Pull requests** → **New pull request** и выбрать ветку
   в **compare**.
2. Проверьте строку **base: main ← compare: menu-lemonade**: во что
   и что вливаем.
3. Заголовок, описание «что и зачем» → **Create pull request**.

| Где на странице | Что там |
|---|---|
| **Conversation** | описание, обсуждение, проверки, кнопка слияния |
| **Commits** | коммиты ветки |
| **Files changed** | дифф: те же `-` и `+`, что в `git diff` |
| **Reviewers** (справа) | у кого вы **просите ревью** |
| **Assignees** (справа) | кто отвечает за PR. Запроса на ревью это не отправляет |

Нашли ошибку — не закрывайте PR: ещё один коммит и `git push` в ту же ветку,
PR обновится сам.

### Ревью

**Files changed** → навести на строку → значок комментария → текст → **Start
a review**. Закончили — **Review changes** → выбрать итог → **Submit
review**. Пока не нажали, комментарии видны только вам.

| Итог | Когда |
|---|---|
| **Comment** | просто замечания |
| **Approve** | можно вливать |
| **Request changes** | сначала исправить |

Одобрить свой собственный PR GitHub не даст.

### Слияние

**Merge pull request** → **Confirm merge**. По умолчанию GitHub делает коммит
слияния — тот же, что `git merge`. После этого ветку на GitHub можно удалить
кнопкой, а себе забрать результат:

```bash
git switch main
git pull
git branch -d menu-lemonade
```

- **Конфликт с `main` не мешает создать PR — он отключает кнопку слияния.**
  Решают его у себя: на своей ветке `git fetch`, `git merge origin/main`,
  файл, `add`, коммит, `git push`.
- **Update branch** — кнопка, которая вливает свежую `main` в вашу ветку
  прямо на GitHub. Она есть не всегда: зависит от настроек репозитория.

🖱 **В VS Code:** `git push -u` — **Publish Branch**. Самого PR во встроенном
git нет, он живёт в браузере.

---

## `rebase`

Пример: [`05-rebase.sh`](examples/05-rebase.sh).

Второй способ соединить ветки: не делать коммит слияния, а переписать
свои коммиты так, будто работа начата от свежей `main`.

```console
$ git switch -c autumn
Switched to a new branch 'autumn'
$ echo "pumpkin pie 80" >> menu.txt
$ git commit -am "осень: пирог"
[autumn 3c86591] осень: пирог
 1 file changed, 1 insertion(+)
$ git switch main
Switched to branch 'main'
Your branch is up to date with 'origin/main'.
$ echo "wash cups" > todo.txt
$ git add todo.txt
$ git commit -m "список дел"
[main 770bbd2] список дел
 1 file changed, 1 insertion(+)
 create mode 100644 todo.txt
$ git switch autumn
Switched to branch 'autumn'
$ git rebase main
Successfully rebased and updated refs/heads/autumn.
$ git log --oneline --graph -3
* 26c74bb (HEAD -> autumn) осень: пирог
* 770bbd2 (main) список дел
*   b08e583 (origin/main) Merge branch 'main' of /home/you/git-lesson/server
|\  
```

История — прямая линия, а у «осень: пирог» **другой SHA**: это новый коммит
вместо старого.

| | `merge` | `rebase` |
|---|---|---|
| ваши коммиты | остаются как были | создаются заново, SHA другие |
| история | расходится и сходится | прямая линия |
| конфликт | один раз на всё слияние | может быть **на каждом** переносимом коммите |
| выйти | `git merge --abort` | `git rebase --abort` |
| продолжить | `git add`, `git commit` | `git add`, `git rebase --continue` |

- **От конфликтов `rebase` не избавляет.** Он останавливается там же, где
  остановился бы `merge`: обе стороны поменяли одно место.
- **Ветку, которая уже на сервере и с которой работает кто-то ещё,
  не перебазируют.** На сервере остались старые коммиты, у вас — новые,
  и обычный push отклонят (`non-fast-forward`). Останется только `--force`.

🖱 **В VS Code:** `⋯` → **Branch** → **Rebase Branch…**; выйти —
`Ctrl+Shift+P` → **Git: Abort Rebase**.

---

## `detached HEAD`

Пример: [`06-look-back.sh`](examples/06-look-back.sh).

Обычно `HEAD` указывает на ветку. Можно встать и прямо на коммит —
посмотреть, как всё было:

```console
$ git switch --detach HEAD~1
HEAD is now at 770bbd2 список дел
$ git status
HEAD detached at 770bbd2
nothing to commit, working tree clean
$ git switch -
Previous HEAD position was 770bbd2 список дел
Switched to branch 'autumn'
```

Смотреть и запускать — сколько угодно. Коммитить — тоже можно, но такой
коммит **не принадлежит ни одной ветке**, и после переключения его
придётся искать в `reflog`. Хотите сохранить — сначала `git switch -c ИМЯ`.

`git switch -` — вернуться туда, где были до этого.

---

## Кто и когда: `blame`, `log -S`, `log -p`

```console
$ git blame -s menu.txt
02aef6fd 1) tea 50
c2ac0e24 2) coffee 70
^d379274 3) cocoa 55
1ac0abaa 4) bun 25
e0b67c92 5) milk 15
2f31718c 6) cake 60
79ef27e2 7) omelet 70
4643c2c0 8) cookie 30
26c74bb1 9) pumpkin pie 80
$ git log -S "cake" --oneline
2f31718 (dessert) десерт: торт
```

| Команда | На какой вопрос отвечает |
|---|---|
| `git blame ФАЙЛ` | кто **последним** менял каждую из **нынешних** строк. `-s` — без автора и даты. `^` у SHA — самый первый коммит |
| `git log -S "текст"` | в каких коммитах этот текст появился или исчез |
| `git log -p ФАЙЛ` | вся история файла, с диффом каждого коммита |

Удалённых строк и прежних версий в `blame` нет: он смотрит на файл, каков
он сейчас.

🖱 **В VS Code:** `Ctrl+Shift+P` → **Git: Toggle Git Blame Editor
Decoration**; история одного файла — Explorer → **Timeline**.

---

## `worktree` — вторая папка того же репозитория

Пример: [`07-worktree.sh`](examples/07-worktree.sh).

Работа не закончена, а срочно нужно исправить другое. Вместо `stash` —
вторая папка:

```console
$ git worktree add -b hotfix ../hotfix
Preparing worktree (new branch 'hotfix')
HEAD is now at 770bbd2 список дел
$ git worktree list
/home/you/git-lesson/cafe    770bbd2 [main]
/home/you/git-lesson/hotfix  770bbd2 [hotfix]
$ git worktree add ../second main
Preparing worktree (checking out 'main')
fatal: 'main' is already used by worktree at '/home/you/git-lesson/cafe'
```

- **У каждой папки своя ветка.** Открыть одну и ту же ветку в двух папках
  git не даёт — третья команда это показывает. Так же в разных папках
  работают несколько агентов: у каждого своя ветка, а результаты потом
  сливают.
- **История общая, файлы свои.** Коммит, сделанный в `hotfix`, сразу виден
  из `cafe` в `git log --all`, но файлы в `cafe` не изменятся, пока
  вы не сделаете `git merge hotfix`.

| Команда | Что делает |
|---|---|
| `git worktree add -b ВЕТКА ПУТЬ` | новая папка на новой ветке |
| `git worktree list` | какие папки есть и на каких они ветках |
| `git worktree remove ПУТЬ` | убрать папку. Ветка останется |
| `git worktree prune` | забыть о папках, которые удалили руками |

🖱 **В VS Code:** `Ctrl+Shift+P` → **Git: Create Worktree…**,
**Git: Delete Worktree…**

---

## Итог урока

1. `git diff` — чего нет в индексе, `--staged` — что уйдёт в коммит.
   `reflog` вернёт только то, что было закоммичено.
2. `git merge ВЕТКА` вливает её **в текущую**. Своих новых коммитов нет —
   fast-forward, есть — коммит слияния с двумя родителями.
3. Конфликт — обе стороны поменяли одно место или соседние строки. Выйти —
   `git merge --abort`.
4. Решить конфликт — файл, `add`, **коммит**, проверить. Complete Merge —
   это только `add`. Пока `git status` пишет `still merging`, слияния нет.
5. Push отклонён — на сервере чужой коммит: `pull`, потом `push`. `pull`
   сливает, а не перезаписывает. `--force` на общей ветке — никогда.
6. Pull request — страница GitHub вокруг `merge`. Ревью просят
   в **Reviewers**.
7. `rebase` переписывает коммиты и тоже может остановиться на конфликте.
   `worktree` — вторая папка со **своей** веткой.

---

## Дальше: урок 9

Git закончен, возвращаемся к TypeScript: типы объектов и модули — как
описать форму объекта и как разложить код по файлам.

---

## Словарь терминов

| Термин | Что значит |
|--------|------------|
| **fast-forward** | слияние, когда в текущей ветке нет своих новых коммитов: git просто передвигает её вперёд, на коммит вливаемой ветки. Нового коммита нет |
| **коммит слияния** (merge commit) | коммит с **двумя** родителями: он соединяет две ветки, которые обе ушли вперёд. Своих правок в нём нет, кроме решённого конфликта |
| **конфликт** (merge conflict) | обе стороны поменяли одно и то же место файла (или соседние строки), и git не знает, чей вариант верный. Он останавливает слияние, вписывает оба варианта в файл между маркерами `<<<<<<<`, `=======`, `>>>>>>>` и ждёт решения и коммита |
| **pull request** (PR) | запрос на слияние ветки в основную на GitHub: страница с диффом, обсуждением и кнопкой слияния. Внутри — тот же `merge` |
| **ревью** (review) | чтение чужого PR с комментариями к строкам. Итог — одобрить, попросить исправить или просто прокомментировать |

Слова урока, которые в план не входили:
- **`rebase`** — переписать свои коммиты так, будто они начаты от вершины
  другой ветки. SHA меняются;
- **`detached HEAD`** — `HEAD` указывает не на ветку, а прямо на коммит;
- **`worktree`** — ещё одна папка того же репозитория, на своей ветке.

Знакомые слова: **ветка**, **`HEAD`**, **удалённый репозиторий**,
**слияние**, **`stash`**, **`reflog`** —
[словарь урока 7](../lesson-07/README.md#словарь-терминов).
