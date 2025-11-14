# Быстрый старт - Все в одном проекте

## Шаг 1: Скопируйте React файлы

Выполните из корня проекта (PowerShell):

```powershell
# Создаем папку
New-Item -ItemType Directory -Path "Backend\ClientApp" -Force

# Копируем файлы
Copy-Item "src" -Destination "Backend\ClientApp\src" -Recurse -Force
Copy-Item "public" -Destination "Backend\ClientApp\public" -Recurse -Force
Copy-Item "package.json" -Destination "Backend\ClientApp\package.json" -Force
if (Test-Path "package-lock.json") {
    Copy-Item "package-lock.json" -Destination "Backend\ClientApp\package-lock.json" -Force
}
```

## Шаг 2: Установите зависимости

```bash
cd Backend/ClientApp
npm install
```

## Шаг 3: Запустите Backend

```bash
cd Backend
dotnet run
```

**Всё!** Backend автоматически:
- ✅ Запустит React dev server
- ✅ Проксирует запросы
- ✅ API работает на `/api/*`

Откройте: **https://localhost:7227**

## Структура проекта

```
Backend/                    # Единственный проект
├── ClientApp/             # React приложение
│   ├── src/
│   ├── public/
│   └── package.json
├── Controllers/           # API контроллеры
│   └── FilesController.cs
├── wwwroot/              # Статические файлы
│   ├── build/           # Production build (после npm run build)
│   └── *.json          # JSON файлы данных
└── Program.cs           # Автоматически запускает React
```

## Production

1. Соберите React:
```bash
cd Backend/ClientApp
npm run build
```

2. Скопируйте build:
```powershell
Copy-Item "ClientApp\build\*" -Destination "wwwroot\build\" -Recurse -Force
```

3. Запустите:
```bash
cd Backend
dotnet run --configuration Release
```

## Преимущества

✅ **Один проект** - все вместе
✅ **Один сервер** - Backend запускает React автоматически
✅ **Простое развертывание** - один процесс
✅ **Нет сторонних серверов** - все встроено

