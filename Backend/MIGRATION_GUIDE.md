# Руководство по миграции React в Backend проект

## Шаг 1: Создайте структуру папок

Убедитесь, что папка `Backend/ClientApp` существует.

## Шаг 2: Скопируйте файлы React

Скопируйте следующие файлы и папки из корня проекта в `Backend/ClientApp/`:

### Обязательные файлы:
- `package.json`
- `package-lock.json` (если есть)

### Папки:
- `src/` → `Backend/ClientApp/src/`
- `public/` → `Backend/ClientApp/public/`

### Команды для копирования (Windows PowerShell):

```powershell
# Перейдите в корень проекта
cd "C:\restaurant-website (2)\restaurant-website"

# Скопируйте package.json
Copy-Item "package.json" -Destination "Backend\ClientApp\package.json"

# Скопируйте папку src
Copy-Item "src" -Destination "Backend\ClientApp\src" -Recurse

# Скопируйте папку public
Copy-Item "public" -Destination "Backend\ClientApp\public" -Recurse
```

## Шаг 3: Установите зависимости

```bash
cd Backend/ClientApp
npm install
```

## Шаг 4: Обновите пути в React приложении

Файлы уже настроены на использование `/api` вместо отдельного сервера.

## Шаг 5: Запустите проект

```bash
cd Backend
dotnet run
```

Откройте: `https://localhost:7227`

## Проверка

1. Backend должен запуститься на порту 7227
2. React dev server должен автоматически запуститься
3. Откройте `https://localhost:7227` - должно открыться React приложение
4. API должно работать на `https://localhost:7227/api/files/list`

## Если что-то не работает

1. Проверьте, что все файлы скопированы в `Backend/ClientApp/`
2. Убедитесь, что зависимости установлены (`npm install` в ClientApp)
3. Проверьте логи в консоли Backend
4. Убедитесь, что порт 7227 свободен

