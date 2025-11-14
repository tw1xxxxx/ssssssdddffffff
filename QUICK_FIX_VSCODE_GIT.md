# Быстрое исправление неверного репозитория в VS Code

## Проблема
VS Code автоматически применяет неверный Git репозиторий.

## Быстрое решение

### Вариант 1: Через PowerShell скрипт (рекомендуется)

```powershell
.\fix-git-remote.ps1
```

Скрипт поможет изменить URL репозитория.

### Вариант 2: Вручную через команды

#### 1. Проверить текущий remote:
```powershell
git remote -v
```

#### 2. Изменить URL на правильный:
```powershell
git remote set-url origin https://github.com/username/правильный-репозиторий.git
```

#### 3. Проверить что изменилось:
```powershell
git remote -v
```

#### 4. Перезапустить VS Code

### Вариант 3: Через VS Code UI

1. Откройте Source Control панель: `Ctrl + Shift + G`
2. Нажмите на три точки `...` вверху панели
3. Выберите **"Remote"** → **"Add Remote..."** или **"Remove Remote"**
4. Если нужно изменить существующий:
   - Удалите старый: **"Remove Remote"** → выберите `origin`
   - Добавьте новый: **"Add Remote..."** → введите имя `origin` и правильный URL

### Вариант 4: Редактировать .git/config напрямую

1. Откройте файл `.git/config` в VS Code
2. Найдите секцию `[remote "origin"]`
3. Измените строку `url = ...` на правильный URL
4. Сохраните файл
5. Перезапустите VS Code

Пример правильного .git/config:
```ini
[remote "origin"]
    url = https://github.com/username/правильный-репозиторий.git
    fetch = +refs/heads/*:refs/remotes/origin/*
```

## Очистка кеша VS Code

Если проблема сохраняется после изменения remote:

1. **Закройте VS Code полностью**

2. **Удалите кеш workspace:**
   ```powershell
   Remove-Item -Path "$env:APPDATA\Code\User\workspaceStorage" -Recurse -Force
   ```
   
   Или вручную удалите папку:
   `C:\Users\ВашеИмя\AppData\Roaming\Code\User\workspaceStorage`

3. **Откройте VS Code заново**

4. **Откройте только нужную папку проекта** (не workspace с несколькими папками)

## Проверка после исправления

```powershell
# Проверить remote
git remote -v

# Проверить подключение
git fetch origin

# Проверить статус
git status
```

## Если у вас нет правильного URL репозитория

1. Откройте GitHub/GitLab/Bitbucket в браузере
2. Перейдите в нужный репозиторий
3. Нажмите кнопку **"Code"** или **"Clone"**
4. Скопируйте URL (HTTPS или SSH)
5. Используйте этот URL в команде `git remote set-url`

## Дополнительные настройки VS Code

### Отключить автоматическую синхронизацию (если мешает):

1. Откройте настройки: `Ctrl + ,`
2. Найдите `git.autofetch`
3. Снимите галочку или установите `false`

Или в `settings.json`:
```json
{
  "git.autofetch": false
}
```

### Проверить настройки Git в VS Code:

1. Откройте Command Palette: `Ctrl + Shift + P`
2. Введите `Git: Show Git Output`
3. Проверьте какой репозиторий используется

## Типичные проблемы

### Проблема: VS Code показывает несколько репозиториев

**Решение:** Откройте только одну папку проекта, а не workspace с несколькими папками.

### Проблема: Remote изменился, но VS Code все еще показывает старый

**Решение:**
1. Перезапустите VS Code
2. Очистите кеш workspace (см. выше)
3. Проверьте что в `.git/config` правильный URL

### Проблема: Не могу найти правильный URL репозитория

**Решение:**
- Если репозиторий на GitHub: `https://github.com/username/repository.git`
- Если репозиторий на GitLab: `https://gitlab.com/username/repository.git`
- Если репозиторий на Bitbucket: `https://bitbucket.org/username/repository.git`

## Быстрая команда для копирования

Если знаете правильный URL, просто выполните:

```powershell
git remote set-url origin ВАШ_ПРАВИЛЬНЫЙ_URL
```

Например:
```powershell
git remote set-url origin https://github.com/username/restaurant-website.git
```

