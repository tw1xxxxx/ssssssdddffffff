# Инструкция по копированию React файлов

## Быстрый способ (PowerShell)

Выполните из корня проекта:

```powershell
# Создаем папку ClientApp, если её нет
New-Item -ItemType Directory -Path "Backend\ClientApp" -Force

# Копируем файлы
Copy-Item "src" -Destination "Backend\ClientApp\src" -Recurse -Force
Copy-Item "public" -Destination "Backend\ClientApp\public" -Recurse -Force
Copy-Item "package.json" -Destination "Backend\ClientApp\package.json" -Force

# Копируем package-lock.json, если есть
if (Test-Path "package-lock.json") {
    Copy-Item "package-lock.json" -Destination "Backend\ClientApp\package-lock.json" -Force
}
```

## После копирования

1. Установите зависимости:
```bash
cd Backend/ClientApp
npm install
```

2. Запустите проект:
```bash
cd Backend
dotnet run
```

Или используйте скрипт:
```powershell
cd Backend
.\start-dev.ps1
```

## Что копировать

✅ **Обязательно:**
- `src/` - исходный код React
- `public/` - публичные файлы
- `package.json` - зависимости

✅ **Опционально:**
- `package-lock.json` - для точных версий

❌ **НЕ копировать:**
- `node_modules/` - установится через npm install
- `build/` - создастся при сборке
- `.git/` - не нужен

