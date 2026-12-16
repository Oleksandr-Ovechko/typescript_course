# Урок 7. Git: коммиты, ветки, обмен с сервером, откаты

Всё держится на двух мыслях:

1. **Правка проходит три места:** файлы в папке → `git add` → индекс →
   `git commit` → история. Почти каждая команда урока переводит правку
   из одного места в другое или назад;
2. **`origin/main` — не сервер, а ваша запись о нём.** `fetch` её
   обновляет, `pull` ещё и вливает новое в вашу ветку и меняет файлы.

**Прошли** настройку, коммит, дифф, ветки, сервер, `fetch`, `pull`,
`stash`, три режима `reset`, `revert` и `reflog`. **Не успели** `amend`,
возврат потерянного коммита через `reflog` и правило «до push / после
push» — с них начнём урок 8, а в конспекте они уже есть. Там же будет
тест 2.

Несколько мест ниже сформулированы точнее, чем прозвучали на занятии.
Если запомнилось иначе — верьте конспекту и проверьте в песочнице.

Запись занятия — в чате группы. [Домашка](homework/README.md) ·
[примеры](examples/README.md).

## Содержание

- [Настройка и песочница](#настройка-и-песочница)
- [Коммит: файлы → индекс → история](#коммит-файлы--индекс--история)
  - [Первый коммит](#первый-коммит)
  - [Коды `git status --short`](#коды-git-status---short)
  - [`add` берёт файл, каков он сейчас](#add-берёт-файл-каков-он-сейчас)
  - [`-am` и новые файлы](#-am-и-новые-файлы)
- [Как читать дифф](#как-читать-дифф)
  - [`git diff` и `git diff --staged`](#git-diff-и-git-diff---staged)
  - [Заголовок диффа](#заголовок-диффа)
  - [Исправленная строка — это минус и плюс](#исправленная-строка--это-минус-и-плюс)
- [Ветки](#ветки)
  - [Ветка — указатель на коммит](#ветка--указатель-на-коммит)
  - [Переключение меняет файлы на диске](#переключение-меняет-файлы-на-диске)
  - [Переключение с незакоммиченной правкой](#переключение-с-незакоммиченной-правкой)
  - [`git restore`](#git-restore)
- [Сервер, `fetch`, `pull`](#сервер-fetch-pull)
  - [Сервер в соседней папке](#сервер-в-соседней-папке)
  - [`fetch` — узнать, не трогая файлы](#fetch--узнать-не-трогая-файлы)
  - [`pull` = `fetch` + слияние](#pull--fetch--слияние)
- [`pull` поверх своих правок, `stash`](#pull-поверх-своих-правок-stash)
  - [`pull` отказался](#pull-отказался)
  - [`stash` — убрать правку в сторону и вернуть](#stash--убрать-правку-в-сторону-и-вернуть)
  - [Несколько отложенных правок](#несколько-отложенных-правок)
- [Откаты](#откаты)
  - [`amend` — поправить последний коммит](#amend--поправить-последний-коммит)
  - [`reset` — вернуть ветку назад](#reset--вернуть-ветку-назад)
  - [`reflog` — вернуть потерянный коммит](#reflog--вернуть-потерянный-коммит)
  - [`revert` — отменить отправленное](#revert--отменить-отправленное)
  - [Чем что отменять](#чем-что-отменять)
- [Если вы на Windows](#если-вы-на-windows)
- [Итог урока](#итог-урока)
- [Дальше: урок 8](#дальше-урок-8)
- [Словарь терминов](#словарь-терминов)

Ниже `$` — это начало команды, его не печатают. Под командой — её вывод.
SHA (номера вроде `1d1bfca`) у вас будут другими: сверяйте смысл.
Блоки с командами — куски урока, а не один сценарий подряд. Целиком,
с начала до конца, урок повторяет [задание 1 домашки](homework/01-predict-status.md),
а каждую тему отдельно — [примеры](examples/README.md).

**🖱 В VS Code** — у каждой темы таблица: где та же кнопка. Почти все
они в панели **Source Control** (`Ctrl+Shift+G`). `⋯` — меню **More
Actions…** в строке репозитория. Где написано «кнопки нет» — только
терминал. Любую команду можно найти и через `Ctrl+Shift+P`, набрав `Git:`.

---

## Настройка и песочница

Проверить, что git стоит и знает, кто вы:

```bash
git --version                     # нужна 2.28 или новее
git config --get user.name
git config --get user.email
git var GIT_EDITOR                # какой редактор git откроет на самом деле
```

Если имя и почта пустые — задать. Редактор и `pull.rebase` стоит
поставить всем:

```bash
git config --global user.name "Ваше Имя"
git config --global user.email "почта"
git config --global core.editor "code --wait"
git config --global pull.rebase false
```

| Команда | Что делает |
|---|---|
| `git config --get КЛЮЧ` | напечатать настройку. Пусто — не задана |
| `git config --global КЛЮЧ "значение"` | записать для всех ваших репозиториев. Без `--global` — только для текущего |
| `core.editor "code --wait"` | если git нужен от вас текст, он откроет VS Code и **подождёт, пока вы закроете вкладку** |
| `pull.rebase false` | чтобы `git pull` у всех вёл себя одинаково |

- Имя и почта попадают в каждый коммит. В публичном репозитории почту
  видят все. GitHub даёт для этого адрес `…@users.noreply.github.com`
  (Settings → Emails).
- Опечатка в имени ключа ошибки не даёт: настройка просто не действует.
  Поэтому редактор проверяют через `git var GIT_EDITOR`.
- Без `core.editor` откроется редактор в терминале. **nano:** `Ctrl+O`,
  Enter, `Ctrl+X`. **vim:** `Esc`, потом `:wq`.

Песочница — отдельная папка, чтобы не задеть ничего настоящего:

```console
$ cd ~
$ mkdir git-lesson
$ cd git-lesson
$ mkdir cafe
$ cd cafe
$ git init -b main
Initialized empty Git repository in /home/you/git-lesson/cafe/.git/
$ git status
On branch main

No commits yet

nothing to commit (create/copy files and use "git add" to track)
```

| Часть | Что значит |
|---|---|
| `mkdir ИМЯ` · `cd ИМЯ` | создать папку · перейти в неё. `cd ..` — на уровень выше |
| `git init` | завести репозиторий в текущей папке |
| `-b main` | имя первой ветки |
| `git status` | что сейчас происходит. Первая команда в любой непонятной ситуации, ничего не меняет |

Удалить папку `.git` — значит удалить историю, файлы останутся.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git config …`, `git var` | **кнопки нет** |
| `git init` | Source Control → **Initialize Repository** — есть, пока в открытой папке нет репозитория |
| `git status` | сама панель Source Control: списки **Staged Changes** и **Changes** |

---

## Коммит: файлы → индекс → история

Пример: [`01-commit.sh`](examples/01-commit.sh).

```
файлы в папке  ── git add ──►  индекс  ── git commit ──►  история
(правите сами)                 (что войдёт                (коммиты)
                                в следующий коммит)
```

### Первый коммит

```console
$ echo "tea 40" > menu.txt
$ git status --short
?? menu.txt
$ git add menu.txt
$ git status --short
A  menu.txt
$ git commit -m "меню: чай"
[main (root-commit) 1d1bfca] меню: чай
 1 file changed, 1 insertion(+)
 create mode 100644 menu.txt
$ git status
On branch main
nothing to commit, working tree clean
```

| Часть | Что значит |
|---|---|
| `echo "текст" > файл` | записать строку в файл, **стерев** всё, что в нём было |
| `echo "текст" >> файл` | **дописать** строку в конец |
| `git add ФАЙЛ` | положить файл в индекс таким, каков он **сейчас** |
| `git commit -m "…"` | сделать из индекса коммит; `-m` — подпись |

`>` и `>>` — не git, а сам терминал. Одна стрелка перезаписывает файл,
две — дописывают. На этом стоят все примеры урока: правка «дописать
строку» — это всегда `>>`.

После коммита чисто: папка, индекс и последний коммит совпадают.

**`.gitignore`** — файл со списком того, что git не должен замечать.
В репозитории курса там `node_modules/`. На файл, за которым git уже
следит, он не действует.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git add ФАЙЛ` | `+` справа от файла в **Changes** (**Stage Changes**); `+` у заголовка **Changes** — все сразу |
| `git commit -m "…"` | подпись в поле над списком → **✓ Commit** или `Ctrl+Enter` |
| файл в `.gitignore` | правый клик по файлу в **Changes** → **Add to .gitignore** |

### Коды `git status --short`

Две колонки: **левая — про индекс, правая — про файл в папке**.

| Код | Что значит | В VS Code |
|---|---|---|
| `??` | **неотслеживаемый**: файл новый, git о нём ничего не знает | `U` |
| `A ` | новый файл добавлен в индекс | `A` в **Staged Changes** |
| ` M` | **изменённый**: git файл знает, правка есть только в папке | `M` в **Changes** |
| `M ` | правка в индексе, войдёт в коммит | `M` в **Staged Changes** |
| `MM` | часть правки в индексе, ещё часть — только в папке | файл в обоих списках |

«Неотслеживаемый» — это только `??`. Файл с ` M` git знает: он был
в коммите, просто новая правка ещё не в индексе. Эти два слова легко
перепутать, а команды с ними ведут себя по-разному — ниже это не раз
пригодится.

### `add` берёт файл, каков он сейчас

Зачем индекс, если можно сразу коммитить? Посмотрите, что будет,
если поправить файл после `add`:

```console
$ echo "coffee 60" >> menu.txt
$ git add menu.txt
$ echo "cocoa 55" >> menu.txt
$ git status --short
MM menu.txt
$ git commit -m "меню: кофе"
[main b1af5b1] меню: кофе
 1 file changed, 1 insertion(+)
$ git status --short
 M menu.txt
```

- `MM`: слева — в индексе есть правка (кофе), справа — в файле есть ещё
  одна, не добавленная (какао).
- В коммит ушёл только кофе. `add` — не «пометить файл», а снять с него
  копию в эту секунду.
- Какао никуда не делось: ` M`, оно в файле.

Индекс нужен, чтобы коммитить не всё подряд, а то, что готово.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git commit` — только индекс | `⋯` → **Commit** → **Commit Staged**. Кнопка **✓ Commit** при непустом индексе делает то же |
| подпись не указана | откроется вкладка `COMMIT_EDITMSG`: написать и закрыть |

Если индекс пуст, кнопка **✓ Commit** спросит `Would you like to stage all
your changes and commit them directly?`. Кто нажал **Always**, тот дальше
коммитит всё подряд, не глядя. `git commit -m` сам не добавляет ничего.

### `-am` и новые файлы

В отдельном репозитории, где закоммичен только `tea 40`:

```console
$ echo "ask about sugar" > notes.txt
$ echo "water 10" >> menu.txt
$ git commit -am "вода и заметка"
[main 5e0b1a2] вода и заметка
 1 file changed, 1 insertion(+)
$ git status --short
?? notes.txt
```

| Часть | Что значит |
|---|---|
| `-a` | добавить в коммит правки во всех файлах, которые git **уже знает**, без `git add` |
| `-am` | `-a` и `-m` вместе |

`menu.txt` ушёл в коммит, поэтому ` M menu.txt` в статусе нет. Новый
`notes.txt` git не знает — `-a` его не берёт, он так и остался `??`.
Его нужно `git add`.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git commit -am "…"` | `⋯` → **Commit** → **Commit All**. **Отличие:** по умолчанию берёт и **новые** файлы |

---

## Как читать дифф

Пример: [`02-diff.sh`](examples/02-diff.sh).

### `git diff` и `git diff --staged`

```console
$ echo "cocoa 55" >> menu.txt
$ git diff
diff --git a/menu.txt b/menu.txt
index 4da6c84..8a107ab 100644
--- a/menu.txt
+++ b/menu.txt
@@ -1,2 +1,3 @@
 tea 40
 coffee 60
+cocoa 55
$ git add menu.txt
$ git diff
$ git diff --staged
diff --git a/menu.txt b/menu.txt
index 4da6c84..8a107ab 100644
--- a/menu.txt
+++ b/menu.txt
@@ -1,2 +1,3 @@
 tea 40
 coffee 60
+cocoa 55
```

| Команда | Что с чем сравнивает | Вопрос |
|---|---|---|
| `git diff` | файлы в папке с индексом | «что я ещё **не добавил**» |
| `git diff --staged` | индекс с последним коммитом | «что **уйдёт в коммит**» |
| `git diff HEAD` | файлы в папке с последним коммитом | «всё вместе» |

**`git diff` показывает только то, чего ещё нет в индексе.** После `add`
он пустой — и это не «изменений нет»: правка уже в индексе, её видно
через `--staged`.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git diff` | клик по файлу в **Changes** — вкладка `menu.txt (Working Tree)` |
| `git diff --staged` | клик по файлу в **Staged Changes** — вкладка `menu.txt (Index)` |
| сразу по всем файлам | значок у заголовка группы: **Open Changes** / **Open Staged Changes** |

Слева в такой вкладке — было, справа — стало. Цветные полоски у номеров
строк в обычном редакторе — то же самое: что изменено с последнего
коммита.

### Заголовок диффа

| Строка | Что значит |
|---|---|
| `diff --git a/menu.txt b/menu.txt` | две версии **одного файла**: `a` — было, `b` — стало |
| `index 4da6c84..8a107ab 100644` | номера этих двух версий файла. **Это не коммиты**: в простом `git diff` коммитов нет вообще, сравниваются папка и индекс |
| `--- a/menu.txt`, `+++ b/menu.txt` | строки версии `a` помечены `-`, версии `b` — `+` |
| `@@ -1,2 +1,3 @@` | где это: было 2 строки начиная с 1-й, стало 3 |
| строка с пробела | не менялась, показана для ориентира |
| `+` · `-` | добавлена · удалена |

### Исправленная строка — это минус и плюс

В редакторе `coffee 60` поменяли на `coffee 65`:

```console
$ git diff
diff --git a/menu.txt b/menu.txt
index 8a107ab..bd6d2f2 100644
--- a/menu.txt
+++ b/menu.txt
@@ -1,3 +1,3 @@
 tea 40
-coffee 60
+coffee 65
 cocoa 55
$ git commit -am "кофе подорожал"
[main 56f2693] кофе подорожал
 1 file changed, 1 insertion(+), 1 deletion(-)
$ git log --oneline
56f2693 (HEAD -> main) кофе подорожал
a8c7819 меню: какао
b1af5b1 меню: кофе
1d1bfca меню: чай
```

«Изменённых» строк в диффе не бывает, даже если поменялась одна цифра:
старая строка удалена, новая добавлена. Поэтому у одной правки
`1 insertion(+), 1 deletion(-)`.

`\ No newline at end of file` — не ошибка: в конце файла нет перевода
строки. Так бывает, если дописывать в редакторе. Тогда дописанная строка
тянет в дифф и предыдущую: у той меняется конец, и она тоже выходит
`-` и `+`. В примере `02-diff.sh` это видно.

| Часть | Что значит |
|---|---|
| `git log --oneline` | история, свежее сверху, по строке на коммит. Длинный вывод открывается постранично: выйти — `q` |

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git log --oneline` | раздел **Graph** внизу панели Source Control; клик по коммиту — его изменения |
| история одного файла | Explorer → **Timeline** |

---

## Ветки

Пример: [`03-branches.sh`](examples/03-branches.sh).

### Ветка — указатель на коммит

```console
$ git switch -c winter
Switched to a new branch 'winter'
$ echo "punch 90" >> menu.txt
$ git commit -am "зима: пунш"
[winter eec9a5a] зима: пунш
 1 file changed, 1 insertion(+)
$ git log --oneline
eec9a5a (HEAD -> winter) зима: пунш
56f2693 (main) кофе подорожал
a8c7819 меню: какао
b1af5b1 меню: кофе
1d1bfca меню: чай
```

```
1-й ◄── 2-й ◄── 3-й ◄── 4-й ◄── зима: пунш
                         ▲            ▲
                        main        winter ◄── HEAD
```

| Часть | Что значит |
|---|---|
| `git switch ВЕТКА` | перейти на ветку |
| `-c` | создать её от текущего коммита и перейти. В старых инструкциях — `git checkout -b` |

**Ветка — не копия папки и не «слепок репозитория», а имя, которое
указывает на один коммит.** После нового коммита имя переезжает на него.
Поэтому сдвинулась только `winter`, а `main` осталась, где была.
Поэтому же создать ветку ничего не стоит: это одна запись.

Слепок — это **коммит**: снимок всех файлов с подписью и ссылкой
на предыдущий коммит. Каждая стрелка на схеме — такая ссылка.

`HEAD` — где вы сейчас. Обычно указывает на ветку: `HEAD -> winter`.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git switch -c winter` | имя ветки (внизу слева или в строке репозитория) → **Create new branch…**; или `⋯` → **Branch** → **Create Branch…** |
| `git switch main` | имя ветки → выбрать из списка; или `⋯` → **Checkout to…** |

### Переключение меняет файлы на диске

```console
$ git switch main
Switched to branch 'main'
$ cat menu.txt
tea 40
coffee 65
cocoa 55
$ git switch winter
Switched to branch 'winter'
$ cat menu.txt
tea 40
coffee 65
cocoa 55
punch 90
```

Файл в папке один. `switch` берёт из `.git` снимок коммита, на который
указывает ветка, и кладёт его файлы в папку. Изменения он не «накатывает»
по одному, и общий предок веткам для этого не нужен: каждый коммит хранит
файлы целиком. Пунш не пропал: он в коммите на `winter`. Вкладка
в VS Code обновится сама.

| Часть | Что значит |
|---|---|
| `cat ФАЙЛ` | напечатать файл в терминал |

### Переключение с незакоммиченной правкой

```console
$ git switch main
Switched to branch 'main'
$ echo "ask about sugar" > notes.txt
$ git switch winter
Switched to branch 'winter'
$ git status --short
?? notes.txt
```

Новый файл переехал с нами: переключение его не затрагивает.

```console
$ git switch main
Switched to branch 'main'
$ echo "water 10" >> menu.txt
$ git switch winter
error: Your local changes to the following files would be overwritten by checkout:
	menu.txt
Please commit your changes or stash them before you switch branches.
Aborting
$ git status --short
 M menu.txt
?? notes.txt
```

**Правило:** git переносит незакоммиченную правку с собой, если
переключение её не затрёт, и **отказывается**, если затрёт. `menu.txt`
на ветках разный — правка затёрлась бы, git отказался и **ничего
не тронул**.

- **Это не конфликт.** Конфликт — когда git соединяет две правки одного
  места и не знает, какую оставить (урок 8). Здесь git ничего
  не соединял: он просто не стал переключаться.
- **Дело не в строках.** Git смотрит на файл целиком: если файл
  на ветках разный, а у вас в нём правка — отказ, даже если вы правили
  совсем другую строку. В примере `03-branches.sh` правят первую строку,
  а ветки отличаются последней — отказ всё равно есть.

Что делать дальше, git подсказывает сам: закоммитить правку или убрать
её в сторону (`stash`, ниже). Или выбросить — `git restore`.

🖱 **В VS Code** вместо отказа появляется окно: **Stash & Checkout** ·
**Migrate Changes** (перенести правку с собой) · **Force Checkout**
(**выбросит правки**) · Cancel.

### `git restore`

```console
$ git restore menu.txt
$ git status --short
?? notes.txt
$ git restore notes.txt
error: pathspec 'notes.txt' did not match any file(s) known to git
$ rm notes.txt
$ git status
On branch main
nothing to commit, working tree clean
```

| Команда | Что делает |
|---|---|
| `git restore ФАЙЛ` | вернуть файл к индексу: **выбросить** правку из папки. Файл остаётся отслеживаемым |
| `git restore --staged ФАЙЛ` | убрать правку из индекса обратно в папку. Из файла она не пропадёт |
| `rm ФАЙЛ` | удалить файл. Это не git, а терминал |

- `restore` выбрасывает правку **навсегда**: её нет ни в индексе,
  ни в коммите. Самая опасная команда урока.
- **Новые файлы (`??`) `restore` не трогает:** git о них ничего не знает,
  и отвечает ошибкой `pathspec … did not match any file(s) known to git`.
  Удалить новый файл — `rm`.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git restore ФАЙЛ` | стрелка-отмена справа от файла в **Changes** (**Discard Changes**) → **Discard File** |
| удалить новый файл | та же кнопка у файла с меткой `U` **удаляет сам файл** — в отличие от `git restore` |
| `git restore --staged ФАЙЛ` | `−` справа от файла в **Staged Changes** (**Unstage Changes**) |

---

## Сервер, `fetch`, `pull`

Пример: [`04-remote.sh`](examples/04-remote.sh).

До сих пор всё было на одной машине. Когда вы делаете `git pull`
в репозитории курса, участвуют трое: ведущий, GitHub и вы. На уроке
этих троих собрали в трёх папках:

```
cafe (автор)  ── push ──►  server.git  ── fetch / pull ──►  student (вы)
                           (вместо GitHub)
```

Сервер может лежать на GitHub, на своём сервере или просто в соседней
папке — для git это всё «адрес». Работать можно и вовсе без сервера:
ветки и история есть и локально.

### Сервер в соседней папке

```console
$ git init --bare -b main ../server.git
Initialized empty Git repository in /home/you/git-lesson/server.git/
$ git remote add origin ../server.git
$ git push -u origin main
To ../server.git
 * [new branch]      main -> main
branch 'main' set up to track 'origin/main'.
$ cd ..
$ git clone server.git student
Cloning into 'student'...
done.
$ cd student
$ git remote -v
origin	/home/you/git-lesson/server.git (fetch)
origin	/home/you/git-lesson/server.git (push)
$ git log --oneline
56f2693 (HEAD -> main, origin/main, origin/HEAD) кофе подорожал
a8c7819 меню: какао
b1af5b1 меню: кофе
1d1bfca меню: чай
```

| Часть | Что значит |
|---|---|
| `git init --bare` | репозиторий без файлов в папке, только история — так устроен сервер |
| `git remote add origin АДРЕС` | записать адрес сервера под именем `origin` |
| `git push origin main` | отправить коммиты ветки `main` |
| `-u` | запомнить пару «моя ветка — ветка на сервере»: дальше хватит `git push` |
| `git clone АДРЕС ПАПКА` | скопировать репозиторий целиком. `origin` и пара веток записываются сами |
| `git remote -v` | какие адреса записаны |

- `origin/main` в логе — **ваша запись** о том, где был `main`
  на сервере, когда вы с ним последний раз связывались. Не сам сервер.
- `push` отправил только `main`. Ветки `winter` на сервере нет.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git init --bare`, `git remote -v` | **кнопки нет** |
| `git remote add` | `⋯` → **Remote** → **Add Remote…** |
| `git push -u origin main` | **Publish Branch** — появляется, пока пары на сервере нет |
| `git clone` | `⋯` → **Clone**; в пустом окне — **Clone Repository** |
| `git log` с `origin/main` | **Graph**: облачко на коммите — ветка сервера |

### `fetch` — узнать, не трогая файлы

Автор поднял цену чая до 45, закоммитил и отправил (`git push`).
У студента:

```console
$ git status
On branch main
Your branch is up to date with 'origin/main'.

nothing to commit, working tree clean
$ git fetch
From /home/you/git-lesson/server
   56f2693..7a83aaa  main       -> origin/main
$ git status
On branch main
Your branch is behind 'origin/main' by 1 commit, and can be fast-forwarded.
  (use "git pull" to update your local branch)

nothing to commit, working tree clean
$ cat menu.txt
tea 40
coffee 65
cocoa 55
$ git diff main origin/main
diff --git a/menu.txt b/menu.txt
index bd6d2f2..6981a3a 100644
--- a/menu.txt
+++ b/menu.txt
@@ -1,3 +1,3 @@
-tea 40
+tea 45
 coffee 65
 cocoa 55
```

| Часть | Что значит |
|---|---|
| `git fetch` | скачать новые коммиты и сдвинуть запись `origin/…`. Ваши файлы и ветки не трогает, ничего не сравнивает |
| `git diff A B` | чем `B` отличается от `A`: минус — как в `A`, плюс — как в `B` |

- Первый `status` сказал `up to date` — и **не ошибся**: он сравнивает
  с записью `origin/main` и на сервер не ходит. Запись старая — значит,
  и ответ про старое.
- После `fetch` запись обновилась: `behind … by 1 commit`. Сравнил
  `status`, а не `fetch`. Файл — прежний, чай всё ещё 40.
- `git diff main origin/main` — посмотреть, что приедет, до того как
  приедет.
- **Привычка:** сел работать — сначала `git fetch`, потом `git status`.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git fetch` | `⋯` → **Fetch**; значок **Fetch From All Remotes** в заголовке **Graph** |
| `git push` | `⋯` → **Push**; значок **Push** в заголовке **Graph** |
| `behind 1` | `1↓` у имени ветки и на кнопке **Sync Changes** |
| `git diff main origin/main` | **Graph** → правый клик по коммиту → **Compare with Remote** или **Compare with…** |

VS Code умеет делать `fetch` сам по таймеру (настройка `git.autofetch`) —
тогда `behind` появится без вашей команды.

### `pull` = `fetch` + слияние

```console
$ git pull
Updating 56f2693..7a83aaa
Fast-forward
 menu.txt | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
$ cat menu.txt
tea 45
coffee 65
cocoa 55
```

- `pull` сделал `fetch` и влил `origin/main` в вашу ветку. Файл
  изменился.
- `Fast-forward` — своих коммитов у вас не было, git просто передвинул
  `main` вперёд.

**Если свои коммиты есть, `pull` их не перезаписывает.** Он соединяет
две истории: ваш коммит остаётся, рядом встаёт серверный, сверху —
коммит слияния. В файле будут обе правки. Если обе правки в одной
и той же строке — будет **конфликт**: git остановится и спросит, что
оставить. Тоже без потерь. Это урок 8, а пока — в примере
`04-remote.sh`, раздел «Свой коммит и pull».

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git pull` | `⋯` → **Pull**; значок **Pull** в заголовке **Graph** |
| `git pull`, потом `git push` | **Sync Changes** — делает **оба** действия сразу |

---

## `pull` поверх своих правок, `stash`

Пример: [`05-stash.sh`](examples/05-stash.sh).

### `pull` отказался

Ваша настоящая ситуация: вы правите домашку прямо в репозитории курса,
и тут выходит новый урок. В песочнице: автор поднял чай до 50 и отправил,
а у студента в файле незакоммиченная строка.

```console
$ echo "lemonade 70" >> menu.txt
$ git pull
From /home/you/git-lesson/server
   7a83aaa..5c2e4ef  main       -> origin/main
Updating 7a83aaa..5c2e4ef
error: Your local changes to the following files would be overwritten by merge:
	menu.txt
Please commit your changes or stash them before you merge.
Aborting
$ git status --short
 M menu.txt
$ cat menu.txt
tea 45
coffee 65
cocoa 55
lemonade 70
```

- Не прошло. Правило то же, что у `switch`: git смотрит на **файл
  целиком**. `pull` его перепишет, а в нём незакоммиченная правка.
- **Это отказ, а не конфликт:** в сообщении такого слова нет, `Aborting` —
  git ничего не сделал. Ваша правка цела, файл не тронут. Половина `fetch`
  сработала (`origin/main` обновился), слияние — нет.
- Если правка в файле, которого новые коммиты не касаются, `pull`
  пройдёт.

> «У меня другая ошибка: `untracked working tree files would be
> overwritten`». — Вы создали новый файл, и файл с таким же именем
> приехал с сервера. Переименуйте свой и повторите `git pull`.

🖱 **В VS Code** отказ выглядит как окно **Please clean your repository
working tree before checkout** — та же ошибка другими словами. **Show
Command Output** покажет текст git.

### `stash` — убрать правку в сторону и вернуть

Выбрасывать жалко, коммитить рано — уберём в сторону.

```console
$ git stash push -m "лимонад"
Saved working directory and index state On main: лимонад
$ git stash list
stash@{0}: On main: лимонад
$ git status --short
$ git pull
Updating 7a83aaa..5c2e4ef
Fast-forward
 menu.txt | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
$ git stash pop
Auto-merging menu.txt
On branch main
Your branch is up to date with 'origin/main'.

Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   menu.txt

no changes added to commit (use "git add" and/or "git commit -a")
Dropped refs/stash@{0} (a25be85cdbbfaa78720d1c8dfb998adc9426b435)
$ cat menu.txt
tea 50
coffee 65
cocoa 55
lemonade 70
```

| Часть | Что значит |
|---|---|
| `git stash push -m "…"` | убрать незакоммиченные правки в сторону; `-m` — подпись |
| `-u` | вместе с новыми файлами. Без него они остаются в папке |
| `git stash list` | что отложено; `stash@{0}` — последнее |
| `git stash pop` | вернуть последнее и убрать из списка |

- Обе правки на месте: чай автора и ваш лимонад. Менялись разные места
  файла, git сложил сам.
- Если место одно и то же, `pop` даст конфликт, а запись **останется
  в списке** — ничего не потеряется. Конфликты — урок 8.
- У `git stash pop` длинный вывод: читайте первую и последнюю строку.

```
git pull отказался:
правка нужна, но не готова   git stash push -m "…"   git pull   git stash pop
правка не нужна              git restore ФАЙЛ        git pull        (навсегда!)
правка готова                git commit -am "…"      git pull        (сольёт, урок 8)
```

### Несколько отложенных правок

Список отложенного работает как массив: `push` кладёт наверх, `pop`
снимает верхнюю. Номер `0` — последняя отложенная.

```console
$ git stash list
stash@{0}: On main: глинтвейн
stash@{1}: On main: лимонад
$ git stash apply 1
```

| Команда | Что делает |
|---|---|
| `git stash apply` | вернуть последнюю правку, но **оставить** её в списке |
| `git stash apply 1` | вернуть правку номер 1 (то же, что `'stash@{1}'`) |
| `git stash pop 1` | вернуть номер 1 и убрать из списка |
| `git stash drop 1` | удалить номер 1, **не применяя** |
| `git stash push -m "…" -- ФАЙЛ` | отложить только этот файл; остальные правки остаются в папке |

- **Отложить отдельный файл можно:** файлы перечисляют после `--`.
  В VS Code похожее делает **Stash Staged** — откладывает только то,
  что в индексе.
- **`drop` печатает SHA** удалённой записи: `Dropped refs/stash@{0} (940215f…)`.
  Пока git не почистил мусор, `git stash apply 940215f…` вернёт правку.
  Надёжнее не полагаться на это: что важно — коммитьте, коммит можно
  держать у себя и не отправлять.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git stash push -m "…"` | `⋯` → **Stash** → **Stash**; подпись спросит |
| с `-u` | `⋯` → **Stash** → **Stash (Include Untracked)** |
| только индекс | `⋯` → **Stash** → **Stash Staged** |
| `git stash list` | `⋯` → **Stash** → **View Stash…** |
| `git stash pop` | `⋯` → **Stash** → **Pop Latest Stash**; конкретную — **Pop Stash…** |
| `git stash apply` | `⋯` → **Stash** → **Apply Latest Stash**; конкретную — **Apply Stash…** |
| `git stash drop` | `⋯` → **Stash** → **Drop Stash…**; **Drop All Stashes…** — удалить все |

---

## Откаты

Пример: [`06-undo.sh`](examples/06-undo.sh).

### `amend` — поправить последний коммит

Правку вернули, коммитим — и опечатались в подписи:

```console
$ git commit -am "меню: лимонд"
[main 48f31ff] меню: лимонд
 1 file changed, 1 insertion(+)
$ git log --oneline -2
48f31ff (HEAD -> main) меню: лимонд
5c2e4ef (origin/main, origin/HEAD) чай снова подорожал
$ git commit --amend -m "меню: лимонад"
[main 2c5a641] меню: лимонад
 Date: Tue Dec 1 10:00:00 2026 +0000
 1 file changed, 1 insertion(+)
$ git log --oneline -2
2c5a641 (HEAD -> main) меню: лимонад
5c2e4ef (origin/main, origin/HEAD) чай снова подорожал
```

| Часть | Что значит |
|---|---|
| `git log -2` | только два последних коммита |
| `--amend` | заменить последний коммит новым: прежнее содержимое плюс то, что сейчас в индексе |
| `--amend --no-edit` | то же, подпись оставить: доложить забытый файл после `git add` |

SHA изменился — это **другой** коммит. `amend` не правит старый, а делает
новый вместо него. Поэтому — только пока коммит не отправлен.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git commit --amend -m "…"` | подпись в поле → `⋯` → **Commit** → **Commit (Amend)** |
| `git commit --amend --no-edit` | `+` у файла → **Commit (Amend)** с пустым полем: откроется прежняя подпись, закрыть вкладку |

### `reset` — вернуть ветку назад

А если коммит вообще не нужен?

```
git reset … HEAD~1        ветка — на коммит назад. А правка из него?
  --soft                  осталась в индексе                   M_
  (без флага, --mixed)    осталась в файле, не в индексе       _M
  --hard                  выброшена отовсюду                   чисто
```

```console
$ echo "ice 5" >> menu.txt
$ git commit -am "меню: лёд"
[main 77bfc52] меню: лёд
 1 file changed, 1 insertion(+)
$ git reset --soft HEAD~1
$ git status --short
M  menu.txt
$ git restore --staged menu.txt
$ git status --short
 M menu.txt
$ git commit -am "меню: лёд"
[main 77bfc52] меню: лёд
 1 file changed, 1 insertion(+)
$ git reset HEAD~1
Unstaged changes after reset:
M	menu.txt
$ git status --short
 M menu.txt
$ git commit -am "меню: лёд"
[main 77bfc52] меню: лёд
 1 file changed, 1 insertion(+)
$ git reset --hard HEAD~1
HEAD is now at 2c5a641 меню: лимонад
$ git status --short
$ cat menu.txt
tea 50
coffee 65
cocoa 55
lemonade 70
```

| Часть | Что значит |
|---|---|
| `HEAD~1` | на один коммит раньше `HEAD`. `HEAD~2` — на два |
| `git restore --staged ФАЙЛ` | убрать из индекса, в файле правка останется |

- **`reset` переставляет ветку.** Во всех трёх режимах она уходит
  на коммит назад, и коммит «меню: лёд» из ветки пропадает. Разница —
  только куда девается правка из него.
- **Файлы в папке меняет только `--hard`.** Без флага правка остаётся
  в файле (` M` — изменённый, не `??`: git файл знает), с `--soft` —
  в индексе.
- `--hard` выбрасывает и всё незакоммиченное в отслеживаемых файлах:
  перед ним — `git status`. Новые файлы (`??`) он не трогает.

🖱 **В VS Code:**

| Команда | Где кнопка |
|---|---|
| `git reset --soft HEAD~1` | `⋯` → **Commit** → **Undo Last Commit** — ровно это |
| `git reset HEAD~1` | одной кнопки нет: **Undo Last Commit**, потом `−` у файла |
| `git reset --hard HEAD~1` | **кнопки нет** — терминал |

### `reflog` — вернуть потерянный коммит

`--hard` убрал коммит со льдом из ветки. Но он был закоммичен — значит,
его можно найти:

```console
$ git reflog -3
2c5a641 (HEAD -> main) HEAD@{0}: reset: moving to HEAD~1
77bfc52 HEAD@{1}: commit: меню: лёд
2c5a641 (HEAD -> main) HEAD@{2}: reset: moving to HEAD~1
$ git reset --hard 'HEAD@{1}'
HEAD is now at 77bfc52 меню: лёд
$ git log --oneline -2
77bfc52 (HEAD -> main) меню: лёд
2c5a641 меню: лимонад
$ cat menu.txt
tea 50
coffee 65
cocoa 55
lemonade 70
ice 5
```

| Часть | Что значит |
|---|---|
| `git reflog` | журнал: где был `HEAD` после каждого действия — коммита, переключения, `reset`, `revert` |
| `'HEAD@{1}'` | где `HEAD` был **одно действие назад**. Кавычки нужны: в PowerShell фигурные скобки — особые символы |

- `HEAD~1` — на коммит раньше **по истории**. `HEAD@{1}` — на действие
  раньше **по журналу**. Это разное.
- Возвращает то, что **было закоммичено**. Правку, которую выбросили
  до коммита через `restore` или `--hard`, не вернёт ничто.
- Журнал только на вашей машине, на сервер он не уходит. И он не вечный:
  записи хранятся 90 дней, а про коммиты, которых нет ни в одной ветке, —
  30.

🖱 **В VS Code:** `git reflog` и `git reset --hard 'HEAD@{1}'` — **кнопок нет**.

### `revert` — отменить отправленное

Пока коммит только у вас, его можно переписать. А если его уже отправили
и скачали другие?

```console
$ git push
To /home/you/git-lesson/server.git
   5c2e4ef..77bfc52  main -> main
$ git revert --no-edit HEAD
[main c16bef4] Revert "меню: лёд"
 Date: Tue Dec 1 10:00:00 2026 +0000
 1 file changed, 1 deletion(-)
$ git log --oneline -3
c16bef4 (HEAD -> main) Revert "меню: лёд"
77bfc52 (origin/main, origin/HEAD) меню: лёд
2c5a641 меню: лимонад
$ git push
To /home/you/git-lesson/server.git
   77bfc52..c16bef4  main -> main
```

| Часть | Что значит |
|---|---|
| `git revert КОММИТ` | сделать **новый** коммит с обратной правкой |
| `--no-edit` | подпись по умолчанию, редактор не открывать |

Старый коммит остался, сверху лёг обратный. История только растёт,
поэтому `push` проходит, и у тех, кто уже скачал «меню: лёд», ничего
не сломается.

**Граница — push, а не коммит.** Пока коммит только у вас — `amend`
и `reset`. Отправили — только `revert`. `reset` отправленного коммита
переписывает общую историю: обычный `push` после него сервер не примет
(урок 8), а у тех, кто уже скачал, всё разъедется.

🖱 **В VS Code:** `git revert` — **кнопки нет**, терминал.

### Чем что отменять

```
где правка                        чем отменить
в файле                           git restore ФАЙЛ            (навсегда)
в индексе                         git restore --staged ФАЙЛ   (в файле останется)
в коммите, НЕ отправлен           git commit --amend · git reset
в коммите, отправлен              git revert
коммит потеряли                   git reflog
новый файл (??)                   rm ФАЙЛ                     (git его не знает)
```

---

## Если вы на Windows

Все команды `git …` на Windows те же самые. Отличаются команды вокруг них.
Самый простой путь — **Git Bash**: он ставится вместе с Git для Windows,
и там всё как в конспекте.

| В конспекте | 🪟 PowerShell 7 | 🪟 Windows PowerShell 5.1 |
|---|---|---|
| `echo "tea 40" > menu.txt` и `>>` | то же | **правку делать в VS Code**: `>` пишет файл в UTF-16, и git считает его двоичным — диффа не будет |
| `cat`, `cd ~`, `mkdir ИМЯ`, `rm ФАЙЛ` | то же | то же |
| `rm -rf ПАПКА` | `Remove-Item -Recurse -Force ПАПКА` | то же, что в PowerShell 7 |
| `команда1 && команда2` | то же | нет: по одной команде |
| `'HEAD@{1}'` | то же, **кавычки обязательны** | то же, кавычки обязательны |

Какая у вас версия — `$PSVersionTable.PSVersion`. Предупреждение git
про `CRLF`/`LF` на Windows — не ошибка: так там переводятся строки.

---

## Итог урока

1. Файлы → `add` → индекс → `commit` → история. `add` снимает копию файла
   в эту секунду. В непонятной ситуации — `git status`.
2. `??` — git файл не знает, ` M` — знает, правка не в индексе. `-a`
   берёт только знакомые файлы.
3. `git diff` — чего ещё **нет** в индексе, `--staged` — что уйдёт в коммит.
   Исправленная строка — это `-` и `+`.
4. Ветка — имя, указывающее на коммит. Переключение меняет файлы,
   а незакоммиченное git не затрёт: перенесёт или откажется. Отказ —
   не конфликт.
5. `fetch` — узнать, `pull` — узнать и влить. `origin/main` — запись,
   а не сервер. Свои коммиты `pull` не перезаписывает, а сливает.
6. `pull` отказался — `stash push`, `pull`, `stash pop`.
7. До push — `amend` и `reset`, после — `revert`. Потеряли коммит —
   `reflog`. Не было коммита — не вернуть.

---

## Дальше: урок 8

Начнём с того, что не успели: `amend`, возврат коммита через `reflog`,
граница push — и тест 2. Потом слияние своих веток, конфликт, отклонённый
`push` и pull request. Для pull request понадобится аккаунт на GitHub
и свой учебный репозиторий — это четвёртое задание домашки.

---

## Словарь терминов

| Термин | Что значит |
|--------|------------|
| **репозиторий** (repository) | папка, за историей которой следит git. Вся история лежит внутри, в скрытой папке `.git` |
| **индекс** (index, staging area) | то, что войдёт в следующий коммит. Набирается командой `git add`. Не путать с SHA — это имя коммита |
| **коммит** (commit) | снимок всех файлов, за которыми git следит, с подписью, автором, датой и ссылкой на предыдущий коммит. У каждого своё имя — SHA, например `1d1bfca` |
| **ветка** (branch) | имя, указывающее на один коммит. После нового коммита имя переезжает на него. Не копия файлов |
| **`HEAD`** | где вы сейчас. Обычно указывает на ветку |
| **удалённый репозиторий** (remote) | другой репозиторий, с которым обмениваются коммитами. `origin` — просто имя для его адреса. `origin/main` — ваша запись о том, где был его `main` |
| **слияние** (merge) | соединить две истории: взять чужие коммиты в свою ветку. Подробно — урок 8 |
| **`stash`** | отложенные правки: сохранены в репозитории, но не в ветке. Список: последняя — `stash@{0}` |
| **`reflog`** | журнал перемещений `HEAD` на вашей машине. По нему находят коммит, который пропал из ветки |

Слова урока, которые в словарь не вошли:
- **неотслеживаемый файл** (untracked, `??`) — git о нём не знает;
- **изменённый** (modified, ` M`) — знает, правка не в индексе;
- **fast-forward** — `pull` без своих коммитов: ветка просто передвинулась
  вперёд;
- **конфликт** — урок 8.
