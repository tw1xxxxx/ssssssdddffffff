# Обнуление Git репозитория

## Автоматический способ (рекомендуется)

```powershell
.\reset-git.ps1
```

Скрипт:
- Удалит существующий Git репозиторий
- Создаст новый чистый репозиторий
- Предложит добавить remote URL

## Ручной способ

### 1. Удалить существующий Git репозиторий

```powershell
# Удалить .git папку
Remove-Item -Path ".git" -Recurse -Force
```

### 2. Инициализировать новый репозиторий

```powershell
git init
```

### 3. Добавить remote (опционально)

```powershell
git remote add origin https://github.com/username/repository.git
```

### 4. Проверить настройки

```powershell
git remote -v
```

## После переинициализации

### 1. Добавить файлы в репозиторий

```powershell
git add .
```

### 2. Создать первый коммит

```powershell
git commit -m "Initial commit"
```

### 3. Отправить на сервер (если remote добавлен)

```powershell
git branch -M main
git push -u origin main
```

## Полная последовательность команд

```powershell
# 1. Удалить старый репозиторий
Remove-Item -Path ".git" -Recurse -Force

# 2. Инициализировать новый
git init

# 3. Добавить remote (замените на ваш URL)
git remote add origin https://github.com/username/repository.git

# 4. Добавить файлы
git add .

# 5. Создать первый коммит
git commit -m "Initial commit"

# 6. Переименовать ветку в main (если нужно)
git branch -M main

# 7. Отправить на сервер
git push -u origin main
```

## Важные замечания

⚠️ **ВНИМАНИЕ:** Переинициализация Git удалит:
- Всю историю коммитов
- Все ветки (кроме текущей)
- Все теги
- Настройки remote

✅ **Сохранено:**
- Все файлы проекта
- .gitignore файл
- Структура проекта

## Если нужно сохранить историю

Если вы хотите сохранить историю коммитов, но изменить remote:

```powershell
# Просто изменить URL remote
git remote set-url origin https://github.com/username/new-repository.git
```

## Проверка после переинициализации

```powershell
# Проверить статус
git status

# Проверить remote
git remote -v

# Проверить ветки
git branch
```

