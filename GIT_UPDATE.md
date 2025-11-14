# Инструкция по обновлению Git репозитория и очистке проекта

## Обновление Git репозитория

### Быстрое обновление (если нет локальных изменений)

```bash
git pull origin main
```

### Обновление с сохранением локальных изменений

```bash
# 1. Сохранить локальные изменения
git stash

# 2. Получить изменения с сервера
git pull origin main

# 3. Применить сохраненные изменения обратно
git stash pop
```

### Полное обновление (сброс к версии на сервере)

```bash
# ⚠️ ВНИМАНИЕ: Это удалит все локальные изменения!

# 1. Получить последние изменения
git fetch origin

# 2. Сбросить к версии на сервере
git reset --hard origin/main

# 3. Очистить неотслеживаемые файлы
git clean -fd
```

### Проверка статуса перед обновлением

```bash
# Посмотреть какие файлы изменены
git status

# Посмотреть разницу
git diff

# Посмотреть что изменилось на сервере
git fetch origin
git log HEAD..origin/main
```

## Очистка локальных настроек проекта

### Автоматическая очистка (рекомендуется)

#### Windows (PowerShell):
```powershell
.\reset-project-local.ps1
```

#### Linux/Mac (Bash):
```bash
chmod +x reset-project-local.sh
./reset-project-local.sh
```

### Ручная очистка

#### 1. Очистка .NET build файлов
```bash
# Windows
Remove-Item -Path "Backend\bin" -Recurse -Force
Remove-Item -Path "Backend\obj" -Recurse -Force

# Linux/Mac
rm -rf Backend/bin Backend/obj
```

#### 2. Очистка React build файлов
```bash
# Windows
Remove-Item -Path "Backend\ClientApp\build" -Recurse -Force
Remove-Item -Path "Backend\wwwroot\build" -Recurse -Force

# Linux/Mac
rm -rf Backend/ClientApp/build Backend/wwwroot/build
```

#### 3. Очистка node_modules
```bash
# Windows
Remove-Item -Path "Backend\ClientApp\node_modules" -Recurse -Force

# Linux/Mac
rm -rf Backend/ClientApp/node_modules
```

#### 4. Очистка publish папок
```bash
# Windows
Remove-Item -Path "Backend\publish" -Recurse -Force

# Linux/Mac
rm -rf Backend/publish
```

#### 5. Очистка кешей
```bash
# npm кеш
npm cache clean --force

# .NET кеш
dotnet nuget locals all --clear
```

## Полная переустановка проекта

### После очистки выполните:

```bash
# 1. Обновить репозиторий
git pull origin main

# 2. Установить зависимости
cd Backend/ClientApp
npm install

# 3. Собрать проект
npm run build
cd ../..

# 4. Проверить что всё работает
cd Backend
dotnet build
```

## Работа с ветками

### Переключение на другую ветку
```bash
git checkout branch-name
git pull origin branch-name
```

### Создание новой ветки
```bash
git checkout -b new-branch-name
```

### Просмотр всех веток
```bash
git branch -a
```

## Решение проблем

### Если git pull не работает из-за конфликтов

```bash
# 1. Посмотреть конфликты
git status

# 2. Разрешить конфликты вручную в файлах

# 3. Добавить разрешенные файлы
git add .

# 4. Завершить слияние
git commit -m "Разрешение конфликтов"
```

### Если нужно отменить локальные изменения

```bash
# Отменить изменения в конкретном файле
git checkout -- filename

# Отменить все изменения
git checkout -- .

# Отменить последний коммит (сохраняя изменения)
git reset --soft HEAD~1

# Отменить последний коммит (удаляя изменения)
git reset --hard HEAD~1
```

### Если нужно удалить неотслеживаемые файлы

```bash
# Посмотреть что будет удалено
git clean -n

# Удалить неотслеживаемые файлы
git clean -f

# Удалить неотслеживаемые файлы и папки
git clean -fd
```

## Полезные команды

```bash
# Посмотреть историю коммитов
git log --oneline

# Посмотреть изменения в файле
git diff filename

# Посмотреть кто изменил файл
git blame filename

# Создать тег версии
git tag -a v1.0.0 -m "Версия 1.0.0"
git push origin v1.0.0
```

## Типичный workflow

```bash
# 1. Проверить статус
git status

# 2. Сохранить локальные изменения (если нужно)
git stash

# 3. Обновить репозиторий
git pull origin main

# 4. Применить сохраненные изменения (если были)
git stash pop

# 5. Очистить проект (если нужно)
.\reset-project-local.ps1  # Windows
# или
./reset-project-local.sh   # Linux/Mac

# 6. Переустановить зависимости
cd Backend/ClientApp
npm install
npm run build
```

