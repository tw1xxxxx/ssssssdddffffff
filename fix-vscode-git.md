# Исправление неверного репозитория в VS Code

## Проблема
VS Code автоматически применяет неверный Git репозиторий.

## Решения

### 1. Проверить текущий remote URL

```bash
git remote -v
```

Покажет текущие настройки удаленного репозитория.

### 2. Изменить remote URL

#### Если нужно изменить URL существующего remote:

```bash
# Изменить URL для origin
git remote set-url origin https://github.com/username/correct-repository.git

# Или для другого remote
git remote set-url upstream https://github.com/username/correct-repository.git
```

#### Если нужно добавить новый remote:

```bash
# Добавить новый remote
git remote add origin https://github.com/username/correct-repository.git

# Или заменить существующий
git remote remove origin
git remote add origin https://github.com/username/correct-repository.git
```

### 3. Проверить настройки VS Code

#### В VS Code:

1. Откройте настройки: `Ctrl + ,` (или `Cmd + ,` на Mac)
2. Найдите "git"
3. Проверьте следующие настройки:
   - `git.enabled` - должен быть `true`
   - `git.path` - путь к Git (если установлен нестандартно)
   - `git.autofetch` - автоматическая загрузка изменений

#### Или через settings.json:

```json
{
  "git.enabled": true,
  "git.autofetch": true,
  "git.defaultCloneDirectory": "C:\\path\\to\\your\\projects"
}
```

### 4. Очистить кеш VS Code

#### Закрыть и переоткрыть VS Code:
1. Полностью закройте VS Code
2. Откройте заново
3. Откройте папку проекта

#### Очистить кеш Git в VS Code:

```bash
# Закрыть VS Code, затем:
# Windows
Remove-Item -Path "$env:APPDATA\Code\User\workspaceStorage" -Recurse -Force

# Или вручную удалить папку:
# C:\Users\YourUsername\AppData\Roaming\Code\User\workspaceStorage
```

### 5. Проверить несколько репозиториев в workspace

Если в workspace несколько папок с разными репозиториями:

1. Откройте Command Palette: `Ctrl + Shift + P`
2. Введите "Git: Show Git Output"
3. Проверьте какой репозиторий используется

Или проверьте в статус-баре VS Code (внизу) - там показывается текущий репозиторий.

### 6. Переинициализировать Git в проекте

```bash
# ⚠️ ВНИМАНИЕ: Это удалит текущую Git конфигурацию!

# Удалить .git папку (если нужно начать заново)
Remove-Item -Path ".git" -Recurse -Force

# Инициализировать новый репозиторий
git init

# Добавить правильный remote
git remote add origin https://github.com/username/correct-repository.git

# Проверить
git remote -v
```

### 7. Исправить через VS Code UI

1. Откройте Source Control панель: `Ctrl + Shift + G`
2. Нажмите на три точки `...` вверху
3. Выберите "Remote" → "Add Remote" или "Remove Remote"
4. Добавьте правильный remote URL

### 8. Проверить .git/config файл

Откройте файл `.git/config` в проекте и проверьте:

```ini
[remote "origin"]
    url = https://github.com/username/correct-repository.git
    fetch = +refs/heads/*:refs/remotes/origin/*
```

Если URL неверный, измените его вручную или через команду `git remote set-url`.

## Быстрое исправление

### Если знаете правильный URL репозитория:

```bash
# 1. Проверить текущий URL
git remote -v

# 2. Изменить на правильный
git remote set-url origin https://github.com/username/correct-repository.git

# 3. Проверить что изменилось
git remote -v

# 4. Перезапустить VS Code
```

### Если не знаете правильный URL:

1. Откройте GitHub/GitLab/Bitbucket в браузере
2. Перейдите в нужный репозиторий
3. Нажмите "Clone" и скопируйте URL
4. Используйте этот URL в команде выше

## Проверка после исправления

```bash
# Проверить remote
git remote -v

# Проверить подключение
git fetch origin

# Проверить статус
git status
```

## Дополнительные настройки VS Code

### Отключить автоматическую синхронизацию (если мешает):

В `settings.json`:
```json
{
  "git.autofetch": false,
  "git.enableSmartCommit": false
}
```

### Настроить правильную папку для Git:

```json
{
  "git.defaultCloneDirectory": "C:\\Projects",
  "git.scanRepositories": [
    "C:\\Projects"
  ]
}
```

## Если проблема сохраняется

1. Полностью закройте VS Code
2. Удалите кеш workspace: `%APPDATA%\Code\User\workspaceStorage`
3. Откройте VS Code заново
4. Откройте только нужную папку проекта (не workspace с несколькими папками)
5. Проверьте remote URL: `git remote -v`

